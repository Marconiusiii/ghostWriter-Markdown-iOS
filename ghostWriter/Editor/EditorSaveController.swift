//
//  EditorSaveController.swift
//  ghostWriter
//
//  Serializes saves requested at explicit editor and app-lifecycle boundaries.
//  Ordinary text entry never reaches this controller.
//

import Foundation
#if DEBUG

// Temporary diagnostics. Compare content only in memory, on the next normal
// read. No extra coordinated file reads while a save or upload is in flight.
@MainActor
enum EditorSaveTrace {
	private static let writer = DispatchQueue(label: "ghostWriter.EditorSaveTrace")
	private static let run = String(UUID().uuidString.prefix(8))
	private static let start = ProcessInfo.processInfo.systemUptime
	private static var ids: [URL: Int] = [:]
	private static var saved: [Int: Int] = [:]
	private static var closing: [Int: Int] = [:]

	enum Event: String {
		case read, back, submit, writing, written, conflict, missing, failed, dismiss, disappear
	}

	static func record(_ event: Event, _ url: URL?, text: String? = nil, detail: String = "") {
		guard let url else { return }
		let key = url.standardizedFileURL.absoluteURL
		let id = ids[key] ?? ids.count + 1
		ids[key] = id
		let origin = start
		let ms = Int((ProcessInfo.processInfo.systemUptime - origin) * 1000)
		var message = "\(run) +\(ms)ms d\(id) \(event.rawValue) \(detail)"
		if let text {
			let bytes = Data(text.utf8)
			let fingerprint = bytes.hashValue
			message += " bytes=\(bytes.count)"
			if let prior = closing[id] { message += " matchesBack=\(prior == fingerprint)" }
			if let prior = saved[id] { message += " matchesWrite=\(prior == fingerprint)" }
			if event == .back { closing[id] = fingerprint }
			if event == .written { saved[id] = fingerprint }
		}
		let data = Data((message + "\n").utf8)
		writer.async {
			let log = URL.cachesDirectory.appendingPathComponent("EditorSave.log")
			do {
				if !FileManager.default.fileExists(atPath: log.path) {
					try data.write(to: log, options: .atomic)
					return
				}
				let handle = try FileHandle(forWritingTo: log)
				defer { try? handle.close() }
				if try handle.seekToEnd() > 512 * 1024 {
					try handle.truncate(atOffset: 0)
					try handle.seek(toOffset: 0)
				}
				try handle.write(contentsOf: data)
			} catch {
				print("Editor save trace could not be written.")
			}
		}
	}
}
#endif

nonisolated enum EditorSaveConflict: Equatable, Sendable {
    case changed(String)
    case missing
}

@MainActor
final class EditorSaveController {
    typealias SaveOperation = @MainActor @Sendable (
        _ text: String,
        _ url: URL,
        _ expectedContents: String
    ) async -> GuardedSaveResult

    private struct Request {
        let snapshot: EditorDocumentBufferSnapshot
        let url: URL
    }

    private let requiresExplicitSave: Bool
    private var saveOperation: SaveOperation?
    private var pendingRequest: Request?
	private var writing: EditorDocumentBufferSnapshot?
	private var closeRefresh: Task<Void, Never>?
    private var saving = false
    private var latestSubmittedRevision: Int
    private var announcementRequested = false
    private var settlementCallbacks: [() -> Void] = []

    private(set) var lastSavedText: String
    private(set) var lastSavedRevision: Int
    var currentURL: URL?
    var onConflict: ((EditorSaveConflict) -> Void)?
    var onFailure: ((_ explicitSave: Bool) -> Void)?
    var onExplicitSave: (() -> Void)?

    init(initialText: String, initialRevision: Int = 0, url: URL?, requiresExplicitSave: Bool = false) {
        self.requiresExplicitSave = requiresExplicitSave
        lastSavedText = initialText
        lastSavedRevision = initialRevision
        latestSubmittedRevision = initialRevision
        currentURL = url
    }

    var isSaving: Bool { saving || pendingRequest != nil }

    func configure(saveOperation: @escaping SaveOperation) {
        self.saveOperation = saveOperation
        drainIfNeeded()
    }

    func submit(
        _ snapshot: EditorDocumentBufferSnapshot,
        announce: Bool,
        whenSettled: (() -> Void)? = nil
    ) {
        guard HelpManualEditing.permitsSave(isManual: requiresExplicitSave, explicit: announce) else { return }
        if announce { announcementRequested = true }
        if let whenSettled { settlementCallbacks.append(whenSettled) }
#if DEBUG
		EditorSaveTrace.record(.submit, currentURL, text: snapshot.text,
			detail: "revision=\(snapshot.revision) saved=\(lastSavedRevision) latest=\(latestSubmittedRevision) busy=\(saving)")
#endif

		guard let url = currentURL else {
			let explicit = announcementRequested
			cancelPending()
			onFailure?(explicit)
			return
		}

		// A stale asynchronous submission must not replace newer work. At the
		// same revision, compare against the newest queued or in-flight text.
		if snapshot.revision >= latestSubmittedRevision {
			let latest = pendingRequest?.snapshot ?? writing
			let baseline = latest?.text ?? lastSavedText
			if snapshot.revision != (latest?.revision ?? lastSavedRevision)
				|| !baseline.utf8.elementsEqual(snapshot.text.utf8) {
				pendingRequest = Request(snapshot: snapshot, url: url)
			}
			latestSubmittedRevision = snapshot.revision
		}
		drainIfNeeded()
	}

	/// A finished write only covers the snapshot that was submitted. Recheck
	/// native text after each wait, including the Library metadata refresh.
	func prepareToClose(
		current: @escaping () -> EditorDocumentBufferSnapshot,
		refresh: @escaping () async -> Void,
		close: @escaping () -> Void
	) {
		guard !requiresExplicitSave else { return }
		let snapshot = current()
		if !isSettled(snapshot) {
			guard snapshot.revision >= latestSubmittedRevision else {
				onFailure?(false)
				return
			}
			submit(snapshot, announce: false) { [weak self] in
				self?.prepareToClose(current: current, refresh: refresh, close: close)
			}
			return
		}

		closeRefresh = Task { @MainActor in
			await refresh()
			guard !Task.isCancelled else { return }
			closeRefresh = nil
			if isSettled(current()) {
				close()
			} else {
				prepareToClose(current: current, refresh: refresh, close: close)
			}
		}
	}

	private func isSettled(_ snapshot: EditorDocumentBufferSnapshot) -> Bool {
		!isSaving && lastSavedRevision == snapshot.revision
			&& lastSavedText.utf8.elementsEqual(snapshot.text.utf8)
	}

    func hasUnsavedChanges(comparedTo revision: Int) -> Bool {
        revision != lastSavedRevision
    }

    func resetSaved(text: String, revision: Int) {
		cancelPending()
		lastSavedText = text
		lastSavedRevision = revision
		latestSubmittedRevision = revision
    }

    func cancelPending() {
		closeRefresh?.cancel()
		closeRefresh = nil
        pendingRequest = nil
        announcementRequested = false
        settlementCallbacks.removeAll()
    }

    private func drainIfNeeded() {
        guard !saving, pendingRequest != nil, saveOperation != nil else {
            settleIfPossible()
            return
        }
        saving = true
        Task { await drain() }
    }

    private func drain() async {
        while let request = pendingRequest, let saveOperation {
            pendingRequest = nil
			writing = request.snapshot
			defer { writing = nil }
            let expectedContents = lastSavedText
#if DEBUG
			EditorSaveTrace.record(.writing, request.url, text: request.snapshot.text,
				detail: "revision=\(request.snapshot.revision)")
#endif

            switch await saveOperation(
                request.snapshot.text,
                request.url,
                expectedContents
            ) {
            case .saved:
#if DEBUG
				EditorSaveTrace.record(.written, request.url, text: request.snapshot.text, detail: "revision=\(request.snapshot.revision)")
#endif
                lastSavedText = request.snapshot.text
                lastSavedRevision = request.snapshot.revision
            case .changedOnDisk(let externalText):
#if DEBUG
				EditorSaveTrace.record(.conflict, request.url, text: externalText, detail: "revision=\(request.snapshot.revision)")
#endif
                saving = false
                cancelPending()
                onConflict?(.changed(externalText))
                return
            case .missing:
#if DEBUG
				EditorSaveTrace.record(.missing, request.url, detail: "revision=\(request.snapshot.revision)")
#endif
                saving = false
                cancelPending()
                onConflict?(.missing)
                return
            case .failed:
#if DEBUG
				EditorSaveTrace.record(.failed, request.url, detail: "revision=\(request.snapshot.revision)")
#endif
                let wasExplicit = announcementRequested
                saving = false
                cancelPending()
                onFailure?(wasExplicit)
                return
            }
        }

        saving = false
        settleIfPossible()
    }

    private func settleIfPossible() {
        guard !saving, pendingRequest == nil else { return }

        if announcementRequested {
            announcementRequested = false
            onExplicitSave?()
        }

        let callbacks = settlementCallbacks
        settlementCallbacks.removeAll()
        callbacks.forEach { $0() }
    }
}

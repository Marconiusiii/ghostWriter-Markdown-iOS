//
//  EditorSaveController.swift
//  ghostWriter
//
//  Serializes saves requested at explicit editor and app-lifecycle boundaries.
//  Ordinary text entry never reaches this controller.
//

import Foundation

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

            switch await saveOperation(
                request.snapshot.text,
                request.url,
                expectedContents
            ) {
            case .saved:
                lastSavedText = request.snapshot.text
                lastSavedRevision = request.snapshot.revision
            case .changedOnDisk(let externalText):
                saving = false
                cancelPending()
                onConflict?(.changed(externalText))
                return
            case .missing:
                saving = false
                cancelPending()
                onConflict?(.missing)
                return
            case .failed:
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

//
//  EditorSaveControllerTests.swift
//  ghostWriterTests
//

import Foundation
import Testing
@testable import ghostWriter

@MainActor
struct EditorSaveControllerTests {

	@Test func cancellingDuringMetadataRefreshPreventsDismissal() async {
		let controller = EditorSaveController(initialText: "Draft", url: URL(fileURLWithPath: "/test.md"))
		await withCheckedContinuation { done in
			controller.prepareToClose(
				current: { EditorDocumentBufferSnapshot(text: "Draft", revision: 0) },
				refresh: {
					controller.cancelPending()
					#expect(Task.isCancelled)
					done.resume()
				},
				close: { Issue.record("Dismissed a cancelled close") }
			)
		}
	}

	@Test func changedTextAtSavedRevisionMustReachDiskBeforeClose() async throws {
		let initial = "# Draft\n\nText"
		let edited = initial + String(repeating: "\n", count: 10)
		let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".md")
		try Data(initial.utf8).write(to: url)
		defer { try? FileManager.default.removeItem(at: url) }
		let controller = EditorSaveController(initialText: initial, url: url)
		let queue = CoordinatedDocumentSaveQueue()
		controller.configure { text, destination, expected in
			let result = await queue.save(text: text, to: destination, ifUnchangedFrom: expected)
			return result == .saved ? .saved : .failed
		}
		var closed = false
		await withCheckedContinuation { done in
			controller.onFailure = { _ in done.resume() }
			controller.prepareToClose(
				current: { EditorDocumentBufferSnapshot(text: edited, revision: 0) },
				refresh: { #expect(controller.lastSavedText == edited) },
				close: { closed = true; done.resume() }
			)
		}
		#expect(closed)
		#expect(try Data(contentsOf: url) == Data(edited.utf8))
	}

	@Test func closeChecksEditsDuringBothWriteAndMetadataRefresh() async {
		let controller = EditorSaveController(initialText: "Draft", url: URL(fileURLWithPath: "/test.md"))
		var current = EditorDocumentBufferSnapshot(text: "Draft!", revision: 1)
		let added = "Draft!" + String(repeating: "\n", count: 10)
		let final = added + "Last edit"
		var writes: [String] = []
		var refreshes: [String] = []
		controller.configure { text, _, expected in
			#expect(expected == (writes.last ?? "Draft"))
			writes.append(text)
			if writes.count == 1 {
				current = EditorDocumentBufferSnapshot(text: added, revision: 11)
			}
			return .saved
		}
		await withCheckedContinuation { done in
			controller.prepareToClose(
				current: { current },
				refresh: {
					refreshes.append(controller.lastSavedText)
					if refreshes.count == 1 {
						current = EditorDocumentBufferSnapshot(text: final, revision: 11)
					}
				},
				close: { done.resume() }
			)
		}
		#expect(writes == ["Draft!", added, final])
		#expect(refreshes == [added, final])
		#expect(controller.lastSavedText == final)
		#expect(!controller.isSaving)
	}

	@Test func failedOrConflictingCloseDoesNotDismiss() async {
		for outcome in [GuardedSaveResult.failed, .missing, .changedOnDisk("External")] {
			let controller = EditorSaveController(initialText: "Draft", url: URL(fileURLWithPath: "/test.md"))
			controller.configure { _, _, _ in outcome }
			await withCheckedContinuation { done in
				controller.onFailure = { _ in done.resume() }
				controller.onConflict = { _ in done.resume() }
				controller.prepareToClose(
					current: { EditorDocumentBufferSnapshot(text: "Edited", revision: 1) },
					refresh: { Issue.record("Refreshed after unsuccessful save") },
					close: { Issue.record("Dismissed after unsuccessful save") }
				)
			}
			#expect(controller.lastSavedText == "Draft")
			#expect(!controller.isSaving)
		}
	}

	@Test func queuedClosePreservesNewlinesAndRejectsAnOlderSubmission() async throws {
		let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".md")
		let initial = "# Draft\n\nText"
		let updated = initial + String(repeating: "\n", count: 10)
		try Data(initial.utf8).write(to: url)
		defer { try? FileManager.default.removeItem(at: url) }
		let controller = EditorSaveController(initialText: initial, url: url)
		let gate = FirstSaveGate()
		let queue = CoordinatedDocumentSaveQueue()
		controller.configure { text, destination, expected in
			if text == initial + "\n" { await gate.pause() }
			let result = await queue.save(text: text, to: destination, ifUnchangedFrom: expected)
			#expect(result == .saved)
			return result == .saved ? .saved : .failed
		}
		let earlier = EditorDocumentBufferSnapshot(text: initial + "\n", revision: 1)
		var settledText: String?
		controller.submit(earlier, announce: false) {
			settledText = try? CoordinatedFileAccess().string(at: url)
		}
		await gate.waitUntilPaused()
		let buffer = EditorDocumentBuffer(initialText: initial)
		buffer.replace(text: updated, revision: 10)
		controller.submit(await buffer.snapshot(), announce: false)
		controller.submit(earlier, announce: false)
		#expect(settledText == nil)
		await gate.resume()
		for _ in 0..<500 where controller.isSaving {
			try await Task.sleep(for: .milliseconds(10))
		}
		#expect(!controller.isSaving)
		#expect(settledText == updated)
		#expect(controller.lastSavedRevision == 10)
		#expect(try Data(contentsOf: url) == Data(updated.utf8))
	}


    @Test func closeSettlementStillWaitsForTheGuardedSave() async throws {
        let url = URL(fileURLWithPath: "/tmp/note.md")
        let controller = EditorSaveController(initialText: "old", url: url)
        let saveGate = FirstSaveGate()
        var didSettle = false
        controller.configure { _, _, _ in
            await saveGate.pause()
            return .saved
        }

        controller.submit(
            EditorDocumentBufferSnapshot(text: "new", revision: 1),
            announce: false
        ) {
            didSettle = true
        }
        await saveGate.waitUntilPaused()
        #expect(!didSettle)

        await saveGate.resume()
        try await Task.sleep(for: .milliseconds(30))

        #expect(didSettle)
        #expect(controller.lastSavedRevision == 1)
    }

    @Test func boundarySaveWithoutAnnouncementDoesNotInvokeInterfaceCallbacks() async throws {
        let url = URL(fileURLWithPath: "/tmp/note.md")
        let controller = EditorSaveController(initialText: "old", url: url)
        var explicitFeedback = 0
        var failures = 0
        var conflicts = 0
        controller.onExplicitSave = { explicitFeedback += 1 }
        controller.onFailure = { _ in failures += 1 }
        controller.onConflict = { _ in conflicts += 1 }
        controller.configure { _, _, _ in .saved }

        controller.submit(
            EditorDocumentBufferSnapshot(text: "new", revision: 1),
            announce: false
        )
        try await Task.sleep(for: .milliseconds(30))

        #expect(controller.lastSavedText == "new")
        #expect(controller.lastSavedRevision == 1)
        #expect(explicitFeedback == 0)
        #expect(failures == 0)
        #expect(conflicts == 0)
    }

    @Test func newerRevisionIsSavedAfterAnInFlightRevision() async throws {
        let url = URL(fileURLWithPath: "/tmp/note.md")
        let controller = EditorSaveController(initialText: "zero", url: url)
        let recorder = SaveRecorder()
        let firstSaveGate = FirstSaveGate()
        controller.configure { text, _, expected in
            await recorder.append(text: text, expected: expected)
            if text == "one" { await firstSaveGate.pause() }
            return .saved
        }

        controller.submit(
            EditorDocumentBufferSnapshot(text: "one", revision: 1),
            announce: false
        )
        await firstSaveGate.waitUntilPaused()
        await withCheckedContinuation { continuation in
            controller.submit(
                EditorDocumentBufferSnapshot(text: "two", revision: 2),
                announce: false
            ) {
                continuation.resume()
            }
            Task { await firstSaveGate.resume() }
        }

        let saves = await recorder.saves
        #expect(saves.last?.text == "two")
        #expect(saves.last?.expected == "one")
        #expect(controller.lastSavedRevision == 2)
    }

    @Test func conflictIsSurfacedWithoutAdvancingSavedRevision() async throws {
        let url = URL(fileURLWithPath: "/tmp/note.md")
        let controller = EditorSaveController(initialText: "old", url: url)
        var conflict: EditorSaveConflict?
        controller.onConflict = { conflict = $0 }
        controller.configure { _, _, _ in .changedOnDisk("external") }

        controller.submit(
            EditorDocumentBufferSnapshot(text: "mine", revision: 1),
            announce: false
        )
        try await Task.sleep(for: .milliseconds(30))

        #expect(conflict == .changed("external"))
        #expect(controller.lastSavedText == "old")
        #expect(controller.lastSavedRevision == 0)
    }
}

private actor SaveRecorder {
    struct Save: Sendable {
        let text: String
        let expected: String
    }

    private(set) var saves: [Save] = []

    func append(text: String, expected: String) {
        saves.append(Save(text: text, expected: expected))
    }
}

private actor FirstSaveGate {
    private var isPaused = false
    private var pauseWaiters: [CheckedContinuation<Void, Never>] = []
    private var resumeContinuation: CheckedContinuation<Void, Never>?

    func pause() async {
        isPaused = true
        pauseWaiters.forEach { $0.resume() }
        pauseWaiters.removeAll()
        await withCheckedContinuation { continuation in
            resumeContinuation = continuation
        }
    }

    func waitUntilPaused() async {
        if isPaused { return }
        await withCheckedContinuation { continuation in
            pauseWaiters.append(continuation)
        }
    }

    func resume() {
        resumeContinuation?.resume()
        resumeContinuation = nil
    }
}

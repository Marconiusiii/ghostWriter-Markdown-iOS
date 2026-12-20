//
//  EditorTextSessionTests.swift
//  ghostWriterTests
//

import Testing
import UIKit
@testable import ghostWriter

@MainActor
struct EditorTextSessionTests {

	@Test func openingRequestSurvivesBindingResetAndWaitsForUsableBounds() {
		var requests = EditorCursorRequests()
		let first = requests.receive(36)
		#expect(first)
		let duplicate = requests.receive(36)
		#expect(!duplicate)
		#expect(requests.take(in: .zero) == nil)
		let cleared = requests.receive(nil)
		#expect(!cleared)
		#expect(requests.take(in: CGSize(width: 402, height: 0)) == nil)
		#expect(requests.take(in: CGSize(width: 0, height: 638)) == nil)
		#expect(requests.take(in: CGSize(width: 402, height: 638)) == 36)
		#expect(requests.take(in: CGSize(width: 402, height: 316)) == nil)
	}

	@Test func laterCommandsCanReplaceOrRepeatAnOffset() {
		var requests = EditorCursorRequests()
		let size = CGSize(width: 402, height: 316)
		let original = requests.receive(36)
		#expect(original)
		let replacement = requests.receive(0)
		#expect(replacement)
		#expect(requests.take(in: size) == 0)
		let repeated = requests.receive(0)
		#expect(!repeated)
		#expect(requests.take(in: size) == nil)
		let reset = requests.receive(nil)
		#expect(!reset)
		let laterCommand = requests.receive(0)
		#expect(laterCommand)
		#expect(requests.take(in: size) == 0)
	}

	@Test func openingRestoresFinalBlankLineOnceAndPreservesSubsequentMovement() {
		let text = String(repeating: "\n", count: 10) + "A👻B\n\n\n"
		let session = EditorTextSession(initialText: text)
		let view = MarkdownEditorTextView.makeTextKit1()
		session.attach(view)
		let controller = MarkdownEditorViewController(textView: view, session: session)
		controller.loadViewIfNeeded()
		view.frame = .zero
		view.selectedRange = NSRange(location: 1, length: 0)
		#expect(controller.receiveCursorRequest(text.count))
		controller.viewDidLayoutSubviews()
		#expect(view.selectedRange.location == 1)
		view.frame = CGRect(x: 0, y: 0, width: 402, height: 638)
		controller.viewDidLayoutSubviews()
		#expect(view.selectedRange == NSRange(location: text.utf16.count, length: 0))
		#expect(session.snapshot().selection.location == text.count)
		view.selectedRange = NSRange(location: 7, length: 0)
		#expect(!controller.receiveCursorRequest(text.count))
		view.frame.size.height = 316
		controller.viewDidLayoutSubviews()
		#expect(view.selectedRange.location == 7)
	}

	@Test func boundaryDetectsNativeTextWithoutAnEditCallback() async {
		let session = EditorTextSession(initialText: "Draft")
		let view = UITextView()
		session.attach(view)
		let updated = "Draft" + String(repeating: "\n", count: 10)
		view.text = updated
		let captured = session.saveSnapshot()
		#expect(captured.revision == 1)
		#expect(captured.text == updated)
		#expect(session.snapshot().revision == 1)
		let buffered = await session.documentBuffer.snapshot()
		#expect(buffered.text == updated)
		#expect(buffered.revision == 1)
	}

	@Test func repeatedReturnsReachTheCloseSnapshot() async {
		let initial = "# Draft\n\nText"
		let session = EditorTextSession(initialText: initial)
		let view = UITextView()
		session.attach(view)
		view.selectedRange = NSRange(location: initial.utf16.count, length: 0)
		for _ in 0..<10 {
			session.willApplyEdit(range: view.selectedRange, replacementText: "\n")
			view.insertText("\n")
			session.textDidChange(in: view)
		}
		let captured = session.snapshot()
		let buffered = await session.documentBuffer.snapshot()
		#expect(captured.text == initial + String(repeating: "\n", count: 10))
		#expect(captured.revision == 10)
		#expect(buffered.text == captured.text)
		#expect(buffered.revision == captured.revision)
	}

    @Test func renderReturnDoesNotRewindAnExternalReplacement() {
        let session = EditorTextSession(initialText: "Draft before review")
        let editor = UITextView()
        session.attach(editor)
        editor.selectedRange = NSRange(location: 6, length: 6)
        let position = session.pauseForRender()
        session.replaceText("New text", selection: TextSelection(location: 3, length: 0))
        session.returnFromRender(position)
        #expect(editor.text == "New text")
        #expect(editor.selectedRange == NSRange(location: 3, length: 0))
    }

    @Test func sustainedNativeTypingDoesNotTouchTheBackgroundBuffer() async {
        let buffer = EditorDocumentBuffer(initialText: "")
        let session = EditorTextSession(initialText: "", documentBuffer: buffer)
        let textView = UITextView()
        session.attach(textView)

        for location in 0..<1_000 {
            session.willApplyEdit(
                range: NSRange(location: location, length: 0),
                replacementText: "a"
            )
            textView.insertText("a")
            session.textDidChange(in: textView)
        }

        let status = session.statusSnapshot()
        #expect(status?.text == String(repeating: "a", count: 1_000))
        #expect(status?.selection.location == 1_000)
        #expect(status?.revision == 1_000)
        let typingSnapshot = await buffer.snapshot()
        #expect(session.revision == 1_000)
        #expect(typingSnapshot.text.isEmpty)
        #expect(typingSnapshot.revision == 0)

        _ = session.snapshot()
        let boundarySnapshot = await buffer.snapshot()
        #expect(boundarySnapshot.text == String(repeating: "a", count: 1_000))
        #expect(boundarySnapshot.revision == 1_000)
    }

    @Test func selectionChangesNeverChangeTheDocumentBuffer() async {
        let buffer = EditorDocumentBuffer(initialText: "A fairly long document")
        let session = EditorTextSession(
            initialText: "A fairly long document",
            documentBuffer: buffer
        )
        let textView = UITextView()
        session.attach(textView)

        for location in 0...textView.text.utf16.count {
            textView.selectedRange = NSRange(location: location, length: 0)
            session.selectionDidChange(in: textView)
        }

        let snapshot = await buffer.snapshot()
        #expect(session.revision == 0)
        #expect(snapshot.text == "A fairly long document")
    }

    @Test func explicitSnapshotSynchronizesTheLatestNativeText() async {
        let buffer = EditorDocumentBuffer(initialText: "Initial")
        let session = EditorTextSession(initialText: "Initial", documentBuffer: buffer)
        let textView = UITextView()
        session.attach(textView)

        session.willApplyEdit(
            range: NSRange(location: 0, length: 7),
            replacementText: "Second"
        )
        textView.text = "Second"
        session.textDidChange(in: textView)
        _ = session.snapshot()

        let snapshot = await buffer.snapshot()
        #expect(snapshot.text == "Second")
        #expect(snapshot.revision == 1)
    }

    @Test func explicitSnapshotConvertsUnicodeSelectionOnlyOnRequest() {
        let session = EditorTextSession(initialText: "A👻B")
        let textView = UITextView()
        session.attach(textView)
        textView.selectedRange = NSRange(location: 3, length: 0)
        session.selectionDidChange(in: textView)

        let snapshot = session.snapshot()

        #expect(snapshot.selection == TextSelection(location: 2, length: 0))
    }

    @Test func markedTextStyleReplacementsSynchronizeAtBoundary() async {
        let buffer = EditorDocumentBuffer(initialText: "")
        let session = EditorTextSession(initialText: "", documentBuffer: buffer)

        let textView = UITextView()
        session.attach(textView)
        session.willApplyEdit(
            range: NSRange(location: 0, length: 0),
            replacementText: "typ"
        )
        textView.text = "typ"
        session.textDidChange(in: textView)
        session.willApplyEdit(
            range: NSRange(location: 0, length: 3),
            replacementText: "typing"
        )
        textView.text = "typing"
        session.textDidChange(in: textView)
        _ = session.snapshot()

        let snapshot = await buffer.snapshot()
        #expect(snapshot.text == "typing")
        #expect(snapshot.revision == 2)
    }

    @Test func deliberateReplacementUpdatesNativeAndBufferedState() async {
        let buffer = EditorDocumentBuffer(initialText: "Old")
        let session = EditorTextSession(initialText: "Old", documentBuffer: buffer)
        let textView = UITextView()
        session.attach(textView)

        session.replaceText(
            "A👻B",
            selection: TextSelection(location: 2, length: 0)
        )
        let nativeSnapshot = session.snapshot()
        let bufferedSnapshot = await buffer.snapshot()

        #expect(textView.text == "A👻B")
        #expect(textView.selectedRange == NSRange(location: 3, length: 0))
        #expect(nativeSnapshot.text == "A👻B")
        #expect(nativeSnapshot.selection == TextSelection(location: 2, length: 0))
        #expect(bufferedSnapshot.text == "A👻B")
        #expect(bufferedSnapshot.revision == 1)
    }
}

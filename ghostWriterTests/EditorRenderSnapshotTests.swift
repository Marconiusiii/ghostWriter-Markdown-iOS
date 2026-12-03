import Foundation
import Testing
import UIKit
@testable import ghostWriter

@MainActor
struct EditorRenderSnapshotTests {
    @Test func previewRetainsCapturedTextWhileNativeEditorContinuesChanging() {
        let session = EditorTextSession(initialText: "# Field notes\n\nThe tide is rising.")
        let textView = UITextView()
        session.attach(textView)
        textView.selectedRange = NSRange(location: 4, length: 5)
        session.selectionDidChange(in: textView)
        let captured = session.snapshot()
        let preview = EditorRenderSnapshot(title: "Field notes", markdown: captured.text,
                                           documentURL: URL(fileURLWithPath: "/tmp/field-notes.md"))
        session.willApplyEdit(range: textView.selectedRange, replacementText: "updated")
        textView.text = "# Field notes\n\nThe tide has turned."
        textView.selectedRange = NSRange(location: 13, length: 0)
        session.textDidChange(in: textView)
        #expect(preview.markdown == "# Field notes\n\nThe tide is rising.")
        #expect(session.snapshot().text == textView.text)
        #expect(session.snapshot().selection.location == 13)
        let refreshed = EditorRenderSnapshot(title: preview.title, markdown: session.snapshot().text,
                                             documentURL: preview.documentURL)
        #expect(refreshed.markdown == "# Field notes\n\nThe tide has turned.")
        #expect(refreshed.id != preview.id)
    }
}

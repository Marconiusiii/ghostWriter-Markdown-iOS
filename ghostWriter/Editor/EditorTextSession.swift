//
//  EditorTextSession.swift
//  ghostWriter
//
//  Keeps UITextView authoritative while the writer is typing. Ordinary edits
//  never publish the document. Status reads after a pause are independent
//  of explicit snapshots for saving and editing commands.
//

import Foundation
import UIKit

nonisolated struct EditorTextSnapshot: Equatable, Sendable {
    let text: String
    let selection: TextSelection
    let revision: Int
}

@MainActor
final class EditorTextSession {
    private weak var textView: UITextView?
    var editorWindow: UIWindow? { textView?.window }
    private var storedText: String
    private var storedSelectedRange = NSRange(location: 0, length: 0)
    private var dismissedSelection: NSRange?
    let documentBuffer: EditorDocumentBuffer

    private(set) var revision = 0

    init(
        initialText: String,
        documentBuffer: EditorDocumentBuffer? = nil
    ) {
        self.storedText = initialText
        self.documentBuffer = documentBuffer
            ?? EditorDocumentBuffer(initialText: initialText)
    }

    func attach(_ textView: UITextView) {
        dismissedSelection = nil
        self.textView = textView
        textView.text = storedText
        storedSelectedRange = textView.selectedRange
    }

    /// Called before UIKit applies an accepted native edit. A revision counter
    /// is the only app-owned work on the ordinary typing path.
    func willApplyEdit(
        range _: NSRange,
        replacementText _: String
    ) {
        dismissedSelection = nil
        revision &+= 1
    }

    func textDidChange(in textView: UITextView) {
        dismissedSelection = nil
        storedSelectedRange = textView.selectedRange
    }

    /// Selection changes can be frequent during Braille composition. Store the
    /// native UTF-16 range without copying or scanning the document.
    func selectionDidChange(in textView: UITextView) {
        storedSelectedRange = textView.selectedRange
    }

    /// Only explicit Dismiss and Escape create a one-use typing position.
    func dismissKeyboard() {
        guard let textView, textView.isFirstResponder else { return }
        dismissedSelection = textView.markedTextRange == nil ? textView.selectedRange : nil
        if !textView.resignFirstResponder() { dismissedSelection = nil }
    }

    func resumeAfterKeyboardDismissal(in editor: UITextView) {
        guard editor === textView, let saved = dismissedSelection else { return }
        dismissedSelection = nil
        guard editor.markedTextRange == nil, saved.location != NSNotFound,
              NSMaxRange(saved) <= editor.textStorage.length else { return }
        // Honor a new selection. A collapsed range at the start is the reset
        // observed when reactivating the inactive editor with VoiceOver.
        let current = editor.selectedRange
        guard current == saved || current == NSRange(location: 0, length: 0) else { return }
        if current != saved { editor.selectedRange = saved }
        storedSelectedRange = saved
        editor.scrollRangeToVisible(saved)
    }

    /// File Actions ends entry without requesting a return to editing.
    func endTextEntry() {
        textView?.resignFirstResponder()
    }

    struct RenderPosition {
        fileprivate let range: NSRange
        fileprivate let revision: Int
        fileprivate let wasEditing: Bool
    }

    /// A hardware keyboard may leave only the editor accessory bar onscreen.
    func keyboardOccupiesContent(_ screenFrame: CGRect) -> Bool {
        guard let textView, let window = textView.window else { return false }
        let frame = window.convert(screenFrame, from: window.screen.coordinateSpace)
        let overlap = window.bounds.intersection(frame)
        let accessoryHeight = textView.inputAccessoryView?.bounds.height ?? 0
        return !overlap.isEmpty && overlap.height > accessoryHeight + window.safeAreaInsets.bottom
    }

    /// Keep UIKit's exact UTF-16 selection separate from status and save snapshots.
    func pauseForRender() -> RenderPosition? {
        guard let textView else { return nil }
        let position = RenderPosition(range: textView.selectedRange, revision: revision,
                                      wasEditing: textView.isFirstResponder)
        if position.wasEditing {
            textView.resignFirstResponder()
            // Calendar also allows direct re-entry before Close Preview.
            restoreRenderSelection(position, in: textView)
        }
        return position
    }

    @discardableResult
    func returnFromRender(_ position: RenderPosition?) -> Bool {
        guard let position, let textView else { return false }
        if position.wasEditing && !textView.isFirstResponder { textView.becomeFirstResponder() }
        restoreRenderSelection(position, in: textView)
        guard position.wasEditing, textView.isFirstResponder else { return false }
        textView.scrollRangeToVisible(textView.selectedRange)
        return true
    }

    /// In Calendar the editor stays interactive. A later selection takes precedence.
    @discardableResult
    func closeCalendarPreview(_ position: RenderPosition?) -> Bool {
        guard let position, position.wasEditing, let textView, !textView.isFirstResponder,
              position.revision == revision, position.range == textView.selectedRange else { return false }
        return returnFromRender(position)
    }

    func ownsEditor(_ view: UITextView) -> Bool { textView === view }

    private func restoreRenderSelection(_ position: RenderPosition, in textView: UITextView) {
        guard position.revision == revision, textView.markedTextRange == nil,
              position.range.location != NSNotFound,
              NSMaxRange(position.range) <= textView.textStorage.length else { return }
        if textView.selectedRange != position.range { textView.selectedRange = position.range }
        storedSelectedRange = position.range
    }

    /// Read committed text without changing the save buffer or the native selection.
    func statusSnapshot() -> EditorTextSnapshot? {
        guard textView?.markedTextRange == nil else { return nil }
        let text = textView?.text ?? storedText
        let range = textView?.selectedRange ?? storedSelectedRange
        return EditorTextSnapshot(text: text, selection: Self.selection(for: range, in: text), revision: revision)
    }

    /// Used only at an explicit action boundary.
    func snapshot() -> EditorTextSnapshot {
        let text = textView?.text ?? storedText
        let range = textView?.selectedRange ?? storedSelectedRange
        storedText = text
        storedSelectedRange = range
        documentBuffer.replace(
            text: text,
            revision: revision
        )
        return EditorTextSnapshot(
            text: text,
            selection: Self.selection(for: range, in: text),
            revision: revision
        )
    }

    /// Applies a deliberate transformation such as Indent, Insert, or conflict
    /// reload. This is never used to mirror ordinary typing back into UIKit.
    func replaceText(_ text: String, selection: TextSelection) {
        dismissedSelection = nil
        storedText = text
        revision &+= 1
        let range = Self.utf16Range(for: selection, in: text)
        storedSelectedRange = range
        textView?.text = text
        textView?.selectedRange = range
        textView?.scrollRangeToVisible(range)
        documentBuffer.replace(
            text: text,
            revision: revision
        )
    }

    func updateNativeSelection(_ range: NSRange) {
        dismissedSelection = nil
        storedSelectedRange = range
    }

    static func selection(for range: NSRange, in text: String) -> TextSelection {
        let safeLocation = min(max(0, range.location), text.utf16.count)
        let safeEnd = min(
            max(safeLocation, range.location + range.length),
            text.utf16.count
        )
        let location = characterOffset(for: safeLocation, in: text)
        let end = characterOffset(for: safeEnd, in: text)
        return TextSelection(location: location, length: max(0, end - location))
    }

    static func utf16Range(for selection: TextSelection, in text: String) -> NSRange {
        let safeLocation = min(max(0, selection.location), text.count)
        let safeEnd = min(
            max(safeLocation, selection.location + selection.length),
            text.count
        )
        let location = utf16Offset(for: safeLocation, in: text)
        let end = utf16Offset(for: safeEnd, in: text)
        return NSRange(location: location, length: max(0, end - location))
    }

    static func utf16Offset(for characterOffset: Int, in text: String) -> Int {
        guard characterOffset > 0 else { return 0 }
        guard characterOffset < text.count else { return text.utf16.count }
        let index = text.index(text.startIndex, offsetBy: characterOffset)
        return text.utf16.distance(from: text.utf16.startIndex, to: index)
    }

    private static func characterOffset(for utf16Offset: Int, in text: String) -> Int {
        guard utf16Offset > 0 else { return 0 }
        let utf16 = text.utf16
        guard utf16Offset < utf16.count else { return text.count }
        guard let index = utf16.index(
            utf16.startIndex,
            offsetBy: utf16Offset,
            limitedBy: utf16.endIndex
        ), let stringIndex = String.Index(index, within: text) else {
            return text.count
        }
        return text.distance(from: text.startIndex, to: stringIndex)
    }
}

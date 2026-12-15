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

#if DEBUG
/// One bounded, local trace per editor. Never serialize the document, labels or file URLs.
@MainActor
private final class EditorReturnTrace: NSObject {
    private weak var session: EditorTextSession?
    private var deadline: TimeInterval = 0
    private var sequence = 0
    private var events: [String] = []
    private var flushPending = false
    private static let writer = DispatchQueue(label: "ghostWriter.editorReturnTrace", qos: .utility)

    init(session: EditorTextSession) {
        self.session = session
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(focused(_:)),
            name: UIAccessibility.elementFocusedNotification, object: nil)
    }

    var isRecording: Bool { ProcessInfo.processInfo.systemUptime < deadline }

    func start() {
        deadline = ProcessInfo.processInfo.systemUptime + 45
    }

    @objc private func focused(_ note: Notification) {
        guard isRecording, UIAccessibility.isVoiceOverRunning, let session,
              let element = note.userInfo?[UIAccessibility.focusedElementUserInfoKey] as? NSObject else { return }
        let role: String
        if let editor = element as? UITextView, session.ownsEditor(editor) {
            role = "editor"
        } else if element.accessibilityTraits.contains(.button) {
            role = element.accessibilityLabel == String(localized: "Back") ? "back-button" : "button"
        } else if element.accessibilityTraits.contains(.header) {
            role = "heading"
        } else {
            role = "other"
        }
        session.traceReturn("voiceover-focused=\(role)")
    }

    func record(_ event: String) {
        sequence += 1
        let time = Int(ProcessInfo.processInfo.systemUptime * 1000)
        events.append("#\(sequence) ms=\(time) \(event)")
        if events.count > 256 { events.removeFirst() }
        guard !flushPending else { return }
        flushPending = true
        // Coalesce file writes only. Editing and focus events are observed synchronously.
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(200)) { [self] in
            flushPending = false
            let data = Data((events.joined(separator: "\n") + "\n").utf8)
            Self.writer.async {
                do {
                    try data.write(to: URL.cachesDirectory.appendingPathComponent("EditorReturn.log"),
                                   options: [.atomic, .completeFileProtection])
                } catch {
                    print("[EditorReturn] Could not save diagnostic trace.")
                }
            }
        }
    }
}
#endif

nonisolated struct EditorTextSnapshot: Equatable, Sendable {
    let text: String
    let selection: TextSelection
    let revision: Int
}

@MainActor
final class EditorTextSession {
    #if DEBUG
    private lazy var trace = EditorReturnTrace(session: self)

    func traceReturn(_ event: String, start: Bool = false) {
        if start { trace.start() }
        guard trace.isRecording, let textView else { return }
        let current = textView.selectedRange
        let saved = dismissedSelection.map { "\($0.location)+\($0.length)" } ?? "none"
        trace.record("\(event) selection=\(current.location)+\(current.length) saved=\(saved) revision=\(revision) active=\(textView.isFirstResponder) marked=\(textView.markedTextRange != nil)")
    }
    #endif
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
        #if DEBUG
        traceReturn("editor-attached")
        #endif
    }

    /// Called before UIKit applies an accepted native edit. A revision counter
    /// is the only app-owned work on the ordinary typing path.
    func willApplyEdit(
        range _: NSRange,
        replacementText _: String
    ) {
        dismissedSelection = nil
        revision &+= 1
        #if DEBUG
        traceReturn("edit-accepted")
        #endif
    }

    func textDidChange(in textView: UITextView) {
        dismissedSelection = nil
        storedSelectedRange = textView.selectedRange
        #if DEBUG
        traceReturn("text-changed")
        #endif
    }

    /// Selection changes can be frequent during Braille composition. Store the
    /// native UTF-16 range without copying or scanning the document.
    func selectionDidChange(in textView: UITextView) {
        storedSelectedRange = textView.selectedRange
        #if DEBUG
        traceReturn("selection-changed")
        #endif
    }

    /// Only explicit Dismiss and Escape create a one-use typing position.
    func dismissKeyboard() {
        #if DEBUG
        traceReturn("dismiss-request", start: true)
        #endif
        guard let textView, textView.isFirstResponder else { return }
        dismissedSelection = textView.markedTextRange == nil ? textView.selectedRange : nil
        #if DEBUG
        traceReturn("before-resign")
        #endif
        if !textView.resignFirstResponder() { dismissedSelection = nil }
        #if DEBUG
        traceReturn("after-resign")
        #endif
    }

    func editingDidBegin(in editor: UITextView) {
        guard editor === textView else { return }
        #if DEBUG
        traceReturn("begin-editing")
        #endif
        dismissedSelection = nil
    }

    /// Only explicit accessibility reactivation owns the saved position. Ordinary
    /// taps and cursor commands keep UIKit's chosen insertion point.
    func resumeDismissedEditorForVoiceOver(_ editor: UITextView) -> Bool {
        guard editor === textView, !editor.isFirstResponder, editor.isEditable,
              let saved = dismissedSelection, saved.location != NSNotFound,
              editor.markedTextRange == nil, NSMaxRange(saved) <= editor.textStorage.length else {
            return false
        }
        // Becoming first responder synchronously calls editingDidBegin. Keep a
        // local copy across that callback and finish the activation exactly once.
        let originalRevision = revision
        #if DEBUG
        traceReturn("voiceover-resume-start", start: true)
        #endif
        guard editor.becomeFirstResponder() else { return false }
        dismissedSelection = nil
        guard editor === textView, revision == originalRevision, editor.markedTextRange == nil,
              NSMaxRange(saved) <= editor.textStorage.length else { return true }
        if editor.selectedRange != saved { editor.selectedRange = saved }
        storedSelectedRange = saved
        editor.scrollRangeToVisible(saved)
        #if DEBUG
        traceReturn("voiceover-resume-complete")
        #endif
        return true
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
        #if DEBUG
        traceReturn("render-pause", start: true)
        defer { traceReturn("render-paused") }
        #endif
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
        #if DEBUG
        traceReturn("render-return", start: true)
        defer { traceReturn("render-return-complete") }
        #endif
        guard let position, let textView else { return false }
        if position.wasEditing && !textView.isFirstResponder { textView.becomeFirstResponder() }
        restoreRenderSelection(position, in: textView)
        guard position.wasEditing, textView.isFirstResponder else { return false }
        textView.scrollRangeToVisible(textView.selectedRange)
        if UIAccessibility.isVoiceOverRunning {
            #if DEBUG
            traceReturn("render-screen-changed-editor")
            #endif
            UIAccessibility.post(notification: .screenChanged, argument: textView)
        }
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
        #if DEBUG
        traceReturn("explicit-cursor-command")
        #endif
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

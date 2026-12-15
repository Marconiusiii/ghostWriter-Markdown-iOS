//
//  EditorCoordinator.swift
//  ghostWriter
//
//  The UITextViewDelegate behind MarkdownTextView.
//
//  This deliberately does almost nothing. The editor is raw markdown and the
//  text view owns its own text, its own selection, and its own speech. Earlier
//  versions of this file rewrote the whole document to continue lists and set
//  an accessibility value as the caret moved; both broke braille screen input
//  and fought what VoiceOver was already saying. Neither is worth it.
//
//  The one remaining behaviour is list continuation, and it is implemented as a
//  small insertion at the caret rather than a document replacement, so the text
//  view's own input machinery stays intact.
//

import SwiftUI
import UIKit

nonisolated struct MarkdownTypingCommitGate {
    private(set) var generation = 0

    mutating func issue() -> Int {
        generation += 1
        return generation
    }

    mutating func invalidate() {
        generation += 1
    }

    func accepts(_ token: Int) -> Bool {
        token == generation
    }
}

nonisolated struct MarkdownTypingAnnouncementFingerprint: Equatable {
    let message: String
    let structureEndUTF16Offset: Int
}

nonisolated enum MarkdownEditorAnnouncement {
    static func queued(_ message: String) -> NSAttributedString {
        NSAttributedString(
            string: message,
            attributes: [
                .accessibilitySpeechAnnouncementPriority:
                    UIAccessibilityPriority.low
            ]
        )
    }
}

@MainActor
final class EditorCoordinator: NSObject, UITextViewDelegate {
    var parent: MarkdownTextView
    private var pendingStatus: Task<Void, Never>?

    private func scheduleStatusRefresh() {
        pendingStatus?.cancel()
        guard parent.onStatusChange != nil else { return }
        pendingStatus = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            self?.parent.onStatusChange?()
        }
    }
    weak var textView: UITextView?
    private var isApplyingSmartListEdit = false
    private var pendingMarkedListReturn: DeferredListReturnPlan?
    private var typingCommitGate = MarkdownTypingCommitGate()
    private var lastTypingAnnouncement:
        MarkdownTypingAnnouncementFingerprint?

    init(_ parent: MarkdownTextView) {
        self.parent = parent
    }

    // MARK: - Keyboard accessory actions

    @objc func handleIndent() {
        parent.onIndent()
    }

    @objc func handleOutdent() {
        parent.onOutdent()
    }

    @objc func handleDismissKeyboard() {
        #if DEBUG
        parent.session.traceReturn("toolbar-dismiss", start: true)
        #endif
        parent.session.dismissKeyboard()
    }

    // MARK: - Typing

    func textViewDidBeginEditing(_ textView: UITextView) {
        parent.session.editingDidBegin(in: textView)
    }

    #if DEBUG
    func textViewDidEndEditing(_ textView: UITextView) {
        parent.session.traceReturn("end-editing")
    }
    #endif

    func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText: String
    ) -> Bool {
        if isApplyingSmartListEdit { return true }

        // A prior marked-text plan must never leak into a later edit if UIKit
        // did not deliver the expected change callback.
        pendingMarkedListReturn = nil

        if textView.markedTextRange != nil,
           parent.smartListsEnabled,
           range.length == 0,
           let plan = ListContinuation.deferredReturnPlan(
            in: textView.text ?? "",
            utf16Cursor: range.location,
            replacementText: replacementText
           ) {
            // Let Braille Screen Input commit its marked text and Return using
            // UIKit's native path. The minimal list edit follows in
            // textViewDidChange, after composition has completed.
            pendingMarkedListReturn = plan
            parent.session.willApplyEdit(
                range: range,
                replacementText: replacementText
            )
            return true
        }

        // Marked text other than a list Return remains completely native.
        if textView.markedTextRange != nil {
            parent.session.willApplyEdit(
                range: range,
                replacementText: replacementText
            )
            return true
        }

        guard parent.smartListsEnabled,
              ListContinuation.isReturn(replacementText),
              range.length == 0 else {
            parent.session.willApplyEdit(
                range: range,
                replacementText: replacementText
            )
            return true
        }

        let text = textView.text ?? ""
        let nsText = text as NSString

        // Find the line the caret sits on, working in UTF-16 because that is
        // what UIKit hands us.
        let lineRange = nsText.lineRange(for: NSRange(location: range.location, length: 0))
        var line = nsText.substring(with: lineRange)
        while line.last == "\n" || line.last == "\r" { line.removeLast() }

        guard let marker = ListMarker(line: line) else {
            parent.session.willApplyEdit(
                range: range,
                replacementText: replacementText
            )
            return true
        }

        if marker.content.trimmingCharacters(in: .whitespaces).isEmpty {
            // Empty item: clear the marker so the list ends. Replace just this
            // line, not the document.
            let lineLength = line.utf16.count
            let replaceRange = NSRange(location: lineRange.location, length: lineLength)
            if let textRange = textRange(in: textView, from: replaceRange) {
                parent.session.willApplyEdit(range: replaceRange, replacementText: "")
                isApplyingSmartListEdit = true
                textView.replace(textRange, withText: "")
                isApplyingSmartListEdit = false
            }
            announce("List ended")
        } else {
            // Continue the list by inserting only the newline and next marker
            // at the caret. `insertText` goes through the normal input path, so
            // undo, autocorrect state, and assistive input all behave.
            let insertion = "\n" + marker.nextItemPrefix
            parent.session.willApplyEdit(range: range, replacementText: insertion)
            isApplyingSmartListEdit = true
            textView.insertText(insertion)
            isApplyingSmartListEdit = false
            announce(continuationAnnouncement(for: marker))
        }

        return false
    }

    /// Describes the item that was just created. Without this the only feedback
    /// is the boundary-reached tone, which says nothing about what happened.
    private func continuationAnnouncement(for marker: ListMarker) -> String {
        let depth = LineAnalyzer.indentColumns(of: marker.indent) / 2

        let base: String
        switch marker.style {
        case .unordered:
            base = marker.taskBox != nil ? "Task added" : "Bullet added"
        case .ordered(let number):
            base = "Item \(number + 1) added"
        }

        return depth > 0 ? "\(base), level \(depth + 1)" : base
    }

    /// Speaks a short state change. This fires only on a deliberate structural
    /// transition — creating or ending a list item — never while typing
    /// ordinary text, so it does not talk over the user's own input echo.
    private func announce(_ message: String) {
        guard parent.voiceOverVerbosity.includesLightFeedback else { return }
        // A brief delay lets UIKit register its native typing feedback. Low
        // priority then queues this confirmation until that speech finishes
        // instead of interrupting translated text, Space, or Return feedback.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            UIAccessibility.post(
                notification: .announcement,
                argument: MarkdownEditorAnnouncement.queued(message)
            )
        }
    }

    private func textRange(in textView: UITextView, from nsRange: NSRange) -> UITextRange? {
        guard let start = textView.position(from: textView.beginningOfDocument, offset: nsRange.location),
              let end = textView.position(from: start, offset: nsRange.length) else { return nil }
        return textView.textRange(from: start, to: end)
    }

    func textViewDidChange(_ textView: UITextView) {
        applyPendingMarkedListReturn(in: textView)
        parent.session.textDidChange(in: textView)
        scheduleStatusRefresh()
        retainOnlyCurrentTypingAnnouncement(in: textView)
    }

    func nativeTextDidCommit(
        _ committedText: String,
        in textView: MarkdownEditorTextView
    ) {
        guard parent.voiceOverVerbosity.includesTypedStructureFeedback,
              !isApplyingSmartListEdit,
              !textView.isPerformingPaste else {
            typingCommitGate.invalidate()
            return
        }

        let token = typingCommitGate.issue()
        DispatchQueue.main.async { [weak self, weak textView] in
            guard let self, let textView,
                  self.typingCommitGate.accepts(token),
                  self.parent.voiceOverVerbosity
                    .includesTypedStructureFeedback else { return }
            self.announceCompletedStructure(
                in: textView,
                committedText: committedText
            )
        }
    }

    private func announceCompletedStructure(
        in textView: UITextView,
        committedText: String
    ) {
        guard parent.voiceOverVerbosity.includesTypedStructureFeedback,
              let fingerprint = typingAnnouncementFingerprint(
                in: textView,
                committedText: committedText
              ), fingerprint != lastTypingAnnouncement,
              fencedCodeState(in: textView) == false else { return }
        lastTypingAnnouncement = fingerprint
        announce(fingerprint.message)
    }

    private func retainOnlyCurrentTypingAnnouncement(
        in textView: UITextView
    ) {
        guard let lastTypingAnnouncement else { return }
        let text = textView.textStorage.string as NSString
        let caret = min(max(0, textView.selectedRange.location), text.length)
        let lastCharacter = caret > 0
            ? text.substring(with: NSRange(location: caret - 1, length: 1))
            : ""
        guard let current = typingAnnouncementFingerprint(
            in: textView,
            committedText: lastCharacter
        ), current == lastTypingAnnouncement else {
            self.lastTypingAnnouncement = nil
            return
        }
    }

    private func typingAnnouncementFingerprint(
        in textView: UITextView,
        committedText: String
    ) -> MarkdownTypingAnnouncementFingerprint? {
        guard let linePrefix = currentLinePrefix(in: textView),
              let candidate = MarkdownTypingAnnouncement.candidate(
                linePrefix: linePrefix,
                committedText: committedText
              ) else { return nil }
        let structureEnd = max(
            0,
            textView.selectedRange.location
                - candidate.trailingBoundaryUTF16Length
        )
        return MarkdownTypingAnnouncementFingerprint(
            message: candidate.message,
            structureEndUTF16Offset: structureEnd
        )
    }

    /// Copies only the portion of the current line before the caret. Extremely
    /// long lines are ignored so a structural announcement can never turn into
    /// an unbounded typing-path operation.
    private func currentLinePrefix(in textView: UITextView) -> String? {
        let text = textView.textStorage.string as NSString
        let caret = min(max(0, textView.selectedRange.location), text.length)
        let probe = caret > 0 ? caret - 1 : 0
        let lineRange = text.lineRange(
            for: NSRange(location: probe, length: 0)
        )
        let length = caret - lineRange.location
        guard length >= 0, length <= 8_192 else { return nil }
        return text.substring(
            with: NSRange(location: lineRange.location, length: length)
        )
    }

    /// A full fence scan happens only after a local candidate has already been
    /// recognized. The cap keeps that rare validation bounded in very large
    /// documents; beyond it, silence is safer than delayed or incorrect speech.
    private func fencedCodeState(in textView: UITextView) -> Bool? {
        let text = textView.textStorage.string as NSString
        let caret = min(max(0, textView.selectedRange.location), text.length)
        guard caret <= 131_072 else { return nil }

        var insideFence = false
        var location = 0
        while location < caret {
            let lineRange = text.lineRange(
                for: NSRange(location: location, length: 0)
            )
            guard lineRange.location < caret else { break }
            let line = text.substring(with: lineRange)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if line.hasPrefix("```") || line.hasPrefix("~~~") {
                insideFence.toggle()
            }
            let next = NSMaxRange(lineRange)
            guard next > location else { break }
            location = next
        }
        return insideFence
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        parent.session.selectionDidChange(in: textView)
        scheduleStatusRefresh()
    }

    private func applyPendingMarkedListReturn(in textView: UITextView) {
        guard let plan = pendingMarkedListReturn else { return }
        pendingMarkedListReturn = nil
        guard let edit = ListContinuation.editAfterNativeReturn(
            plan,
            in: textView.text ?? "",
            selectedRange: textView.selectedRange
        ), let textRange = textRange(
            in: textView,
            from: edit.range
        ) else { return }

        isApplyingSmartListEdit = true
        textView.replace(textRange, withText: edit.replacementText)
        textView.selectedRange = edit.selectedRange
        isApplyingSmartListEdit = false
        parent.session.updateNativeSelection(edit.selectedRange)

        switch plan.action {
        case .continueList:
            announce(continuationAnnouncement(for: plan.marker))
        case .endList:
            announce("List ended")
        }
    }
}

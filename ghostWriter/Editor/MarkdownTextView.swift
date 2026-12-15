//
//  MarkdownTextView.swift
//  ghostWriter
//
//  A UITextView hosted in SwiftUI. SwiftUI's TextEditor exposes no cursor or
//  selection, which rules out indentation controls and jump-to-heading.
//
//  The guiding rule here: this is a raw markdown text field and nothing more.
//  No accessibility label overrides, no accessibility value, no announcements,
//  no re-rendering of the user's text. UITextView already has years of work
//  behind its VoiceOver, braille screen input, and hardware keyboard support,
//  and every layer added on top of it is a layer that can break those.
//

import SwiftUI
import UIKit

struct MarkdownTextView: UIViewControllerRepresentable {
    let session: EditorTextSession

    var smartListsEnabled: Bool
    var voiceOverVerbosity: VoiceOverVerbosity
    var editorFontDesign: EditorFontDesign
    var keyboardShortcutsEnabled: Bool
    var headingSwipeNavigationEnabled: Bool
    /// Set by the parent to move the cursor, for example from the outline.
    /// Cleared once applied.
    @Binding var pendingCursorOffset: Int?

    /// A new identifier requests the system Find and Replace navigator. An
    /// identifier instead of a Boolean ensures one request is handled once.
    @Binding var pendingFindRequest: UUID?

    /// Keyboard accessory actions. These are supplied by the editor screen and
    /// attached to the text view as its input accessory view, which is the only
    /// placement that reliably reaches this hosted UIKit editor — SwiftUI's
    /// `.keyboard` toolbar placement does not apply to a hosted UIKit view.
    var onIndent: () -> Void = {}
    var onOutdent: () -> Void = {}
    var onStatusChange: (() -> Void)? = nil

    func makeCoordinator() -> EditorCoordinator {
        EditorCoordinator(self)
    }

    func makeUIViewController(context: Context) -> MarkdownEditorViewController {
        MarkdownEditorViewController(textView: makeTextView(context: context))
    }

    private func makeTextView(context: Context) -> MarkdownEditorTextView {
        let textView = MarkdownEditorTextView.makeTextKit1()
        textView.delegate = context.coordinator
        textView.isEditable = true
        textView.appKeyboardShortcutsEnabled = keyboardShortcutsEnabled
        textView.headingSwipeNavigationEnabled = headingSwipeNavigationEnabled

        // Monospaced for alignment, but scaled by Dynamic Type so it grows with
        // the reader's setting.
        textView.font = Self.editorFont(
            design: editorFontDesign,
            compatibleWith: textView.traitCollection
        )
        textView.adjustsFontForContentSizeCategory = true

        textView.backgroundColor = UIColor(named: "EditorBackground") ?? .systemBackground
        textView.textColor = UIColor(named: "GhostText") ?? .label
        textView.tintColor = UIColor(named: "GhostAccent") ?? .tintColor

        // Deliberately not `alwaysBounceVertical`. Forcing bounce makes the
        // text view report itself as scrollable even when the text fits on
        // screen, so VoiceOver offers a scroll control that cannot move
        // anything — an adjustable stop that responds to nothing. Left at the
        // default, the view is scrollable only when the content actually
        // overflows, which is when a scroll control is meaningful.
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 12, bottom: 16, right: 12)

        // Markdown is punctuation that must survive exactly as typed. Smart
        // quotes and smart dashes silently corrupt link and code syntax.
        textView.autocorrectionType = .default
        textView.autocapitalizationType = .sentences
        textView.smartQuotesType = .no
        textView.smartDashesType = .no
        textView.smartInsertDeleteType = .no
        textView.spellCheckingType = .default
        textView.isFindInteractionEnabled = true

        // A bare text view is announced only as "text field". Naming it says
        // what you have landed in. This is a label on a native control, not a
        // replacement for its behaviour — the value, traits, and all typing
        // feedback remain the text view's own.
        textView.accessibilityLabel = "Markdown Editor"

        session.attach(textView)
        textView.onDismissKeyboard = { [weak session] in session?.dismissKeyboard() }
        textView.inputAccessoryView = makeAccessoryToolbar(coordinator: context.coordinator)
        context.coordinator.textView = textView
        textView.onCommittedTextInput = {
            [weak textView, weak coordinator = context.coordinator] committedText in
            guard let textView else { return }
            coordinator?.nativeTextDidCommit(
                committedText,
                in: textView
            )
        }
        textView.onHeadingSwipeSelectionChanged = { selection in
            session.updateNativeSelection(selection)
        }

        return textView
    }

    /// The bar above the on-screen keyboard: indent, outdent, and an explicit
    /// Dismiss. Built with UIBarButtonItem so it belongs to the text view's own
    /// input accessory, which means it appears for every input mode.
    private func makeAccessoryToolbar(coordinator: EditorCoordinator) -> UIInputView {
        let input = UIInputView(frame: CGRect(x: 0, y: 0, width: 320, height: 48), inputViewStyle: .keyboard)
        input.autoresizingMask = [.flexibleWidth]
        input.backgroundColor = UIColor(resource: .panelBackground)
        let toolbar = UIToolbar(frame: input.bounds)
        toolbar.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        input.addSubview(toolbar)
        let appearance = UIToolbarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(resource: .panelBackground)
        appearance.shadowColor = UIColor(resource: .ghostBorder)
        toolbar.standardAppearance = appearance
        toolbar.scrollEdgeAppearance = appearance
        toolbar.compactAppearance = appearance
        toolbar.compactScrollEdgeAppearance = appearance
        toolbar.tintColor = UIColor(resource: .ghostAccent)


        let outdent = UIBarButtonItem(
            image: UIImage(systemName: "decrease.indent"),
            style: .plain,
            target: coordinator,
            action: #selector(EditorCoordinator.handleOutdent)
        )
        outdent.accessibilityLabel = "Outdent"

        let indent = UIBarButtonItem(
            image: UIImage(systemName: "increase.indent"),
            style: .plain,
            target: coordinator,
            action: #selector(EditorCoordinator.handleIndent)
        )
        indent.accessibilityLabel = "Indent"

        let flexible = UIBarButtonItem(
            barButtonSystemItem: .flexibleSpace,
            target: nil,
            action: nil
        )

        let dismiss = UIBarButtonItem(
            title: "Dismiss",
            style: .plain,
            target: coordinator,
            action: #selector(EditorCoordinator.handleDismissKeyboard)
        )
        dismiss.accessibilityLabel = "Dismiss keyboard"

        if #available(iOS 26, *) {
            for item in [outdent, indent, dismiss] {
                item.hidesSharedBackground = true
            }
        }
        toolbar.items = [outdent, indent, flexible, dismiss]
        return input
    }

    func updateUIViewController(_ controller: MarkdownEditorViewController, context: Context) {
        let textView = controller.textView
        context.coordinator.parent = self
        if textView.appKeyboardShortcutsEnabled != keyboardShortcutsEnabled {
            textView.appKeyboardShortcutsEnabled = keyboardShortcutsEnabled
        }
        if textView.headingSwipeNavigationEnabled != headingSwipeNavigationEnabled {
            textView.headingSwipeNavigationEnabled = headingSwipeNavigationEnabled
        }

        let desiredFont = Self.editorFont(
            design: editorFontDesign,
            compatibleWith: textView.traitCollection
        )
        if textView.font?.fontName != desiredFont.fontName {
            textView.font = desiredFont
        }

        if let request = pendingFindRequest {
            DispatchQueue.main.async {
                guard self.pendingFindRequest == request else { return }
                self.pendingFindRequest = nil
                if !textView.isFirstResponder {
                    textView.becomeFirstResponder()
                }
                textView.findInteraction?.presentFindNavigator(showingReplace: true)
            }
        }

        if let offset = pendingCursorOffset {
            let currentText = textView.text ?? ""
            let synchronizedSelection = Self.selection(
                forRequestedCharacterOffset: offset,
                in: currentText
            )
            let utf16Offset = Self.utf16Offset(
                for: synchronizedSelection.location,
                in: currentText
            )
            let target = NSRange(location: utf16Offset, length: 0)

            // Initial restoration sets selection before presentation. Later
            // cursor commands resume editing only after the controller appeared.
            if controller.hasAppeared, !textView.isFirstResponder {
                textView.becomeFirstResponder()
            }

            textView.selectedRange = target
            textView.scrollRangeToVisible(target)
            session.updateNativeSelection(target)

            DispatchQueue.main.async { self.pendingCursorOffset = nil }
        }
    }

    /// Clamps an external cursor request to a valid Character boundary. Both
    /// Outline offsets and the Status Bar use Character counts, keeping emoji
    /// and composed characters as one position.
    static func selection(
        forRequestedCharacterOffset offset: Int,
        in text: String
    ) -> TextSelection {
        TextSelection(
            location: min(max(0, offset), text.count),
            length: 0
        )
    }

    /// Converts a Character offset to the UTF-16 offset UIKit expects.
    static func utf16Offset(for characterOffset: Int, in text: String) -> Int {
        EditorTextSession.utf16Offset(for: characterOffset, in: text)
    }

    /// Converts UIKit's UTF-16 insertion point to the Character offsets used
    /// by the outline, without splitting composed characters.
    static func characterOffset(forUTF16Offset utf16Offset: Int, in text: String) -> Int {
        let utf16 = text.utf16
        var utf16Index = utf16.index(
            utf16.startIndex,
            offsetBy: min(max(0, utf16Offset), utf16.count)
        )

        while String.Index(utf16Index, within: text) == nil,
              utf16Index > utf16.startIndex {
            utf16.formIndex(before: &utf16Index)
        }

        guard let stringIndex = String.Index(utf16Index, within: text) else {
            return 0
        }
        return text[..<stringIndex].count
    }

    /// Uses the system's already-scaled preferred body descriptor and changes
    /// only its design. Applying UIFontMetrics to preferredFont's point size
    /// would scale the same Dynamic Type preference twice at accessibility sizes.
    private static func editorFont(
        design: EditorFontDesign,
        compatibleWith traits: UITraitCollection
    ) -> UIFont {
        let preferred = UIFontDescriptor.preferredFontDescriptor(
            withTextStyle: .body,
            compatibleWith: traits
        )

        let systemDesign: UIFontDescriptor.SystemDesign
        switch design {
        case .monospaced:
            systemDesign = .monospaced
        case .system:
            systemDesign = .default
        case .rounded:
            systemDesign = .rounded
        case .serif:
            systemDesign = .serif
        }

        let descriptor = preferred.withDesign(systemDesign) ?? preferred
        return UIFont(descriptor: descriptor, size: 0)
    }
}

/// Native controller lifecycle separates becoming visible from joining a window.
final class MarkdownEditorViewController: UIViewController {
    let textView: MarkdownEditorTextView
    private(set) var hasAppeared = false

    init(textView: MarkdownEditorTextView) {
        self.textView = textView
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("Use init(textView:)") }

    override func loadView() { view = textView }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let inset: CGFloat = textView.bounds.height < 120 ? 2 : 16
        if textView.textContainerInset.top != inset {
            textView.textContainerInset = UIEdgeInsets(top: inset, left: 12, bottom: inset, right: 12)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !hasAppeared else { return }
        hasAppeared = true
        textView.becomeFirstResponder()
        if #available(iOS 26.0, *) {
            // EditorView declares the default VoiceOver target for the screen.
        } else if UIAccessibility.isVoiceOverRunning {
            // Text input focus and VoiceOver focus are separate. Set the
            // initial accessibility target once, on this screen's appearance.
            UIAccessibility.post(notification: .screenChanged, argument: textView)
        }
    }
}

final class MarkdownEditorTextView: UITextView {
    override func accessibilityActivate() -> Bool {
        if UIAccessibility.isVoiceOverRunning, !isFirstResponder,
           let coordinator = delegate as? EditorCoordinator,
           coordinator.parent.session.resumeDismissedEditorForVoiceOver(self) {
            return true
        }
        return super.accessibilityActivate()
    }

    #if DEBUG
    @discardableResult
    override func becomeFirstResponder() -> Bool {
        let session = (delegate as? EditorCoordinator)?.parent.session
        session?.traceReturn("before-become-first-responder")
        let result = super.becomeFirstResponder()
        session?.traceReturn("after-become-first-responder result=\(result)")
        return result
    }

    @discardableResult
    override func resignFirstResponder() -> Bool {
        let session = (delegate as? EditorCoordinator)?.parent.session
        session?.traceReturn("before-resign-first-responder")
        let result = super.resignFirstResponder()
        session?.traceReturn("after-resign-first-responder result=\(result)")
        return result
    }
    #endif
    static let headingFeedbackNotification: UIAccessibility.Notification = .announcement

    /// Builds the editor on TextKit 1 instead of the TextKit 2 stack that
    /// `UITextView()` selects by default on iOS 16 and later.
    ///
    /// This is what stops the app locking up when VoiceOver reads the
    /// deactivated editor line by line. That reading path asks the view for the
    /// content and frame of a given line number. TextKit 2 lays out lazily by
    /// viewport with no indexed access by line, so each request forces layout
    /// over an ever-longer prefix of the document — the cost grows the further
    /// down you are, and it blocks the main thread with no interruption point.
    /// TextKit 1's NSLayoutManager keeps indexed line fragments, so the same
    /// request is a lookup rather than a re-layout.
    ///
    /// UIKit silently falls back to TextKit 2 if the text container is not
    /// wired to an NSLayoutManager, so the wiring below is load-bearing.
    static func makeTextKit1() -> MarkdownEditorTextView {
        let textStorage = NSTextStorage()
        let layoutManager = NSLayoutManager()
        textStorage.addLayoutManager(layoutManager)

        let textContainer = NSTextContainer(size: .zero)
        textContainer.widthTracksTextView = true
        layoutManager.addTextContainer(textContainer)

        return MarkdownEditorTextView(
            frame: .zero,
            textContainer: textContainer
        )
    }

    var appKeyboardShortcutsEnabled = true
    var headingSwipeNavigationEnabled = true
    var onCommittedTextInput: ((String) -> Void)?
    var onDismissKeyboard: (() -> Void)?
    var onHeadingSwipeSelectionChanged: ((NSRange) -> Void)?
    private(set) var isPerformingPaste = false
    private var headingFeedbackGeneration = 0

    override func accessibilityScroll(
        _ direction: UIAccessibilityScrollDirection
    ) -> Bool {
        guard headingSwipeNavigationEnabled else {
            return super.accessibilityScroll(direction)
        }

        let headingDirection: HeadingNavigationDirection
        switch direction {
        case .right:
            headingDirection = .next
        case .left:
            headingDirection = .previous
        default:
            return super.accessibilityScroll(direction)
        }

        headingFeedbackGeneration &+= 1
        moveToHeading(
            headingDirection,
            feedbackGeneration: headingFeedbackGeneration
        )
        return true
    }

    private func moveToHeading(
        _ direction: HeadingNavigationDirection,
        feedbackGeneration: Int
    ) {
        let currentText = text ?? ""
        let entries = OutlineBuilder.build(from: currentText)

        guard !entries.isEmpty else {
            postHeadingPosition(
                "No headings.",
                generation: feedbackGeneration
            )
            return
        }

        let characterOffset = MarkdownTextView.characterOffset(
            forUTF16Offset: selectedRange.location,
            in: currentText
        )
        guard let destination = OutlineBuilder.destination(
            in: entries,
            from: characterOffset,
            moving: direction
        ) else {
            switch direction {
            case .next:
                postHeadingPosition(
                    "No next heading.",
                    generation: feedbackGeneration
                )
            case .previous:
                postHeadingPosition(
                    "No previous heading.",
                    generation: feedbackGeneration
                )
            }
            return
        }

        let target = NSRange(
            location: MarkdownTextView.utf16Offset(
                for: destination.characterOffset,
                in: currentText
            ),
            length: 0
        )

        scrollCursorDestinationIntoView(target)
        selectedRange = target
        onHeadingSwipeSelectionChanged?(target)

        guard let position = entries.firstIndex(of: destination) else { return }
        postHeadingPosition(
            Self.headingPositionDescription(
                destination: destination,
                position: position,
                count: entries.count
            ),
            generation: feedbackGeneration
        )
    }

    private func scrollCursorDestinationIntoView(_ target: NSRange) {
        guard let textPosition = position(
            from: beginningOfDocument,
            offset: target.location
        ) else {
            return
        }

        let verticalMargin = max(font?.lineHeight ?? 0, 8)
        let destinationRect = caretRect(for: textPosition).insetBy(
            dx: 0,
            dy: -verticalMargin
        )
        scrollRectToVisible(destinationRect, animated: false)
    }

    static func headingPositionDescription(
        destination: OutlineEntry,
        position: Int,
        count: Int
    ) -> String {
        let title = destination.title.isEmpty ? "Empty heading" : destination.title
        return String(localized: "Heading \(position + 1) of \(count), \(title), heading level \(destination.level).")
    }

    private func postHeadingPosition(
        _ description: String,
        generation: Int
    ) {
        let announcement = Self.headingPositionAnnouncement(description)

        // VoiceOver completes accessibilityScroll after this method returns.
        // Only the newest rapid gesture may publish feedback; default priority
        // lets that heading interrupt prior speech and be interrupted in turn.
        DispatchQueue.main.async { [weak self] in
            guard let self,
                  self.headingFeedbackGeneration == generation else {
                return
            }
            UIAccessibility.post(
                notification: Self.headingFeedbackNotification,
                argument: announcement
            )
        }
    }

    static func headingPositionAnnouncement(
        _ description: String
    ) -> NSAttributedString {
        NSAttributedString(
            string: description,
            attributes: [
                .accessibilitySpeechAnnouncementPriority:
                    UIAccessibilityPriority.default
            ]
        )
    }

    override var keyCommands: [UIKeyCommand]? {
        var commands = super.keyCommands ?? []
        if appKeyboardShortcutsEnabled {
            commands.append(
                UIKeyCommand(
                    title: "Dismiss Keyboard",
                    action: #selector(dismissKeyboardCommand),
                    input: UIKeyCommand.inputEscape,
                    modifierFlags: []
                )
            )
        }
        return commands
    }

    @objc private func dismissKeyboardCommand() {
        if let onDismissKeyboard { onDismissKeyboard() }
        else { resignFirstResponder() }
    }

    override func paste(_ sender: Any?) {
        isPerformingPaste = true
        super.paste(sender)
        isPerformingPaste = false
    }

    override func insertText(_ text: String) {
        super.insertText(text)
        guard !isPerformingPaste else { return }
        onCommittedTextInput?(text)
    }

    override func unmarkText() {
        let committedText = markedTextRange.flatMap { text(in: $0) }
        super.unmarkText()
        guard let committedText, !committedText.isEmpty,
              !isPerformingPaste else { return }
        onCommittedTextInput?(committedText)
    }
}

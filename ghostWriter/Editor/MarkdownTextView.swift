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
		MarkdownEditorViewController(textView: makeTextView(context: context), session: session)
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

		if controller.receiveCursorRequest(pendingCursorOffset), let offset = pendingCursorOffset {
			DispatchQueue.main.async {
				guard self.pendingCursorOffset == offset else { return }
				self.pendingCursorOffset = nil
			}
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

/// SwiftUI can repeat a binding before its asynchronous reset. Clearing the
/// binding allows a later command at the same offset without cancelling layout.
nonisolated struct EditorCursorRequests {
	private var accepted: Int?
	private var pending: Int?

	mutating func receive(_ offset: Int?) -> Bool {
		guard offset != accepted else { return false }
		accepted = offset
		guard let offset else { return false }
		pending = offset
		return true
	}

	mutating func take(in size: CGSize) -> Int? {
		guard size.width > 0, size.height > 0 else { return nil }
		defer { pending = nil }
		return pending
	}
}

/// Native controller lifecycle separates becoming visible from joining a window.
final class MarkdownEditorViewController: UIViewController {
    let textView: MarkdownEditorTextView
	private let session: EditorTextSession
	private var cursorRequests = EditorCursorRequests()
	private var hasAppeared = false
#if DEBUG
	// Temporary opening diagnostics. Only aggregate counts, geometry and fixed
	// control names reach the cache. Keep UIKit objects out of the writer queue.
	static let traceButtons = NSHashTable<UIButton>.weakObjects()
	private static let traceControllers = NSHashTable<MarkdownEditorViewController>.weakObjects()
	private static let writer = DispatchQueue(label: "ghostWriter.EditorOpeningTrace")
	private let openingID = String(UUID().uuidString.prefix(8))
	private let started = ProcessInfo.processInfo.systemUptime
	private var keyboardEnd: CGRect = .null

	static func traceKeyboardChange(in window: UIWindow, frame: CGRect) {
		for controller in traceControllers.allObjects where controller.textView.window === window {
			controller.keyboardEnd = frame
			controller.traceOpening("keyboardWillChange")
		}
	}

	private func startOpeningTrace() {
		guard UIAccessibility.isVoiceOverRunning else { return }
		Self.traceControllers.add(self)
		let initial = textView.text ?? ""
		let id = openingID
		Self.writer.async {
			var lines = 1
			var characters = 0
			for character in initial {
				characters += 1
				if character.isNewline { lines += 1 }
			}
			Self.writeTrace("\(id) initial characters=\(characters) lines=\(lines)")
		}
		let center = NotificationCenter.default
		center.addObserver(self, selector: #selector(traceFocus(_:)), name: UIAccessibility.elementFocusedNotification, object: nil)
		center.addObserver(self, selector: #selector(traceKeyboard(_:)), name: UIResponder.keyboardDidChangeFrameNotification, object: nil)
	}

	@objc private func traceKeyboard(_ note: Notification) {
		guard let window = textView.window,
			let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
		keyboardEnd = window.convert(frame, from: window.screen.coordinateSpace)
		traceOpening("keyboardDidChange")
	}

	private var traceButton: UIButton? {
		guard let window = textView.window else { return nil }
		return Self.traceButtons.allObjects.first { $0.window === window }
	}

	// Only these fixed categories can enter the trace. A document title,
	// accessibility hint or key label must never be used as a log value.
	private enum TraceControl: String {
		case unknown, other, editor, editorProxy, fileActions, fileActionsProxy
		case libraryHeading, documentsHeading, documentRow, loading, navigationBar
		case back, editorHeading, heading, render, outline, insert
		case keyboardKey, accessory, indent, outdent, dismissKeyboard
	}

	private enum TraceSide: String {
		case incoming, outgoing, unknown
	}

	private func traceSide(of view: UIView?) -> TraceSide {
		guard let view, let transition = transitionCoordinator,
			let from = transition.viewController(forKey: .from)?.viewIfLoaded,
			let to = transition.viewController(forKey: .to)?.viewIfLoaded else { return .unknown }
		let outgoing = view.isDescendant(of: from)
		let incoming = view.isDescendant(of: to)
		guard outgoing != incoming else { return .unknown }
		return incoming ? .incoming : .outgoing
	}

	private func traceControl(_ element: NSObject, view: UIView?, side: TraceSide) -> TraceControl {
		if element === textView { return .editor }
		if element === traceButton { return .fileActions }
		let traits = element.accessibilityTraits
		if traits.contains(.keyboardKey) { return .keyboardKey }
		let label = element.accessibilityLabel
		if let accessory = textView.inputAccessoryView,
			view?.isDescendant(of: accessory) == true || (element as? UIBarButtonItem).map({ item in
				accessory.subviews.compactMap { $0 as? UIToolbar }.contains { toolbar in
					toolbar.items?.contains(where: { $0 === item }) == true
				}
			}) == true {
			switch label {
			case "Indent": return .indent
			case "Outdent": return .outdent
			case "Dismiss keyboard": return .dismissKeyboard
			default: return .accessory
			}
		}
		let button = traits.contains(.button) || element is UIButton || element is UIBarButtonItem
		if button, label == String(localized: "Back") { return .back }
		if element is UINavigationBar { return .navigationBar }
		if let bar = navigationController?.navigationBar, view?.isDescendant(of: bar) == true {
			return .navigationBar
		}
		switch element.accessibilityHint {
		case "Opens in the editor", "Downloads this document and opens it when ready":
			return .documentRow
		default: break
		}
		if traits.contains(.header) {
			if side != .unknown, side == traceSide(of: textView) { return .editorHeading }
			if label == String(localized: "ghostWriter Markdown") { return .libraryHeading }
			if label == String(localized: "Documents") { return .documentsHeading }
			return .heading
		}
		guard let label else { return .other }
		if label == textView.accessibilityLabel { return .editorProxy }
		if label == traceButton?.accessibilityLabel { return .fileActionsProxy }
		if !button, label == String(localized: "Opening document…") { return .loading }
		if button {
			if label == String(localized: "Render") { return .render }
			if label == String(localized: "Outline") { return .outline }
			if label == String(localized: "Insert…") { return .insert }
		}
		return .other
	}

	private func describeFocus(_ element: NSObject?) -> String {
		guard let element else { return "unknown type=none side=unknown" }
		// SwiftUI may expose a proxy instead of the owning UIKit view.
		var owner: AnyObject? = element
		for _ in 0..<8 {
			guard let proxy = owner as? UIAccessibilityElement else { break }
			owner = proxy.accessibilityContainer as AnyObject?
		}
		let view = owner as? UIView
		let side = traceSide(of: view)
		let control = traceControl(element, view: view, side: side)
		let type: String
		switch element {
		case is UITextView: type = "textView"
		case is UIButton: type = "button"
		case is UIBarButtonItem: type = "barButtonItem"
		case is UINavigationBar: type = "navigationBar"
		case is UIToolbar: type = "toolbar"
		case is UILabel: type = "label"
		case is UIActivityIndicatorView: type = "activityIndicator"
		case is UIAccessibilityElement: type = "accessibilityElement"
		case is UIView: type = "view"
		default: type = "other"
		}
		return "\(control.rawValue) type=\(type) side=\(side.rawValue)"
	}

	@objc private func traceFocus(_ note: Notification) {
		guard textView.window != nil, isTracing else { return }
		let focused = note.userInfo?[UIAccessibility.focusedElementUserInfoKey] as? NSObject
		let previous = note.userInfo?[UIAccessibility.unfocusedElementUserInfoKey] as? NSObject
		let phase = hasAppeared ? "visible" : "opening"
		traceOpening("focus=\(describeFocus(focused)) previous=\(describeFocus(previous)) phase=\(phase)")
	}

	private var isTracing: Bool {
		UIAccessibility.isVoiceOverRunning && ProcessInfo.processInfo.systemUptime - started < 10
	}

	func traceOpening(_ event: String) {
		guard isTracing else { return }
		let ms = Int((ProcessInfo.processInfo.systemUptime - started) * 1000)
		let range = textView.selectedRange
		var entry = "\(openingID) +\(ms)ms \(event) firstResponder=\(textView.isFirstResponder)"
		entry += " selectionUTF16=\(range.location)+\(range.length) bounds=\(textView.bounds) content=\(textView.contentSize)"
		if let window = textView.window {
			let rect = textView.convert(textView.bounds, to: window).intersection(window.bounds)
			let overlap = rect.intersection(keyboardEnd)
			entry += " editorWindowRect=\(rect) keyboardOverlap=\(overlap) uncoveredHeight=\(rect.height - overlap.height)"
			entry += " editorAX=\(textView.accessibilityFrame)"
			if let button = traceButton { entry += " fileActionsAX=\(button.accessibilityFrame)" }
		}
		Self.writer.async { [entry] in Self.writeTrace(entry) }
	}

	nonisolated private static func writeTrace(_ entry: String) {
		let url = URL.cachesDirectory.appendingPathComponent("EditorOpening.log")
		let data = Data((entry + "\n").utf8)
		do {
			if !FileManager.default.fileExists(atPath: url.path) {
				try data.write(to: url, options: .atomic)
				return
			}
			let handle = try FileHandle(forWritingTo: url)
			defer { try? handle.close() }
			if try handle.seekToEnd() > 512 * 1024 {
				try handle.truncate(atOffset: 0)
				try handle.seek(toOffset: 0)
			}
			try handle.write(contentsOf: data)
		} catch {
			print("Editor opening trace could not be written.")
		}
	}
#endif

	init(textView: MarkdownEditorTextView, session: EditorTextSession) {
		self.textView = textView
		self.session = session
        super.init(nibName: nil, bundle: nil)
#if DEBUG
		startOpeningTrace()
#endif
    }

    required init?(coder: NSCoder) { fatalError("Use init(textView:)") }

    override func loadView() { view = textView }

	func receiveCursorRequest(_ offset: Int?) -> Bool {
		guard cursorRequests.receive(offset) else { return false }
		if hasAppeared { applyPendingCursor() }
		return true
	}

	private func applyPendingCursor() {
		// Consume before touching UIKit so a nested layout cannot replay the move.
		guard let offset = cursorRequests.take(in: textView.bounds.size) else { return }
		let text = textView.text ?? ""
		let selection = MarkdownTextView.selection(forRequestedCharacterOffset: offset, in: text)
		let target = EditorTextSession.utf16Range(for: selection, in: text)
		if hasAppeared, !textView.isFirstResponder {
			textView.becomeFirstResponder()
		}
		textView.selectedRange = target
		session.updateNativeSelection(target)
		textView.scrollRangeToVisible(target)
#if DEBUG
		traceOpening("restore requestedCharacters=\(offset) targetUTF16=\(target.location)")
#endif
	}

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
#if DEBUG
		traceOpening("layout")
#endif
        let inset: CGFloat = textView.bounds.height < 120 ? 2 : 16
        if textView.textContainerInset.top != inset {
            textView.textContainerInset = UIEdgeInsets(top: inset, left: 12, bottom: inset, right: 12)
        }
		applyPendingCursor()
	}

	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		guard !hasAppeared else { return }
		applyPendingCursor()
		hasAppeared = true
#if DEBUG
		traceOpening("appeared")
#endif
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
        resignFirstResponder()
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

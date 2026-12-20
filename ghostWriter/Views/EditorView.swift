//
//  EditorView.swift
//  ghostWriter
//
//  The writing screen: a heading, the actions, then the editor.
//
//  The document is tracked by its file URL rather than by a Document value.
//  That matters: the store republishes its document list whenever it re-reads
//  the folder, and holding a value type across that could leave this screen
//  pointing at a stale record and writing a second file. A URL is stable.
//

import SwiftUI
import UIKit

nonisolated enum EditorSaveFeedback {
    static func explicitSaveMessage(
        usesICloudStorage: Bool
    ) -> String {
        usesICloudStorage
            ? "Saved. iCloud will upload changes in the background."
            : "Saved."
    }
}

struct EditorView: View {
    /// The file being edited. Nil until the first save creates it.
    @State private var fileURL: URL?
    @State private var text: String
    @State private var selection = TextSelection(location: 0, length: 0)
    @State private var editorSession: EditorTextSession
    @State private var saveController: EditorSaveController
    @State private var keyboardFrame: CGRect = .null
    @State private var statusHeight: CGFloat?
    @State private var statusIndex: DocumentStatusIndex?
    @State private var pendingCursorOffset: Int?
    @State private var pendingFindRequest: UUID?

    @State private var showingRendered = false
    @State private var fullScreenRenderPosition: EditorTextSession.RenderPosition?
    @State private var renderSnapshot: EditorRenderSnapshot?
    @State private var hasDivisionRegion = false
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showingOutline = false
    @State private var showingReference = false
    @State private var showingRename = false
    @State private var renameSubmitted = false
    @FocusState private var jumpLineFieldFocused: Bool
    @State private var showingJumpToLine = false
    @State private var showingDocumentLanguage = false
    @State private var showingBaseStyle = false
    @State private var showingInsertActions = false
    @State private var fileShortcutRequest = EditorFileShortcutRequest.idle
    @State private var showingShare = false
    private enum EditorButton: Hashable {
        case outline, insert, fileActions
    }
    @AccessibilityFocusState(for: .voiceOver) private var focusedButton: EditorButton?
    @AccessibilityFocusState(for: .voiceOver) private var focusedFormat: EditorShareFormat?
    @State private var shareOrigin: EditorShareFormat?
    @State private var sharingFormat: EditorShareFormat?
    @State private var insertionSelection = TextSelection(location: 0, length: 0)
    @State private var insertionInitialText = ""
    @State private var pendingInsertion: PendingInsertion?
    @State private var renameText = ""
    @State private var jumpLineText = ""
    @State private var jumpLineError: LineNavigationError?
    @State private var navigationCursorOffset: Int?

    @State private var statusTask: Task<Void, Never>?
    @State private var lastCapturedRevision = 0
    @State private var pendingFileAction: PendingFileAction?
    @State private var backgroundSaveIdentifier: UIBackgroundTaskIdentifier = .invalid
    @State private var pendingExternalCheck = false
    @State private var externalConflict: ExternalConflict?
    @State private var statusMessage = ""
    @State private var statusMessageTask: Task<Void, Never>?
    @State private var pendingHTMLCopyConfirmation = false
    // Observes native focus only; never assigns a VoiceOver focus destination.
    @AccessibilityFocusState private var focusedElement: EditorFocus?
    @AccessibilityFocusState(for: .voiceOver) private var editorHasVoiceOverFocus: Bool
    /// The name the file was last saved under, so ordinary editing does not
    /// rename the file as the first heading is typed.
    @State private var savedName: String?

    private let isHelpManual: Bool
    @State private var showingManualSavePrompt = false
    @State private var manualSaveFailed = false
    @State private var manualSaveInProgress = false

    private let draftName: String
    private let onDocumentURLChange: (URL) -> Void
    private let onClose: (URL) -> Void
    private let prepareForClose: (URL) async -> Void
    @State private var preparingToClose = false

    private enum EditorFocus: Hashable {
        case status
    }

    private enum PendingFileAction {
        case close
        case rename(String)
        case duplicate
    }

    /// The export formats offered by Share, presented through a native sheet.
    enum EditorShareFormat: String, CaseIterable, Identifiable {
        case markdown
        case plainText
        case html
        case word
        case powerPoint
        case pdf
        case epub
        case eBraille
        case brf

        var id: String { rawValue }

        var label: String {
            switch self {
            case .markdown: return String(localized: "Markdown")
            case .plainText: return String(localized: "Plain Text")
            case .html: return String(localized: "HTML")
            case .word: return String(localized: "Word Document")
            case .powerPoint: return String(localized: "PowerPoint")
            case .pdf: return String(localized: "PDF")
            case .epub: return String(localized: "EPUB")
            case .eBraille: return String(localized: "eBraille")
            case .brf: return String(localized: "Braille Ready Format")
            }
        }
    }

    private struct PendingInsertion {
        let result: MarkdownInsertionResult
        let confirmation: String
    }

    @Environment(DocumentStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(DocumentLibraryMetadataStore.self) private var libraryMetadata
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss

    init(
        document: Document,
        initialText: String,
        onDocumentURLChange: @escaping (URL) -> Void = { _ in },
        onClose: @escaping (URL) -> Void = { _ in },
        prepareForClose: @escaping (URL) async -> Void = { _ in }
    ) {
        self.isHelpManual = HelpManualDocument.isManual(document.url)
        let documentBuffer = EditorDocumentBuffer(initialText: initialText)
        _fileURL = State(initialValue: document.url)
        _text = State(initialValue: initialText)
        _editorSession = State(
            initialValue: EditorTextSession(
                initialText: initialText,
                documentBuffer: documentBuffer
            )
        )
        _saveController = State(
            initialValue: EditorSaveController(
                initialText: initialText,
                url: document.url,
                requiresExplicitSave: HelpManualDocument.isManual(document.url)
            )
        )
        _statusIndex = State(initialValue: nil)
        _pendingCursorOffset = State(
            initialValue: EditorPositionStore.shared.position(for: document.url)
        )
        _savedName = State(initialValue: document.displayName)
        self.draftName = document.displayName
        self.onDocumentURLChange = onDocumentURLChange
        self.onClose = onClose
        self.prepareForClose = prepareForClose
    }

    var body: some View {
        renderWorkspace
        .modifier(EditorDefaultAccessibilityFocus(focus: $editorHasVoiceOverFocus))
#if DEBUG
		.onChange(of: editorHasVoiceOverFocus) { _, focused in
			LibraryReturnTrace.editorEvent("text binding=\(focused)")
		}
		.onChange(of: focusedButton) { _, button in
			LibraryReturnTrace.editorEvent("button binding=\(button.map { String(describing: $0) } ?? "-")")
		}
		.onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
			LibraryReturnTrace.editorEvent("keyboard did show")
		}
		.onReceive(NotificationCenter.default.publisher(for: UITextView.textDidBeginEditingNotification)) { note in
			guard note.object is MarkdownEditorTextView else { return }
			LibraryReturnTrace.editorEvent("text editing began")
		}
		.onReceive(NotificationCenter.default.publisher(for: UITextView.textDidEndEditingNotification)) { note in
			guard note.object is MarkdownEditorTextView else { return }
			LibraryReturnTrace.editorEvent("text editing ended")
		}
#endif
        .background(Color.editorBackground)
        .tint(Color.ghostAccent)
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(isHelpManual)
        .interactiveDismissDisabled(isHelpManual)
        .accessibilityAction(.escape) { closeEditor() }
        .alert("Save changes to ghostWriter Help Manual?", isPresented: $showingManualSavePrompt) {
            Button("Save") {
                pendingFileAction = .close
                requestSave(announce: true)
            }
            Button("Don’t Save", role: .destructive) { discardManualChangesAndClose() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Save your changes to the Help document, or choose Don’t Save to discard them and return to the Library.")
        }
        .alert("Help Manual could not be saved", isPresented: $manualSaveFailed) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your changes are still open. Try Save again, or go Back and choose Don’t Save.")
        }
        .focusedSceneValue(\.editorFileShortcuts, settings.keyboardShortcutsEnabled
            && !manualSaveInProgress
            ? $fileShortcutRequest : nil)
        .onChange(of: fileShortcutRequest) { _, request in
            guard let command = request.command else { return }
            fileShortcutRequest = .idle
            performFileCommand(command)
        }
        .onAppear {
#if DEBUG
			LibraryReturnTrace.editorEvent("appeared textFocus=\(editorHasVoiceOverFocus) fileActionsFocus=\(focusedButton == .fileActions)")
#endif
            configureEditorPipelines()
            scheduleStatusUpdate(immediately: true)
            // Warm the audio session now, so the cost of activating it is not
            // paid at the moment Render is tapped — that was the burst of
            // static at the start of the tone.
            if settings.renderSoundEnabled { RenderSound.shared.prepare() }
        }
        .onChange(of: settings.statusBarEnabled) { _, isEnabled in
            if isEnabled {
                scheduleStatusUpdate(immediately: true)
            } else {
                statusTask?.cancel()
                statusIndex = nil
            }
        }
        .onChange(of: focusedElement) { _, element in
            // Capture the live editor state without changing keyboard focus.
            if element == .status {
                captureCurrentEditorState()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                if saveController.isSaving
                    || saveController.hasUnsavedChanges(
                        comparedTo: editorSession.revision
                    ) {
                    pendingExternalCheck = true
                } else {
                    Task { await checkForExternalChanges() }
                }
            } else {
                let snapshot = captureCurrentEditorState()
                persistEditingPosition(snapshot)
                requestBackgroundSave()
            }
        }
        .onDisappear {
#if DEBUG
			LibraryReturnTrace.editorEvent("disappeared")
#endif
            let snapshot = captureCurrentEditorState()
            statusTask?.cancel()
            persistEditingPosition(snapshot)
            requestSave(announce: false)
            RenderSound.shared.stop()
        }
        .fullScreenCover(isPresented: $showingRendered, onDismiss: {
            editorSession.returnFromRender(fullScreenRenderPosition)
            fullScreenRenderPosition = nil
        }) {
            RenderedHTMLView(
                title: renderSnapshot?.title ?? displayTitle,
                markdown: renderSnapshot?.markdown ?? text,
                documentURL: renderSnapshot?.documentURL ?? fileURL,
                baseStyle: renderSnapshot?.baseStyle ?? currentBaseStyle
            )
        }
        .sheet(isPresented: $showingOutline, onDismiss: { finishCursorNavigation(from: .outline) }) {
            OutlineView(entries: OutlineBuilder.build(from: text)) { offset in
                navigationCursorOffset = offset
            }
        }
		.sheet(isPresented: $showingReference, onDismiss: {
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions return from showingReference")
#endif
			focusedButton = .fileActions
		}) {
            MarkdownReferenceView()
        }
		.sheet(isPresented: $showingBaseStyle, onDismiss: {
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions return from showingBaseStyle")
#endif
			focusedButton = .fileActions
		}) {
            DocumentBaseStyleView(initialStyle: currentBaseStyle) { style in
                if let url = fileURL ?? saveController.currentURL { libraryMetadata.setBaseStyle(style, for: url) }
                showingBaseStyle = false
            }
        }
		.sheet(isPresented: $showingDocumentLanguage, onDismiss: {
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions return from showingDocumentLanguage")
#endif
			focusedButton = .fileActions
		}) {
            DocumentLanguageView(
                initialTag: currentDocumentLanguage,
                onSave: { tag in
                    if !isHelpManual, let url = fileURL ?? saveController.currentURL {
                        libraryMetadata.setDocumentLanguage(tag, for: url)
                    }
                    showingDocumentLanguage = false
                },
                onCancel: { showingDocumentLanguage = false }
            )
        }
        .sheet(isPresented: $showingInsertActions, onDismiss: finishInsertionPresentation) {
            if let documentURL = fileURL ?? saveController.currentURL {
                InsertActionsView(
                    initialLinkText: insertionInitialText,
                    documentURL: documentURL
                ) { command in
                    pendingInsertion = PendingInsertion(
                        result: MarkdownInsertion.apply(
                            command,
                            in: text,
                            selection: insertionSelection
                        ),
                        confirmation: command.confirmation
                    )
                }
                .presentationDragIndicator(.hidden)
            }
        }
        .sheet(isPresented: $showingRename, onDismiss: {
            if renameSubmitted {
                renameSubmitted = false
                commitRename()
            } else {
#if DEBUG
				LibraryReturnTrace.editorEvent("File Actions return from rename")
#endif
                focusedButton = .fileActions
            }
        }) {
            RenameItemView(title: "Rename Document", fieldLabel: "Document name", name: $renameText,
                onCancel: { showingRename = false },
                onRename: { renameSubmitted = true; showingRename = false })
        }
        .sheet(isPresented: $showingJumpToLine, onDismiss: { finishCursorNavigation(from: .fileActions) }) {
            jumpToLineSheet
        }
        .alert("ghostWriter Error", isPresented: errorBinding) {
            Button("OK") {
                store.lastError = nil
            }
        } message: {
            Text(store.lastError ?? String(localized: "An unknown error occurred."))
        }
        .alert(
            externalConflict?.title ?? "Document Changed",
            isPresented: externalConflictBinding,
            presenting: externalConflict
        ) { conflict in
            switch conflict {
            case .changed(let externalText):
                Button("Save Mine as a Copy") {
                    saveCurrentTextAsNewDocument(
                        preferredName: "\(displayTitle) copy"
                    )
                }
                Button("Reload External Version", role: .destructive) {
                    reloadExternalVersion(externalText)
                }
                Button("Cancel", role: .cancel) { }
            case .missing:
                Button("Save as New Document") {
                    saveCurrentTextAsNewDocument(
                        preferredName: displayTitle
                    )
                }
                Button("Close Without Saving", role: .destructive) {
                    closeWithoutSaving()
                }
                Button("Cancel", role: .cancel) { }
            }
        } message: { conflict in
            Text(conflict.message)
        }
    }

    // MARK: - Header

    private var editingContent: some View {
        GeometryReader { space in
            // Keep a full line of text visible above the landscape keyboard.
            // AnyLayout preserves the native editor and its selection on rotation.
            let bounds = space.frame(in: .global)
            let overlap = keyboardFrame.minY > bounds.minY && keyboardFrame.maxY >= bounds.maxY
                && keyboardFrame.width >= bounds.width ? max(0, bounds.maxY - keyboardFrame.minY) : 0
            let height = max(0, space.size.height - overlap)
            let sideBySide = height < 210 && space.size.width >= 520
            let layout = sideBySide
                ? AnyLayout(HStackLayout(spacing: 0))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            VStack(alignment: .leading, spacing: 0) {
                header(width: space.size.width, height: height)
                layout {
                    editor.disabled(manualSaveInProgress)
                        .accessibilityFocused($editorHasVoiceOverFocus)
                    if settings.statusBarEnabled, statusIndex != nil {
                        ScrollView {
                            statusBar
                                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                                    statusHeight = $0
#if DEBUG
									LibraryReturnTrace.editorEvent("status layout changed")
#endif
                                }
                        }
                        .scrollBounceBehavior(.basedOnSize)
                        .frame(
                            width: sideBySide ? space.size.width * 0.35 : nil,
                            height: sideBySide ? nil : min(statusHeight ?? 32, max(54, height * 0.36))
                        )
                        .background(Color.panelBackground)
                    }
                }
            }
            .frame(height: height, alignment: .top)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
            guard let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            guard let window = editorSession.editorWindow else { return }
            keyboardFrame = window.convert(frame, from: window.screen.coordinateSpace)
#if DEBUG
			LibraryReturnTrace.editorEvent("keyboard frame changed")
#endif
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardFrame = .null
#if DEBUG
			LibraryReturnTrace.editorEvent("keyboard will hide")
#endif
        }
    }

    @ViewBuilder private var renderWorkspace: some View {
        if #available(iOS 27.1, *) {
            EditorRenderWorkspace(
                snapshot: $renderSnapshot,
                splitEnabled: usesSplitPreview,
                session: editorSession
            ) { editingContent }
                .background {
                    Color.clear
                        .onGeometryChange(for: Bool.self) { geometry in
                            !geometry.reservedRegions(kind: .division, options: .includeInactive).isEmpty
                        } action: { hasDivisionRegion = $0 }
                        .ignoresSafeArea(.keyboard)
                }
        } else {
            editingContent
        }
    }

    private var usesSplitPreview: Bool {
        EditorRenderLayout.supportsSplit(hasDivisionRegion: hasDivisionRegion,
                                         horizontalSizeClass: horizontalSizeClass)
    }

    // Keep a single set of controls and sheets as the editor pane resizes.
    private func header(width: CGFloat, height: CGFloat) -> some View {
        let compact = height < 300
        let singleRow = width >= (compact ? 520 : 680)
        let layout = singleRow
            ? AnyLayout(HStackLayout(spacing: 0))
            : AnyLayout(VStackLayout(spacing: 0))

        return VStack(alignment: .leading, spacing: 4) {
            layout {
                HStack(spacing: 0) {
                    Button {
                        closeEditor()
                    } label: {
                        Group {
                            if compact || dynamicTypeSize >= .xxLarge || width < 460 {
                                Label("Documents", systemImage: "chevron.left")
                                    .labelStyle(.iconOnly)
                                    .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize, surface: .panelBackground)
                            } else {
                                Label("Documents", systemImage: "chevron.left")
                                    .ghostActionLabel(fillsWidth: false, surface: .panelBackground)
                            }
                        }
                        .ghostHeaderCell(.leading)
                    }
                    .buttonStyle(.plain)
                    .fixedSize(horizontal: true, vertical: false)
                    .accessibilityLabel("Back")
                    .keyboardShortcut(shortcut("w", modifiers: .command))

                    Text(displayTitle)
                        .font(compact ? .headline : .title3.bold())
                        .lineLimit(compact ? 1 : 2)
                        .truncationMode(.middle)
                        .foregroundStyle(Color.ghostAccent)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity, alignment: .leading)
                        .background(Color.panelBackground)
                        .contentShape(Rectangle())
                        .contextMenu {
                            if !isHelpManual, let url = fileURL ?? saveController.currentURL {
                                Button(libraryMetadata.inclusionActionLabel(for: url)) { toggleCompilationInclusion(for: url) }
                            }
                        }
                        .accessibilityActions {
                            if !isHelpManual, let url = fileURL ?? saveController.currentURL {
                                Button(libraryMetadata.inclusionActionLabel(for: url)) { toggleCompilationInclusion(for: url) }
                            }
                        }
                        .accessibilityAddTraits(.isHeader)
                    renderButton(singleRow: singleRow)
                        .fixedSize(horizontal: true, vertical: false)
                }

                HStack(spacing: 0) {
                    outlineButton(singleRow: singleRow)
                    insertButton
                    fileActionsMenu
                }
                .frame(maxWidth: singleRow ? 240 : .infinity)
            }
            .fixedSize(horizontal: false, vertical: true)
            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.ghostMuted)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        .background(Color.panelBackground)
    }

    private func renderButton(singleRow: Bool) -> some View {
        Button {
            render()
        } label: {
            Label("Render", systemImage: "doc.richtext")
                .labelStyle(.iconOnly)
                .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize, primary: true, surface: .panelBackground)
                .ghostHeaderCell(singleRow ? [] : .trailing)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Shows this document as formatted HTML")
        .keyboardShortcut(shortcut("r", modifiers: .command))
    }

    private func outlineButton(singleRow: Bool) -> some View {
        Button {
            captureCurrentEditorState()
            present { showingOutline = true }
        } label: {
            Label("Outline", systemImage: "list.bullet.indent")
                .labelStyle(.iconOnly)
                .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize, surface: .panelBackground)
                .ghostHeaderCell(singleRow ? [] : .leading)
        }
        .buttonStyle(.plain)
        .accessibilityHint("Shows a list of document headings")
        .accessibilityFocused($focusedButton, equals: .outline)
        .keyboardShortcut(
            shortcut("o", modifiers: [.command, .shift])
        )
    }

    private var insertButton: some View {
        Button {
            beginInsertion()
        } label: {
            Label("Insert…", systemImage: "plus")
                .labelStyle(.iconOnly)
                .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize, surface: .panelBackground)
                .ghostHeaderCell()
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens list of insertable Markdown elements")
        .accessibilityFocused($focusedButton, equals: .insert)
        .keyboardShortcut(
            shortcut("i", modifiers: [.command, .shift])
        )
    }

    private var fileActionsMenu: some View {
        EditorFileActionsView(
            isHelpManual: isHelpManual,
            saving: manualSaveInProgress,
            inclusionLabel: (fileURL ?? saveController.currentURL).map {
                libraryMetadata.inclusionActionLabel(for: $0)
            },
            onOpen: {
                captureCurrentEditorState()
                editorSession.endTextEntry()
            },
            onSelect: performFileCommand,
            onMenuReturn: { focusedButton = .fileActions }
        )
        .accessibilityFocused($focusedButton, equals: .fileActions)
        .frame(minWidth: 56, maxWidth: .infinity, minHeight: 44, maxHeight: .infinity)
		.sheet(isPresented: $showingShare, onDismiss: {
#if DEBUG
			LibraryReturnTrace.editorEvent("File Actions return from showingShare")
#endif
			focusedButton = .fileActions
		}) {
            NavigationStack {
                List(EditorShareFormat.allCases) { format in
                    Button(format.label) {
                        shareOrigin = format
                        sharingFormat = format
                    }
                    .accessibilityFocused($focusedFormat, equals: format)
                    .ghostControlRows()
                }
                .ghostControlList()
                .navigationTitle("Share")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { showingShare = false }
                    }
                    .ghostToolbarItem()
                }
            }
            .sheet(item: $sharingFormat, onDismiss: finishSharePresentation) { format in
                EditorShareView(
                    format: format,
                    title: displayTitle,
                    fileName: shareFileName,
                    markdown: text,
                    sourceDirectory: fileURL?.deletingLastPathComponent(),
                    documentLanguage: resolvedDocumentLanguage,
                    initialHTMLStyle: currentBaseStyle,
                    onClose: { sharingFormat = nil },
                    onHTMLCopied: { pendingHTMLCopyConfirmation = true }
                )
            }
        }
    }

    private func performFileCommand(_ command: EditorFileCommand) {
        captureCurrentEditorState()
        switch command {
        case .rename:
            renameText = displayTitle
            showingRename = true
        case .reference:
            showingReference = true
        case .find:
            pendingFindRequest = UUID()
        case .jump:
            jumpLineText = ""
            jumpLineError = nil
            navigationCursorOffset = nil
            showingJumpToLine = true
        case .baseStyle:
            showingBaseStyle = true
        case .language:
            showingDocumentLanguage = true
        case .save:
            requestSave(announce: true)
        case .inclusion:
            if let url = fileURL ?? saveController.currentURL {
                toggleCompilationInclusion(for: url)
            }
        case .share:
            showingShare = true
        case .duplicate:
            duplicate()
        }
    }

    // MARK: - Editor

    private var editor: some View {
        MarkdownTextView(
            session: editorSession,
            smartListsEnabled: settings.smartListsEnabled,
            voiceOverVerbosity: settings.voiceOverVerbosity,
            editorFontDesign: settings.editorFontDesign,
            keyboardShortcutsEnabled: settings.keyboardShortcutsEnabled,
            headingSwipeNavigationEnabled: settings.headingSwipeNavigationEnabled,
            pendingCursorOffset: $pendingCursorOffset,
            pendingFindRequest: $pendingFindRequest,
            onIndent: { applyIndent(outdent: false) },
            onOutdent: { applyIndent(outdent: true) },
            onStatusChange: settings.statusBarEnabled ? { scheduleStatusUpdate(immediately: true) } : nil
        )
    }

    /// A single, quiet focus stop after the editor. Updating this text never
    /// posts an announcement, so it cannot compete with typing feedback. A
    /// writer hears it only by navigating out of the editor and into the bar.
    private var statusBar: some View {
        Text(statusBarText)
            .font(.footnote)
            .foregroundStyle(Color.ghostMuted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 5)
            .background(Color.panelBackground)
            .accessibilityIdentifier("editor-status-bar")
            // A label on a Text replaces its content rather than prefixing it,
            // so the statistics move to the value. VoiceOver then speaks the
            // two together as "Status Bar, line 4 of 12…", naming the stop
            // before reading what it holds.
            .accessibilityLabel("Status Bar")
            .accessibilityValue(statusBarText)
            .accessibilityFocused($focusedElement, equals: .status)
    }

    private var statusBarText: String {
        guard let statusIndex else { return "" }
        return statusIndex.status(selection: selection)
            .description(options: statusBarOptions)
    }

    private var statusBarOptions: DocumentStatusOptions {
        DocumentStatusOptions(
            lineAndColumn: settings.statusShowsLineAndColumn,
            lineCount: settings.statusShowsLineCount,
            wordCount: settings.statusShowsWordCount,
            sentenceCount: settings.statusShowsSentenceCount,
            characterCount: settings.statusShowsCharacterCount,
            headingLevel: settings.statusShowsHeadingLevel,
            selectedWordCount: settings.statusShowsSelectedWordCount,
            selectedCharacterCount: settings.statusShowsSelectedCharacterCount
        )
    }

    // MARK: - Title

    /// The document's name. Chosen by the user when the document was created,
    /// and changed only by an explicit rename — never inferred from the text.
    private var displayTitle: String {
        savedName ?? draftName
    }

    private var shareFileName: String {
        DocumentStore.sanitize(displayTitle)
    }

    // MARK: - Actions

    /// Presents an editor action without dismissing the keyboard.
    private func present(_ action: @escaping () -> Void) {
        action()
    }

    @discardableResult
    private func captureCurrentEditorState(
        publishingChanges: Bool = true
    ) -> EditorTextSnapshot {
        let snapshot = editorSession.snapshot()
        if publishingChanges {
            acceptSnapshot(snapshot)
        } else {
            // Closing needs the native text in the save buffer, but publishing
            // that complete document into SwiftUI and rebuilding status output
            // immediately before dismissal only delays the Back action.
            selection = snapshot.selection
            lastCapturedRevision = snapshot.revision
            statusTask?.cancel()
        }
        return snapshot
    }

    private func acceptSnapshot(_ snapshot: EditorTextSnapshot) {
        selection = snapshot.selection
        guard snapshot.revision != lastCapturedRevision else { return }

        text = snapshot.text
        lastCapturedRevision = snapshot.revision
        scheduleStatusUpdate()
    }

    private func applyEditorReplacement(_ result: MarkdownInsertionResult) {
        editorSession.replaceText(result.text, selection: result.selection)
        acceptSnapshot(editorSession.snapshot())
    }

    private func render() {
        captureCurrentEditorState()
        if settings.renderSoundEnabled { RenderSound.shared.play() }
        requestSave(announce: false)
        if usesSplitPreview {
            renderSnapshot = EditorRenderSnapshot(title: displayTitle, markdown: text, documentURL: fileURL, baseStyle: currentBaseStyle)
            return
        }
        fullScreenRenderPosition = editorSession.pauseForRender()
        renderSnapshot = nil
        showingRendered = true
    }

    private func applyIndent(outdent: Bool) {
        captureCurrentEditorState()
        let result = outdent
            ? Indentation.outdent(text: text, selection: selection, unit: settings.indentUnit)
            : Indentation.indent(text: text, selection: selection, unit: settings.indentUnit)

        applyEditorReplacement(
            MarkdownInsertionResult(text: result.text, selection: result.selection)
        )
        pendingCursorOffset = result.selection.location
        if settings.voiceOverVerbosity.includesLightFeedback {
            UIAccessibility.post(
                notification: .announcement,
                argument: result.announcement
            )
        }
    }

    private func beginInsertion() {
        captureCurrentEditorState()
        insertionSelection = selection
        insertionInitialText = MarkdownInsertion.selectedText(
            in: text,
            selection: selection
        )
        pendingInsertion = nil
        present { showingInsertActions = true }
    }

    private func finishInsertionPresentation() {
        guard let insertion = pendingInsertion else {
            focusedButton = .insert
            return
        }

        pendingInsertion = nil
        applyInsertion(insertion)
    }

    private func applyInsertion(_ insertion: PendingInsertion) {
        applyEditorReplacement(insertion.result)
        pendingCursorOffset = insertion.result.selection.location

        guard settings.voiceOverVerbosity.includesLightFeedback else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(700))
            announce(insertion.confirmation)
        }
    }

    private var jumpToLineSheet: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Line number")
                            .font(.subheadline)
                            .accessibilityHidden(true)
                        TextField("", text: $jumpLineText)
                            .ghostField()
                            .keyboardType(.numberPad)
                            .focused($jumpLineFieldFocused)
                            .accessibilityLabel("Line number")
                    }
                    Text("Enter a line number from 1 through \(LineNavigation.lineCount(in: text)).")
                    if let jumpLineError { Text(jumpLineError.message) }
                    Button("Jump", action: jumpToLine)
                        .ghostProminentButtonStyle()
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle("Jump to Line")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingJumpToLine = false }
                }
                .ghostToolbarItem()
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Dismiss") { jumpLineFieldFocused = false }
                        .accessibilityLabel("Dismiss keyboard")
                }
            }
        }
    }

    private func jumpToLine() {
        captureCurrentEditorState()
        switch LineNavigation.destination(for: jumpLineText, in: text) {
        case .success(let offset):
            navigationCursorOffset = offset
            showingJumpToLine = false
        case .failure(let error):
            jumpLineError = error
        }
    }

    /// The native sheet has finished dismissing before a requested jump is applied.
    private func finishCursorNavigation(from origin: EditorButton) {
        if let offset = navigationCursorOffset {
            pendingCursorOffset = offset
        } else {
#if DEBUG
			LibraryReturnTrace.editorEvent("navigation return to \(origin)")
#endif
            focusedButton = origin
        }
        navigationCursorOffset = nil
        jumpLineError = nil
    }

    // MARK: - Saving

    private func configureEditorPipelines() {
        saveController.currentURL = fileURL
        saveController.configure { text, url, expectedContents in
            await store.saveAsynchronously(
                text: text,
                to: url,
                ifUnchangedFrom: expectedContents
            )
        }
        saveController.onConflict = { conflict in
            manualSaveInProgress = false
            switch conflict {
            case .changed(let externalText):
                showExternalConflict(.changed(externalText))
            case .missing:
                showExternalConflict(.missing)
            }
        }
        saveController.onFailure = { explicitSave in
            manualSaveInProgress = false
            if isHelpManual { manualSaveFailed = true }
            pendingFileAction = nil
            finishBackgroundSave()
            if explicitSave { announce("Could not save.") }
        }
        saveController.onExplicitSave = {
            announce(
                EditorSaveFeedback.explicitSaveMessage(
                    usesICloudStorage: store.usesICloudStorage
                )
            )
        }
    }

    private func persistEditingPosition(
        _ snapshot: EditorTextSnapshot? = nil
    ) {
        guard let url = fileURL else { return }
        let savedSelection = snapshot?.selection ?? selection
        let documentLength = snapshot?.text.count ?? text.count
        EditorPositionStore.shared.save(
            position: min(
                max(0, savedSelection.location),
                documentLength
            ),
            for: url
        )
    }

    /// Saves occur only at explicit action and app-lifecycle boundaries. The
    /// snapshot comes from the serial background buffer so saving never needs
    /// to copy the complete native text view on the main actor.
    private func requestSave(announce shouldAnnounce: Bool) {
        guard HelpManualEditing.permitsSave(isManual: isHelpManual, explicit: shouldAnnounce) else { return }
        if isHelpManual {
            guard !manualSaveInProgress else { return }
            manualSaveInProgress = true
        }
        Task {
            let snapshot = await editorSession.documentBuffer.snapshot()
            saveController.submit(
                snapshot,
                announce: shouldAnnounce
            ) {
                manualSaveInProgress = false
                performPendingFileAction()
                finishBackgroundSave()

                if pendingExternalCheck {
                    pendingExternalCheck = false
                    Task { await checkForExternalChanges() }
                }
            }
        }
    }

    /// Scene transitions may suspend the app shortly after the callback
    /// returns. Keep a finite background task alive until the off-main save
    /// transaction completes so responsiveness does not trade away durability.
    private func requestBackgroundSave() {
        guard !isHelpManual else { return }
        if backgroundSaveIdentifier == .invalid {
            backgroundSaveIdentifier = UIApplication.shared.beginBackgroundTask(
                withName: "Save open document"
            ) {
                Task { @MainActor in finishBackgroundSave() }
            }
        }
        requestSave(announce: false)
    }

    private func finishBackgroundSave() {
        guard backgroundSaveIdentifier != .invalid else { return }
        UIApplication.shared.endBackgroundTask(backgroundSaveIdentifier)
        backgroundSaveIdentifier = .invalid
    }

    private func scheduleStatusUpdate(immediately: Bool = false) {
        guard settings.statusBarEnabled else { return }
        statusTask?.cancel()
        statusTask = Task {
            if !immediately {
                try? await Task.sleep(for: .milliseconds(250))
            }
            guard !Task.isCancelled, let snapshot = editorSession.statusSnapshot() else { return }

            let cached = statusIndex
            let index = await Task.detached(priority: .utility) {
                if let cached, cached.sourceText.utf8.elementsEqual(snapshot.text.utf8) { return cached }
                return DocumentStatusIndex(text: snapshot.text)
            }.value

            guard !Task.isCancelled, snapshot.revision == editorSession.revision else { return }
            selection = snapshot.selection
#if DEBUG
			if statusIndex == nil { LibraryReturnTrace.editorEvent("initial status ready") }
#endif
            statusIndex = index
        }
    }

    /// Checks as soon as the app returns from Files, rather than waiting for a
    /// later explicit save to reveal the conflict.
    private func checkForExternalChanges() async {
        guard !isHelpManual else { return }
        guard externalConflict == nil,
              !saveController.isSaving,
              !saveController.hasUnsavedChanges(
                comparedTo: editorSession.revision
              ),
              let url = fileURL else { return }

        switch await store.diskStateAsynchronously(
            for: url,
            expectedContents: saveController.lastSavedText
        ) {
        case .unchanged:
            break
        case .changed(let externalText):
            showExternalConflict(.changed(externalText))
        case .missing:
            showExternalConflict(.missing)
        case .unreadable:
            break
        }
    }

    private func showExternalConflict(_ conflict: ExternalConflict) {
        saveController.cancelPending()
        pendingFileAction = nil
        finishBackgroundSave()
        externalConflict = conflict
    }

    private func reloadExternalVersion(_ externalText: String) {
        let currentSelection = editorSession.snapshot().selection
        editorSession.replaceText(externalText, selection: currentSelection)
        acceptSnapshot(editorSession.snapshot())
        saveController.resetSaved(
            text: externalText,
            revision: lastCapturedRevision
        )
        externalConflict = nil
        scheduleStatusUpdate(immediately: true)
        announce("Reloaded the version from Files.")
    }

    private func saveCurrentTextAsNewDocument(preferredName: String) {
        captureCurrentEditorState()
        let previousURL = fileURL
        let contents = text
        let replacesMissingDocument: Bool
        if case .missing = externalConflict {
            replacesMissingDocument = true
        } else {
            replacesMissingDocument = false
        }

        Task {
            guard let newURL = await store.createDocument(
                named: preferredName,
                contents: contents,
                in: previousURL.map(store.containingDirectory(for:))
            ) else { return }

            if let previousURL {
                EditorPositionStore.shared.migratePosition(
                    from: previousURL,
                    to: newURL
                )
                if replacesMissingDocument {
                    libraryMetadata.migrateMetadata(
                        from: previousURL,
                        to: newURL
                    )
                } else {
                    libraryMetadata.recordOpened(newURL)
                }
            }
            fileURL = newURL
            saveController.currentURL = newURL
            onDocumentURLChange(newURL)
            savedName = newURL.deletingPathExtension().lastPathComponent
            saveController.resetSaved(
                text: contents,
                revision: lastCapturedRevision
            )
            externalConflict = nil
            announce("Saved as \(savedName ?? preferredName).")
        }
    }

    /// The custom Back button must not leave while an attempted guarded save
    /// still has local work outstanding. That would make Cancel on a conflict
    /// alert meaningless and discard the in-memory version when the view closes.
    private func closeEditor() {
        guard !preparingToClose, !manualSaveInProgress else { return }
        let current = captureCurrentEditorState(publishingChanges: false)
        if isHelpManual {
            if HelpManualEditing.needsSavePrompt(current: current.text, saved: saveController.lastSavedText) {
                showingManualSavePrompt = true
            } else { finishClosingEditor() }
            return
        }
        pendingFileAction = .close
        guard saveController.isSaving
                || saveController.hasUnsavedChanges(
                    comparedTo: editorSession.revision
                ) else {
            performPendingFileAction()
            return
        }
        requestSave(announce: false)
    }

    private func finishClosingEditor() {
        guard !preparingToClose else { return }
        preparingToClose = true
        let closingRevision = editorSession.revision
        Task { @MainActor in
            if let fileURL {
                await prepareForClose(fileURL)
                // If writing continued during the metadata read, settle those
                // edits before leaving rather than dismissing newer content.
                guard editorSession.revision == closingRevision else {
                    preparingToClose = false
                    closeEditor()
                    return
                }
                onClose(fileURL)
            }
            dismiss()
        }
    }

    private func closeWithoutSaving() {
        saveController.cancelPending()
        pendingFileAction = nil
        externalConflict = nil
        finishClosingEditor()
    }

    private func commitRename() {
        guard !isHelpManual else { return }
        let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        captureCurrentEditorState()
        pendingFileAction = .rename(trimmed)
        guard saveController.isSaving
                || saveController.hasUnsavedChanges(
                    comparedTo: editorSession.revision
                ) else {
            performPendingFileAction()
            return
        }
        requestSave(announce: false)
    }

    private func finishRename(_ trimmed: String) {
        guard let url = fileURL else { return }

        if let renamed = store.rename(at: url, to: trimmed) {
            EditorPositionStore.shared.migratePosition(from: url, to: renamed)
            libraryMetadata.migrateMetadata(from: url, to: renamed)
            fileURL = renamed
            saveController.currentURL = renamed
            onDocumentURLChange(renamed)
            savedName = renamed.deletingPathExtension().lastPathComponent
            announce("Renamed to \(savedName ?? trimmed).")
        } else {
            announce("Could not rename.")
        }
    }

    private func discardManualChangesAndClose() {
        saveController.cancelPending()
        pendingFileAction = nil
        editorSession.replaceText(saveController.lastSavedText, selection: TextSelection(location: 0, length: 0))
        acceptSnapshot(editorSession.snapshot())
        saveController.resetSaved(text: text, revision: editorSession.revision)
        finishClosingEditor()
    }

    private func duplicate() {
        captureCurrentEditorState()
        pendingFileAction = .duplicate
        guard saveController.isSaving
                || saveController.hasUnsavedChanges(
                    comparedTo: editorSession.revision
                ) else {
            performPendingFileAction()
            return
        }
        requestSave(announce: false)
    }

    private func finishDuplicate() {
        guard let url = fileURL,
              let document = Document(fileURL: url) else { return }
        Task {
            if let duplicate = await store.duplicate(document) {
                libraryMetadata.copyMetadata(from: url, to: duplicate.url)
                announce("Duplicated.")
            }
        }
    }

    private func performPendingFileAction() {
        guard let action = pendingFileAction else { return }
        pendingFileAction = nil

        switch action {
        case .close:
            // If typing continued while the explicit write was completing,
            // keep those newer edits open rather than dismissing them.
            if isHelpManual,
               HelpManualEditing.needsSavePrompt(current: editorSession.snapshot().text, saved: saveController.lastSavedText) {
                showingManualSavePrompt = true
            } else { finishClosingEditor() }
        case .rename(let name):
            finishRename(name)
        case .duplicate:
            finishDuplicate()
        }
    }

    private func toggleCompilationInclusion(for url: URL) {
        let confirmation = libraryMetadata.toggleDefaultInclusion(for: url)
        UIAccessibility.post(notification: .announcement, argument: confirmation)
    }

    private func finishSharePresentation() {
        if showingShare, let shareOrigin { focusedFormat = shareOrigin }
        shareOrigin = nil
        guard pendingHTMLCopyConfirmation else { return }
        pendingHTMLCopyConfirmation = false
        announce(String(localized: "HTML copied to clipboard."), queued: true)
    }

    private func announce(_ message: String, queued: Bool = false) {
        statusMessageTask?.cancel()
        statusMessage = message
        if queued {
            AccessibilityNotification.Announcement(NSAttributedString(
                string: message, attributes: [.accessibilitySpeechQueueAnnouncement: true]
            )).post()
        } else {
            UIAccessibility.post(notification: .announcement, argument: message)
        }
        statusMessageTask = Task {
            do { try await Task.sleep(for: .seconds(4)) }
            catch { return }
            if statusMessage == message { statusMessage = "" }
        }
    }

    private var currentBaseStyle: HTMLExportStyle {
        guard let url = fileURL ?? saveController.currentURL else { return .ghostWriter }
        return libraryMetadata.baseStyle(for: url)
    }

    private var currentDocumentLanguage: String {
        guard let url = fileURL ?? saveController.currentURL else {
            return DocumentLanguage.automatic
        }
        return libraryMetadata.documentLanguage(for: url)
    }

    private var resolvedDocumentLanguage: String {
        DocumentLanguage.resolvedTag(currentDocumentLanguage)
    }

    private func shortcut(
        _ key: KeyEquivalent,
        modifiers: EventModifiers
    ) -> KeyboardShortcut? {
        settings.keyboardShortcutsEnabled
            ? KeyboardShortcut(key, modifiers: modifiers)
            : nil
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { store.lastError != nil },
            set: { if !$0 { store.lastError = nil } }
        )
    }

    private var externalConflictBinding: Binding<Bool> {
        Binding(
            get: { externalConflict != nil },
            set: { if !$0 { externalConflict = nil } }
        )
    }
}

private enum ExternalConflict {
    case changed(String)
    case missing

    var title: String {
        switch self {
        case .changed:
            return String(localized: "Document Changed in Files")
        case .missing:
            return String(localized: "Document Removed in Files")
        }
    }

    var message: String {
        switch self {
        case .changed:
            return String(localized: "This document changed outside ghostWriter. Save your current work as a copy or reload the external version.")
        case .missing:
            return String(localized: "This document was removed outside ghostWriter. Save your current work as a new document or close without saving.")
        }
    }
}

/// Declares the screen's default target without issuing a second focus request.
private struct EditorDefaultAccessibilityFocus: ViewModifier {
    let focus: AccessibilityFocusState<Bool>.Binding

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.accessibilityDefaultFocus(focus, true)
        } else {
            content
        }
    }
}

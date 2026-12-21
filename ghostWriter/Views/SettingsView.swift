//
//  SettingsView.swift
//  ghostWriter
//
//  App-wide options. Everything here is a native Form control, so each row is
//  announced with its role, current value, and how to change it without any
//  accessibility work on our part.
//

import MessageUI
import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    var onOpenHelpManual: () -> Void = {}
    @Environment(DocumentStorage.self) private var storage
    @Environment(DocumentStore.self) private var store
    @Environment(DocumentLibraryMetadataStore.self) private var libraryMetadata
    @Environment(AppSettings.self) private var settings
    @Environment(SupportStore.self) private var supportStore
    @Environment(\.dismiss) private var dismiss
    private enum Destination: Hashable {
        case help, storage, verbosity, status, braille, story, credits, feedback, support(String)
    }
    @AccessibilityFocusState(for: .voiceOver) private var focusedSetting: Destination?
    @State private var supportTrigger: String?
    @State private var settingsPath: [Destination] = []
    @State private var showingHelp = false
    @State private var openingHelpManual = false
    @State private var showingWhyGhostWriter = false
    @State private var showingAcknowledgements = false
    @State private var showingStatusBarSettings = false
    @State private var showingFileListVerbosity = false
    @State private var showingMailComposer = false
    @State private var showingMailUnavailable = false
    @State private var requestedStorageLocation: DocumentStorageChoice?
    @State private var supportAlert: SupportAlertContent?
    @State private var showingSupportAlert = false
    @State private var supportConfirmation: SupportConfirmationContent?
    @State private var showingSupportConfirmation = false

    private struct SupportAlertContent {
        let title: String
        let message: String
    }

    private struct SupportConfirmationContent {
        let title: String
        let message: String
    }

    private struct SupportConfirmationSheet: View {
        @Environment(\.dismiss) private var dismiss

        let confirmation: SupportConfirmationContent

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(confirmation.title)
                        .font(.title2)
                        .foregroundStyle(Color.ghostAccent)
                        .accessibilityAddTraits(.isHeader)

                    Text(confirmation.message)
                        .fixedSize(horizontal: false, vertical: true)

                    Button { dismiss() } label: {
                        Text("Done").ghostActionLabel(primary: true)
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .ghostColumn()
            .ghostScreen()
        }
    }

    var body: some View {
        @Bindable var settings = settings

        return NavigationStack(path: $settingsPath) {
            Form {
                Section {
                    NativeMenuPicker(
                        title: "Document Storage",
                        selection: documentStorageBinding,
                        options: DocumentStorageChoice.allCases,
                        optionLabel: \.label
                    )
                    .accessibilityFocused($focusedSetting, equals: .storage)
                    if storage.activeDirectory == nil { Text(storage.statusDescription) }
                } header: {
                    Text("Files").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    NativeMenuPicker(
                        title: "When App Opens",
                        selection: $settings.appLaunchBehavior,
                        options: AppLaunchBehavior.allCases,
                        optionLabel: \.label
                    )
                } header: {
                    Text("App Launch").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    NativeMenuPicker(
                        title: "When Starting a New Document",
                        selection: $settings.newDocumentCreationMode,
                        options: NewDocumentCreationMode.allCases,
                        optionLabel: \.label
                    )
                } header: {
                    Text("New Documents").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    Toggle("Use smart punctuation", isOn: $settings.usesSmartPunctuation)
                        .ghostFilledControlTint()
                    NativeMenuPicker(
                        title: "Thematic separator",
                        selection: $settings.thematicSeparator,
                        options: ThematicSeparator.allCases,
                        optionLabel: \.label
                    )
                    WordStylesheetPicker(selection: $settings.wordStylesheetFilename)
                } header: {
                    Text("Export").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    NativeMenuPicker(
                        title: "Indentation",
                        selection: $settings.indentUnit,
                        options: IndentUnit.allCases,
                        optionLabel: \.label
                    )

                    Toggle("Automatic Lists", isOn: $settings.smartListsEnabled)
                        .ghostFilledControlTint()
                        .accessibilityHint("Continues bullets and numbering when you press return")

                    Toggle(
                        "Keyboard Shortcuts",
                        isOn: $settings.keyboardShortcutsEnabled
                    )
                    .ghostFilledControlTint()
                    .accessibilityHint(
                        "Enables ghostWriter commands for a hardware keyboard"
                    )
                } header: {
                    Text("Editing").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    Button("File List Verbosity") { showingFileListVerbosity = true }
                        .accessibilityFocused($focusedSetting, equals: .verbosity)
                        .accessibilityHint("Changes the file list information")
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Editor Verbosity")
                            .font(.subheadline.weight(.semibold))
                            .accessibilityHidden(true)

                        Picker(
                            "Editor Verbosity",
                            selection: $settings.voiceOverVerbosity
                        ) {
                            ForEach(VoiceOverVerbosity.allCases) { verbosity in
                                Text(verbosity.label).tag(verbosity)
                            }
                        }
                        .pickerStyle(.wheel)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel("Editor Verbosity")
                    }
                    Toggle("Heading Swipe Navigation", isOn: $settings.headingSwipeNavigationEnabled)
                        .ghostFilledControlTint()
                } header: {
                    Text("VoiceOver Settings").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    NativeMenuPicker(
                        title: "Theme",
                        selection: $settings.appearance,
                        options: AppearanceMode.allCases,
                        optionLabel: \.label
                    )

                    NativeMenuPicker(
                        title: "Editor Font",
                        selection: $settings.editorFontDesign,
                        options: EditorFontDesign.allCases,
                        optionLabel: \.label
                    )
                } header: {
                    Text("Appearance").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    Toggle("Status Bar", isOn: $settings.statusBarEnabled)
                        .ghostFilledControlTint()
                        .accessibilityHint("Shows selected document information after the editor")

                    if settings.statusBarEnabled {
                        Button("Customize Status Bar") {
                            showingStatusBarSettings = true
                        }
                        .accessibilityFocused($focusedSetting, equals: .status)
                    }
                } header: {
                    Text("Editor Status").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    Toggle("Render Sound", isOn: $settings.renderSoundEnabled)
                        .ghostFilledControlTint()
                } header: {
                    Text("Sound").ghostHeading()
                }
                .ghostControlRows()

                Section {
                    NavigationLink("Set eBraille Defaults", value: Destination.braille)
                        .accessibilityFocused($focusedSetting, equals: .braille)
                } header: {
                    Text("eBraille metadata").ghostHeading()
                }
                .ghostControlRows()

                supportSection

                Section {
                    Button("Why ghostWriter?") {
                        showingWhyGhostWriter = true
                    }
                    .accessibilityHint("Opens the lore of ghostWriter")
                    .accessibilityFocused($focusedSetting, equals: .story)
                    Button("Acknowledgements") {
                        showingAcknowledgements = true
                    }
                    .accessibilityHint("Opens software acknowledgements and licenses")
                    .accessibilityFocused($focusedSetting, equals: .credits)
                    externalLink(
                        title: "ghostWriter on the web",
                        url: "https://marconius.com/fun/ghostWriter/"
                    )
                    externalLink(
                        title: "Privacy Policy",
                        url: "https://marconius.com/gwPrivacy/"
                    )
                    Button("Send Feedback", action: sendFeedback)
                        .accessibilityFocused($focusedSetting, equals: .feedback)
                        .accessibilityHint("Opens an in-app email with app and system information included")
                } header: {
                    Text("About").ghostHeading()
                } footer: {
                    Text(aboutFooter)
                        .foregroundStyle(Color.ghostMuted)
                }
                .ghostControlRows()
            }
            .textCase(nil)
            .ghostControlList()
            .navigationDestination(for: Destination.self) { destination in
                if destination == .braille { EBrailleMetadataSettingsView() }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Help") { showingHelp = true }
                        .accessibilityFocused($focusedSetting, equals: .help)
                }
                .ghostToolbarItem()
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { dismiss() }
                }
                .ghostToolbarItem()
            }
            .task {
                if supportStore.products.count
                    != SupportStore.supportOptions.count {
                    await supportStore.loadProducts()
                }
            }
        }
        .onChange(of: settingsPath) { previous, current in
            if current.isEmpty, previous.last == .braille { focusedSetting = .braille }
        }
        .sheet(isPresented: $showingSupportConfirmation, onDismiss: restoreSupportFocus) {
            if let supportConfirmation {
                SupportConfirmationSheet(
                    confirmation: supportConfirmation
                )
            }
        }
        .sheet(isPresented: $showingHelp, onDismiss: {
            if openingHelpManual {
                openingHelpManual = false
                onOpenHelpManual()
                dismiss()
            } else {
                focusedSetting = .help
            }
        }) {
            HelpView(onOpenHelpManual: { openingHelpManual = true })
        }
        .sheet(item: $requestedStorageLocation, onDismiss: { focusedSetting = .storage }) { destination in
            ICloudMigrationView(
                destination: destination,
                onCompletion: {}
            )
            .environment(storage)
            .environment(store)
            .environment(libraryMetadata)
        }
        .sheet(isPresented: $showingWhyGhostWriter, onDismiss: { focusedSetting = .story }) {
            WhyGhostWriterView()
                .presentationDragIndicator(.hidden)
        }
        .sheet(isPresented: $showingAcknowledgements, onDismiss: { focusedSetting = .credits }) {
            AcknowledgementsView()
        }
        .sheet(isPresented: $showingFileListVerbosity, onDismiss: { focusedSetting = .verbosity }) {
            FileListVerbosityView()
        }
        .sheet(isPresented: $showingStatusBarSettings, onDismiss: { focusedSetting = .status }) {
            StatusBarSettingsView()
        }
        .sheet(isPresented: $showingMailComposer, onDismiss: { focusedSetting = .feedback }) {
            MailComposerView(
                recipient: FeedbackMailDraft.recipient,
                subject: FeedbackMailDraft.subject,
                body: FeedbackMailDraft.currentBody,
                onFinish: { _ in }
            )
        }
        .onChange(of: showingMailUnavailable) { _, presented in
            if !presented { focusedSetting = .feedback }
        }
        .alert("Mail Is Not Available", isPresented: $showingMailUnavailable) {
            Button("Copy Email Address") {
                UIPasteboard.general.string = FeedbackMailDraft.recipient
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Mail is not configured on this device. You can copy the feedback address and use it in another mail app.")
        }
    }

    private var aboutFooter: String {
        let year = String(Calendar.current.component(.year, from: .now))
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return String(localized: "© \(year) Marco Salsiccia, Version \(version) (\(build))", comment: "About footer: copyright year, creator, app version, and build number in one text element. Keep the name unchanged.")
    }

    private var supportSection: some View {
        Section {
            Text(
                "ghostWriter has no ads or subscriptions. If it helps you write, you can support future updates with one of these optional friendly hauntings. Every option offers the same heartfelt thank-you."
            )
            .fixedSize(horizontal: false, vertical: true)

            if let statusText = supportStatusText {
                Text(statusText)
                    .foregroundStyle(Color.ghostMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if supportStore.status == .productLoadFailed {
                Button("Try Again") {
                    Task { await supportStore.loadProducts() }
                }
            }

            ForEach(SupportStore.supportOptions) { option in
                Button {
                    supportTrigger = option.id
                    Task {
                        await supportStore.purchase(option)
                        if case .success(let thankYou) = supportStore.status {
                            supportConfirmation = SupportConfirmationContent(
                                title: String(
                                    localized: "Friendly Haunting Received"
                                ),
                                message: thankYouText(thankYou)
                            )
                            showingSupportConfirmation = true
                        } else if let alert = supportAlertContent {
                            supportAlert = alert
                            showingSupportAlert = true
                        } else {
                            restoreSupportFocus()
                        }
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(supportStore.displayName(for: option))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(supportPrice(for: option))
                            .foregroundStyle(Color.ghostMuted)
                    }
                }
                .accessibilityFocused($focusedSetting, equals: .support(option.id))
                .disabled(
                    !supportStore.isAvailable(option)
                        || supportStore.isPurchasing
                )
            }
        } header: {
            Text("Support ghostWriter Markdown").ghostHeading()
        }
        .ghostControlRows()
        .alert(
            supportAlert?.title ?? "",
            isPresented: $showingSupportAlert,
            presenting: supportAlert
        ) { _ in
            Button("Done", action: restoreSupportFocus)
        } message: { alert in
            Text(alert.message)
        }
    }

    private var supportAlertContent: SupportAlertContent? {
        let standardTitle = String(localized: "Support ghostWriter Markdown")

        switch supportStore.status {
        case .pending, .productLoadFailed, .purchaseFailed,
             .verificationFailed, .unexpected:
            guard let message = supportStatusText else { return nil }
            return SupportAlertContent(
                title: standardTitle,
                message: message
            )
        case .idle, .loading, .purchasing, .success:
            return nil
        }
    }

    private var supportStatusText: String? {
        switch supportStore.status {
        case .idle:
            return supportStore.latestThankYou.map(thankYouText)
        case .loading:
            return String(localized: "The support spirits are gathering…")
        case .purchasing(let name):
            return String.localizedStringWithFormat(
                String(localized: "Sending your %@ through the haunted halls…"),
                name
            )
        case .success(let thankYou):
            return thankYouText(thankYou)
        case .pending:
            return String(
                localized: "Your support is waiting for approval. The ghost will keep watch."
            )
        case .productLoadFailed:
            return String(
                localized: "The support options are hiding in the fog. Please check your connection and try again."
            )
        case .purchaseFailed:
            return String(
                localized: "That haunting lost its way. No support was recorded. Please try again."
            )
        case .verificationFailed:
            return String(
                localized: "The App Store could not verify this support, so nothing was recorded."
            )
        case .unexpected:
            return String(
                localized: "Something unexpected rattled the walls. No support was recorded."
            )
        }
    }

    private func supportPrice(for option: SupportStore.SupportOption) -> String {
        supportStore.displayPrice(for: option)
            ?? String(localized: "Price unavailable")
    }

    private func thankYouText(
        _ thankYou: SupportStore.SupportThankYou
    ) -> String {
        let date = thankYou.date.formatted(date: .long, time: .omitted)
        return String.localizedStringWithFormat(
            String(
                localized: "Thank you for your %@ on %@. ghostWriter is feeling pleasantly haunted."
            ),
            thankYou.supportName,
            date
        )
    }

    private var documentStorageBinding: Binding<DocumentStorageChoice> {
        Binding(
            get: { storage.selectedLocation },
            set: { location in
                guard location != storage.selectedLocation else { return }

                requestedStorageLocation = location
            }
        )
    }

    private func restoreSupportFocus() {
        guard let id = supportTrigger else { return }
        supportTrigger = nil
        focusedSetting = .support(id)
    }

    private func sendFeedback() {
        if MFMailComposeViewController.canSendMail() {
            showingMailComposer = true
        } else {
            showingMailUnavailable = true
        }
    }

    private func externalLink(title: LocalizedStringKey, url: String) -> some View {
        Link(title, destination: URL(string: url)!)
            .tint(Color.ghostLink)
            .accessibilityAddTraits(.isLink)
            .accessibilityRemoveTraits(.isButton)
            .accessibilityHint("Opens in external browser")
    }
}

private struct StatusBarSettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var settings = settings

        return NavigationStack {
            Form {
                Section {
                    Toggle("Current Line and Column", isOn: $settings.statusShowsLineAndColumn)
                        .ghostFilledControlTint()
                    Toggle("Line Count", isOn: $settings.statusShowsLineCount)
                        .ghostFilledControlTint()
                    Toggle("Word Count", isOn: $settings.statusShowsWordCount)
                        .ghostFilledControlTint()
                    Toggle("Sentences", isOn: $settings.statusShowsSentenceCount)
                        .ghostFilledControlTint()
                    Toggle("Character Count", isOn: $settings.statusShowsCharacterCount)
                        .ghostFilledControlTint()
                    Toggle("Heading Level", isOn: $settings.statusShowsHeadingLevel)
                        .ghostFilledControlTint()
                    Toggle("Selected Word Count", isOn: $settings.statusShowsSelectedWordCount)
                        .ghostFilledControlTint()
                    Toggle(
                        "Selected Character Count",
                        isOn: $settings.statusShowsSelectedCharacterCount
                    )
                    .ghostFilledControlTint()
                }
                .ghostControlRows()

                Section("Sample Status") {
                    Text(sampleStatus)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .ghostControlRows()
            }
            .ghostControlList()
            .navigationTitle("Customize Status Bar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { dismiss() }
                }
                .ghostToolbarItem()
            }
        }
    }

    private var sampleStatus: String {
        let text = String(localized: "# Sample heading\nA short status bar example.")
        let status = DocumentStatus.calculate(
            text: text,
            selection: TextSelection(location: 2, length: 6)
        )
        return status.description(
            options: DocumentStatusOptions(
                lineAndColumn: settings.statusShowsLineAndColumn,
                lineCount: settings.statusShowsLineCount,
                wordCount: settings.statusShowsWordCount,
                sentenceCount: settings.statusShowsSentenceCount,
                characterCount: settings.statusShowsCharacterCount,
                headingLevel: settings.statusShowsHeadingLevel,
                selectedWordCount: settings.statusShowsSelectedWordCount,
                selectedCharacterCount: settings.statusShowsSelectedCharacterCount
            )
        )
    }
}

private struct FileListVerbosityView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var settings = settings
        NavigationStack {
            Form {
                Toggle("Creation Dates", isOn: $settings.fileListShowsCreationDates)
                    .ghostFilledControlTint()
                    .ghostControlRows()
                Toggle("Modified Dates", isOn: $settings.fileListShowsModifiedDates)
                    .ghostFilledControlTint()
                    .ghostControlRows()
                Toggle("Compilation Status", isOn: $settings.fileListShowsCompilationStatus)
                    .ghostFilledControlTint()
                    .ghostControlRows()
            }
            .ghostControlList()
            .navigationTitle("File List Verbosity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { dismiss() }
                }
                .ghostToolbarItem()
            }
        }
    }
}

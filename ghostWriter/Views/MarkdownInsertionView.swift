//
//  MarkdownInsertionView.swift
//  ghostWriter
//
//  Native forms for guided links and image insertion.
//

import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

enum MarkdownInsertionKind: String, Identifiable {
    case link
    case image

    var id: String { rawValue }

    var title: String {
        switch self {
        case .link: return String(localized: "Insert Link")
        case .image: return String(localized: "Insert Image")
        }
    }
}

enum ImageAttachmentSource: Sendable {
    case files
    case photoLibrary

    var title: LocalizedStringKey {
        switch self {
        case .files: "Image from Files"
        case .photoLibrary: "Image from Photo Library"
        }
    }
}

struct ImageAttachmentInsertionView: View {
    let source: ImageAttachmentSource
    let documentURL: URL
    let onInsert: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var alternativeText = ""
    @State private var isDecorative = false
    @State private var selectedFile: URL?
    @State private var selectedPhoto: PhotosPickerItem?
    @AccessibilityFocusState(for: .voiceOver) private var chooseFileFocused: Bool
    @State private var showingFileImporter = false
    @State private var isImporting = false
    @State private var failureMessage: String?
    @FocusState private var alternativeTextFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Decorative image", isOn: $isDecorative)
                        .ghostFilledControlTint()
                    LabeledContent("Alternative text") {
                        TextField("", text: $alternativeText, axis: .vertical)
                            .ghostField()
                            .focused($alternativeTextFocused)
                            .disabled(isDecorative)
                    }
                }
                .ghostRows()

                Section {
                    sourcePicker
                }
                .ghostRows()

                Section {
                    Button(isImporting ? "Attaching…" : "Attach and insert") {
                        attachAndInsert()
                    }
                    .ghostProminentButtonStyle()
                    .disabled(!canInsert || isImporting)
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .labeledContentStyle(ReflowingLabeledContentStyle())
            .navigationTitle(source.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                .ghostToolbarItem()
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Dismiss") { alternativeTextFocused = false }
                        .accessibilityLabel("Dismiss keyboard")
                }
            }
        }
        .fileImporter(
            isPresented: $showingFileImporter,
            allowedContentTypes: [.svg, .png, .jpeg],
            allowsMultipleSelection: false,
            onCompletion: { result in
                switch result {
                case .success(let urls):
                    selectedFile = urls.first
                    chooseFileFocused = true
                case .failure(let error): failureMessage = error.localizedDescription
                }
            },
            onCancellation: { chooseFileFocused = true }
        )
        .alert("Could Not Attach Image", isPresented: failureBinding) {
            Button("OK") { failureMessage = nil }
        } message: {
            Text(failureMessage ?? String(localized: "The selected image could not be attached."))
        }
        .onChange(of: isDecorative) { _, decorative in
            if decorative { alternativeTextFocused = false }
        }
    }

    @ViewBuilder
    private var sourcePicker: some View {
        switch source {
        case .files:
            LabeledContent("File", value: selectedFile?.lastPathComponent ?? String(localized: "None selected"))
            Button(selectedFile == nil ? "Choose file…" : "Choose another file…") {
                showingFileImporter = true
            }
            .accessibilityFocused($chooseFileFocused)
        case .photoLibrary:
            LabeledContent("Photo", value: selectedPhoto == nil ? String(localized: "None selected") : String(localized: "Selected"))
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                Text(selectedPhoto == nil ? String(localized: "Choose photo…") : String(localized: "Choose another photo…"))
            }
        }
    }

    private var trimmedAlternativeText: String {
        alternativeText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasSelection: Bool {
        switch source {
        case .files: selectedFile != nil
        case .photoLibrary: selectedPhoto != nil
        }
    }

    private var canInsert: Bool {
        hasSelection && (isDecorative || !trimmedAlternativeText.isEmpty)
    }

    private var failureBinding: Binding<Bool> {
        Binding(
            get: { failureMessage != nil },
            set: { if !$0 { failureMessage = nil } }
        )
    }

    private func attachAndInsert() {
        guard canInsert else { return }
        alternativeTextFocused = false
        isImporting = true

        Task {
            do {
                let relativePath = try await storeSelectedImage()
                isImporting = false
                onInsert(isDecorative ? "" : trimmedAlternativeText, relativePath)
                dismiss()
            } catch {
                isImporting = false
                failureMessage = error.localizedDescription
            }
        }
    }

    private func storeSelectedImage() async throws -> String {
        switch source {
        case .files:
            guard let selectedFile else { throw CocoaError(.fileNoSuchFile) }
            let accessed = selectedFile.startAccessingSecurityScopedResource()
            defer {
                if accessed { selectedFile.stopAccessingSecurityScopedResource() }
            }
            return try await Task.detached(priority: .userInitiated) {
                let data = try BoundedFile.read(selectedFile, maximumBytes: ExportImageResource.maximumBytes)
                return try DocumentAssets.importAsset(
                    data: data,
                    originalFileName: selectedFile.lastPathComponent,
                    beside: documentURL
                )
            }.value

        case .photoLibrary:
            guard let selectedPhoto,
                  let data = try await selectedPhoto.loadTransferable(type: Data.self) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return try await Task.detached(priority: .userInitiated) {
                let prepared = try DocumentAssets.preparePhotoAsset(data: data)
                return try DocumentAssets.importAsset(
                    data: prepared.data,
                    originalFileName: prepared.fileName,
                    beside: documentURL
                )
            }.value
        }
    }
}

struct TactileGraphicInsertionView: View {
    let documentURL: URL
    let onInsert: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var descriptionText = ""
    @State private var selectedFile: URL?
    @AccessibilityFocusState(for: .voiceOver) private var chooseFileFocused: Bool
    @State private var showingImporter = false
    @State private var isImporting = false
    @State private var failureMessage: String?
    @FocusState private var descriptionFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Description") {
                        TextField("", text: $descriptionText, axis: .vertical)
                            .ghostField()
                            .focused($descriptionFocused)
                    }
                } footer: {
                    Text("Briefly identify the tactile graphic and the information it presents. This description is used when the graphic cannot be displayed.")
                        .foregroundStyle(Color.ghostMuted)
                }
                .ghostRows()

                Section {
                    LabeledContent("File", value: selectedFile?.lastPathComponent ?? String(localized: "None selected"))
                    Button(selectedFile == nil ? "Choose file…" : "Choose another file…") {
                        showingImporter = true
                    }
                    .accessibilityFocused($chooseFileFocused)
                } footer: {
                    Text("Choose an SVG, PNG, or JPG file that was prepared for tactile presentation.")
                        .foregroundStyle(Color.ghostMuted)
                }
                .ghostRows()

                Section {
                    Button(isImporting ? "Attaching…" : "Attach and insert", action: insert)
                        .ghostProminentButtonStyle()
                        .disabled(!canInsert || isImporting)
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle("Tactile Graphic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                .ghostToolbarItem()
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Dismiss") { descriptionFocused = false }
                        .accessibilityLabel("Dismiss keyboard")
                }
            }
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [.svg, .png, .jpeg],
            allowsMultipleSelection: false,
            onCompletion: { result in
                switch result {
                case .success(let urls):
                    selectedFile = urls.first
                    chooseFileFocused = true
                case .failure(let error): failureMessage = error.localizedDescription
                }
            },
            onCancellation: { chooseFileFocused = true }
        )
        .alert("Could Not Attach Tactile Graphic", isPresented: failureBinding) {
            Button("OK") { failureMessage = nil }
        } message: {
            Text(failureMessage ?? String(localized: "The selected file could not be attached."))
        }
    }

    private var trimmedDescription: String {
        descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canInsert: Bool {
        selectedFile != nil && !trimmedDescription.isEmpty
    }

    private var failureBinding: Binding<Bool> {
        Binding(
            get: { failureMessage != nil },
            set: { if !$0 { failureMessage = nil } }
        )
    }

    private func insert() {
        guard canInsert, let source = selectedFile else { return }
        descriptionFocused = false
        isImporting = true
        let description = trimmedDescription
        let accessed = source.startAccessingSecurityScopedResource()

        Task {
            defer {
                if accessed { source.stopAccessingSecurityScopedResource() }
            }
            let result = await Task.detached(priority: .userInitiated) {
                Result {
                    let data = try Data(contentsOf: source)
                    return try DocumentAssets.importAsset(
                        data: data,
                        originalFileName: source.lastPathComponent,
                        beside: documentURL
                    )
                }
            }.value

            isImporting = false
            switch result {
            case .success(let relativePath):
                onInsert(description, relativePath)
                dismiss()
            case .failure(let error):
                failureMessage = error.localizedDescription
            }
        }
    }
}

struct MarkdownInsertionView: View {
    let kind: MarkdownInsertionKind
    let initialText: String
    let onInsert: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var descriptiveText: String
    @State private var address = ""
    @FocusState private var focusedField: Field?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Text in a field lines up with the row it sits in: trailing beside its
    /// label, leading when stacked beneath it.
    private var fieldAlignment: TextAlignment {
        dynamicTypeSize.isAccessibilitySize ? .leading : .trailing
    }

    private enum Field {
        case descriptiveText
        case address
    }

    init(
        kind: MarkdownInsertionKind,
        initialText: String,
        onInsert: @escaping (String, String) -> Void
    ) {
        self.kind = kind
        self.initialText = initialText
        self.onInsert = onInsert
        _descriptiveText = State(initialValue: initialText)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    // LabeledContent rather than a placeholder: a placeholder
                    // disappears as soon as there is a value, leaving a field
                    // no one can identify afterwards. The label is visible for
                    // good and is the row's only accessible name, so the
                    // fields themselves pass no label of their own.
                    LabeledContent(descriptiveTextLabel) {
                        TextField("", text: $descriptiveText, axis: .vertical)
                            .ghostField()
                            .focused($focusedField, equals: .descriptiveText)
                            .multilineTextAlignment(fieldAlignment)
                    }

                    LabeledContent("Address") {
                        TextField("", text: $address)
                            .ghostField()
                            .focused($focusedField, equals: .address)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                            .submitLabel(.done)
                            .multilineTextAlignment(fieldAlignment)
                            .onSubmit(insert)
                    }
                } footer: {
                    Text(instructions)
                        .foregroundStyle(Color.ghostMuted)
                }
                .ghostRows()

                Section {
                    Button("Insert", action: insert)
                        .ghostProminentButtonStyle()
                        .disabled(!canInsert)
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .labeledContentStyle(ReflowingLabeledContentStyle())
            .navigationTitle(kind.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                .ghostToolbarItem()
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Dismiss") {
                        focusedField = nil
                    }
                    .accessibilityLabel("Dismiss keyboard")
                }
            }
        }
    }

    private var descriptiveTextLabel: String {
        kind == .link ? String(localized: "Link text") : String(localized: "Alternative text")
    }

    private var instructions: String {
        switch kind {
        case .link:
            return String(localized: "Enter the link text and full address, such as https://example.com.")
        case .image:
            return String(localized: "Enter alternative text and the full image address, such as https://example.com/photo.jpg. Leave alternative text empty only when the image is decorative.")
        }
    }

    private var trimmedDescriptiveText: String {
        descriptiveText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedAddress: String {
        address.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var validAddress: Bool {
        guard let url = URL(string: trimmedAddress),
              let scheme = url.scheme?.lowercased(),
              !scheme.isEmpty else {
            return false
        }

        if kind == .image {
            return scheme == "https" || scheme == "http"
        }
        return true
    }

    private var canInsert: Bool {
        validAddress && (kind == .image || !trimmedDescriptiveText.isEmpty)
    }

    private func insert() {
        guard canInsert else { return }
        onInsert(trimmedDescriptiveText, trimmedAddress)
        dismiss()
    }
}

//
//  DocumentLanguageView.swift
//  ghostWriter
//
//  A native, per-document language setting used by every export format.
//

import SwiftUI

struct DocumentLanguageView: View {
    let initialTag: String
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @State private var selection: Selection
    @State private var customTag: String
    @FocusState private var customFieldFocused: Bool

    private enum Selection: Hashable {
        case automatic
        case common(String)
        case custom

        static let options: [Self] = [.automatic] + DocumentLanguage.commonTags.map(Self.common) + [.custom]

        var label: String {
            switch self {
            case .automatic: String(localized: "Automatic (device language)")
            case .common(let tag): DocumentLanguage.localizedName(for: tag)
            case .custom: String(localized: "Other language tag…")
            }
        }
    }

    init(
        initialTag: String,
        onSave: @escaping (String) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.initialTag = initialTag
        self.onSave = onSave
        self.onCancel = onCancel
        let normalized = DocumentLanguage.normalizedTag(initialTag)
        if normalized.isEmpty {
            _selection = State(initialValue: .automatic)
            _customTag = State(initialValue: "")
        } else if DocumentLanguage.commonTags.contains(normalized) {
            _selection = State(initialValue: .common(normalized))
            _customTag = State(initialValue: "")
        } else {
            _selection = State(initialValue: .custom)
            _customTag = State(initialValue: normalized)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NativeMenuPicker(
                        title: "Document language",
                        selection: $selection,
                        options: Selection.options,
                        optionLabel: \.label
                    )

                    if selection == .custom {
                        LabeledContent("Language tag") {
                            TextField("", text: $customTag)
                                .ghostField()
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($customFieldFocused)
                        }
                    }
                } footer: {
                    Text("This setting describes the document, not the app interface. It is added to exports that support language metadata. Enter a BCP 47 tag, such as es-MX, for a language or regional form not listed.")
                        .foregroundStyle(Color.ghostMuted)
                }
                .ghostControlRows()

                Section {
                    Button(action: save) {
                        Text("Save").ghostActionLabel(primary: true, surface: .panelBackground)
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets())
                    .disabled(selection == .custom && normalizedCustomTag.isEmpty)
                    Button("Cancel", role: .cancel, action: onCancel)
                }
                .ghostControlRows()
            }
            .ghostControlList()
            .labeledContentStyle(ReflowingLabeledContentStyle())
            .navigationTitle("Document language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Dismiss") { customFieldFocused = false }
                        .accessibilityLabel("Dismiss keyboard")
                }
            }
        }
    }

    private var normalizedCustomTag: String {
        DocumentLanguage.normalizedTag(customTag)
    }

    private func save() {
        switch selection {
        case .automatic:
            onSave(DocumentLanguage.automatic)
        case .common(let tag):
            onSave(tag)
        case .custom:
            onSave(normalizedCustomTag)
        }
    }
}

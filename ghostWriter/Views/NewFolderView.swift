//
//  NewFolderView.swift
//  ghostWriter
//
//  Names a new folder.
//

import SwiftUI

struct NewFolderView: View {
    let onCreate: (String, NewDocumentCreationMode?) -> Void
    @State private var creationMode: NewDocumentCreationMode?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var name = ""
    @State private var showingNameRequired = false
    @FocusState private var nameFieldFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent(fieldLabel) {
                        TextField("", text: $name)
                            .ghostField()
                            .focused($nameFieldFocused)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                    }
                    .labeledContentStyle(ReflowingLabeledContentStyle())

                    FolderCreationPicker(selection: $creationMode)
                } header: {
                    Text("New Folder")
                        .font(.title.bold())
                        .foregroundStyle(Color.ghostAccent)
                        .accessibilityAddTraits(.isHeader)
                        .textCase(nil)
                }
                .ghostControlRows()

                buttonLayout {
                    Button { dismiss() } label: {
                        Text("Cancel").ghostActionLabel(surface: .panelBackground)
                    }
                    Button {
                        guard !trimmedName.isEmpty else {
                            showingNameRequired = true
                            return
                        }
                        onCreate(name, creationMode)
                        dismiss()
                    } label: {
                        Text("Create").ghostActionLabel(primary: true, surface: .panelBackground)
                    }
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets())
                .ghostRows()
            }
            .ghostControlList()
            .alert("Folder Name Required", isPresented: $showingNameRequired) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Enter a name for the new folder.")
            }
            .onAppear { nameFieldFocused = true }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Dismiss") { nameFieldFocused = false }
                        .accessibilityLabel("Dismiss keyboard")
                }
            }
        }
    }

    private let fieldLabel = String(localized: "Folder Name")

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// `AnyLayout` rather than an if/else so the buttons keep their identity
    /// across the switch and do not lose focus as the text size changes.
    @ViewBuilder
    private func buttonLayout(
        @ViewBuilder _ content: () -> some View
    ) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(spacing: 0))

        layout {
            content()
        }
    }
}

struct FolderCreationPicker: View {
    @Binding var selection: NewDocumentCreationMode?

    var body: some View {
        NativeMenuPicker(
            title: "New documents",
            selection: $selection,
            options: [nil, .askForTitle, .useTodaysDate],
            optionLabel: { mode in
                switch mode {
                case nil: return String(localized: "Use app setting")
                case .askForTitle: return String(localized: "Ask for a name")
                case .useTodaysDate: return String(localized: "Use today’s date")
                }
            }
        )
    }
}

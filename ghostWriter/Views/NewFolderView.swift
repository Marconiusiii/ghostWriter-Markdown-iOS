//
//  NewFolderView.swift
//  ghostWriter
//
//  Names a new folder.
//
//  Not a Form, so the field is labelled by a Text above it rather than by
//  LabeledContent. A placeholder is not a label: it vanishes as soon as there
//  is a value, leaving a field no one can identify afterwards.
//
//  The visible label is hidden from VoiceOver and its text given to the field
//  as the field's own name. Combining the two into one element would risk
//  VoiceOver losing the ability to activate and edit the field, and leaving
//  the label visible to VoiceOver would put a dead stop in front of it. This
//  way there is one element, it is editable, and it is named.
//

import SwiftUI

struct NewFolderView: View {
    let onCreate: (String, NewDocumentCreationMode?) -> Void
    @State private var creationMode: NewDocumentCreationMode?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var name = ""
    @FocusState private var nameFieldFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("New Folder")
                        .font(.title.bold())
                        .foregroundStyle(Color.ghostAccent)
                        .accessibilityAddTraits(.isHeader)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(fieldLabel)
                            .font(.subheadline)
                            .accessibilityHidden(true)

                        TextField("", text: $name)
                            .ghostField()
                            .focused($nameFieldFocused)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .accessibilityLabel(fieldLabel)
                    }

                    FolderCreationPicker(selection: $creationMode)

                    // A row of buttons at an accessibility text size runs out of width
                    // and truncates, so the two stack instead.
                    buttonLayout {
                        Button("Cancel") { dismiss() }
                            .ghostSecondaryButtonStyle()

                        Button("Create") {
                            onCreate(name, creationMode)
                            dismiss()
                        }
                        .ghostProminentButtonStyle()
                        .disabled(trimmedName.isEmpty)
                    }

                    Spacer(minLength: 0)
                }
                .ghostColumn(maxWidth: 560)
                .padding(20)
            }
            .ghostScreen()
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

    /// One string for both the visible label and the field's accessible name,
    /// so the two can never drift apart.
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
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))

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

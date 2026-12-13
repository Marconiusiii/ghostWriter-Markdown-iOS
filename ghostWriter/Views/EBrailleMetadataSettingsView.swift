//
//  EBrailleMetadataSettingsView.swift
//  ghostWriter
//
//  Saved values used to fill in each new eBraille export.
//

import SwiftUI

struct EBrailleMetadataSettingsView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case creator
        case transcriber
        case copyrightDate
        case source
        case publisher
        case rights
        case subject
        case description
        case educationLevel
    }

    private var fieldAlignment: TextAlignment {
        dynamicTypeSize.isAccessibilitySize ? .leading : .trailing
    }

    private var copyrightNote: String {
        let entered = settings.eBrailleCopyrightDate.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        guard !entered.isEmpty else {
            return String(localized: "Enter a year, a year and month, or a full date.")
        }
        guard let normalized = EBrailleMetadata.normalizedCopyrightDate(entered) else {
            return String(localized: "Enter a year, a year and month, or a full date.")
        }
        guard normalized != entered else {
            return String(localized: "Used as the copyright date in new exports.")
        }
        return String(localized: "New exports will use \(normalized).")
    }

    var body: some View {
        @Bindable var settings = settings

        Form {
            Section {
                NativeMenuPicker(title: "Preferred braille code", selection: $settings.eBrailleGrade,
                                 options: BrailleGrade.allCases, optionLabel: \.displayName)
            }
            .ghostControlRows()

            Section {
                LabeledContent("Author") {
                    TextField("", text: $settings.eBrailleCreator)
                        .ghostField()
                        .focused($focusedField, equals: .creator)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(fieldAlignment)
                }

                LabeledContent("Produced by") {
                    TextField("", text: $settings.eBrailleTranscriber)
                        .ghostField()
                        .focused($focusedField, equals: .transcriber)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(fieldAlignment)
                }

                LabeledContent("Copyright date") {
                    TextField("", text: $settings.eBrailleCopyrightDate)
                        .ghostField()
                        .focused($focusedField, equals: .copyrightDate)
                        .keyboardType(.numbersAndPunctuation)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(fieldAlignment)
                }

                Text(copyrightNote)
                    .font(.footnote)
                    .foregroundStyle(Color.ghostMuted)

                Toggle(
                    "Complete document",
                    isOn: $settings.eBrailleIsCompleteDocument
                )
                .ghostFilledControlTint()
            }
            .ghostControlRows()

            Section {
                LabeledContent("Source work") {
                    TextField("", text: $settings.eBrailleSource)
                        .ghostField()
                        .focused($focusedField, equals: .source)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(fieldAlignment)
                }

                LabeledContent("Publisher") {
                    TextField("", text: $settings.eBraillePublisher)
                        .ghostField()
                        .focused($focusedField, equals: .publisher)
                        .textInputAutocapitalization(.words)
                        .multilineTextAlignment(fieldAlignment)
                }

                LabeledContent("Rights") {
                    TextField("", text: $settings.eBrailleRights)
                        .ghostField()
                        .focused($focusedField, equals: .rights)
                        .multilineTextAlignment(fieldAlignment)
                }

                LabeledContent("Subject") {
                    TextField("", text: $settings.eBrailleSubject)
                        .ghostField()
                        .focused($focusedField, equals: .subject)
                        .multilineTextAlignment(fieldAlignment)
                }

                LabeledContent("Description") {
                    TextField(
                        "",
                        text: $settings.eBrailleDescription,
                        axis: .vertical
                    )
                    .ghostField()
                    .focused($focusedField, equals: .description)
                    .lineLimit(1...4)
                    .multilineTextAlignment(fieldAlignment)
                }

                LabeledContent("Education level") {
                    TextField("", text: $settings.eBrailleEducationLevel)
                        .ghostField()
                        .focused($focusedField, equals: .educationLevel)
                        .multilineTextAlignment(fieldAlignment)
                }
            }
            .ghostControlRows()
        }
        .ghostControlList()
        .labeledContentStyle(ReflowingLabeledContentStyle())
        .navigationTitle("eBraille metadata")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Dismiss") { focusedField = nil }
                    .accessibilityLabel("Dismiss keyboard")
            }
        }
    }
}

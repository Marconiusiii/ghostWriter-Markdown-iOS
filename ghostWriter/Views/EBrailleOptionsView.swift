//
//  EBrailleOptionsView.swift
//  ghostWriter
//
//  Collects the facts eBraille requires before an export can be produced.
//
//  Every other share format is derivable from the document alone. eBraille is
//  not: the standard makes a creator, a producer, a copyright date, a braille
//  grade, and a completeness declaration mandatory, and none of those can be
//  inferred from markdown. Rather than guess and produce a file that
//  misdescribes itself, this asks.
//
//  The standard also marks six properties RECOMMENDED — the source work, the
//  publisher, the rights, the subject, a description, and the education level.
//  Those sit in their own section below the required ones, so the short path
//  stays short for someone exporting a document they wrote themselves, while a
//  producer working from a published book has somewhere to record the source
//  work and the terms under which the braille edition is being shared.
//
//  Author and producer are deliberately two fields. eBraille reserves
//  `dc:creator` for the author of the original work and `a11y:producer` for
//  whoever produced the braille; collapsing them into one "Author" box meant
//  every braille edition of someone else's book named the wrong person.
//
//  Settings supplies initial values. Changes made here apply only to this
//  export, so a one-time edit does not replace the saved defaults.
//
//  The actions sit at the end of the form rather than in the toolbar, so they
//  come last in reading order — after the choices they act on, which is where
//  someone moving through the screen in sequence expects to meet them.
//
//  Every control here is labelled with LabeledContent. A placeholder is not a
//  label: it vanishes the moment there is a value, leaving a field no one can
//  identify afterwards. LabeledContent renders the label visibly, keeps it out
//  of the VoiceOver focus order as a stop of its own, and still folds it into
//  what the control announces — so the label is heard once, with the control,
//  rather than sitting in front of it as dead text to swipe past.
//
//  The wrapped controls carry no label of their own. Naming a control that is
//  already inside a LabeledContent names the row twice, and VoiceOver reads
//  both — `labelsHidden()` does not prevent this, because it only hides a
//  label on screen while leaving it as the control's accessibility name. The
//  label belongs to the LabeledContent and nowhere else.
//

import SwiftUI

struct EBrailleOptionsView: View {
    let documentTitle: String
    let documentLanguage: String
    let onCancel: () -> Void
    let onExport: (EBrailleMetadata) -> Void

    @State private var grade: BrailleGrade
    @State private var creator: String
    @State private var transcriber: String
    @State private var copyrightYear: String
    @State private var isCompleteTranscription: Bool
    @State private var source: String
    @State private var publisher: String
    @State private var rights: String
    @State private var subject: String
    @State private var descriptionText: String
    @State private var educationLevel: String
    @FocusState private var focusedField: Field?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Text in a field lines up with the row it sits in: trailing beside its
    /// label, leading when stacked beneath it.
    private var fieldAlignment: TextAlignment {
        dynamicTypeSize.isAccessibilitySize ? .leading : .trailing
    }

    private enum Field {
        case creator
        case transcriber
        case copyrightYear
        case source
        case publisher
        case rights
        case subject
        case descriptionText
        case educationLevel
    }

    init(
        settings: AppSettings,
        documentTitle: String,
        documentLanguage: String,
        onCancel: @escaping () -> Void,
        onExport: @escaping (EBrailleMetadata) -> Void
    ) {
        self.documentTitle = documentTitle
        self.documentLanguage = documentLanguage
        self.onCancel = onCancel
        self.onExport = onExport
        let defaults = settings.eBrailleMetadataDefaults
        _grade = State(initialValue: BrailleGrade.suggested(
            for: documentLanguage,
            englishDefault: defaults.grade
        ))
        _creator = State(initialValue: defaults.creator)
        _transcriber = State(initialValue: defaults.transcriber)
        _copyrightYear = State(initialValue: defaults.copyrightYear)
        _isCompleteTranscription = State(
            initialValue: defaults.isCompleteTranscription
        )
        _source = State(initialValue: defaults.source)
        _publisher = State(initialValue: defaults.publisher)
        _rights = State(initialValue: defaults.rights)
        _subject = State(initialValue: defaults.subject)
        _descriptionText = State(initialValue: defaults.descriptionText)
        _educationLevel = State(initialValue: defaults.educationLevel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Title", value: documentTitle)
                    NativeMenuPicker(title: "Braille code", selection: $grade,
                                     options: BrailleGrade.allCases, optionLabel: \.displayName)

                    LabeledContent("Author") {
                        TextField("", text: $creator)
                            .ghostField()
                            .focused($focusedField, equals: .creator)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .multilineTextAlignment(fieldAlignment)
                    }
                    if metadata.effectiveCreator.isEmpty {
                        Text("Enter the author or enter Unknown when the author is not known.")
                    }

                    LabeledContent("Produced by") {
                        TextField("", text: $transcriber)
                            .ghostField()
                            .focused($focusedField, equals: .transcriber)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .multilineTextAlignment(fieldAlignment)
                    }
                    if metadata.effectiveProducers.isEmpty {
                        Text("Enter the person or organization producing this braille edition.")
                    }

                    LabeledContent("Copyright date") {
                        TextField("", text: $copyrightYear)
                            .ghostField()
                            .focused($focusedField, equals: .copyrightYear)
                            .keyboardType(.numbersAndPunctuation)
                            .autocorrectionDisabled()
                            .multilineTextAlignment(fieldAlignment)
                    }
                    if metadata.effectiveCopyrightYear == nil {
                        Text("Enter a copyright date as a year, year and month, or full date.")
                    }

                    LabeledContent("Complete document") {
                        Toggle(isOn: $isCompleteTranscription) {
                            EmptyView()
                        }
                        .ghostFilledControlTint()
                    }
                }
                .ghostControlRows()

                Section {
                    DisclosureGroup("Additional publication metadata") {
                        LabeledContent("Source work") {
                            TextField("", text: $source)
                                .ghostField()
                                .focused($focusedField, equals: .source)
                                .autocorrectionDisabled()
                                .multilineTextAlignment(fieldAlignment)
                        }

                        LabeledContent("Publisher") {
                            TextField("", text: $publisher)
                                .ghostField()
                                .focused($focusedField, equals: .publisher)
                                .textInputAutocapitalization(.words)
                                .multilineTextAlignment(fieldAlignment)
                        }

                        LabeledContent("Rights") {
                            TextField("", text: $rights)
                                .ghostField()
                                .focused($focusedField, equals: .rights)
                                .multilineTextAlignment(fieldAlignment)
                        }

                        LabeledContent("Subject") {
                            TextField("", text: $subject)
                                .ghostField()
                                .focused($focusedField, equals: .subject)
                                .multilineTextAlignment(fieldAlignment)
                        }

                        LabeledContent("Description") {
                            TextField("", text: $descriptionText, axis: .vertical)
                                .ghostField()
                                .focused($focusedField, equals: .descriptionText)
                                .lineLimit(1...4)
                                .multilineTextAlignment(fieldAlignment)
                        }

                        LabeledContent("Education level") {
                            TextField("", text: $educationLevel)
                                .ghostField()
                                .focused($focusedField, equals: .educationLevel)
                                .multilineTextAlignment(fieldAlignment)
                        }
                    }
                }
                .ghostControlRows()

                Section {
                    Button(action: export) {
                        Text("Export and share…").ghostActionLabel(primary: true, surface: .panelBackground)
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets())
                    .disabled(metadata.validationMessage != nil)
                    Button("Cancel", role: .cancel, action: onCancel)
                }
                .ghostControlRows()
            }
            .ghostControlList()
            .labeledContentStyle(ReflowingLabeledContentStyle())
            .navigationTitle("eBraille export")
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

    private func export() {
        focusedField = nil
        onExport(metadata)
    }

    private var metadata: EBrailleMetadata {
        EBrailleMetadata(
            creator: creator,
            transcriber: transcriber,
            grade: grade,
            copyrightYear: copyrightYear,
            isCompleteTranscription: isCompleteTranscription,
            source: source,
            publisher: publisher,
            rights: rights,
            subject: subject,
            descriptionText: descriptionText,
            educationLevel: educationLevel
        )
    }
}

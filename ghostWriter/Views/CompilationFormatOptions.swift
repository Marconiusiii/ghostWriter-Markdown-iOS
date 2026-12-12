import SwiftUI

nonisolated enum CompilationTextField: Hashable {
    case outputName, author, producer, copyright, source, publisher, rights, subject, description, education
}

struct CompilationFormatOptions: View {
    @Binding var options: CompilationExportSettings
    var focusedField: FocusState<CompilationTextField?>.Binding

    var body: some View {
        if options.format.supportsPageBreaks || options.format.supportsHeadingOptions {
            Section {
                if options.format.supportsPageBreaks {
                    Toggle("Start each document on a new page", isOn: $options.startsOnNewPages)
                }
                if options.format.supportsHeadingOptions {
                    Toggle("Preserve individual document heading structure", isOn: $options.preservesHeadings)
                    if !options.preservesHeadings {
                        Text("The first document’s title is the only Heading 1. All other headings move down one level.")
                        Text(WordCompilation.headingWarning)
                    }
                }
            }
        }
        if options.format == .html || options.format == .pdf {
            Section {
                if options.format == .html { HTMLExportOptions(output: $options.htmlOutput, style: $options.htmlStyle) }
                Toggle("Table of Contents", isOn: $options.includesTableOfContents)
            }
        }
        switch options.format {
        case .word: EmptyView()
        case .powerPoint:
            Section("Presentation options") {
                NativeMenuPicker(
                    title: "Presentation theme",
                    selection: $options.powerPointTheme,
                    options: PowerPointTheme.allCases,
                    optionLabel: \.label
                )
                NativeMenuPicker(
                    title: "Font family",
                    selection: $options.powerPointFont,
                    options: PowerPointFont.allCases,
                    optionLabel: \.rawValue
                )
                Text("Each document starts a new slide. Heading 2 starts additional slides within that document, following the standard PowerPoint export rules.")
            }
        case .eBraille:
            Section("Braille options") {
                NativeMenuPicker(title: "Braille code", selection: $options.eBraille.grade,
                                 options: BrailleGrade.allCases, optionLabel: \.displayName)
                Text("The selected braille code applies to the whole compilation.")
                field("Author", text: $options.eBraille.creator, id: .author)
                field("Produced by", text: $options.eBraille.transcriber, id: .producer)
                field("Copyright date", text: $options.eBraille.copyrightYear, id: .copyright)
                Text("Use YYYY, YYYY-MM, or YYYY-MM-DD for the copyright date.")
                Toggle("Complete transcription", isOn: $options.eBraille.isCompleteTranscription)
                DisclosureGroup("Additional publication metadata") {
                    field("Source", text: $options.eBraille.source, id: .source)
                    field("Publisher", text: $options.eBraille.publisher, id: .publisher)
                    field("Rights", text: $options.eBraille.rights, id: .rights)
                    field("Subject", text: $options.eBraille.subject, id: .subject)
                    field("Description", text: $options.eBraille.descriptionText, id: .description)
                    field("Education level", text: $options.eBraille.educationLevel, id: .education)
                }
                if let message = options.eBraille.validationMessage { Text(message) }
            }
        case .brf:
            Section("Braille options") {
                NativeMenuPicker(title: "Braille code", selection: $options.brfGrade,
                                 options: BrailleGrade.allCases, optionLabel: \.displayName)
                Text("The selected braille code applies to the whole compilation.")
                VStack(alignment: .leading, spacing: 6) {
                    Text("Use").accessibilityHidden(true)
                    Picker("Use", selection: $options.brfPurpose) {
                        Text("Braille display").tag(BRFWriter.OutputPurpose.brailleDisplay)
                        Text("Embossed Output").tag(BRFWriter.OutputPurpose.embossedPages)
                    }
                    .pickerStyle(.wheel)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Use")
                }
                if options.brfPurpose == .embossedPages {
                    Toggle("Include braille page numbers", isOn: $options.brfPageNumbers)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Layout").accessibilityHidden(true)
                    Picker("Layout", selection: $options.brfCustomLayout) {
                        Text("Common page, 40 cells by 25 lines").tag(false)
                        Text("Custom braille page").tag(true)
                    }
                    .pickerStyle(.wheel)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel("Layout")
                }
                if options.brfCustomLayout {
                    NativeMenuPicker(title: "Cells per line", selection: $options.brfCells,
                                     options: [20, 24, 27, 30, 32, 34, 38, 40, 42], optionLabel: { String($0) })
                    NativeMenuPicker(title: "Lines per page", selection: $options.brfLines,
                                     options: [6, 8, 10, 20, 24, 25, 26, 28, 30], optionLabel: { String($0) })
                }
                Text("Match the page dimensions to your display or embossing setup. Set paper and margins in your embossing software.")
            }
        case .markdown:
            Section {
                Text("Local images and linked files are included in a ZIP with the Markdown document. Extract the ZIP before opening the Markdown file.")
            }
        default: EmptyView()
        }
    }

    private func field(_ label: String, text: Binding<String>, id: CompilationTextField) -> some View {
        LabeledContent(label) {
            TextField("", text: text)
                .focused(focusedField, equals: id)
                .autocorrectionDisabled()
        }
    }
}

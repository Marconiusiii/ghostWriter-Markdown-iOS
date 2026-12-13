//
//  InsertActionsView.swift
//  ghostWriter
//
//  A persistent parent for Markdown insertion categories. Each category opens
//  its own compact sheet, so cancelling a choice returns to this list.
//

import SwiftUI

struct InsertActionsView: View {
    let initialLinkText: String
    let documentURL: URL
    let onInsert: (MarkdownInsertionCommand) -> Void

    @Environment(\.dismiss) private var dismiss
    @AccessibilityFocusState(for: .voiceOver) private var focusedCategory: InsertCategory?
    @State private var categoryOrigin: InsertCategory?
    @State private var presentedCategory: InsertCategory?
    @State private var pendingCommand: MarkdownInsertionCommand?

    var body: some View {
        NavigationStack {
            List {
                categoryButton("Headings…", category: .headings)
                categoryButton("Footnote…", category: .footnote)
                categoryButton("Link…", category: .link)
                categoryButton("Image from Files…", category: .fileImage)
                categoryButton("Image from Photo Library…", category: .photoImage)
                categoryButton("Image from Web…", category: .webImage)
                categoryButton("Tactile Graphic…", category: .tactileGraphic)
                categoryButton("Emphasis…", category: .emphasis)
                categoryButton("Code…", category: .code)
                categoryButton("Lists…", category: .lists)
                categoryButton("Table…", category: .table)
                categoryButton("Blocks…", category: .blocks)
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle("Insert Actions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                .ghostToolbarItem()
            }
        }
        .sheet(item: $presentedCategory, onDismiss: finishCategoryPresentation) { category in
            categoryView(category)
                .presentationDragIndicator(.hidden)
        }
    }

    private func categoryButton(
        _ title: LocalizedStringKey,
        category: InsertCategory
    ) -> some View {
        Button(title) {
            pendingCommand = nil
            categoryOrigin = category
            presentedCategory = category
        }
        .accessibilityFocused($focusedCategory, equals: category)
        .ghostRows()
    }

    @ViewBuilder
    private func categoryView(_ category: InsertCategory) -> some View {
        switch category {
        case .headings:
            InsertChoiceView(
                title: "Headings",
                choices: (1...6).map {
                    InsertChoice(
                        title: String(localized: "Heading \($0)"),
                        command: .heading(level: $0)
                    )
                },
                onChoose: choose
            )
        case .footnote:
            FootnoteInsertionSheet(onInsert: { choose(.footnote($0)) })
        case .link:
            MarkdownInsertionView(kind: .link, initialText: initialLinkText) {
                choose(.link(label: $0, address: $1))
            }
        case .fileImage:
            ImageAttachmentInsertionView(
                source: .files,
                documentURL: documentURL
            ) {
                choose(.image(alternativeText: $0, address: $1))
            }
        case .photoImage:
            ImageAttachmentInsertionView(
                source: .photoLibrary,
                documentURL: documentURL
            ) {
                choose(.image(alternativeText: $0, address: $1))
            }
        case .webImage:
            MarkdownInsertionView(kind: .image, initialText: "") {
                choose(.image(alternativeText: $0, address: $1))
            }
        case .tactileGraphic:
            TactileGraphicInsertionView(documentURL: documentURL) {
                choose(.tactileGraphic(description: $0, address: $1))
            }
        case .emphasis:
            InsertChoiceView(
                title: "Emphasis",
                choices: [
                    InsertChoice(title: "Bold", command: .bold),
                    InsertChoice(title: "Italic", command: .italic),
                    InsertChoice(title: "Strikethrough", command: .strikethrough)
                ],
                onChoose: choose
            )
        case .code:
            InsertChoiceView(
                title: "Code",
                choices: [
                    InsertChoice(title: "Inline Code", command: .inlineCode),
                    InsertChoice(title: "Code Block", command: .codeBlock)
                ],
                onChoose: choose
            )
        case .lists:
            InsertChoiceView(
                title: "Lists",
                choices: [
                    InsertChoice(title: "Bulleted List", command: .bulletedList),
                    InsertChoice(title: "Numbered List", command: .numberedList),
                    InsertChoice(title: "Task List", command: .taskList)
                ],
                onChoose: choose
            )
        case .table:
            TableInsertionView {
                choose(.table(columns: $0, rows: $1))
            }
        case .blocks:
            InsertChoiceView(
                title: "Blocks",
                choices: [
                    InsertChoice(title: "Block Quote", command: .blockQuote),
                    InsertChoice(title: "Horizontal Rule", command: .horizontalRule)
                ],
                onChoose: choose
            )
        }
    }

    private func choose(_ command: MarkdownInsertionCommand) {
        pendingCommand = command
    }

    private func finishCategoryPresentation() {
        defer { categoryOrigin = nil }
        if let command = pendingCommand {
            pendingCommand = nil
            onInsert(command)
            dismiss()
        } else if let categoryOrigin {
            focusedCategory = categoryOrigin
        }
    }
}

private enum InsertCategory: String, Identifiable, Hashable {
    case headings
    case footnote
    case link
    case fileImage
    case photoImage
    case webImage
    case tactileGraphic
    case emphasis
    case code
    case lists
    case table
    case blocks

    var id: String { rawValue }
}

private struct InsertChoice: Identifiable {
    let title: String
    let command: MarkdownInsertionCommand

    var id: String { title }
}

private struct InsertChoiceView: View {
    let title: String
    let choices: [InsertChoice]
    let onChoose: (MarkdownInsertionCommand) -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(choices) { choice in
                Button(String(localized: String.LocalizationValue(choice.title))) {
                    onChoose(choice.command)
                    dismiss()
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle(String(localized: String.LocalizationValue(title)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                .ghostToolbarItem()
            }
        }
    }
}

private struct FootnoteInsertionSheet: View {
    let onInsert: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""

    var body: some View {
        NavigationStack {
            Form {
                VStack(alignment: .leading) {
                    Text("Footnote text").accessibilityHidden(true)
                    TextField("Footnote text", text: $text, axis: .vertical)
                        .ghostField()
                        .lineLimit(2...10)
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle("Footnote")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                .ghostToolbarItem()
                ToolbarItem(placement: .confirmationAction) {
                    Button("Insert") { onInsert(text); dismiss() }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .ghostToolbarItem()
            }
        }
    }
}

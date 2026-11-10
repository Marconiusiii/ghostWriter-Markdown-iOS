//
//  MarkdownInsertionTests.swift
//  ghostWriterTests
//

import Foundation
import Testing
@testable import ghostWriter

struct MarkdownInsertionTests {

    @Test func linkReplacesTheCurrentSelectionAndMovesTheCaret() {
        let result = MarkdownInsertion.link(
            in: "Read this today",
            selection: TextSelection(location: 5, length: 4),
            label: "this",
            address: "https://example.com"
        )

        #expect(result.text == "Read [this](https://example.com) today")
        #expect(result.selection.location == 32)
        #expect(result.selection.length == 0)
    }

    @Test func selectedTextUsesHumanCharacterOffsets() {
        let selected = MarkdownInsertion.selectedText(
            in: "A👻BC",
            selection: TextSelection(location: 1, length: 2)
        )

        #expect(selected == "👻B")
    }

    @Test func imageCanUseEmptyAlternativeTextForDecoration() {
        let result = MarkdownInsertion.image(
            in: "Before  after",
            selection: TextSelection(location: 7, length: 0),
            alternativeText: "",
            address: "https://example.com/image.jpg"
        )

        #expect(result.text == "Before ![](https://example.com/image.jpg) after")
    }

    @Test func attachedOrdinaryImageUsesItsManagedRelativeReference() {
        let result = MarkdownInsertion.image(
            in: "",
            selection: TextSelection(location: 0, length: 0),
            alternativeText: "An owl perched on a branch",
            address: ".ghostwriter-assets-123/owl.jpg"
        )

        #expect(
            result.text == "![An owl perched on a branch](.ghostwriter-assets-123/owl.jpg)"
        )
        #expect(!result.text.contains("\"tactile\""))
    }

    @Test func tactileGraphicUsesTheDocumentedMarkdownTitle() {
        let result = MarkdownInsertion.tactileGraphic(
            in: "",
            selection: TextSelection(location: 0, length: 0),
            description: "Raised map of the route",
            address: ".ghostwriter-assets-123/map.svg"
        )

        #expect(
            result.text == "![Raised map of the route](.ghostwriter-assets-123/map.svg \"tactile\")"
        )
    }

    @Test func addressesAreTrimmedAndUnsafeDelimitersAreEncoded() {
        let result = MarkdownInsertion.link(
            in: "",
            selection: TextSelection(location: 0, length: 0),
            label: "Example",
            address: " https://example.com/a file(1) "
        )

        #expect(result.text == "[Example](https://example.com/a%20file%281%29)")
    }

    @Test func outOfRangeSelectionsAreSafelyClamped() {
        let result = MarkdownInsertion.link(
            in: "Draft",
            selection: TextSelection(location: 99, length: 10),
            label: "Source",
            address: "https://example.com"
        )

        #expect(result.text == "Draft[Source](https://example.com)")
    }

    @Test func inlineFormattingWrapsSelectionOrPlacesCaretBetweenMarkers() {
        let selected = MarkdownInsertion.bold(
            in: "Make this strong",
            selection: TextSelection(location: 5, length: 4)
        )
        let empty = MarkdownInsertion.italic(
            in: "Write ",
            selection: TextSelection(location: 6, length: 0)
        )
        let code = MarkdownInsertion.inlineCode(
            in: "Use value",
            selection: TextSelection(location: 4, length: 5)
        )

        #expect(selected.text == "Make **this** strong")
        #expect(selected.selection.location == 13)
        #expect(empty.text == "Write **")
        #expect(empty.selection.location == 7)
        #expect(code.text == "Use `value`")
    }

    @Test func headingReplacesAnExistingHeadingMarker() {
        let result = MarkdownInsertion.heading(
            level: 3,
            in: "Before\n# Title\nAfter",
            selection: TextSelection(location: 10, length: 0)
        )

        #expect(result.text == "Before\n### Title\nAfter")
        #expect(result.selection.location == 16)
    }

    @Test func lineActionsTransformEverySelectedLine() {
        let text = "One\nTwo\nThree"
        let quote = MarkdownInsertion.blockQuote(
            in: text,
            selection: TextSelection(location: 0, length: 7)
        )
        let numbered = MarkdownInsertion.numberedList(
            in: text,
            selection: TextSelection(location: 0, length: 7)
        )
        let tasks = MarkdownInsertion.taskList(
            in: "- One\n2. Two",
            selection: TextSelection(location: 0, length: 12)
        )

        #expect(quote.text == "> One\n> Two\nThree")
        #expect(numbered.text == "1. One\n2. Two\nThree")
        #expect(tasks.text == "- [ ] One\n- [ ] Two")
    }

    @Test func codeBlockPlacesCaretInsideAnEmptyFence() {
        let empty = MarkdownInsertion.codeBlock(
            in: "",
            selection: TextSelection(location: 0, length: 0)
        )
        let selected = MarkdownInsertion.codeBlock(
            in: "swift",
            selection: TextSelection(location: 0, length: 5)
        )

        #expect(empty.text == "```\n\n```")
        #expect(empty.selection.location == 4)
        #expect(selected.text == "```\nswift\n```")
        #expect(selected.selection.location == 13)
    }

    @Test func horizontalRulePreservesSurroundingParagraphBoundaries() {
        let result = MarkdownInsertion.horizontalRule(
            in: "BeforeAfter",
            selection: TextSelection(location: 6, length: 0)
        )

        #expect(result.text == "Before\n\n---\n\nAfter")
    }

    @Test func tableCreatesHeadersAndTheRequestedNumberOfRows() {
        let result = MarkdownInsertion.table(
            columns: 2,
            rows: 3,
            in: "",
            selection: TextSelection(location: 0, length: 0)
        )

        #expect(
            result.text == """
            | Column 1 | Column 2 |
            | --- | --- |
            |  |  |
            |  |  |
            """
        )
        #expect(result.selection == TextSelection(location: 40, length: 0))
    }

    @Test func tableKeepsParagraphsSeparateAndSelectsTheFirstEmptyCell() {
        let result = MarkdownInsertion.table(
            columns: 1,
            rows: 2,
            in: "BeforeAfter",
            selection: TextSelection(location: 6, length: 0)
        )

        #expect(
            result.text == """
            Before

            | Column 1 |
            | --- |
            |  |

            After
            """
        )
        #expect(result.selection == TextSelection(location: 31, length: 0))
    }

    @Test func tableDimensionsAreClampedToSupportedValues() {
        let result = MarkdownInsertion.table(
            columns: 0,
            rows: 1,
            in: "",
            selection: TextSelection(location: 0, length: 0)
        )

        #expect(
            result.text == """
            | Column 1 |
            | --- |
            |  |
            """
        )
    }

    @Test func commandsApplyTheChosenPrimitive() {
        let heading = MarkdownInsertion.apply(
            .heading(level: 2),
            in: "Title",
            selection: TextSelection(location: 0, length: 0)
        )
        let strike = MarkdownInsertion.apply(
            .strikethrough,
            in: "Remove this",
            selection: TextSelection(location: 7, length: 4)
        )
        let link = MarkdownInsertion.apply(
            .link(label: "Home", address: "https://example.com"),
            in: "",
            selection: TextSelection(location: 0, length: 0)
        )

        #expect(heading.text == "## Title")
        #expect(strike.text == "Remove ~~this~~")
        #expect(link.text == "[Home](https://example.com)")
    }

    @Test func commandsProvideConciseConfirmations() {
        #expect(MarkdownInsertionCommand.heading(level: 2).confirmation == "Heading level 2 applied.")
        #expect(MarkdownInsertionCommand.bold.confirmation == "Bold applied.")
        #expect(MarkdownInsertionCommand.italic.confirmation == "Italics applied.")
        #expect(MarkdownInsertionCommand.link(label: "Home", address: "/").confirmation == "Link created.")
        #expect(MarkdownInsertionCommand.image(alternativeText: "", address: "/image").confirmation == "Image created.")
        #expect(MarkdownInsertionCommand.table(columns: 3, rows: 4).confirmation == "Table created, 3 columns and 4 rows.")
    }
}

extension MarkdownInsertionTests {
    @Test func footnotePreservesSelectionAndSkipsUsedLabel() {
        let result = MarkdownInsertion.apply(.footnote("First\nNext"), in: "👻B after [^1]", selection: TextSelection(location: 1, length: 1))
        #expect(result.text == "👻B[^2] after [^1]\n\n## Footnotes\n\n[^2]: First\n    Next")
        #expect(result.selection.location == 6)
    }

    @Test func notesLinkEachOccurrenceAndKeepLiteralCode() {
        let source = "First[^b], second[^a], again[^b]. ``[^b]``\n\n[^a]: Alpha\n[^b]: Bravo\n    Continued"
        let html = MarkdownRenderer.html(from: source)
        #expect(html.contains("id=\"footnote-1-ref-2\""))
        #expect(html.contains("href=\"#footnote-1-ref-2\""))
        #expect(html.contains("<h2>Footnotes</h2><ol>"))
        #expect(html.contains("<li id=\"footnote-2\" tabindex=\"-1\">Alpha"))
        #expect(html.contains("Footnote </span>1a</a>"))
        #expect(html.contains("Footnote </span>1b</a>"))
        #expect(html.contains("Return to </span>1b</a>"))
        #expect(html.contains("Footnote </span>2</a>"))
        #expect(html.contains("<code>[^b]</code>"))
        let normalized = CompilationMarkdownWriter.write(MarkdownDocumentParser.parse(source))
        #expect(normalized.contains("[^b]: Bravo Continued"))
    }

    @Test func insertionReusesRenamedHeadingAndUpgradesOlderDefinitions() {
        for heading in ["", "## Sources\n\n"] {
            let source = "A[^old]. B.\n\n" + heading + "[^old]: Original."
            let result = MarkdownInsertion.apply(.footnote("New."), in: source, selection: TextSelection(location: 10, length: 0))
            let title = heading.isEmpty ? "Footnotes" : "Sources"
            #expect(result.text == "A[^old]. B[^1].\n\n## " + title + "\n\n[^old]: Original.\n\n[^1]: New.")
            let html = MarkdownRenderer.html(from: result.text)
            #expect(html.contains("<h2>" + title + "</h2><ol>"))
            #expect(html.components(separatedBy: "<h2>").count == 2)
            let word = MarkdownToWordConverter.document(from: result.text)
            #expect(word.footnotes.count == 2)
            let hasHeading = word.blocks.contains { block in
                if case .paragraph(let p) = block { return p.headingLevel == 2 }
                return false
            }
            #expect(hasHeading == !heading.isEmpty)
        }
    }

    @Test func aHeadingThatCitesANoteIsPreservedAsBodyContent() {
        let source = "# Guide\n\n## Directions[^map]\n\n[^map]: Trail map."
        let word = MarkdownToWordConverter.document(from: source)
        #expect(word.blocks.contains { block in
            guard case .paragraph(let paragraph) = block else { return false }
            return paragraph.headingLevel == 2 && paragraph.runs.contains { $0.footnoteLabel == "map" }
        })
        #expect(MarkdownRenderer.html(from: source).contains("<h2>Footnotes</h2><ol>"))
    }

    @Test func richNotesSurviveMarkdownAndWordRoundTrips() throws {
        let source = """
        See the notice[^meeting].

        ## Footnotes

        [^meeting]: Opening paragraph.

            See the [agenda](https://example.org/agenda).

            - First item
            - Second item

            > Quoted text.
        """
        let normalized = CompilationMarkdownWriter.write(MarkdownDocumentParser.parse(source))
        let word = try MarkdownToWordConverter.convert(title: "Notice", markdown: source)
        let imported = try WordToMarkdownConverter.convert(data: word)
        for markdown in [source, normalized, imported] {
            let html = MarkdownRenderer.html(from: markdown)
            let note = try #require(html.components(separatedBy: "id=\"footnote-1\"").last)
            #expect(note.contains("<ul>"))
            #expect(note.contains("<blockquote>"))
            #expect(note.contains("href=\"https://example.org/agenda\""))
            #expect(note.contains("href=\"#footnote-1-ref-1\""))
        }
    }

    @Test func repeatedNoteLettersContinueAfterZ() {
        let source = Array(repeating: "Text[^map]", count: 27).joined(separator: " ") + "\n\n[^map]: Map."
        let html = MarkdownRenderer.html(from: source)
        #expect(html.contains("Footnote </span>1z</a>"))
        #expect(html.contains("href=\"#footnote-1-ref-27\"><span class=\"note-link-prefix\">Return to </span>1aa</a>"))
        #expect(html.components(separatedBy: "<li id=").count == 2)
    }

    @Test func wordStoresRepeatedReferencesAsOneEditableNote() throws {
        let data = try MarkdownToWordConverter.convert(title: "Notes", markdown: "A[^n] and B[^n].\n\n[^n]: A **detail**.")
        let imported = try WordToMarkdownConverter.convert(data: data)
        #expect(imported.contains("A[^1] and B[^1]."))
        #expect(imported.contains("[^1]:"))
        #expect(imported.contains("**detail**"))
    }

    @Test func compilationsResolveRepeatedLabelsWithinTheirSourceDocument() throws {
        let sources = ["First", "Second"].map { title in
            WordCompilationSource(title: title, markdown: "Text[^n].\n\n[^n]: " + title, language: "en")
        }
        let document = try CompilationDocument.prepare(sources: sources, preservesHeadings: true, assetDirectory: FileManager.default.temporaryDirectory)
        let markdown = CompilationMarkdownWriter.write(document)
        #expect(markdown.contains("[^doc1-n]: First"))
        #expect(markdown.contains("[^doc2-n]: Second"))
        let html = EPUBWriter.compilationHTML(title: "Collection", document: document, sourceDirectory: FileManager.default.temporaryDirectory, language: "en")
        #expect(html.contains("<ol start=\"2\">"))
        for n in 1...2 {
            #expect(html.contains("id=\"footnote-\(n)\" tabindex=\"-1\""))
            #expect(html.contains("href=\"#footnote-\(n)-ref-1\""))
        }
        let parsed = MarkdownDocumentParser.parse(markdown)
        #expect(parsed.footnoteCount == 2)
        let word = try WordCompilation.document(sources: sources, options: WordExportOptions())
        #expect(word.footnotes.count == 2)
        let labels = word.blocks.flatMap { block -> [String] in
            guard case .paragraph(let paragraph) = block else { return [] }
            return paragraph.runs.compactMap(\.footnoteLabel)
        }
        #expect(labels.count == 2)
        #expect(Set(labels) == Set(word.footnotes.keys))
    }
}

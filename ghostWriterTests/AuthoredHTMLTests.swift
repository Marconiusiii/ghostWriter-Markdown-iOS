import Foundation
import Testing
@testable import ghostWriter

struct AuthoredHTMLTests {
    @Test func styleBeforeMarkdownTitleDoesNotCreateAnotherTitle() {
        let source = "<style>\n#fake { color: red; }\n</style>\n\n# Real title\n\nText"
        let html = MarkdownRenderer.html(from: source, title: "Filename")
        #expect(!html.contains("Filename"))
        #expect(html.contains("<h1>Real title</h1>"))
        #expect(OutlineBuilder.build(from: source).map(\.title) == ["Real title"])
        #expect(MarkdownDocumentParser.parse(source).headings().map { $0.content.plainText } == ["Real title"])
    }

    @Test func htmlHeadingHasTitleSemanticsAndSourcePosition() {
        let source = "<style>h1 { color: blue; }</style>\n<h1 id=\"title\">My <em>title</em></h1>\n\n## Next"
        let html = MarkdownRenderer.html(from: source, title: "Filename", includesTableOfContents: true)
        #expect(!html.contains("Filename"))
        #expect(html.contains("id=\"title\""))
        #expect(html.contains("id=\"heading-1\""))
        #expect(html.contains("href=\"#heading-2\""))
        let outline = OutlineBuilder.build(from: source)
        #expect(outline.map(\.title) == ["My title", "Next"])
        #expect(String(source.dropFirst(outline[0].characterOffset)).hasPrefix("<h1"))
    }

    @Test func codeExamplesRemainCode() {
        let source = "```html\n<style>h1 {color:red}</style>\n<h1>Example</h1>\n```\n\n`<mark>literal</mark>`"
        let html = MarkdownRenderer.html(from: source)
        #expect(!html.contains("<style>"))
        #expect(html.contains("&lt;style&gt;"))
        #expect(html.contains("<code>&lt;mark&gt;literal&lt;/mark&gt;</code>"))
        #expect(OutlineBuilder.build(from: source).isEmpty)
    }

    @Test func stylesMoveToHeadAndNoneRetainsAuthoredCSS() {
        let body = MarkdownRenderer.html(from: "<style>p {color:navy}</style>\n\n<p style=\"margin:2em\">Hello</p>")
        for style in HTMLExportStyle.allCases {
            let html = HTMLTemplate.exportDocument(title: "Test", style: style, body: body)
            let head = String(html.components(separatedBy: "</head>")[0])
            let rest = String(html.components(separatedBy: "</head>")[1])
            #expect(head.contains("p {color:navy}"))
            #expect(!rest.contains("<style>"))
            #expect(rest.contains("style=\"margin:2em\""))
            if style == .none { #expect(!html.contains("--page-background")) }
        }
        let fragment = HTMLTemplate.exportDocument(title: "Test", output: .contentOnly, body: body)
        #expect(fragment.contains("p {color:navy}"))
        #expect(!fragment.contains("<html"))
    }

    @Test func detailsPreserveHTMLButExpandSemanticExports() {
        let source = "## Context\n\n<details><summary>Outer</summary><p>First</p><details><summary>Inner</summary><ul><li>Second</li></ul></details></details>"
        let html = MarkdownRenderer.html(from: source)
        #expect(html.contains("<details><summary>Outer</summary>"))
        let document = MarkdownDocumentParser.parse(source)
        #expect(document.headings().map(\.level) == [2, 3, 4])
        #expect(document.headings().map { $0.content.plainText } == ["Context", "Outer", "Inner"])
        let text = PlainTextWriter.write(title: "", markdown: source)
        #expect(text.contains("First"))
        #expect(text.contains("Second"))
        #expect(!text.contains("<details>"))
    }

    @Test func htmlTableAndImageHaveSemanticFallbacks() {
        let source = "<table><tr><th>Name</th></tr><tr><td>Bird</td></tr></table>\n\n<img src=\"https://example.com/bird.png\" alt=\"A bird\">"
        let document = MarkdownDocumentParser.parse(source)
        #expect(document.images.map(\.alternativeText) == ["A bird"])
        guard case .table(let table) = document.blocks.first else { Issue.record("Missing table"); return }
        #expect(table.headers[0].plainText == "Name")
        #expect(table.rows[0][0].plainText == "Bird")
    }

    @Test func unsafeAttributesAndEmbeddedContentCannotExecute() {
        let source = "<p onclick=\"bad()\">Safe <a href=\"javascript:bad()\">link</a><script>bad()</script><iframe src=\"https://example.com\"></iframe></p>"
        let html = MarkdownRenderer.html(from: source)
        #expect(!html.contains("onclick"))
        #expect(!html.contains("javascript:"))
        #expect(!html.contains("<script"))
        #expect(!html.contains("<iframe"))
        #expect(html.contains("Safe"))
    }

    @Test func cssDefinitionsAreNotFootnotesOrReferenceLinks() {
        let css = "<style>\n[title]:hover {color:red}\n[^note]:not(*) {display:none}\n</style>"
        let html = MarkdownRenderer.html(from: css + "\n\n# Actual")
        #expect(html.contains("[title]:hover"))
        #expect(html.contains("[^note]:not"))
        #expect(!html.contains("Footnotes"))
    }

    @Test func inlineStylesAndSubscriptSurviveRender() {
        let html = MarkdownRenderer.html(from: "Water: H<sub>2</sub>O and <span style=\"color:red\">red</span>.")
        #expect(html.contains("H<sub>2</sub>O"))
        #expect(html.contains("<span style=\"color:red\">red</span>"))
    }
}

extension AuthoredHTMLTests {
    @Test func wordArchiveContainsExpandedDisclosuresAndNoCSS() throws {
        let source = "<style>p {color:purple}</style>\n\n<h1>Title</h1>\n\n## Section\n\n<details><summary>More</summary><p>Hidden <strong>content</strong>.</p></details>"
        let data = try MarkdownToWordConverter.convert(title: "Filename", markdown: source)
        let entries = try WordPackage.entries(from: data, paths: ["word/document.xml"])
        let xml = String(decoding: try #require(entries["word/document.xml"]), as: UTF8.self)
        #expect(xml.contains("Hidden"))
        #expect(xml.contains("content"))
        #expect(xml.contains("Heading3"))
        #expect(!xml.contains("color:purple"))
        #expect(!xml.contains("&lt;details"))
        #expect(XMLParser(data: Data(xml.utf8)).parse())
    }

    @Test func epubRetainsHTMLAndStylesAsValidXHTML() throws {
        let source = "<style>p > span { color: navy; }</style>\n\n<h1>Title</h1>\n\n<details><summary>More</summary><p><span style=\"font-weight:bold\">Content</span><br>Next</p></details>"
        let data = try EPUBWriter.write(title: "Filename", markdown: source)
        let entries = try WordPackage.entries(from: data, paths: ["OEBPS/content.xhtml"])
        let xml = String(decoding: try #require(entries["OEBPS/content.xhtml"]), as: UTF8.self)
        #expect(xml.contains("<details>"))
        #expect(xml.contains("font-weight:bold"))
        #expect(xml.contains("color: navy"))
        #expect(XMLParser(data: Data(xml.utf8)).parse())
        #expect(!xml.components(separatedBy: "</head>")[1].contains("<style>"))
    }

    @Test func commentsAndIndentedClosingsDoNotLoseContent() {
        let source = "<!-- <h1>Not a heading</h1> -->\n\n<div>\n  <p>First</p>\n  </div>After"
        let html = MarkdownRenderer.html(from: source)
        #expect(!html.contains("Not a heading"))
        #expect(html.contains("First"))
        #expect(html.contains("After"))
        #expect(OutlineBuilder.build(from: source).isEmpty)
    }

    @Test func disclosureAfterHTMLHeadingUsesContext() {
        let source = "<h2>Context</h2><details><summary>More</summary><p>Body</p></details>"
        #expect(MarkdownDocumentParser.parse(source).headings().map(\.level) == [2, 3])
        let model = MarkdownToWordConverter.document(from: source)
        let headings = model.blocks.compactMap { block -> Int? in
            if case .paragraph(let p) = block { return p.headingLevel }
            return nil
        }
        #expect(headings == [2, 3])
    }
}

extension AuthoredHTMLTests {
    @Test func styleMediaConditionsSurviveHeadExtraction() {
        let body = MarkdownRenderer.html(from: "<style media=\"print\">p {color:black}</style>\n\nText")
        let html = HTMLTemplate.exportDocument(title: "Test", style: .none, body: body)
        #expect(html.components(separatedBy: "</head>")[0].contains("<style media=\"print\">"))
        #expect(!html.components(separatedBy: "</head>")[1].contains("color:black"))
    }
}

extension AuthoredHTMLTests {
    @Test func htmlTextDoesNotBecomeMarkdownFormatting() {
        let document = MarkdownDocumentParser.parse("<p>Literal *stars* and &lt;em&gt;text&lt;/em&gt;</p>")
        guard case .paragraph(let spans) = document.blocks.first else { Issue.record("Missing paragraph"); return }
        #expect(spans.plainText == "Literal *stars* and <em>text</em>")
        #expect(spans == [.text("Literal *stars* and <em>text</em>")])
    }

    @Test func standardPreviewUsesReadersTextSizeBeforeAuthoredCSS() {
        let html = HTMLTemplate.document(title: "Test", body: "<style>html {font-size:20px}</style><p>Text</p>", baseFontPointSize: 28, baseStyle: .standard)
        #expect(html.contains("font-size: 28.0px"))
        #expect(html.range(of: "font-size: 28.0px")!.lowerBound < html.range(of: "font-size:20px")!.lowerBound)
    }
}

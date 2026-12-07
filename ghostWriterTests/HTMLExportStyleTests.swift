import Foundation
import Testing
import UIKit
import UniformTypeIdentifiers
@testable import ghostWriter

struct HTMLExportStyleTests {
    @Test func contentOnlyHasNoDocumentWrapperOrStylesInEitherExportPath() async throws {
        let markdown = "# Title\n\n## Chapter\n\n| A | B |\n| :--- | ---: |\n| One | Two |\n\nText[^1].\n\n[^1]: A note."
        for style in HTMLExportStyle.allCases {
            let single = try await EditorShareFileWriter.write(
                format: .html, title: "Title", fileName: "Title", markdown: markdown,
                sourceDirectory: nil, includesTableOfContents: true, htmlStyle: style, htmlOutput: .contentOnly
            )
            var settings = CompilationExportSettings()
            settings.format = .html
            settings.htmlStyle = style
            settings.htmlOutput = .contentOnly
            settings.includesTableOfContents = true
            let compilation = try await CompilationFileWriter.write(title: "Title", sources: [WordCompilationSource(title: "Title", markdown: markdown, language: "de")], settings: settings)
            defer { TemporaryExportFiles.finish([single, compilation]) }
            for url in [single, compilation] {
                let html = try String(contentsOf: url, encoding: .utf8)
                for forbidden in ["<!DOCTYPE", "<?xml", "<html", "<head>", "<body>", "<main>", "<style", " style=", "rel=\"stylesheet\"", "epub:"] {
                    #expect(!html.contains(forbidden))
                }
                #expect(html.contains("id=\"heading-2\""))
                #expect(html.contains("href=\"#heading-2\""))
                #expect(html.contains("scope=\"col\""))
                #expect(html.contains("A note."))
            }
            #expect(try String(contentsOf: compilation, encoding: .utf8).contains("lang=\"de\""))
        }
        #expect(CompilationExportSettings().htmlOutput == .completeDocument)
    }

    @Test func headingTargetsStayStableWhenContentsIsToggled() {
        let markdown = "# Title\n\n##\n\n## Chapter\n\n[Jump](#heading-2)"
        for output in HTMLExportOutput.allCases {
            for contents in [false, true] {
                let html = ShareItemBuilder.contents(title: "Title", markdown: markdown, format: .html, includesTableOfContents: contents, htmlOutput: output)
                #expect(html.contains("<h2 id=\"heading-2\">Chapter</h2>"))
                #expect(html.contains("href=\"#heading-2\""))
                #expect(html.contains("<details>") == contents)
            }
        }
    }

    @Test func compilationHTMLKeepsWebImagesWithoutChangingEPUB() throws {
        let markdown = "# Title\n\n![Map](https://example.com/map.png?a=1&b=2)\n\n![](http://example.com/decoration.png)\n\n![Blocked](file:///private/image.png)"
        let document = MarkdownDocumentParser.parse(markdown)
        for output in HTMLExportOutput.allCases {
            let html = EPUBWriter.compilationHTML(title: "Title", document: document, sourceDirectory: .temporaryDirectory, language: "en", htmlOutput: output)
            #expect(html.contains("src=\"https://example.com/map.png?a=1&amp;b=2\" alt=\"Map\""))
            #expect(html.contains("src=\"http://example.com/decoration.png\" alt=\"\""))
            #expect(!html.contains("file:///"))
        }
        let epub = try EPUBWriter.write(title: "Title", markdown: markdown)
        let entries = try WordPackage.entries(from: epub, paths: ["OEBPS/content.xhtml"])
        let content = String(decoding: try #require(entries["OEBPS/content.xhtml"]), as: UTF8.self)
        #expect(!content.contains("src=\"https://"))
        #expect(!content.contains("src=\"http://"))
        #expect(content.contains("Image: Map"))
    }

    @Test func unstyledExportsPreserveStructureWithoutCSS() async throws {
        let markdown = """
        # Title

        ## Chapter

        [Example](https://example.com)

        - [x] Finished

        | Left | Center | Right |
        | :--- | :---: | ---: |
        | One | Two | Three |

        A note[^1].

        [^1]: Footnote text.

        ```html
        <style>authored code</style>
        ```
        """
        let single = try await EditorShareFileWriter.write(
            format: .html, title: "Title", fileName: "Title", markdown: markdown,
            sourceDirectory: nil, includesTableOfContents: true, htmlStyle: .none
        )
        var settings = CompilationExportSettings()
        settings.format = .html
        settings.htmlStyle = .none
        settings.includesTableOfContents = true
        let compilation = try await CompilationFileWriter.write(
            title: "Title", sources: [WordCompilationSource(title: "Title", markdown: markdown, language: "en")], settings: settings
        )
        defer { TemporaryExportFiles.finish([single, compilation]) }
        for url in [single, compilation] {
            let html = try String(contentsOf: url, encoding: .utf8)
            #expect(!html.contains("<style"))
            #expect(!html.contains(" style="))
            #expect(!html.contains("rel=\"stylesheet\""))
            #expect(html.contains("<h1"))
            #expect(html.contains("<h2"))
            #expect(html.contains("scope=\"col\""))
            #expect(html.contains("href=\"https://example.com\""))
            #expect(html.contains("Footnote text."))
            #expect(html.contains("Return to "))
            #expect(html.contains("Finished"))
            #expect(html.contains("Table of Contents"))
            #expect(html.contains("&lt;style&gt;authored code&lt;/style&gt;"))
        }
    }

    @Test @MainActor func sourceCopyUsesOnlyPlainTextAndReplacesRichClipboardContent() throws {
        let board = UIPasteboard.withUniqueName()
        defer { UIPasteboard.remove(withName: board.name) }
        board.setData(Data("<b>Old content</b>".utf8), forPasteboardType: UTType.html.identifier)
        for output in HTMLExportOutput.allCases {
            let source = HTMLTemplate.exportDocument(title: "Title", style: .none, output: output, body: "<h1>Title</h1><p>A &amp; B</p>")
            HTMLSourceClipboard.copy(source, to: board)
            #expect(board.string == source)
            #expect(board.data(forPasteboardType: UTType.html.identifier) == nil)
            #expect(board.data(forPasteboardType: UTType.rtf.identifier) == nil)
        }
    }

    @Test func compilationCopyPreparesHTMLInsteadOfAttachmentArchive() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try Data("Attachment".utf8).write(to: root.appendingPathComponent("notes.txt"))
        let sources = [WordCompilationSource(title: "Title", markdown: "# Title\n\n[Notes](notes.txt)", sourceDirectory: root, language: "en", sourceURL: root.appendingPathComponent("title.md"))]
        var settings = CompilationExportSettings()
        settings.format = .html
        settings.htmlStyle = .none
        let shared = try await CompilationFileWriter.write(title: "Title", sources: sources, settings: settings)
        let copied = try await CompilationFileWriter.write(title: "Title", sources: sources, settings: settings, packagesLinkedAssets: false)
        defer { TemporaryExportFiles.finish([shared, copied]) }
        #expect(shared.pathExtension == "zip")
        #expect(copied.pathExtension == "html")
        let archived = try WordPackage.entries(from: Data(contentsOf: shared), paths: ["Title.html"])
        #expect(archived["Title.html"] == (try Data(contentsOf: copied)))
    }

    @Test func bothExportPathsApplyOnlyTheSelectedStyle() async throws {
        for style in HTMLExportStyle.allCases {
            let markdown = "# Title\n\n## Chapter\n\n[Link](https://example.com)\n\n| A | B |\n|---|---|\n| One | Two |"
            let single = try await EditorShareFileWriter.write(
                format: .html, title: "Title", fileName: "Title", markdown: markdown,
                sourceDirectory: nil, includesTableOfContents: true, htmlStyle: style
            )
            defer { try? FileManager.default.removeItem(at: single.deletingLastPathComponent()) }
            var settings = CompilationExportSettings()
            settings.format = .html
            settings.htmlStyle = style
            settings.includesTableOfContents = true
            let compilation = try await CompilationFileWriter.write(
                title: "Title", sources: [WordCompilationSource(title: "Title", markdown: markdown, language: "en")], settings: settings
            )
            defer { try? FileManager.default.removeItem(at: compilation.deletingLastPathComponent()) }
            for url in [single, compilation] {
                let html = try String(contentsOf: url, encoding: .utf8)
                if style != .none {
                    #expect(html.contains(HTMLTemplate.exportStylesheet(for: style)))
                } else {
                    #expect(!html.contains("<style"))
                }
                #expect(!html.split(separator: "\n", omittingEmptySubsequences: false).contains { $0.first == " " })
                #expect(html.contains("prefers-color-scheme: dark") == (style != .none))
                #expect(html.contains("<main>"))
                #expect(html.contains("name=\"viewport\""))
                #expect(html.contains("<details><summary><h2>Table of Contents</h2></summary>"))
                #expect(html.contains("href=\"#heading-2\""))
                #expect(!html.contains("href=\"style.css\""))
                if style == .ghostWriter {
                    #expect(html.contains("class=\"table-scroll\" tabindex=\"0\""))
                }
            }
        }
    }

    @Test func standardIsTheDefaultAndThemeSupportsReaderPreferences() {
        #expect(CompilationExportSettings().htmlStyle == .standard)
        let standard = HTMLTemplate.exportDocument(title: "Title", body: "<p>Text</p>")
        #expect(standard.contains(HTMLTemplate.exportStylesheet(for: .standard)))
        let css = HTMLTemplate.exportStylesheet(for: .ghostWriter)
        #expect(css.contains("font-size: 100%"))
        #expect(css.contains("@media (prefers-color-scheme: dark)"))
        #expect(css.contains("@media (forced-colors: active)"))
        #expect(css.contains("@media print"))
        #expect(css.contains(":focus-visible"))
        #expect(css.contains("text-decoration: underline"))
    }

    @Test(arguments: HTMLExportStyle.allCases)
    func exportColorsAreAtTheTopAndIndentationUsesTabs(style: HTMLExportStyle) throws {
        guard style != .none else { return }
        let css = HTMLTemplate.exportStylesheet(for: style)
        let sections = css.components(separatedBy: "/* Document */")
        #expect(sections.count == 2)
        #expect(sections[0].hasPrefix("/* Colors */\n:root {"))
        #expect(sections[0].contains("@media (prefers-color-scheme: dark)"))
        #expect(!sections[1].contains(":root"))
        #expect(!sections[1].contains("#"))
        for style in HTMLExportStyle.allCases where style != .none {
            let output = HTMLTemplate.exportStylesheet(for: style)
            #expect(output.contains("\n\t"))
            #expect(!output.split(separator: "\n").contains { $0.first == " " })
        }
        let body = "<pre><code>    keep these four spaces\n\tkeep this tab</code></pre>"
        let html = HTMLTemplate.exportDocument(title: "Code", style: style, body: body)
        #expect(html.contains(body))
    }

    @Test(arguments: HTMLExportStyle.allCases)
    func themePaletteMeetsContrastMinimums(style: HTMLExportStyle) throws {
        guard style != .none else { return }
        let css = HTMLTemplate.exportStylesheet(for: style)
        func palette(_ dark: Bool) throws -> [String: String] {
            // Read actual exported declarations in order, including dark overrides.
            let expression = try NSRegularExpression(pattern: #"--([a-z-]+):\s*(#[a-fA-F0-9]{6})"#)
            let light = css.components(separatedBy: "@media (prefers-color-scheme: dark)")[0]
            var result: [String: String] = [:]
            func apply(_ source: String) {
                for m in expression.matches(in: source, range: NSRange(source.startIndex..., in: source)) {
                    let key = String(source[Range(m.range(at: 1), in: source)!])
                    result[key] = String(source[Range(m.range(at: 2), in: source)!])
                }
            }
            apply(light)
            if dark {
                for block in css.components(separatedBy: "@media (prefers-color-scheme: dark)").dropFirst() {
                    apply(String(block.prefix { $0 != "}" }))
                }
            }
            return result
        }
        func luminance(_ hex: String) -> Double {
            let value = Int(hex.dropFirst(), radix: 16)!
            let channels = [16, 8, 0].map { shift -> Double in
                let c = Double((value >> shift) & 255) / 255
                return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
            }
            return channels[0] * 0.2126 + channels[1] * 0.7152 + channels[2] * 0.0722
        }
        func contrast(_ a: String, _ b: String) -> Double {
            let x = luminance(a), y = luminance(b)
            return (max(x, y) + 0.05) / (min(x, y) + 0.05)
        }
        for dark in [false, true] {
            let colors = try palette(dark)
            for background in ["page-background", "code-background", "table-header-background"] {
                for foreground in ["text-color", "secondary-text-color", "heading-color", "link-color"] {
                    #expect(contrast(try #require(colors[foreground]), try #require(colors[background])) >= 4.5)
                }
                #expect(contrast(try #require(colors["border-color"]), try #require(colors[background])) >= 3)
                #expect(contrast(try #require(colors["focus-color"]), try #require(colors[background])) >= 3)
            }
        }
    }
}

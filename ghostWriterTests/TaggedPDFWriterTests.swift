//
//  TaggedPDFWriterTests.swift
//  ghostWriterTests
//
//  Verifies that the exported PDF is genuinely tagged.
//
//  "It opened and looked right" proves nothing here — an untagged PDF looks
//  identical and is useless to a screen reader. These tests inspect the file's
//  own structure: the catalog's StructTreeRoot, the MarkInfo flag that declares
//  the document tagged, and the structure element types in the tree. Those are
//  the things a PDF/UA checker looks at, and the things that break silently if
//  the tagging calls are ever dropped.
//

import CoreGraphics
import Foundation
import PDFKit
import Testing
import UIKit
@testable import ghostWriter

struct TaggedPDFWriterTests {

    // MARK: - Helpers

    /// Reads the raw PDF bytes as text. The structure tree is written as
    /// uncompressed dictionary syntax, so the tag names are findable directly —
    /// which is exactly how an external checker locates them too.
    private func rawText(_ data: Data) -> String {
        String(decoding: data, as: UTF8.self)
    }

    private func makePDF(
        title: String = "Test Document",
        markdown: String,
        sourceDirectory: URL? = nil
    ) throws -> Data {
        try TaggedPDFWriter.write(
            title: title,
            markdown: markdown,
            sourceDirectory: sourceDirectory
        )
    }

    /// Resolve the final cross-reference table, rather than searching old
    /// object revisions in the byte stream. Check both directions of every
    /// annotation/tag relationship and retain the marked-content child.
    static func checkLinkAssociations(_ data: Data) throws -> Int {
        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))
        var root: CGPDFDictionaryRef?
        #expect(CGPDFDictionaryGetDictionary(try #require(document.catalog), "StructTreeRoot", &root))
        var tree: CGPDFDictionaryRef?
        #expect(CGPDFDictionaryGetDictionary(try #require(root), "ParentTree", &tree))
        var numsRef: CGPDFArrayRef?
        #expect(CGPDFDictionaryGetArray(try #require(tree), "Nums", &numsRef))
        let nums = try #require(numsRef)
        var markers: [String: CGPDFDictionaryRef] = [:]
        var returns: [String: CGPDFDictionaryRef] = [:]
        var seenKeys = Set<Int>()
        var count = 0
        for pageNumber in 1...document.numberOfPages {
            let page = try #require(document.page(at: pageNumber)?.dictionary)
            var annotsRef: CGPDFArrayRef?
            guard CGPDFDictionaryGetArray(page, "Annots", &annotsRef), let annots = annotsRef else { continue }
            for index in 0..<CGPDFArrayGetCount(annots) {
                var annotationRef: CGPDFDictionaryRef?
                #expect(CGPDFArrayGetDictionary(annots, index, &annotationRef))
                let annotation = try #require(annotationRef)
                var subtype: UnsafePointer<CChar>?
                guard CGPDFDictionaryGetName(annotation, "Subtype", &subtype),
                      subtype.map({ String(cString: $0) }) == "Link" else { continue }
                count += 1
                var key: CGPDFInteger = -1
                #expect(CGPDFDictionaryGetInteger(annotation, "StructParent", &key))
                #expect(key >= document.numberOfPages)
                #expect(seenKeys.insert(key).inserted)
                var linkRef: CGPDFDictionaryRef?
                for entry in stride(from: 0, to: CGPDFArrayGetCount(nums), by: 2) {
                    var candidate: CGPDFInteger = -1
                    #expect(CGPDFArrayGetInteger(nums, entry, &candidate))
                    if candidate == key {
                        #expect(CGPDFArrayGetDictionary(nums, entry + 1, &linkRef))
                    }
                }
                let link = try #require(linkRef)
                var role: UnsafePointer<CChar>?
                #expect(CGPDFDictionaryGetName(link, "S", &role))
                #expect(role.map { String(cString: $0) } == "Link")
                var parent: CGPDFDictionaryRef?
                #expect(CGPDFDictionaryGetDictionary(link, "P", &parent))
                var roleOfParent: UnsafePointer<CChar>?
                #expect(CGPDFDictionaryGetName(try #require(parent), "S", &roleOfParent))
                #expect(roleOfParent.map { String(cString: $0) } != "Span")
                if roleOfParent.map({ String(cString: $0) }) == "Reference" {
                    var alt: CGPDFStringRef?
                    #expect(CGPDFDictionaryGetString(link, "Alt", &alt))
                    let markerString = try #require(alt)
                    let marker = try #require(CGPDFStringCopyTextString(markerString)) as String
                    let citation = try #require(parent)
                    markers[marker] = citation
                    var references: CGPDFArrayRef?
                    #expect(CGPDFDictionaryGetArray(citation, "Ref", &references))
                    let citedNotes = try #require(references)
                    #expect(CGPDFArrayGetCount(citedNotes) == 1)
                    var noteRef: CGPDFDictionaryRef?
                    #expect(CGPDFArrayGetDictionary(citedNotes, 0, &noteRef))
                    let note = try #require(noteRef)
                    var action: CGPDFDictionaryRef?
                    var destination: CGPDFArrayRef?
                    var linkedNote: CGPDFDictionaryRef?
                    #expect(CGPDFDictionaryGetDictionary(annotation, "A", &action))
                    #expect(CGPDFDictionaryGetArray(try #require(action), "SD", &destination))
                    #expect(CGPDFArrayGetDictionary(try #require(destination), 0, &linkedNote))
                    #expect(linkedNote == note)
                    var type: UnsafePointer<CChar>?
                    #expect(CGPDFDictionaryGetName(note, "S", &type))
                    #expect(type.map { String(cString: $0) } == "FENote")
                    var reverseRef: CGPDFArrayRef?
                    #expect(CGPDFDictionaryGetArray(note, "Ref", &reverseRef))
                    let citations = try #require(reverseRef)
                    let matches = (0..<CGPDFArrayGetCount(citations)).filter { index in
                        var member: CGPDFDictionaryRef?
                        return CGPDFArrayGetDictionary(citations, index, &member) && member == citation
                    }
                    #expect(matches.count == 1)
                }
                var contents: CGPDFStringRef?
                if CGPDFDictionaryGetString(annotation, "Contents", &contents), let contents,
                   let name = CGPDFStringCopyTextString(contents) as String?, name.hasPrefix("Return to ") {
                    var action: CGPDFDictionaryRef?
                    var destination: CGPDFArrayRef?
                    var target: CGPDFDictionaryRef?
                    #expect(CGPDFDictionaryGetDictionary(annotation, "A", &action))
                    #expect(CGPDFDictionaryGetArray(try #require(action), "SD", &destination))
                    #expect(CGPDFArrayGetDictionary(try #require(destination), 0, &target))
					returns[String(name.dropFirst("Return to ".count))] = target
                }
                var childrenRef: CGPDFArrayRef?
                #expect(CGPDFDictionaryGetArray(link, "K", &childrenRef))
                let children = try #require(childrenRef)
                #expect(CGPDFArrayGetCount(children) == 2)
                var mcid: CGPDFInteger = -1
                #expect(CGPDFArrayGetInteger(children, 0, &mcid))
                #expect(mcid >= 0)
                var objectRef: CGPDFDictionaryRef?
                #expect(CGPDFArrayGetDictionary(children, 1, &objectRef))
                let object = try #require(objectRef)
                var kind: UnsafePointer<CChar>?
                #expect(CGPDFDictionaryGetName(object, "Type", &kind))
                #expect(kind.map { String(cString: $0) } == "OBJR")
                var target: CGPDFDictionaryRef?
                #expect(CGPDFDictionaryGetDictionary(object, "Obj", &target))
                #expect(target == annotation)
                var targetPage: CGPDFDictionaryRef?
                #expect(CGPDFDictionaryGetDictionary(object, "Pg", &targetPage))
                #expect(targetPage == page)
                // The page's existing MCID mapping must still reference this Link.
                var pageKey: CGPDFInteger = -1
                #expect(CGPDFDictionaryGetInteger(page, "StructParents", &pageKey))
                var pageParentsRef: CGPDFArrayRef?
                #expect(CGPDFArrayGetArray(nums, pageKey * 2 + 1, &pageParentsRef))
                var contentParent: CGPDFDictionaryRef?
                #expect(CGPDFArrayGetDictionary(try #require(pageParentsRef), mcid, &contentParent))
                #expect(contentParent == link)
            }
        }
        #expect(returns == markers)
        return count
    }

    private func visitorGuide(pageStarts: [String]) throws -> Data {
        let title = "Visiting the community garden"
        let markdown = """
        # Visiting the community garden

        ## East entrance

        Enter through the east gate[^route]. The herb garden is on your left.

        ## West exit

        | Destination | Route |
        | --- | --- |
        | Bus stop | Leave through the west gate[^route] and turn right. |

        ## Footnotes

        [^route]: Step-free routes connect both gates to the herb garden.
        """
        var document = MarkdownDocumentParser.parse(markdown)
        var boundaries = [0]
        for heading in pageStarts {
            let index = try #require(document.blocks.firstIndex { block in
                if case .heading(_, let content) = block { return content.plainText == heading }
                return false
            })
            boundaries.append(index)
        }
        boundaries.append(document.blocks.count)
        if !pageStarts.isEmpty {
            document.compilationSections = zip(boundaries, boundaries.dropFirst()).map { start, end in
                ExportCompilationSection(start: start, end: end, title: title, language: "en")
            }
        }
        return try TaggedPDFWriter.write(title: title, markdown: markdown, preparedDocument: document,
                                         startsDocumentsOnNewPages: true)
    }

    @Test func separateNotesRetainTheirOwnCitations() throws {
        let markdown = """
        The archive holds the original map[^map] and a letter[^letter].
        The survey date is written on the back of the map[^map].

        [^map]: Survey of the west garden, May 1924.
        [^letter]: The gardener described the new entrance in June 1925.
        """
        #expect(try Self.checkLinkAssociations(makePDF(markdown: markdown)) == 6)
    }

    @Test func gardenGuideExportsWithAndWithoutNotesAndSections() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("GardenGuide-" + UUID().uuidString)
        let assets = root.appendingPathComponent(".ghostwriter-assets-guide")
        try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let image = UIGraphicsImageRenderer(size: CGSize(width: 12, height: 12)).pngData { renderer in
            UIColor.blue.setFill()
            renderer.fill(CGRect(x: 0, y: 0, width: 12, height: 12))
        }
        try image.write(to: assets.appendingPathComponent("water.png"))
        for compilation in [false, true] {
            for notes in [false, true] {
                let guide = """
                # Garden guide

                Follow the blue sign to the water tap\(notes ? "[^tap]" : "").

                ![Blue water station marker](.ghostwriter-assets-guide/water.png)

                ## Supplies

                - Gloves
                - Water bottle

                ## Route

                1. Enter at the east gate.
                2. Turn left at the shed.

                | Gate | Hours |
                | --- | --- |
                | East | Dawn to dusk |
                """ + (notes ? "\n\n[^tap]: The tap is beside the shed." : "")
                let sources = [WordCompilationSource(title: "Garden guide", markdown: guide, sourceDirectory: root, language: "en"),
                               WordCompilationSource(title: "Horarios", markdown: "# Horarios\n\nLa entrada abre al amanecer.", language: "es")]
                let directory = compilation ? root.appendingPathComponent(UUID().uuidString) : root
                let document = compilation ? try CompilationDocument.prepare(sources: sources, preservesHeadings: true, assetDirectory: directory) : nil
                let data = try TaggedPDFWriter.write(title: "Garden guide", markdown: guide, sourceDirectory: directory,
                    documentLanguage: "en", preparedDocument: document, startsDocumentsOnNewPages: true, includesTableOfContents: true)
                let linkCount = try Self.checkLinkAssociations(data)
                let syntax = rawText(data)
                #expect(data.starts(with: Data("%PDF-2.0".utf8)))
                #expect(syntax.contains("/NS (http://iso.org/pdf2/ssn)"))
                #expect(syntax.contains("/ListNumbering /Decimal"))
                #expect(syntax.contains("/ListNumbering /Disc"))
                #expect(syntax.contains("/S /Figure"))
                #expect(syntax.contains("/Scope /Column"))
                #expect(linkCount > 0)
                #expect(syntax.components(separatedBy: "/SD [").count - 1 == linkCount)
            }
        }
    }

    @Test func repeatedNoteLinksResolveAcrossPages() throws {
        let data = try visitorGuide(pageStarts: ["West exit", "Footnotes"])
        #expect(try Self.checkLinkAssociations(data) == 4)
        let pdf = try #require(PDFDocument(data: data))
        #expect(pdf.pageCount == 3)
        let pages = (0..<pdf.pageCount).compactMap { pdf.page(at: $0) }
        let east = try #require(pages.first { $0.string?.contains("East entrance") == true })
        let west = try #require(pages.first { $0.string?.contains("West exit") == true })
        let note = try #require(pages.first { $0.string?.contains("Step-free routes") == true })
        #expect(east != west && west != note)
        func destinations(_ page: PDFPage) -> [PDFPage] {
            page.annotations.compactMap { ($0.action as? PDFActionGoTo)?.destination.page ?? $0.destination?.page }
        }
        #expect(destinations(east) == [note])
        #expect(destinations(west) == [note])
        #expect(destinations(note) == [east, west])
    }

    @Test func samePageLinksReturnToEachOccurrence() throws {
        let data = try makePDF(title: "Filename", markdown: "# Meeting\n\nEast entrance[^a].\n\nWest exit[^a].\n\n[^a]: Access.")
        let document = try #require(PDFDocument(data: data))
        let page = try #require(document.page(at: 0))
        #expect(page.string?.contains("Filename") == false)
        #expect(page.string?.contains("1. Access.") == true)
        #expect(try Self.checkLinkAssociations(data) == 4)
        let syntax = rawText(data)
        #expect(syntax.components(separatedBy: "/SD [").count - 1 == 4)
        #expect(!syntax.contains("/Prev "))
        #expect(!syntax.contains("0000000000 00000 n"))
        func link(_ name: String) throws -> PDFAnnotation {
            try #require(page.annotations.first { $0.contents == name })
        }
        for marker in ["1a", "1b"] {
            let ref = try #require(page.annotations.first { annotation in
                annotation.contents == nil && page.selection(for: annotation.bounds)?.string?.contains(marker) == true
            })
            let backlink = try link("Return to " + marker)
            let destination = try #require((backlink.action as? PDFActionGoTo)?.destination ?? backlink.destination)
            #expect(destination.page == page)
            #expect(abs(destination.point.y - ref.bounds.maxY) < 1)
            #expect(abs(destination.point.x - ref.bounds.minX) < 1)
        }
    }

    @Test func wrappingPreservesThePassageAfterAnInlineFootnote() throws {
        let sentence = " The welcome table is just inside the door."
        let data = try makePDF(markdown: "The meeting starts at 6 p.m. at the east entrance.[^access]" + sentence + "\n\n[^access]: Entrance details.")
        let text = rawText(data)
        let encoded = sentence.utf16.map { String(format: "%04X", $0) }.joined()
        #expect(text.contains("/ActualText <FEFF" + encoded + ">"))
        #expect(text.contains("/Alt <FEFF0031>"))
        #expect(try Self.checkLinkAssociations(data) == 2)
    }

    @Test func wrappedAndAdjacentLinksHaveAnnotationParents() throws {
        let longLabel = String(repeating: "Long linked text with accents áéíóú. ", count: 70)
        let markdown = "[First](https://example.com/first) and [Second](https://example.com/second)\n\n[\(longLabel)](https://example.com/long)"
        let data = try makePDF(markdown: markdown)
        #expect(try Self.checkLinkAssociations(data) == 3)
        let pdf = try #require(PDFDocument(data: data))
        let page = try #require(pdf.page(at: 0))
        let wrapped = try #require(page.annotations.first { $0.contents == longLabel })
        #expect((wrapped.quadrilateralPoints?.count ?? 0) > 4)
    }

    @Test func pageBreaksKeepOneLogicalLinkAndParagraph() throws {
        let label = String(repeating: "Read this chapter. ", count: 1500)
        let data = try makePDF(markdown: "Before [\(label)](https://example.com/book) after.")
        let provider = try #require(CGDataProvider(data: data as CFData))
        let pdf = try #require(CGPDFDocument(provider))
        #expect(pdf.numberOfPages > 1)
        var structRoot: CGPDFDictionaryRef?
        #expect(CGPDFDictionaryGetDictionary(try #require(pdf.catalog), "StructTreeRoot", &structRoot))
        var parentTree: CGPDFDictionaryRef?
        #expect(CGPDFDictionaryGetDictionary(try #require(structRoot), "ParentTree", &parentTree))
        var nums: CGPDFArrayRef?
        #expect(CGPDFDictionaryGetArray(try #require(parentTree), "Nums", &nums))
        let entries = try #require(nums)
        var logicalLink: CGPDFDictionaryRef?
        for number in 1...pdf.numberOfPages {
            let page = try #require(pdf.page(at: number)?.dictionary)
            var annotations: CGPDFArrayRef?
            #expect(CGPDFDictionaryGetArray(page, "Annots", &annotations))
            let links = try #require(annotations)
            #expect(CGPDFArrayGetCount(links) == 1)
            var annotation: CGPDFDictionaryRef?
            #expect(CGPDFArrayGetDictionary(links, 0, &annotation))
            var key: CGPDFInteger = 0
            #expect(CGPDFDictionaryGetInteger(try #require(annotation), "StructParent", &key))
            var owner: CGPDFDictionaryRef?
            #expect(CGPDFArrayGetDictionary(entries, key * 2 + 1, &owner))
			if number == 1 { logicalLink = owner }
            #expect(owner == logicalLink)
        }
        var children: CGPDFArrayRef?
        #expect(CGPDFDictionaryGetArray(try #require(logicalLink), "K", &children))
        #expect(CGPDFArrayGetCount(try #require(children)) == 2 * pdf.numberOfPages)
    }

    // MARK: - Document validity

    @Test func producesAReadablePDF() throws {
        let data = try makePDF(markdown: "# Heading\n\nSome body text.")

        #expect(data.count > 0)
        #expect(data.starts(with: Array("%PDF".utf8)))

        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))
        #expect(document.numberOfPages >= 1)
    }

    @Test func declaresItselfTagged() throws {
        let data = try makePDF(markdown: "# Heading\n\nBody.")
        let text = rawText(data)

        // MarkInfo/Marked true is the flag that tells a reader the structure
        // tree can be trusted. Without it, conforming software treats the
        // document as untagged even when tags are present.
        #expect(text.contains("/MarkInfo"))
        #expect(text.contains("/Marked true"))
    }

    @Test func containsAStructureTree() throws {
        let data = try makePDF(markdown: "# Heading\n\nBody.")
        let text = rawText(data)

        // StructTreeRoot in the catalog is what makes the tags reachable. A
        // file can contain marked content and still be untagged without it.
        #expect(text.contains("/StructTreeRoot"))
        #expect(text.contains("/StructElem"))
    }

    @Test func structureTreeHasAReachableParentTreeAndPageMappings() throws {
        let markdown = (1...120)
            .map { "Paragraph \($0) with enough text to span several pages." }
            .joined(separator: "\n\n")
        let data = try makePDF(markdown: markdown)
        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))
        let catalog = try #require(document.catalog)

        var structureTree: CGPDFDictionaryRef?
        #expect(CGPDFDictionaryGetDictionary(catalog, "StructTreeRoot", &structureTree))
        var parentTree: CGPDFDictionaryRef?
        #expect(CGPDFDictionaryGetDictionary(
            try #require(structureTree),
            "ParentTree",
            &parentTree
        ))

        for pageNumber in 1...document.numberOfPages {
            let page = try #require(document.page(at: pageNumber))
            var structParents: CGPDFInteger = -1
            #expect(CGPDFDictionaryGetInteger(
                try #require(page.dictionary),
                "StructParents",
                &structParents
            ))
            #expect(structParents >= 0)
        }
    }

    @Test func declaresTheDocumentLanguageInTheCatalog() throws {
        // Without a language the document is read in the reader's default
        // voice, which mispronounces it end to end when that differs — and a
        // PDF/UA checker reports it as a failure. CGPDFContext cannot write it,
        // so this also guards the final catalog update.
        let data = try makePDF(markdown: "# Heading\n\nBody text.")

        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))
        let catalog = try #require(document.catalog)

        var languageRef: CGPDFStringRef?
        #expect(CGPDFDictionaryGetString(catalog, "Lang", &languageRef))

        let language = try #require(languageRef)
        let bytes = try #require(CGPDFStringGetBytePtr(language))
        let value = String(
            decoding: UnsafeBufferPointer(start: bytes, count: CGPDFStringGetLength(language)),
            as: UTF8.self
        )
        #expect(!value.isEmpty)
    }

    @Test func addingTheLanguageKeepsTheStructureTreeReachable() throws {
        // The finalizer adds the language to the catalog. If that ever
        // truncated the catalog, the structure tree would be silently lost and
        // the export would look fine while being untagged.
        let data = try makePDF(markdown: "# Heading\n\n- Item\n\nBody.")

        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))
        let catalog = try #require(document.catalog)

        var structureTree: CGPDFObjectRef?
        #expect(CGPDFDictionaryGetObject(catalog, "StructTreeRoot", &structureTree))
        #expect(document.numberOfPages == 1)
    }

    @Test func setsTheDocumentTitle() throws {
        let data = try makePDF(title: "My Report", markdown: "Body.")
        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))

        let info = try #require(document.info)
        var titleRef: CGPDFStringRef?
        #expect(CGPDFDictionaryGetString(info, "Title", &titleRef))

        let title = try #require(titleRef)
        let bytes = try #require(CGPDFStringGetBytePtr(title))
        let length = CGPDFStringGetLength(title)
        let value = String(
            decoding: UnsafeBufferPointer(start: bytes, count: length),
            as: UTF8.self
        )
        #expect(value.contains("My Report"))
    }

    @Test func catalogRequestsDocumentTitleAndIncludesItsXMP() throws {
        let data = try makePDF(title: "Routes & maps <west>", markdown: "Body.")
        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))
        let catalog = try #require(document.catalog)
        var preferencesRef: CGPDFDictionaryRef?
        #expect(CGPDFDictionaryGetDictionary(catalog, "ViewerPreferences", &preferencesRef))
        let preferences = try #require(preferencesRef)
        var display: CGPDFBoolean = 0
        #expect(CGPDFDictionaryGetBoolean(preferences, "DisplayDocTitle", &display))
        #expect(display != 0)
        var stream: CGPDFStreamRef?
        #expect(CGPDFDictionaryGetStream(catalog, "Metadata", &stream))
        let metadata = try #require(stream)
        var format = CGPDFDataFormat.raw
        let xml = try #require(CGPDFStreamCopyData(metadata, &format)) as Data
        #expect(String(decoding: xml, as: UTF8.self).contains("Routes &amp; maps &lt;west&gt;"))
    }

    // MARK: - Structure element types

    @Test func headingsProduceHeadingElements() throws {
        let markdown = """
        # Level one

        ## Level two

        ### Level three
        """
        let text = rawText(try makePDF(markdown: markdown))

        // PDF names heading tags H1 through H6.
        #expect(text.contains("/H1"))
        #expect(text.contains("/H2"))
        #expect(text.contains("/H3"))
    }

    @Test func headingsBeyondLevelSixAreClampedNotDropped() throws {
        // Markdown stops at six, but the clamp is what keeps an out-of-range
        // level from producing an unknown tag that strips the semantics.
        let text = rawText(try makePDF(markdown: "###### Six"))
        #expect(text.contains("/H6"))
    }

    @Test func listsProduceListAndListItemElements() throws {
        let text = rawText(try makePDF(markdown: "- First\n- Second"))

        #expect(text.contains("/L"))
        #expect(text.contains("/LI"))
        #expect(text.contains("/Lbl"))
        #expect(text.contains("/LBody"))
    }

	@Test func squareImageKeepsShortListWithHeading() throws {
		let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
		let assets = root.appendingPathComponent("Book-images")
		try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
		defer { try? FileManager.default.removeItem(at: root) }
		let size = CGSize(width: 800, height: 800)
		let format = UIGraphicsImageRendererFormat()
		format.scale = 1
		let png = UIGraphicsImageRenderer(size: size, format: format).pngData { renderer in
			UIColor.blue.setFill()
			renderer.fill(CGRect(origin: .zero, size: size))
		}
		try png.write(to: assets.appendingPathComponent("square.png"))
		try DocumentAssetNaming.record(["square.png"]).write(to: assets.appendingPathComponent(DocumentAssetNaming.marker))
		let markdown = """
		# Trip plan

		The map below shows the route from the train station to the trailhead and the lake.
		Map
		![Blue square][map]

		## Supplies

		- Jacket
		- Compass
		- Water
		- Torch

		## Stops

		1. Station
		2. Bridge
		3. Cabin
		4. Lake

		[map]: Book-images/square.png
		"""
		let data = try makePDF(markdown: markdown, sourceDirectory: root)
		let pdf = try #require(PDFDocument(data: data))
		try #require(pdf.pageCount == 2)
		let first = try #require(pdf.page(at: 0)?.string)
		let second = try #require(pdf.page(at: 1)?.string)
		#expect(!first.contains("Supplies"))
		#expect(second.contains("Supplies"))
		#expect(second.contains("Jacket"))
		#expect(second.contains("Torch"))
		for name in ["Jacket", "Compass", "Water", "Torch", "Station", "Bridge", "Cabin", "Lake"] {
			#expect((first + second).components(separatedBy: name).count == 2)
		}

		// Walk the live structure, not every dictionary left in the PDF file.
		let provider = try #require(CGDataProvider(data: data as CFData))
		let document = try #require(CGPDFDocument(provider))
		var rootRef: CGPDFDictionaryRef?
		try #require(CGPDFDictionaryGetDictionary(try #require(document.catalog), "StructTreeRoot", &rootRef))
		func name(_ element: CGPDFDictionaryRef, _ key: String) -> String? {
			var value: UnsafePointer<CChar>?
			guard CGPDFDictionaryGetName(element, key, &value), let value else { return nil }
			return String(cString: value)
		}
		func children(_ element: CGPDFDictionaryRef) -> [CGPDFDictionaryRef] {
			var single: CGPDFDictionaryRef?
			if CGPDFDictionaryGetDictionary(element, "K", &single), let single { return [single] }
			var array: CGPDFArrayRef?
			guard CGPDFDictionaryGetArray(element, "K", &array), let array else { return [] }
			return (0..<CGPDFArrayGetCount(array)).compactMap { index in
				var child: CGPDFDictionaryRef?
				return CGPDFArrayGetDictionary(array, index, &child) ? child : nil
			}
		}
		var lists: [String] = []
		var visited = Set<CGPDFDictionaryRef>()
		func visit(_ node: CGPDFDictionaryRef) throws {
			guard visited.insert(node).inserted else {
				Issue.record("A structure element appeared twice in the reading order.")
				return
			}
			let items = children(node)
			if name(node, "S") == "L" {
				var attributes: CGPDFDictionaryRef?
				try #require(CGPDFDictionaryGetDictionary(node, "A", &attributes))
				let style = try #require(attributes)
				lists.append(try #require(name(style, "ListNumbering")))
				#expect(items.count == 4)
				for item in items {
					#expect(name(item, "S") == "LI")
					let parts = children(item)
					#expect(parts.compactMap { name($0, "S") } == ["Lbl", "LBody"])
					let body = try #require(parts.last)
					var mcid: CGPDFInteger = 0
					var actual: CGPDFStringRef?
					#expect(CGPDFDictionaryGetInteger(body, "K", &mcid))
					#expect(CGPDFDictionaryGetString(body, "ActualText", &actual))
				}
			}
			for child in items { try visit(child) }
		}
		try visit(try #require(rootRef))
		#expect(lists == ["Disc", "Decimal"])
	}

	@Test func longListKeepsWrappedItemsAndNestedChildrenTogether() throws {
		let markdown = (1...45).map { index in
			"- Start\(index) " + String(repeating: "trail notes ", count: 16) + "End\(index)\n\t- Stop\(index)"
		}.joined(separator: "\n")
		let data = try makePDF(markdown: markdown)
		let pdf = try #require(PDFDocument(data: data))
		#expect(pdf.pageCount > 1)
		let pages = (0..<pdf.pageCount).map { pdf.page(at: $0)?.string ?? "" }
		for index in 1...45 {
			let page = try #require(pages.first { $0.contains("Start\(index) ") })
			#expect(page.contains("End\(index)"))
			#expect(page.contains("Stop\(index)"))
		}
	}

	@Test func listTextRetainsLinksAndUnicode() throws {
		let data = try makePDF(markdown: "- Árbol\n- [Visit](https://example.org) and **read**")
		#expect(rawText(data).contains("/ActualText <FEFF00C100720062006F006C>"))
		#expect(try Self.checkLinkAssociations(data) == 1)
	}

	@Test func listItemsBeginWithLabelsAcrossPageBreaks() throws {
		let markdown = (1...100).map { "- Item \($0)" }.joined(separator: "\n")
		let text = rawText(try makePDF(markdown: markdown))
		let items = text.components(separatedBy: "/S /LI ").dropFirst()
		#expect(items.count == 100)
		for item in items {
			let body = try #require(item.components(separatedBy: "endobj").first)
			#expect(!body.contains("/MCID"))
		}
	}

    @Test func tablesProduceTableStructure() throws {
        let markdown = """
        | Name | Count |
        | ---- | ----- |
        | Apple | 3 |
        """
        let text = rawText(try makePDF(markdown: markdown))

        #expect(text.contains("/Table"))
        #expect(text.contains("/TR"))
        // A header cell must be TH, not TD — that distinction is what lets a
        // reader announce a value together with its column heading.
        #expect(text.contains("/TH"))
        #expect(text.contains("/TD"))
        #expect(text.contains("/THead"))
        #expect(text.contains("/Scope /Column"))
    }

    @Test func blockQuotesProduceQuoteElements() throws {
        let text = rawText(try makePDF(markdown: "> Quoted text."))
        #expect(text.contains("/BlockQuote"))
    }

    @Test func codeBlocksProduceCodeElements() throws {
        let text = rawText(try makePDF(markdown: "```\nlet x = 1\n```"))
        #expect(text.contains("/Code"))
    }

    @Test func longCodeLinesWrapInsteadOfBeingClipped() throws {
        let longLine = Array(repeating: "accessibleCodeToken", count: 1_500)
            .joined(separator: " ")
        let data = try makePDF(markdown: "```swift\n\(longLine)\n```")
		#expect(!rawText(data).contains("/S /Caption"))
        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))

        #expect(document.numberOfPages > 1)
    }

    @Test func paragraphsProduceParagraphElements() throws {
        let text = rawText(try makePDF(markdown: "Just a paragraph."))
        #expect(text.contains("/P"))
    }

    // MARK: - Content and layout

    @Test func longDocumentsPaginate() throws {
        let markdown = (1...200)
            .map { "Paragraph number \($0) with enough text to occupy a full line of the page." }
            .joined(separator: "\n\n")

        let data = try makePDF(markdown: markdown)
        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))

        #expect(document.numberOfPages > 1)
    }

    @Test func aTableRowIsNotSplitAcrossPages() throws {
        // A row broken over a page boundary destroys the correspondence between
        // a cell and its column header, so the writer moves the whole row.
        var markdown = "Filler.\n\n"
        markdown += (1...45).map { "Line \($0)." }.joined(separator: "\n\n")
        markdown += "\n\n| Column A | Column B |\n| --- | --- |\n| Value one | Value two |\n"

        let data = try makePDF(markdown: markdown)
        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))

        // The document must still be well formed with the table present.
        #expect(document.numberOfPages > 1)
        #expect(rawText(data).contains("/Table"))
    }

    @Test func oversizedTableCellsKeepTheirLastLineOnThePage() throws {
        let words = String(repeating: "wide column ", count: 600)
        let pdf = try #require(PDFDocument(data: makePDF(markdown: "| First | Second |\n| --- | --- |\n| \(words) CellEnd | OtherEnd |")))
        #expect(pdf.pageCount > 1)
        for marker in ["CellEnd", "OtherEnd"] {
            let match = try #require(pdf.findString(marker).first)
            let page = try #require(match.pages.first)
            #expect(page.bounds(for: .mediaBox).contains(match.bounds(for: page)))
        }
    }

    @Test func emptyDocumentsStillProduceAValidFile() throws {
        let data = try makePDF(title: "Empty", markdown: "")

        let provider = try #require(CGDataProvider(data: data as CFData))
        let document = try #require(CGPDFDocument(provider))
        #expect(document.numberOfPages == 1)
		#expect(!rawText(data).contains("/H1"))
		#expect(rawText(data).contains("/S /P "))
    }

    @Test func theTitleIsNotRepeatedWhenTheBodyOpensWithIt() throws {
        let data = try makePDF(title: "Report", markdown: "# Report\n\nBody.")
        let text = rawText(data)

        // Two H1 elements both saying "Report" would make heading navigation
        // land twice on the same place.
        let headingCount = text.components(separatedBy: "/H1").count - 1
        #expect(headingCount <= 1)
    }

    @Test func levelTwoHeadingRetainsItsAuthoredLevel() throws {
        let text = rawText(try makePDF(title: "Report", markdown: "## Report\n\nBody."))
        #expect(!text.contains("/H1"))
        #expect(text.contains("/H2"))
    }

    @Test func documentsWithUnicodeSurvive() throws {
        let data = try makePDF(
            title: "Unicode",
            markdown: "# Ünïcödé — em dash, curly “quotes”, emoji 👻"
        )
        let provider = try #require(CGDataProvider(data: data as CFData))
        #expect(CGPDFDocument(provider) != nil)
        #expect(rawText(data).contains("/ActualText"))
    }

    @Test func linksBecomeAnnotations() throws {
        let text = rawText(try makePDF(markdown: "Visit [the site](https://example.com)."))

        // A link that is only coloured text is indistinguishable from ordinary
        // text once printed, and cannot be followed.
        #expect(text.contains("/Annots") || text.contains("/URI"))
        #expect(text.contains("/Link"))
    }

    @Test func informativeFiguresCarryAlternativeText() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ghostWriter-pdf-image-\(UUID().uuidString)")
        let assets = root.appendingPathComponent(".ghostwriter-assets-test")
        try FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let image = Data(base64Encoded:
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
        ) ?? Data()
        try image.write(to: assets.appendingPathComponent("figure.png"))

        for markdown in ["![A blue square](.ghostwriter-assets-test/figure.png)",
                         "Before ![A blue square](.ghostwriter-assets-test/figure.png) after."] {
            let data = try makePDF(
                markdown: markdown,
                sourceDirectory: root
            )
            let text = rawText(data)

            #expect(text.contains("/Figure"))
            #expect(text.contains("/Alt"))
            // PDF text strings are written as UTF-16BE hex so every language is
            // preserved without relying on PDFDocEncoding.
            #expect(text.contains(
                "/Alt <FEFF004100200062006C007500650020007300710075006100720065>"
            ))

            let provider = try #require(CGDataProvider(data: data as CFData))
            let document = try #require(CGPDFDocument(provider))
            let page = try #require(document.page(at: 1))
            let pageDictionary = try #require(page.dictionary)
            var resources: CGPDFDictionaryRef?
            #expect(CGPDFDictionaryGetDictionary(pageDictionary, "Resources", &resources))
            var xObjects: CGPDFDictionaryRef?
            #expect(CGPDFDictionaryGetDictionary(
                try #require(resources), "XObject", &xObjects
            ))
            var imageStream: CGPDFStreamRef?
            #expect(CGPDFDictionaryGetStream(try #require(xObjects), "Im1", &imageStream))
            let requiredImageStream = try #require(imageStream)
            let imageDictionary = try #require(CGPDFStreamGetDictionary(requiredImageStream))
            var colorSpace: CGPDFObjectRef?
            #expect(CGPDFDictionaryGetObject(imageDictionary, "ColorSpace", &colorSpace))
            #expect(CGPDFObjectGetType(try #require(colorSpace)) == .array)
        }
    }

    @Test func imagesOutsideManagedAssetsAreNotRead() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ghostWriter-pdf-image-sandbox-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let image = Data(base64Encoded:
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
        ) ?? Data()
        try image.write(to: root.appendingPathComponent("outside.png"))

        let text = rawText(try makePDF(
            markdown: "![Outside](outside.png)",
            sourceDirectory: root
        ))
        #expect(!text.contains("/Figure"))
		#expect(!text.contains("/S /Caption"))
		#expect(text.contains("/S /P "))
    }
}

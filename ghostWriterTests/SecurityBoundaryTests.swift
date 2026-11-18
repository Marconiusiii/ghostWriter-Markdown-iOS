import Foundation
import PDFKit
import Testing
import UIKit
@testable import ghostWriter

struct SecurityBoundaryTests {
    private func root() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("SecurityTests-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private func linkedImage(_ target: String, duplicate: Bool = false) throws -> Data {
        let relationship = """
        <Relationship Id="image" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="\(target)" TargetMode="External"/>
        """
        let document = """
        <w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><w:body><w:p><w:r><w:drawing><a:blip r:link="image"/><a:docPr descr="Map"/></w:drawing></w:r></w:p></w:body></w:document>
        """
        return try WordPackage.create(entries: [
            "word/document.xml": Data(document.utf8),
            "word/_rels/document.xml.rels": Data(("<Relationships>" + relationship + (duplicate ? relationship : "") + "</Relationships>").utf8)
        ])
    }

    @Test func wordLinkedImagesStayInsideTheSourceAndMustBeImages() throws {
        let directory = try root()
        defer { try? FileManager.default.removeItem(at: directory) }
        let source = directory.appendingPathComponent("Source")
        try FileManager.default.createDirectory(at: source, withIntermediateDirectories: true)
        let image = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).pngData { _ in }
        try image.write(to: directory.appendingPathComponent("outside.png"))
        try image.write(to: source.appendingPathComponent("inside.png"))
        try Data("Private text".utf8).write(to: source.appendingPathComponent("secret.png"))
        try FileManager.default.createSymbolicLink(at: source.appendingPathComponent("link.png"), withDestinationURL: directory.appendingPathComponent("outside.png"))
        for target in ["../outside.png", "%2e%2e/outside.png", directory.appendingPathComponent("outside.png").absoluteString, "link.png", "secret.png"] {
            let imported = try WordToMarkdownConverter.importDocument(data: linkedImage(target), sourceDirectory: source, assetDirectoryName: ".ghostwriter-assets-test")
            #expect(imported.assets.isEmpty)
            #expect(imported.markdown.contains("Map"))
        }
        let valid = try WordToMarkdownConverter.importDocument(data: linkedImage("inside.png"), sourceDirectory: source, assetDirectoryName: ".ghostwriter-assets-test")
        #expect(valid.assets.count == 1)
    }

    @Test func duplicateWordRelationshipIDsAreAnError() throws {
        let data = try linkedImage("inside.png", duplicate: true)
        #expect(throws: WordConversionError.invalidPackage) {
            try WordprocessingMLReader.read(data: data)
        }
    }

    @Test func wordXMLRejectsEntitiesAndExcessiveDepth() {
        for text in [
            "<!DOCTYPE root [<!ENTITY a 'expanded'>]><root>&a;</root>",
            String(repeating: "<a>", count: 65) + String(repeating: "</a>", count: 65)
        ] {
            #expect(throws: (any Error).self) {
                try WordXMLTreeParser.parse(Data(text.utf8), partName: "test")
            }
        }
    }

    @Test func wordPackageRejectsFalseUncompressedSize() throws {
        var data = try WordPackage.create(entries: ["word/document.xml": Data(repeating: 65, count: 4096)])
        let signature = Data([0x50, 0x4b, 0x01, 0x02])
        let central = try #require(data.range(of: signature)).lowerBound
        data.replaceSubrange((central + 24)..<(central + 28), with: [1, 0, 0, 0])
        #expect(throws: (any Error).self) {
            try WordPackage.entries(from: data, paths: ["word/document.xml"])
        }
    }

    @Test func wordPackageRejectsIncorrectChecksum() throws {
        var data = try WordPackage.create(entries: ["word/document.xml": Data("Document".utf8)])
        let central = try #require(data.range(of: Data([0x50, 0x4b, 0x01, 0x02]))).lowerBound
        data[central + 16] ^= 1
        #expect(throws: (any Error).self) {
            try WordPackage.entries(from: data, paths: ["word/document.xml"])
        }
    }

    @Test func attachmentSharingRejectsSymbolicLinks() throws {
        let directory = try root()
        defer { try? FileManager.default.removeItem(at: directory) }
        let document = directory.appendingPathComponent("Document.md")
        let access = CoordinatedFileAccess()
        let reference = try DocumentAssets.importAsset(data: Data([1]), originalFileName: "map.png", beside: document)
        let asset = directory.appendingPathComponent(reference).deletingLastPathComponent()
        let privateFile = directory.appendingPathComponent("private.txt")
        try Data("Private".utf8).write(to: privateFile)
        try FileManager.default.createSymbolicLink(at: asset.appendingPathComponent("linked.txt"), withDestinationURL: privateFile)
        #expect(throws: (any Error).self) {
            try DocumentAssets.files(referencedBy: "![Map](\(reference))", beside: document, fileAccess: access)
        }
    }

    @Test func extremeListMarkersRemainOrdinaryText() throws {
        let text = "9223372036854775807. Item"
        #expect(ListMarker(line: text) == nil)
        #expect(PlainTextWriter.write(title: "", markdown: text).contains(text))
        #expect(try TaggedPDFWriter.write(title: "", markdown: text).count > 0)
        #expect(ListMarker(line: "999999999. Item") != nil)
    }

    @Test func proseAndCodeDoNotOwnAttachments() {
        let name = ".ghostwriter-assets-11111111-1111-1111-1111-111111111111"
        #expect(DocumentAssets.directoryNames(in: "Example \(name)/image.png").isEmpty)
        #expect(DocumentAssets.directoryNames(in: "~~~\n![](\(name)/image.png)\n~~~").isEmpty)
        #expect(DocumentAssets.directoryNames(in: "![Map](\(name)/image.png)") == [name])
    }

    @Test func movingASharedAttachmentPreservesTheOtherDocument() throws {
        let directory = try root()
        defer { try? FileManager.default.removeItem(at: directory) }
        let destinationFolder = directory.appendingPathComponent("Moved")
        try FileManager.default.createDirectory(at: destinationFolder, withIntermediateDirectories: true)
        let a = directory.appendingPathComponent("A.md")
        let b = directory.appendingPathComponent("B.md")
        let access = CoordinatedFileAccess()
        let reference = try DocumentAssets.importAsset(data: Data([1]), originalFileName: "map.png", beside: a)
        let markdown = "![Map](\(reference))"
        try access.write(markdown, to: a)
        try access.write(markdown, to: b)
        #expect(try DocumentAssets.directories(for: b, fileAccess: access).isEmpty)
        let moved = destinationFolder.appendingPathComponent("B.md")
        try access.moveItem(at: b, to: moved)
        try DocumentAssets.moveAfterDocumentMove(from: b, to: moved, fileAccess: access)
        #expect(FileManager.default.fileExists(atPath: directory.appendingPathComponent(reference).path))
        #expect(FileManager.default.fileExists(atPath: destinationFolder.appendingPathComponent(reference).path))
    }

    @Test func svgCDATAAndPresentationAttributesCannotHideExternalResources() {
        for content in [
            "<style><![CDATA[@import url(https://example.invalid/style.css);]]></style>",
            "<path fill='url(https://example.invalid/image.svg)'/>"
        ] {
            #expect(!ExportImageResource.isSafeSVG(Data(("<svg xmlns='http://www.w3.org/2000/svg'>" + content + "</svg>").utf8)))
        }
        #expect(ExportImageResource.isSafeSVG(Data("<svg xmlns='http://www.w3.org/2000/svg'><path fill='url(#gradient)'/></svg>".utf8)))
    }

    @Test func unsafeExportLinksKeepTheirText() throws {
        let markdown = "[Danger](javascript:evil) and [Website](https://example.com)"
        let pdf = try #require(PDFDocument(data: TaggedPDFWriter.write(title: "", markdown: markdown)))
        let page = try #require(pdf.page(at: 0))
        #expect(page.string?.contains("Danger") == true)
        #expect(page.annotations.count == 1)
        let word = try MarkdownToWordConverter.convert(title: "", markdown: markdown)
        let entries = try WordPackage.entries(from: word, paths: ["word/_rels/document.xml.rels"])
        let relationships = String(decoding: try #require(entries["word/_rels/document.xml.rels"]), as: UTF8.self)
        #expect(!relationships.contains("javascript:"))
        #expect(relationships.contains("https://example.com"))
    }

    @Test func powerPointDropsUnsafeLinks() throws {
        let data = try PowerPointWriter.write(title: "Notes", markdown: "[Danger](file:///private.txt) [Website](https://example.com)")
        let entries = try WordPackage.entries(from: data, withPrefix: "ppt/slides/_rels/")
        let relationships = entries.values.map { String(decoding: $0, as: UTF8.self) }.joined()
        #expect(!relationships.contains("file:"))
        #expect(relationships.contains("https://example.com"))
    }

    @Test func expiredExportCleanupPreservesRecentFiles() throws {
        let old = try TemporaryExportFiles.directory()
        let recent = try TemporaryExportFiles.directory()
        defer { try? FileManager.default.removeItem(at: old); try? FileManager.default.removeItem(at: recent) }
        let now = Date()
        try FileManager.default.setAttributes([.creationDate: now.addingTimeInterval(-8 * 24 * 60 * 60)], ofItemAtPath: old.path)
        TemporaryExportFiles.removeExpired(now: now)
        #expect(!FileManager.default.fileExists(atPath: old.path))
        #expect(FileManager.default.fileExists(atPath: recent.path))
    }

    @Test func boundedReadAndExportCleanupRespectTheirBoundaries() throws {
        let directory = try root()
        defer { try? FileManager.default.removeItem(at: directory) }
        let original = directory.appendingPathComponent("Original.md")
        try Data(repeating: 65, count: 17).write(to: original)
        #expect(throws: (any Error).self) { try BoundedFile.read(original, maximumBytes: 16) }
        let temporary = try TemporaryExportFiles.directory().appendingPathComponent("Export.md")
        try Data("Export".utf8).write(to: temporary)
        TemporaryExportFiles.finish([original, temporary])
        #expect(FileManager.default.fileExists(atPath: original.path))
        #expect(!FileManager.default.fileExists(atPath: temporary.path))
    }
}

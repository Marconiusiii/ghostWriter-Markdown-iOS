import Foundation
import Testing
@testable import ghostWriter

struct DocumentAssetNamingTests {
	@Test func attachmentsUseReadableNamesAcrossInsertionRenameAndCopy() throws {
		let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
		let files = FileManager.default
		try files.createDirectory(at: root, withIntermediateDirectories: true)
		defer { try? files.removeItem(at: root) }
		let document = root.appendingPathComponent("Café & 東京.md")
		let existing = root.appendingPathComponent("Café-東京-images", isDirectory: true)
		try files.createDirectory(at: existing, withIntermediateDirectories: false)
		let access = CoordinatedFileAccess()
		let data = Data(#"<svg xmlns="http://www.w3.org/2000/svg" width="8" height="8"/>"#.utf8)
		let first = try DocumentAssets.importAsset(data: data, originalFileName: "Red rose.svg", beside: document)
		#expect(first == "Café-東京-images-2/Red-rose.svg")
		try access.write("![Map](\(first))", to: document)
		let second = try DocumentAssets.importAsset(data: data, originalFileName: "Red rose.svg", beside: document)
		#expect(second == "Café-東京-images-2/Red-rose-2.svg")
		let original = "![Map](\(first))\n![Other](\(second))\n\nExample \(first)"
		try access.write(original, to: document)
		let folder = root.appendingPathComponent("Café-東京-images-2", isDirectory: true)
		#expect(DocumentAssetNaming.inventory(folder) == ["Red-rose.svg", "Red-rose-2.svg"])
		#expect(LibraryFolder(fileURL: folder) == nil)
		#expect(LibraryFolder(fileURL: existing) != nil)
		let personal = folder.appendingPathComponent("My notes.txt")
		try access.write("Personal", to: personal)
		let target = root.appendingPathComponent("New Map.md")
		try access.moveItem(at: document, to: target)
		try DocumentAssets.moveAfterDocumentMove(from: document, to: target, fileAccess: access)
		let text = try access.string(at: target)
		#expect(text.hasPrefix("![Map](New-Map-images/Red-rose.svg)"))
		#expect(text.hasSuffix("Example \(first)"))
		#expect(try access.string(at: personal) == "Personal")
		#expect(!files.fileExists(atPath: root.appendingPathComponent("New-Map-images/My notes.txt").path))
		let imported = try DocumentAssets.importedMarkdown(text, from: target, to: root.appendingPathComponent("Copy.md"))
		#expect(imported.assets.count == 2)
		#expect(imported.markdown.hasPrefix("![Map](Copy-images/Red-rose.svg)"))
	}
}

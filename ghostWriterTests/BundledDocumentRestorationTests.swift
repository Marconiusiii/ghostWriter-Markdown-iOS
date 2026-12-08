import Foundation
import Testing
@testable import ghostWriter

@MainActor
struct BundledDocumentRestorationTests {
    @Test(arguments: ["de", "de-CH"])
    func restorationAddsLocalizedCopiesAndPreservesEdits(language: String) async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let bundle = try makeBundle(in: root)
        let store = DocumentStore(directory: root.appendingPathComponent("Library"))
        let welcome = try #require(await store.createDocument(named: WelcomeDocument.name, contents: "My welcome edits"))
        let manual = try #require(await store.createDocument(named: HelpManualDocument.name, contents: "My manual notes"))
        for _ in 0..<2 {
            let result = await BundledDocumentRestoration.restore(in: store, bundle: bundle, preferredLanguages: [language])
            #expect(result.error == nil)
            #expect(result.added.count == 2)
            #expect(!result.added.contains(welcome))
            #expect(!result.added.contains(manual))
            for (url, name) in zip(result.added, [WelcomeDocument.name, HelpManualDocument.name]) {
                #expect(try String(contentsOf: url, encoding: .utf8) == "\(language): \(name)")
            }
        }
        #expect(try String(contentsOf: welcome, encoding: .utf8) == "My welcome edits")
        #expect(try String(contentsOf: manual, encoding: .utf8) == "My manual notes")
        #expect(store.documents.count == 6)
    }

    @Test func missingResourceDoesNotCreateHalfThePair() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let bundle = try makeBundle(in: root, includesManual: false)
        let store = DocumentStore(directory: root.appendingPathComponent("Library"))
        let result = await BundledDocumentRestoration.restore(in: store, bundle: bundle, preferredLanguages: ["de"])
        #expect(result.error != nil)
        #expect(result.added.isEmpty)
        #expect(store.documents.isEmpty)
    }

    @Test func unavailableStorageReportsFailure() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let bundle = try makeBundle(in: root)
        let store = DocumentStore(directory: root.appendingPathComponent("Library"), storageAvailable: false)
        let result = await BundledDocumentRestoration.restore(in: store, bundle: bundle, preferredLanguages: ["de"])
        #expect(result.error != nil)
        #expect(result.added.isEmpty)
    }

    private func makeBundle(in root: URL, includesManual: Bool = true) throws -> Bundle {
        let url = root.appendingPathComponent("Guides.bundle")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        let info: [String: Any] = ["CFBundleIdentifier": "tests.guides.\(UUID().uuidString)",
                                 "CFBundleDevelopmentRegion": "en", "CFBundleLocalizations": ["en", "de", "de-CH"]]
        try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0).write(to: url.appendingPathComponent("Info.plist"))
        for language in ["en", "de", "de-CH"] {
            let folder = url.appendingPathComponent(language + ".lproj")
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for name in [WelcomeDocument.name] + (includesManual ? [HelpManualDocument.name] : []) {
                try "\(language): \(name)".write(to: folder.appendingPathComponent(name + ".md"), atomically: true, encoding: .utf8)
            }
        }
        return try #require(Bundle(url: url))
    }
}

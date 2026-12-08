import Foundation
import Testing
@testable import ghostWriter

@MainActor
struct DocumentBaseStyleTests {
    @Test func stylePersistsAndFollowsRenameAndDuplicate() throws {
        let name = "DocumentBaseStyleTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let root = URL(fileURLWithPath: "/library")
        let first = root.appendingPathComponent("First.md")
        let renamed = root.appendingPathComponent("Renamed.md")
        let duplicate = root.appendingPathComponent("Copy.md")
        let store = DocumentLibraryMetadataStore(defaults: defaults)
        store.useLibraryRoot(root)
        #expect(store.baseStyle(for: first) == .ghostWriter)
        store.setBaseStyle(.none, for: first)
        let reloaded = DocumentLibraryMetadataStore(defaults: defaults)
        reloaded.useLibraryRoot(root)
        #expect(reloaded.baseStyle(for: first) == .none)
        reloaded.migrateMetadata(from: first, to: renamed)
        #expect(reloaded.baseStyle(for: renamed) == .none)
        reloaded.copyMetadata(from: renamed, to: duplicate)
        #expect(reloaded.baseStyle(for: duplicate) == .none)
        reloaded.removeMetadata(for: duplicate)
        #expect(reloaded.baseStyle(for: duplicate) == .ghostWriter)
        #expect(reloaded.baseStyle(for: renamed) == .none)
    }
}

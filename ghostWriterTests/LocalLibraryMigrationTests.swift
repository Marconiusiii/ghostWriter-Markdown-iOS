import Foundation
import Testing
@testable import ghostWriter

struct LocalLibraryMigrationTests {
    private func withLibrary(_ body: (LocalLibraryMigration) throws -> Void) throws {
        let temp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let root = temp.appendingPathComponent("Documents", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: temp) }
        try body(LocalLibraryMigration(root: root, journal: temp.appendingPathComponent("state.json")))
    }

    @Test func freshInstallLeavesDocumentsEmptyAndRespectsFutureFolder() throws {
        try withLibrary { migration in
            #expect(try migration.prepare(cloudSelected: false) == nil)
            #expect(try FileManager.default.contentsOfDirectory(atPath: migration.root.path).isEmpty)
            try FileManager.default.createDirectory(at: migration.legacy, withIntermediateDirectories: true)
            let note = migration.legacy.appendingPathComponent("Personal.md")
            try Data([1]).write(to: note)
            #expect(try migration.prepare(cloudSelected: false) == nil)
            #expect(try Data(contentsOf: note) == Data([1]))
        }
    }

    @Test(arguments: 1...8)
    func resumesAfterEveryMove(interruption: Int) throws {
        try withLibrary { migration in
            let fm = FileManager.default
            for name in ["Recently Deleted", ".assets", "ghostWriter", "Empty"] {
                try fm.createDirectory(at: migration.legacy.appendingPathComponent(name), withIntermediateDirectories: true)
            }
            let files = ["Note.md", ".assets/image.png", "Recently Deleted/.record.json",
                         "Recently Deleted/Old.md", "ghostWriter/More.md", "Style.json"]
            for name in files {
                try Data(name.utf8).write(to: migration.legacy.appendingPathComponent(name))
            }
            let note = migration.root.appendingPathComponent("Note.md")
            try Data("outside".utf8).write(to: note)
            let keys: Set<URLResourceKey> = [.creationDateKey, .contentModificationDateKey]
            let original = try migration.legacy.appendingPathComponent("Note.md").resourceValues(forKeys: keys)
            var count = 0
            #expect(throws: CocoaError.self) {
                try migration.prepare(cloudSelected: false) {
                    count += 1
                    if count == interruption { throw CocoaError(.userCancelled) }
                }
            }
            #expect(try migration.prepare(cloudSelected: false) != nil)
            #expect(try migration.prepare(cloudSelected: false) != nil)
            try migration.finish()
            #expect(try migration.prepare(cloudSelected: false) == nil)
            for name in files {
                #expect(try Data(contentsOf: migration.root.appendingPathComponent(name)) == Data(name.utf8))
            }
            let dates = try note.resourceValues(forKeys: keys)
            #expect(dates.creationDate == original.creationDate)
            #expect(dates.contentModificationDate == original.contentModificationDate)
            #expect(try Data(contentsOf: migration.root.appendingPathComponent("Note 2.md")) == Data("outside".utf8))
            #expect(fm.fileExists(atPath: migration.root.appendingPathComponent("Empty").path))
        }
    }

    @Test func unexpectedCollisionStopsAndCanBeRetried() throws {
        try withLibrary { migration in
            let fm = FileManager.default
            try fm.createDirectory(at: migration.legacy, withIntermediateDirectories: true)
            try Data([1]).write(to: migration.legacy.appendingPathComponent("Note.md"))
            let outside = migration.root.appendingPathComponent("Note.md")
            #expect(throws: (any Error).self) {
                try migration.prepare(cloudSelected: false) {
                    try Data([2]).write(to: outside, options: .withoutOverwriting)
                }
            }
            #expect(try Data(contentsOf: outside) == Data([2]))
            try fm.moveItem(at: outside, to: migration.root.appendingPathComponent("Other.md"))
            #expect(try migration.prepare(cloudSelected: false) != nil)
            #expect(try Data(contentsOf: outside) == Data([1]))
        }
    }

    @Test func preservesUserInboxAndSystemInbox() throws {
        try withLibrary { migration in
            let fm = FileManager.default
            let original = migration.legacy.appendingPathComponent("Inbox")
            let system = migration.root.appendingPathComponent("Inbox")
            for folder in [original, system] {
                try fm.createDirectory(at: folder, withIntermediateDirectories: true)
            }
            try Data([1]).write(to: original.appendingPathComponent("Note.md"))
            try Data([2]).write(to: system.appendingPathComponent("Note.md"))
            let renamed = try #require(try migration.prepare(cloudSelected: false))
            #expect(renamed["Inbox"] == "Inbox 2")
            #expect(try Data(contentsOf: system.appendingPathComponent("Note.md")) == Data([2]))
            #expect(try Data(contentsOf: migration.root.appendingPathComponent("Inbox 2/Note.md")) == Data([1]))
        }
    }

    @MainActor
    @Test func metadataSurvivesRestart() throws {
        try withLibrary { migration in
            let suite = UUID().uuidString
            let defaults = try #require(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            let old = migration.legacy.appendingPathComponent("Notes/One.md").path
            defaults.set([old], forKey: "pinnedDocuments")
            defaults.set(["Notes"], forKey: "excludedCompilationItems")
            defaults.set([old: 16, "Notes/Two.md": 34], forKey: "documentEditingPositions")
            defaults.set([migration.legacy.path: [old]], forKey: "libraryManualOrders")
            let keys = LocalLibraryKeys(legacy: migration.legacy, renamed: [:])
            for _ in 0..<2 {
                DocumentLibraryMetadataStore(defaults: defaults).upgradeLocalKeys(keys)
                EditorPositionStore(defaults: defaults).upgradeLocalKeys(keys)
            }
            let metadata = DocumentLibraryMetadataStore(defaults: defaults)
            let editor = EditorPositionStore(defaults: defaults)
            metadata.useLibraryRoot(migration.root)
            editor.useLibraryRoot(migration.root)
            let note = migration.root.appendingPathComponent("Notes/One.md")
            #expect(metadata.isPinned(note))
            #expect(!metadata.isIncludedInStatistics(note))
            #expect(metadata.manualOrders["."] == ["Notes/One.md"])
            #expect(editor.position(for: note) == 16)
            #expect(editor.position(for: migration.root.appendingPathComponent("Notes/Two.md")) == 34)
        }
    }

    @Test(arguments: [true, false])
    func cloudKeepsUnexpectedLocalContent(hasFile: Bool) throws {
        try withLibrary { migration in
            let deleted = migration.legacy.appendingPathComponent("Recently Deleted")
            try FileManager.default.createDirectory(at: deleted, withIntermediateDirectories: true)
            let file = deleted.appendingPathComponent(".record")
            if hasFile { try Data([1]).write(to: file) }
            #expect(try migration.prepare(cloudSelected: true) == nil)
            #expect(FileManager.default.fileExists(atPath: migration.legacy.path) == hasFile)
            if hasFile { #expect(try Data(contentsOf: file) == Data([1])) }
        }
    }
}

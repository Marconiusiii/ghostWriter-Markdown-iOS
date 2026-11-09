//
//  DocumentLibraryMetadataStoreTests.swift
//  ghostWriterTests
//

import Foundation
import Testing
@testable import ghostWriter

@MainActor
struct DocumentLibraryMetadataStoreTests {

    @Test func fileListVerbosityControlsDatesAndSavedInclusionForFilesAndFolders() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let metadata = makeStore(testDefaults.defaults)
        let root = URL(fileURLWithPath: "/library", isDirectory: true)
        metadata.useLibraryRoot(root)
        let document = Document(url: root.appendingPathComponent("Chapter.md"),
                                created: Date(timeIntervalSince1970: 100),
                                modified: Date(timeIntervalSince1970: 200), byteCount: 10)
        let folder = LibraryFolder(url: root.appendingPathComponent("Notes", isDirectory: true))
        for included in [true, false] {
            if !included {
                metadata.toggleDefaultInclusion(for: document.url)
                metadata.toggleDefaultInclusion(for: folder.url)
            }
            for creation in [true, false] {
                for modified in [true, false] {
                    for status in [true, false] {
                        let options = FileListVerbosity(creationDates: creation,
                                                       modifiedDates: modified,
                                                       compilationStatus: status)
                        let snapshot = LibraryPresentationSnapshot.build(
                            documents: [document], folders: [folder], currentDirectory: root,
                            query: "", searchIndex: .empty,
                            sort: DocumentSort(field: .modified, direction: .descending),
                            metadata: metadata, verbosity: options
                        )
                        let row = snapshot.documents[0]
                        #expect(row.verbosity == options)
                        #expect(row.accessibilityLabel.contains(", created ") == creation)
                        #expect(row.accessibilityLabel.contains(", modified ") == modified)
                        let expected: LibraryCompilationStatus? = status ? (included ? .included : .excluded) : nil
                        #expect(row.compilationStatus == expected)
                        #expect(snapshot.folders[0].compilationStatus == expected)
                        #expect(row.accessibilityLabel.contains("Compilations") == status)
                        #expect(row.accessibilityLabel.contains("Chapter"))
                        if let expected {
                            #expect(row.accessibilityLabel.contains(expected.label))
                            #expect(expected.symbol == (included ? "checkmark.circle" : "minus.circle"))
                        }
                    }
                }
            }
        }
    }

    @Test func libraryPresentationCachesSortedRowsAndFolderCounts() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let metadata = makeStore(testDefaults.defaults)
        let root = URL(fileURLWithPath: "/library", isDirectory: true)
        metadata.useLibraryRoot(root)
        let pinned = Document(
            url: root.appendingPathComponent("Pinned.md"),
            created: Date(timeIntervalSince1970: 100),
            modified: Date(timeIntervalSince1970: 100),
            byteCount: 10
        )
        let recent = Document(
            url: root.appendingPathComponent("Recent.md"),
            created: Date(timeIntervalSince1970: 200),
            modified: Date(timeIntervalSince1970: 200),
            byteCount: 20
        )
        let folder = LibraryFolder(
            url: root.appendingPathComponent("Projects", isDirectory: true)
        )
        let nested = Document(
            url: folder.url.appendingPathComponent("Nested.md"),
            created: Date(timeIntervalSince1970: 300),
            modified: Date(timeIntervalSince1970: 300),
            byteCount: 30
        )
        metadata.togglePin(for: pinned.url)

        let snapshot = LibraryPresentationSnapshot.build(
            documents: [recent, nested, pinned],
            folders: [folder],
            currentDirectory: root,
            query: "",
            searchIndex: .empty,
            sort: DocumentSort(
                field: .modified,
                direction: .descending
            ),
            metadata: metadata
        )

        #expect(snapshot.documents.map(\.document) == [pinned, recent])
        #expect(snapshot.documents.first?.isPinned == true)
        #expect(snapshot.documents.first?.accessibilityLabel.contains("Pinned.md") == false)
        #expect(snapshot.documents.first?.accessibilityLabel.contains("Pinned") == true)
        #expect(snapshot.folders.first?.itemCount == 1)
        #expect(snapshot.currentItemCount == 3)
    }

    @Test func pinStatePersists() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let url = URL(fileURLWithPath: "/tmp/Pinned.md")
        let store = makeStore(testDefaults.defaults)

        store.togglePin(for: url)

        let restored = makeStore(testDefaults.defaults)
        #expect(restored.isPinned(url))
    }

    @Test func openingDatePersists() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let url = URL(fileURLWithPath: "/tmp/Opened.md")
        let date = Date(timeIntervalSince1970: 1_234)
        let store = makeStore(testDefaults.defaults)

        store.recordOpened(url, at: date)

        let restored = makeStore(testDefaults.defaults)
        #expect(restored.lastOpened(url) == date)
    }

    @Test func documentLanguagePersistsAndNormalizes() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let url = URL(fileURLWithPath: "/tmp/Spanish.md")
        let store = makeStore(testDefaults.defaults)

        store.setDocumentLanguage(" es_mx ", for: url)

        let restored = makeStore(testDefaults.defaults)
        #expect(restored.documentLanguage(for: url) == "es-MX")
    }

    @Test func mostRecentlyOpenedDocumentIgnoresMissingHistory() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let store = makeStore(testDefaults.defaults)
        let older = document("/tmp/Older.md")
        let newer = document("/tmp/Newer.md")
        let neverOpened = document("/tmp/Never Opened.md")
        store.recordOpened(
            older.url,
            at: Date(timeIntervalSince1970: 100)
        )
        store.recordOpened(
            newer.url,
            at: Date(timeIntervalSince1970: 200)
        )

        let result = store.mostRecentlyOpenedDocument(
            in: [neverOpened, newer, older]
        )

        #expect(result == newer)
    }

    @Test func mostRecentlyOpenedDocumentReturnsNilWithoutHistory() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let store = makeStore(testDefaults.defaults)

        #expect(
            store.mostRecentlyOpenedDocument(
                in: [document("/tmp/Never Opened.md")]
            ) == nil
        )
    }

    @Test func migrationMovesPinAndOpeningDate() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let oldURL = URL(fileURLWithPath: "/tmp/Before.md")
        let newURL = URL(fileURLWithPath: "/tmp/After.md")
        let date = Date(timeIntervalSince1970: 5_678)
        let store = makeStore(testDefaults.defaults)
        store.togglePin(for: oldURL)
        store.recordOpened(oldURL, at: date)
        store.setDocumentLanguage("es", for: oldURL)

        store.migrateMetadata(from: oldURL, to: newURL)

        #expect(!store.isPinned(oldURL))
        #expect(store.lastOpened(oldURL) == nil)
        #expect(store.isPinned(newURL))
        #expect(store.lastOpened(newURL) == date)
        #expect(store.documentLanguage(for: newURL) == "es")
    }

    @Test func permanentDeletionRemovesAllMetadata() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let url = URL(fileURLWithPath: "/tmp/Deleted.md")
        let store = makeStore(testDefaults.defaults)
        store.togglePin(for: url)
        store.recordOpened(url)
        store.setDocumentLanguage("es", for: url)

        store.removeMetadata(for: url)

        #expect(!store.isPinned(url))
        #expect(store.lastOpened(url) == nil)
        #expect(store.documentLanguage(for: url).isEmpty)
    }

    @Test func metadataFollowsTheDocumentFromLocalStorageToICloud() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let localURL = URL(
            fileURLWithPath: "/local/Documents/ghostWriter/Note.md"
        )
        let cloudURL = URL(
            fileURLWithPath: "/cloud/Documents/Note.md"
        )
        let date = Date(timeIntervalSince1970: 9_876)
        let store = makeStore(testDefaults.defaults)
        store.togglePin(for: localURL)
        store.recordOpened(localURL, at: date)

        store.migrateMetadata(from: localURL, to: cloudURL)

        #expect(store.isPinned(cloudURL))
        #expect(store.lastOpened(cloudURL) == date)
    }

    @Test func legacyAbsolutePathMetadataIsMigrated() {
        let testDefaults = makeDefaults()
        defer { cleanUp(testDefaults) }
        let oldURL = URL(
            fileURLWithPath: "/local/Documents/ghostWriter/Note.md"
        )
        let cloudURL = URL(
            fileURLWithPath: "/cloud/Documents/Note.md"
        )
        testDefaults.defaults.set(
            [oldURL.standardizedFileURL.path],
            forKey: "testPins"
        )
        let store = makeStore(testDefaults.defaults)

        store.migrateMetadata(from: oldURL, to: cloudURL)

        #expect(store.isPinned(cloudURL))
    }

    private func makeStore(_ defaults: UserDefaults) -> DocumentLibraryMetadataStore {
        DocumentLibraryMetadataStore(
            defaults: defaults,
            pinnedStorageKey: "testPins",
            lastOpenedStorageKey: "testLastOpened",
            languageStorageKey: "testDocumentLanguages"
        )
    }

    private func document(_ path: String) -> Document {
        Document(
            url: URL(fileURLWithPath: path),
            created: .distantPast,
            modified: .distantPast,
            byteCount: 0
        )
    }

    private func makeDefaults() -> (defaults: UserDefaults, suiteName: String) {
        let suiteName = "ghostWriterLibraryMetadataTests-\(UUID().uuidString)"
        return (UserDefaults(suiteName: suiteName)!, suiteName)
    }

    private func cleanUp(_ testDefaults: (defaults: UserDefaults, suiteName: String)) {
        testDefaults.defaults.removePersistentDomain(forName: testDefaults.suiteName)
    }
}

extension DocumentLibraryMetadataStoreTests {
    @Test func folderNamingPreferenceFollowsFolderAndCanReturnToAppSetting() {
        let suite = makeDefaults()
        defer { cleanUp(suite) }
        let store = makeStore(suite.defaults)
        let root = URL(fileURLWithPath: "/library", isDirectory: true)
        store.useLibraryRoot(root)
        let old = root.appendingPathComponent("Notes")
        let new = root.appendingPathComponent("Drafts")
        store.setCreationMode(.useTodaysDate, in: old)
        #expect(store.creationMode(in: old.appendingPathComponent("Child")) == nil)
        store.migrateManualOrder(from: old, to: new)
        #expect(store.creationMode(in: old) == nil)
        #expect(store.creationMode(in: new) == .useTodaysDate)
        store.setCreationMode(nil, in: new)
        #expect(store.creationMode(in: new) == nil)
    }
}

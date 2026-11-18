//
//  ghostWriterApp.swift
//  ghostWriter
//
//  Created by Marco Salsiccia on 7/27/26.
//

import SwiftUI
import WebKit

@main
struct ghostWriterApp: App {
    // The store and settings are created once and shared through the
    // environment, so every screen reads the same state.
    @State private var storage: DocumentStorage
    @State private var store: DocumentStore
    @State private var settings = AppSettings()
    @State private var libraryMetadata = DocumentLibraryMetadataStore()
    @State private var supportStore = SupportStore()

    init() {
        Task.detached(priority: .utility) { TemporaryExportFiles.removeExpired() }
        Task { @MainActor in
            await WKWebsiteDataStore.default().removeData(
                ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast
            )
        }
        let storage = DocumentStorage()
        _storage = State(initialValue: storage)
        _store = State(
            initialValue: DocumentStore(
                directory: storage.localDirectory,
                storageAvailable: storage.selectedLocation == .onDevice
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(storage)
                .environment(store)
                .environment(settings)
                .environment(libraryMetadata)
                .environment(supportStore)
                // A theme override applies to the whole app; `nil` means follow
                // the system, which is the default.
                .preferredColorScheme(settings.appearance.colorScheme)
        }
        .commands {
            LibraryCommands()
            EditorFileCommands()
        }
    }
}

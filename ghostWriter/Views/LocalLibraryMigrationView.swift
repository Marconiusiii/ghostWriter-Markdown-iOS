import SwiftUI

struct LocalLibraryMigrationView: View {
    @Environment(DocumentStorage.self) private var storage
    @Environment(DocumentLibraryMetadataStore.self) private var metadata

    var body: some View {
        switch storage.startup {
        case .ready:
            ContentView()
        case .failed(let reason):
            Form {
                Section {
                    Text("Could not update the local library.")
                    Text(reason)
                    Button("Try Again") {
                        Task { await storage.prepareLibrary(metadata: metadata) }
                    }
                    .ghostProminentButtonStyle()
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
        case .pending, .running:
            ProgressView("Updating the local library…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ghostScreen()
                .task { await storage.prepareLibrary(metadata: metadata) }
        }
    }
}

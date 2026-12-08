import SwiftUI

struct FolderRow: View {
    let folder: LibraryFolder
    let itemCount: Int
    var compilationStatus: LibraryCompilationStatus? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(folder.displayName, systemImage: "folder")
                .font(.headline)
                .foregroundStyle(Color.ghostText)
            if let status = compilationStatus {
                Image(systemName: status.symbol)
                    .foregroundStyle(Color.ghostMuted)
                    .accessibilityHidden(true)
            }
            Text(LibraryLocalizedText.itemCount(itemCount))
                .font(.caption)
                .foregroundStyle(Color.ghostMuted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            LibraryLocalizedText.folderDescription(name: folder.displayName, count: itemCount)
                + (compilationStatus.map { ", " + $0.label } ?? "")
        )
    }
}

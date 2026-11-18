import Foundation

nonisolated enum TemporaryExportFiles {
    private static func isManagedDirectory(_ url: URL) -> Bool {
        let root = FileManager.default.temporaryDirectory.standardizedFileURL.resolvingSymlinksInPath()
        let candidate = url.standardizedFileURL.resolvingSymlinksInPath()
        guard candidate.deletingLastPathComponent() == root else { return false }
        let name = candidate.lastPathComponent
        for prefix in ["ghostWriter-Share-", "ghostWriter-Word-", "ghostWriter-Compilation-"] {
            if name.hasPrefix(prefix), UUID(uuidString: String(name.dropFirst(prefix.count))) != nil { return true }
        }
        return false
    }

    static func directory() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ghostWriter-Share-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    static func finish(_ files: [URL]) {
        let directories = Set(files.map { $0.deletingLastPathComponent() })
        for directory in directories where isManagedDirectory(directory) {
            try? FileManager.default.removeItem(at: directory)
        }
    }

    /// Old transfers are expired only at launch, before this process creates any.
    static func removeExpired(now: Date = Date()) {
        let manager = FileManager.default
        guard let files = try? manager.contentsOfDirectory(
            at: manager.temporaryDirectory,
            includingPropertiesForKeys: [.creationDateKey, .isDirectoryKey, .isSymbolicLinkKey]
        ) else { return }
        for file in files where isManagedDirectory(file) {
            guard let values = try? file.resourceValues(forKeys: [.creationDateKey, .isDirectoryKey, .isSymbolicLinkKey]),
                  values.isDirectory == true, values.isSymbolicLink != true,
                  let created = values.creationDate, now.timeIntervalSince(created) > 7 * 24 * 60 * 60 else { continue }
            try? manager.removeItem(at: file)
        }
    }
}

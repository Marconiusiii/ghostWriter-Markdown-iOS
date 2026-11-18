import Foundation
import ImageIO
import UniformTypeIdentifiers

nonisolated enum DocumentAssets {
    private static let directoryPrefix = ".ghostwriter-assets-"

    struct PreparedPhoto: Equatable, Sendable {
        let data: Data
        let fileName: String
    }

    static func newDirectoryName() -> String {
        directoryPrefix + UUID().uuidString.lowercased()
    }

    /// Stores a user-selected resource beside the document and returns the
    /// relative path written into Markdown. Using the same managed-directory
    /// convention as Word import means rename, duplicate, iCloud download, and
    /// deletion already carry the attachment with its document.
    static func importAsset(
        data: Data,
        originalFileName: String,
        beside documentURL: URL,
        fileAccess: CoordinatedFileAccess = CoordinatedFileAccess()
    ) throws -> String {
        guard !data.isEmpty, data.count <= ExportImageResource.maximumBytes else { throw CocoaError(.fileReadTooLarge) }

        let directoryName = newDirectoryName()
        let assetDirectory = directory(named: directoryName, beside: documentURL)
        let fileName = safeFileName(originalFileName)

        do {
            try fileAccess.createDirectory(at: assetDirectory)
            try fileAccess.write(data, to: assetDirectory.appendingPathComponent(fileName))
            return "\(directoryName)/\(fileName)"
        } catch {
            if fileAccess.itemExists(at: assetDirectory) {
                try? fileAccess.removeItem(at: assetDirectory)
            }
            throw error
        }
    }

    /// Keeps photo-library images in formats supported by every structured
    /// export. The native picker can return HEIC and other decodable formats,
    /// so those are converted to JPEG before they enter the document bundle.
    static func preparePhotoAsset(data: Data) throws -> PreparedPhoto {
        guard !data.isEmpty, data.count <= ExportImageResource.maximumBytes,
              let source = CGImageSourceCreateWithData(data as CFData, nil),
              CGImageSourceGetCount(source) > 0,
              let identifier = CGImageSourceGetType(source) as String?,
              let type = UTType(identifier),
              let dimensions = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = dimensions[kCGImagePropertyPixelWidth] as? Double,
              let height = dimensions[kCGImagePropertyPixelHeight] as? Double,
              width > 0, height > 0, width * height <= ExportImageResource.maximumPixels,
              CGImageSourceCreateImageAtIndex(source, 0, nil) != nil else {
            throw CocoaError(.fileReadCorruptFile)
        }

        if type.conforms(to: .png) {
            return PreparedPhoto(data: data, fileName: "photo.png")
        }
        if type.conforms(to: .jpeg) {
            return PreparedPhoto(data: data, fileName: "photo.jpg")
        }

        let converted = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            converted,
            UTType.jpeg.identifier as CFString,
            1,
            nil
        ) else {
            throw CocoaError(.fileWriteUnknown)
        }
        var properties: [CFString: Any] = [
            kCGImageDestinationLossyCompressionQuality: 0.9
        ]
        if let sourceProperties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil)
            as? [CFString: Any],
           let orientation = sourceProperties[kCGImagePropertyOrientation] {
            properties[kCGImagePropertyOrientation] = orientation
        }
        CGImageDestinationAddImageFromSource(
            destination,
            source,
            0,
            properties as CFDictionary
        )
        guard CGImageDestinationFinalize(destination), !converted.isEmpty else {
            throw CocoaError(.fileWriteUnknown)
        }
        return PreparedPhoto(data: converted as Data, fileName: "photo.jpg")
    }

    private static func safeFileName(_ original: String) -> String {
        let name = URL(fileURLWithPath: original).lastPathComponent
        let allowed = CharacterSet.alphanumerics.union(
            CharacterSet(charactersIn: "._-")
        )
        let cleaned = String(name.unicodeScalars.map {
            allowed.contains($0) ? Character($0) : "_"
        })
        return cleaned.isEmpty ? "graphic" : cleaned
    }

    static func directory(
        named name: String,
        beside documentURL: URL
    ) -> URL {
        documentURL.deletingLastPathComponent().appendingPathComponent(
            name,
            isDirectory: true
        )
    }

    static func write(
        _ imported: MarkdownDocumentImport,
        to documentURL: URL,
        fileAccess: CoordinatedFileAccess
    ) throws {
        let assetDirectory = imported.assetDirectoryName.map {
            directory(named: $0, beside: documentURL)
        }
        do {
            if let assetDirectory, !imported.assets.isEmpty {
                try fileAccess.createDirectory(at: assetDirectory)
                for asset in imported.assets {
                    try fileAccess.write(
                        asset.data,
                        to: assetDirectory.appendingPathComponent(asset.fileName)
                    )
                }
            }
            try fileAccess.write(imported.markdown, to: documentURL)
        } catch {
            if let assetDirectory, fileAccess.itemExists(at: assetDirectory) {
                try? fileAccess.removeItem(at: assetDirectory)
            }
            throw error
        }
    }

    static func moveAfterDocumentMove(
        from sourceURL: URL,
        to destinationURL: URL,
        fileAccess: CoordinatedFileAccess
    ) throws {
        let original = try fileAccess.string(at: destinationURL)
        var markdown = original
        var operations: [(source: URL, destination: URL, copied: Bool)] = []
        do {
            for name in directoryNames(in: original) {
                let source = directory(named: name, beside: sourceURL)
                guard fileAccess.itemExists(at: source) else { continue }
                try validateAssetDirectory(source)
                var destination = directory(named: name, beside: destinationURL)
                if source.standardizedFileURL == destination.standardizedFileURL { continue }
                if fileAccess.itemExists(at: destination) {
                    let replacement = newDirectoryName()
                    destination = directory(named: replacement, beside: destinationURL)
                    markdown = rewriteReferences(in: markdown, from: name, to: replacement)
                }
                let shared = try isReferencedByAnotherDocument(name, beside: sourceURL, fileAccess: fileAccess)
                if shared { try fileAccess.copyItem(at: source, to: destination) }
                else { try fileAccess.moveItem(at: source, to: destination) }
                operations.append((source, destination, shared))
            }
            if markdown != original { try fileAccess.write(markdown, to: destinationURL) }
        } catch {
            for operation in operations.reversed() {
                if operation.copied { try? fileAccess.removeItem(at: operation.destination) }
                else { try? fileAccess.moveItem(at: operation.destination, to: operation.source) }
            }
            throw error
        }
    }

    static func copyAfterDocumentCopy(
        from sourceURL: URL,
        to destinationURL: URL,
        fileAccess: CoordinatedFileAccess
    ) throws {
        var markdown = try fileAccess.string(at: destinationURL)
        let originalNames = directoryNames(in: markdown)
        var copiedDirectories: [URL] = []
        do {
            for originalName in originalNames {
                let source = directory(named: originalName, beside: sourceURL)
                guard fileAccess.itemExists(at: source) else { continue }
                try validateAssetDirectory(source)
                let newName = newDirectoryName()
                let destination = directory(named: newName, beside: destinationURL)
                try fileAccess.copyItem(at: source, to: destination)
                copiedDirectories.append(destination)
                markdown = rewriteReferences(
                    in: markdown,
                    from: originalName,
                    to: newName
                )
            }
            try fileAccess.write(markdown, to: destinationURL)
        } catch {
            for directory in copiedDirectories {
                try? fileAccess.removeItem(at: directory)
            }
            throw error
        }
    }

    static func duplicateIntoICloud(
        from sourceURL: URL,
        to destinationURL: URL,
        fileAccess: CoordinatedFileAccess,
        placeItem: (Data, URL) async throws -> Void
    ) async throws {
        var markdown = try fileAccess.string(at: sourceURL)
        var placements: [(data: Data, relativePath: String)] = []
        var directoryNamesToCreate: [String] = []
        for originalName in directoryNames(in: markdown) {
            let sourceDirectory = directory(named: originalName, beside: sourceURL)
            guard fileAccess.itemExists(at: sourceDirectory) else { continue }
            try validateAssetDirectory(sourceDirectory)
            let newName = newDirectoryName()
            directoryNamesToCreate.append(newName)
            let files = try fileAccess.contentsOfDirectory(
                at: sourceDirectory,
                includingPropertiesForKeys: [.isRegularFileKey]
            )
            for file in files where
                (try? file.resourceValues(forKeys: [.isRegularFileKey]))?
                    .isRegularFile == true {
                placements.append((
                    try fileAccess.data(at: file),
                    newName + "/" + file.lastPathComponent
                ))
            }
            markdown = rewriteReferences(
                in: markdown,
                from: originalName,
                to: newName
            )
        }

        var createdDirectories: [URL] = []
        do {
            for name in directoryNamesToCreate {
                let assetDirectory = directory(named: name, beside: destinationURL)
                try fileAccess.createDirectory(at: assetDirectory)
                createdDirectories.append(assetDirectory)
            }
            for placement in placements {
                try await placeItem(
                    placement.data,
                    destinationURL.deletingLastPathComponent()
                        .appendingPathComponent(placement.relativePath)
                )
            }
            try await placeItem(Data(markdown.utf8), destinationURL)
        } catch {
            for directory in createdDirectories {
                try? fileAccess.removeItem(at: directory)
            }
            if fileAccess.itemExists(at: destinationURL) {
                try? fileAccess.removeItem(at: destinationURL)
            }
            throw error
        }
    }

    static func directories(
        for documentURL: URL,
        fileAccess: CoordinatedFileAccess
    ) throws -> [URL] {
        let markdown = try fileAccess.string(at: documentURL)
        return try directoryNames(in: markdown).map {
            directory(named: $0, beside: documentURL)
        }.filter { asset in
            guard fileAccess.itemExists(at: asset) else { return false }
            return try !isReferencedByAnotherDocument(asset.lastPathComponent, beside: documentURL, fileAccess: fileAccess)
        }
    }

    static func files(
        referencedBy markdown: String,
        beside documentURL: URL,
        fileAccess: CoordinatedFileAccess
    ) throws -> [URL] {
        var result: [URL] = []
        for name in directoryNames(in: markdown) {
            let assetDirectory = directory(named: name, beside: documentURL)
            guard fileAccess.itemExists(at: assetDirectory) else { continue }
            try validateAssetDirectory(assetDirectory)
            result += try fileAccess.contentsOfDirectory(
                at: assetDirectory,
                includingPropertiesForKeys: [
                    .isRegularFileKey,
                    .isUbiquitousItemKey,
                    .ubiquitousItemDownloadingStatusKey
                ]
            ).filter { url in
                guard let values = try? url.resourceValues(forKeys: [.isRegularFileKey]) else {
                    return false
                }
                return values.isRegularFile == true
            }
        }
        return result
    }

    private static func validateAssetDirectory(_ directory: URL) throws {
        let keys: Set<URLResourceKey> = [.isSymbolicLinkKey, .isDirectoryKey]
        let values = try directory.resourceValues(forKeys: keys)
        guard values.isDirectory == true, values.isSymbolicLink != true else {
            throw CocoaError(.fileReadInvalidFileName)
        }
        var enumerationError: Error?
        guard let items = FileManager.default.enumerator(
            at: directory, includingPropertiesForKeys: Array(keys),
            errorHandler: { _, error in enumerationError = error; return false }
        ) else { throw CocoaError(.fileReadUnknown) }
        for case let item as URL in items {
            try Task.checkCancellation()
            if try item.resourceValues(forKeys: keys).isSymbolicLink == true {
                throw CocoaError(.fileReadInvalidFileName)
            }
        }
        if let enumerationError { throw enumerationError }
    }

    static func directoryNames(in markdown: String) -> [String] {
        var names: [String] = []
        for image in MarkdownDocumentParser.parse(markdown).images {
            guard let decoded = image.source.removingPercentEncoding,
                  URL(string: decoded)?.scheme == nil, !decoded.hasPrefix("/"),
                  !decoded.contains("\\") else { continue }
            let parts = decoded.split(separator: "/", omittingEmptySubsequences: false)
            guard parts.count >= 2, !parts.contains(".."),
                  let first = parts.first,
                  first.range(of: #"^\.ghostwriter-assets-[a-fA-F0-9-]+$"#, options: .regularExpression) != nil else { continue }
            let name = String(first)
            if !names.contains(name) { names.append(name) }
        }
        return names
    }

    private static func isReferencedByAnotherDocument(
        _ name: String, beside documentURL: URL, fileAccess: CoordinatedFileAccess
    ) throws -> Bool {
        let siblings = try fileAccess.contentsOfDirectory(
            at: documentURL.deletingLastPathComponent(), includingPropertiesForKeys: [.isRegularFileKey]
        )
        for sibling in siblings where sibling.standardizedFileURL != documentURL.standardizedFileURL {
            guard ["md", "markdown", "txt"].contains(sibling.pathExtension.lowercased()) else { continue }
            // Preserve assets if another document cannot currently be inspected,
            // including an iCloud file that has not finished downloading.
            guard let data = try? fileAccess.read(at: sibling, {
                try BoundedFile.read($0, maximumBytes: WordPackage.maximumFileSize)
            }), let text = String(data: data, encoding: .utf8) else { return true }
            if directoryNames(in: text).contains(name) { return true }
        }
        return false
    }

    private static func rewriteReferences(
        in markdown: String,
        from oldName: String,
        to newName: String
    ) -> String {
        markdown
            .replacingOccurrences(of: oldName + "/", with: newName + "/")
            .replacingOccurrences(
                of: encodedPathComponent(oldName) + "/",
                with: encodedPathComponent(newName) + "/"
            )
    }

    private static func encodedPathComponent(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? value
    }
}

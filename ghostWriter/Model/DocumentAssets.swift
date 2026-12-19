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

		let fm = FileManager.default
		let markdown = (try? fileAccess.string(at: documentURL)) ?? ""
		let existing = directoryNames(in: markdown).map { directory(named: $0, beside: documentURL) }.first {
			DocumentAssetNaming.inventory($0) != nil &&
				(try? isReferencedByAnotherDocument($0.lastPathComponent, beside: documentURL, fileAccess: fileAccess)) == false
		}
		let folder = existing ?? directory(named: DocumentAssetNaming.available(for: documentURL), beside: documentURL)
		if existing == nil { try createFolder(folder, fileAccess) }
		do {
			return try fileAccess.write(at: folder) { url in
				let previous = DocumentAssetNaming.inventory(url) ?? []
				guard existing == nil || !previous.isEmpty else { throw CocoaError(.fileWriteUnknown) }
				let used = Set(try fm.contentsOfDirectory(atPath: url.path)).subtracting([DocumentAssetNaming.marker])
				let name = DocumentAssetNaming.filename(originalFileName, used: used.union(previous))
				let file = url.appendingPathComponent(name)
				try data.write(to: file, options: .withoutOverwriting)
				do {
					try DocumentAssetNaming.record(Array(previous.union([name]))).write(
						to: url.appendingPathComponent(DocumentAssetNaming.marker), options: .atomic)
				} catch {
					try? fm.removeItem(at: file)
					throw error
				}
				return "\(folder.lastPathComponent)/\(name)"
			}
		} catch {
			if existing == nil { try? fileAccess.removeItem(at: folder) }
			throw error
		}
	}

	static func createFolder(_ folder: URL, _ access: CoordinatedFileAccess) throws {
		try access.write(at: folder) { url in
			try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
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
		var created = false
		do {
			if let assetDirectory, !imported.assets.isEmpty {
				try createFolder(assetDirectory, fileAccess)
				created = true
				if !DocumentAssetNaming.legacy(assetDirectory.lastPathComponent) {
					try fileAccess.write(DocumentAssetNaming.record(imported.assets.map(\.fileName)),
						to: assetDirectory.appendingPathComponent(DocumentAssetNaming.marker))
				}
                for asset in imported.assets {
                    try fileAccess.write(
                        asset.data,
                        to: assetDirectory.appendingPathComponent(asset.fileName)
                    )
                }
            }
            try fileAccess.write(imported.markdown, to: documentURL)
        } catch {
			if created, let assetDirectory, fileAccess.itemExists(at: assetDirectory) {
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
				guard fileAccess.itemExists(at: source), DocumentAssetNaming.managed(source) else { continue }
				try validateAssetDirectory(source)
				let legacy = DocumentAssetNaming.legacy(name)
				var destination = directory(named: name, beside: destinationURL)
				let renamed = sourceURL.lastPathComponent != destinationURL.lastPathComponent
				if source.standardizedFileURL == destination.standardizedFileURL && (legacy || !renamed) { continue }
				if (!legacy && renamed) || DocumentAssetNaming.exists(destination) {
					let replacement = legacy ? newDirectoryName() : DocumentAssetNaming.available(for: destinationURL)
					destination = directory(named: replacement, beside: destinationURL)
					markdown = try rewriteReferences(in: markdown, from: name, to: replacement)
				}
				let shared = try DocumentAssetNaming.hasExtras(source) || isReferencedByAnotherDocument(
					name, beside: sourceURL, fileAccess: fileAccess, excluding: destinationURL)
				if shared { try DocumentAssetNaming.copyOwned(source, to: destination) }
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
				guard fileAccess.itemExists(at: source), DocumentAssetNaming.managed(source) else { continue }
                try validateAssetDirectory(source)
				let newName = DocumentAssetNaming.available(for: destinationURL)
                let destination = directory(named: newName, beside: destinationURL)
				try DocumentAssetNaming.copyOwned(source, to: destination)
				copiedDirectories.append(destination)
				if DocumentAssetNaming.legacy(originalName) {
					let files = try FileManager.default.contentsOfDirectory(atPath: destination.path)
					try fileAccess.write(DocumentAssetNaming.record(files), to: destination.appendingPathComponent(DocumentAssetNaming.marker))
				}
				markdown = try rewriteReferences(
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
			guard fileAccess.itemExists(at: sourceDirectory), DocumentAssetNaming.managed(sourceDirectory) else { continue }
            try validateAssetDirectory(sourceDirectory)
			let newName = DocumentAssetNaming.available(for: destinationURL, excluding: Set(directoryNamesToCreate))
            directoryNamesToCreate.append(newName)
            let files = try fileAccess.contentsOfDirectory(
                at: sourceDirectory,
                includingPropertiesForKeys: [.isRegularFileKey]
            )
			let inventory = DocumentAssetNaming.inventory(sourceDirectory)
			var names = [String]()
			for file in files where
                (try? file.resourceValues(forKeys: [.isRegularFileKey]))?
                    .isRegularFile == true {
				if let inventory, !inventory.contains(file.lastPathComponent) { continue }
				names.append(file.lastPathComponent)
				placements.append((
                    try fileAccess.data(at: file),
                    newName + "/" + file.lastPathComponent
                ))
            }
			placements.append((try DocumentAssetNaming.record(names), newName + "/" + DocumentAssetNaming.marker))
			markdown = try rewriteReferences(
                in: markdown,
                from: originalName,
                to: newName
            )
        }

        var createdDirectories: [URL] = []
        do {
            for name in directoryNamesToCreate {
                let assetDirectory = directory(named: name, beside: destinationURL)
				try createFolder(assetDirectory, fileAccess)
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
			guard fileAccess.itemExists(at: asset), DocumentAssetNaming.managed(asset),
				try !DocumentAssetNaming.hasExtras(asset) else { return false }
			try validateAssetDirectory(asset)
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
			guard fileAccess.itemExists(at: assetDirectory), DocumentAssetNaming.managed(assetDirectory) else { continue }
            try validateAssetDirectory(assetDirectory)
			let owned = DocumentAssetNaming.inventory(assetDirectory)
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
				return values.isRegularFile == true && (owned?.contains(url.lastPathComponent) ?? true)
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
					DocumentAssetNaming.candidate(String(first)) else { continue }
            let name = String(first)
            if !names.contains(name) { names.append(name) }
        }
        return names
    }

    private static func isReferencedByAnotherDocument(
		_ name: String, beside documentURL: URL, fileAccess: CoordinatedFileAccess, excluding destination: URL? = nil
    ) throws -> Bool {
        let siblings = try fileAccess.contentsOfDirectory(
            at: documentURL.deletingLastPathComponent(), includingPropertiesForKeys: [.isRegularFileKey]
        )
        for sibling in siblings where sibling.standardizedFileURL != documentURL.standardizedFileURL {
			if sibling.standardizedFileURL == destination?.standardizedFileURL { continue }
			guard ["md", "markdown", "mdown", "txt"].contains(sibling.pathExtension.lowercased()) else { continue }
            // Preserve assets if another document cannot currently be inspected,
            // including an iCloud file that has not finished downloading.
            guard let data = try? fileAccess.read(at: sibling, {
                try BoundedFile.read($0, maximumBytes: WordPackage.maximumFileSize)
            }), let text = String(data: data, encoding: .utf8) else { return true }
			if text.localizedCaseInsensitiveContains(name) || text.removingPercentEncoding?.localizedCaseInsensitiveContains(name) == true { return true }
        }
        return false
    }

	// Preserve ordinary authored links. Only copy accessible images from a ghostWriter document.
	static func importedMarkdown(_ text: String, from source: URL, to destination: URL) throws -> MarkdownDocumentImport {
		var assets = [MarkdownImportedAsset]()
		let directory = DocumentAssetNaming.available(for: destination)
		let root = source.deletingLastPathComponent()
		let budget = ExportImageResource.Budget()
		var names = [String: String]()
		let updated = NSMutableString(string: text)
		if !directoryNames(in: text).isEmpty {
			var edits = [(NSRange, String)]()
			for (range, path) in try destinations(text) {
				try Task.checkCancellation()
				if let name = names[path] {
					edits.append((range, name))
					continue
				}
				guard let decoded = path.removingPercentEncoding, let first = decoded.split(separator: "/").first,
					DocumentAssetNaming.candidate(String(first)),
					let image = ExportImageResource.resolveManagedAsset(source: path, sourceDirectory: root, budget: budget)
				else { continue }
				let name = DocumentAssetNaming.filename(image.fileName, used: Set(names.values))
				names[path] = name
				assets.append(MarkdownImportedAsset(fileName: name, data: image.data))
				edits.append((range, name))
			}
			for (range, name) in edits.reversed() {
				updated.replaceCharacters(in: range, with: directory + "/" + name)
			}
		}
		return MarkdownDocumentImport(markdown: updated as String, assets: assets,
			imagesNeedingAlternativeText: 0, assetDirectoryName: assets.isEmpty ? nil : directory)
	}

	static func rewriteReferences(in markdown: String, from oldName: String, to newName: String) throws -> String {
		let rewritten = NSMutableString(string: markdown)
		var changed = false
		for (range, value) in try destinations(markdown).reversed() {
			guard let slash = value.firstIndex(of: "/"),
				String(value[..<slash]).removingPercentEncoding == oldName else { continue }
			rewritten.replaceCharacters(in: range, with: newName + value[slash...])
			changed = true
		}
		guard changed else { throw CocoaError(.fileReadCorruptFile) }
		return rewritten as String
	}

	private static func sources(_ text: String) -> [String] {
		MarkdownDocumentParser.parse(text).images.map(\.source)
	}

	// The parser identifies actual images but doesn't retain source offsets. Tag candidate
	// destinations in a scratch string and parse it again. Code, comments, unused definitions
	// and ordinary links never produce an image token and are left byte-for-byte intact.
	private static func destinations(_ text: String) throws -> [(NSRange, String)] {
		let pattern = #"(?im)!\[(?:\\.|[^\]\\]|\[[^\]]*\])*\]\(<?([^\s)>]+)>?|^[ \t]*\[[^\]\r\n]+\]:[ \t]*(\S+)|<img\b(?:[^>"']|"[^"]*"|'[^']*')*?\s+src\s*=\s*(?:"([^"]+)"|'([^']+)'|([^\s>]+))"#
		let regex = try NSRegularExpression(pattern: pattern)
		let tagged = NSMutableString(string: text)
		let token = "gw" + UUID().uuidString.lowercased()
		var ranges = [String: NSRange]()
		for match in regex.matches(in: text, range: NSRange(location: 0, length: tagged.length)).reversed() {
			guard let range = (1..<match.numberOfRanges).map({ match.range(at: $0) }).first(where: { $0.location != NSNotFound }) else { continue }
			let key = token + String(ranges.count)
			ranges[key] = range
			tagged.replaceCharacters(in: range, with: key)
		}
		let original = sources(text)
		let marked = sources(tagged as String)
		guard original.count == marked.count else { throw CocoaError(.fileReadCorruptFile) }
		var seen = Set<String>()
		return zip(marked, original).compactMap { key, source -> (NSRange, String)? in
			guard let range = ranges[key], seen.insert(key).inserted else { return nil }
			return (range, source)
		}.sorted { $0.0.location < $1.0.location }
	}

}

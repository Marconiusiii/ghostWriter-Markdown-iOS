//
//  DocumentMigration.swift
//  ghostWriter
//
//  Copies and verifies a complete library before removing any source files.
//  A failed copy rolls back everything created during that attempt, leaving the
//  active library unchanged.
//

import Foundation
import CryptoKit

nonisolated struct DocumentMigrationPair: Equatable, Sendable {
    let sourceURL: URL
    let destinationURL: URL
}

nonisolated struct DocumentMigrationResult: Equatable, Sendable {
    let migrated: [DocumentMigrationPair]
    let cleanupFailures: [URL]
}

nonisolated enum DocumentMigrationError: LocalizedError {
    case sameLocation
    case couldNotVerify(String)

    var errorDescription: String? {
        switch self {
        case .sameLocation:
            return String(localized: "The source and destination libraries are the same.")
        case .couldNotVerify(let fileName):
            return String(localized: "ghostWriter could not verify \(fileName) after copying it.")
        }
    }
}

nonisolated final class DocumentMigration {
    private struct MigrationOperation {
        let pair: DocumentMigrationPair
        let sourceDigest: SHA256.Digest
        let destinationDigest: SHA256.Digest?
    }

    private let fileAccess: CoordinatedFileAccess
    private let fileManager: FileManager
    private let placeUbiquitousItem: (Data, URL) throws -> Void

    init(
        fileAccess: CoordinatedFileAccess = CoordinatedFileAccess(),
        fileManager: FileManager = .default,
        placeUbiquitousItem:
            ((Data, URL) throws -> Void)? = nil
    ) {
        self.fileAccess = fileAccess
        self.fileManager = fileManager
        self.placeUbiquitousItem = placeUbiquitousItem ?? {
            try fileAccess.placeUbiquitousItem(data: $0, at: $1)
        }
    }

    func migrate(
        from sourceDirectory: URL,
        to destinationDirectory: URL,
        destinationUsesICloud: Bool = false,
        reusableSourceTemplates: [String: Data] = [:]
    ) throws
        -> DocumentMigrationResult {
        let source = sourceDirectory.resolvingSymlinksInPath().pathComponents
        let destination = destinationDirectory.resolvingSymlinksInPath().pathComponents
        guard !source.starts(with: destination), !destination.starts(with: source) else {
            throw DocumentMigrationError.sameLocation
        }

        let inventory = try fileAccess.migrationInventory(at: sourceDirectory)
        try fileAccess.createDirectory(at: destinationDirectory)
        let sourceDirectories = inventory.folders
        let sourceFiles = inventory.files.sorted {
            $0.standardizedFileURL.path
                .localizedStandardCompare($1.standardizedFileURL.path)
                == .orderedAscending
        }
        var operations: [MigrationOperation] = []
        var createdDestinationDirectories: [URL] = []
        var assetDirectoryRenames: [String: String] = [:]

        for sourceFolder in sourceDirectories
		where DocumentAssetNaming.managed(sourceFolder) {
            let relativeFolderPath = relativePath(
                of: sourceFolder,
                beneath: sourceDirectory
            )
            let proposedDestination = destinationDirectory.appendingPathComponent(
                relativeFolderPath,
                isDirectory: true
            )
            if fileManager.fileExists(atPath: proposedDestination.path) {
                let parent = (relativeFolderPath as NSString).deletingLastPathComponent
				let replacement = DocumentAssetNaming.legacy(sourceFolder.lastPathComponent)
					? DocumentAssets.newDirectoryName()
					: DocumentAssetNaming.available(sourceFolder.lastPathComponent,
						in: proposedDestination.deletingLastPathComponent(),
						excluding: Set(sourceDirectories.map(\.lastPathComponent) + assetDirectoryRenames.values.map { ($0 as NSString).lastPathComponent }))
                assetDirectoryRenames[relativeFolderPath] = parent.isEmpty
                    ? replacement
                    : (parent as NSString).appendingPathComponent(replacement)
            }
        }

        do {
            for sourceFolder in sourceDirectories {
                let relativeFolderPath = mappedRelativePath(
                    relativePath(of: sourceFolder, beneath: sourceDirectory),
                    assetDirectoryRenames: assetDirectoryRenames
                )
                let destinationFolder = destinationDirectory
                    .appendingPathComponent(
                        relativeFolderPath,
                        isDirectory: true
                    )
                guard !CoordinatedFileAccess.isInbox(destinationFolder, in: destinationDirectory) else {
                    throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: destinationFolder.path])
                }
                if fileManager.fileExists(atPath: destinationFolder.path) {
                    guard try fileManager.attributesOfItem(atPath: destinationFolder.path)[.type] as? FileAttributeType == .typeDirectory else {
                        throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: destinationFolder.path])
                    }
                } else {
                    try fileAccess.createDirectory(at: destinationFolder)
                    createdDestinationDirectories.append(destinationFolder)
                }
            }
            for sourceURL in sourceFiles {
                let originalRelativePath = relativePath(
                    of: sourceURL,
                    beneath: sourceDirectory
                )
                let relativePath = mappedRelativePath(
                    originalRelativePath,
                    assetDirectoryRenames: assetDirectoryRenames
                )
                let proposedDestination = destinationDirectory
                    .appendingPathComponent(relativePath)
                guard !CoordinatedFileAccess.isInbox(proposedDestination, in: destinationDirectory) else {
                    throw CocoaError(.fileWriteFileExists, userInfo: [NSFilePathErrorKey: proposedDestination.path])
                }
                let sourceData = try fileAccess.data(at: sourceURL)
				let destinationData = try rewrittenDocumentData(
                    sourceData,
					sourceURL: sourceURL, root: sourceDirectory,
                    assetDirectoryRenames: assetDirectoryRenames
                )

                // A bundled starter document is replaceable only while its
                // source bytes are still pristine. Reusing an existing
                // destination prevents reinstall migrations from creating a
                // numbered Welcome duplicate while preserving any edits that
                // already exist in iCloud.
                if reusableSourceTemplates[originalRelativePath] == sourceData,
                   isRegularFile(at: proposedDestination) {
                    operations.append(
                        MigrationOperation(
                            pair: DocumentMigrationPair(
                                sourceURL: sourceURL,
                                destinationURL: proposedDestination
                            ),
                            sourceDigest: SHA256.hash(data: sourceData),
                            destinationDigest: nil
                        )
                    )
                    continue
                }

                let destinationURL = availableURL(for: proposedDestination)

                try fileAccess.createDirectory(
                    at: destinationURL.deletingLastPathComponent()
                )
                if destinationUsesICloud {
                    try placeUbiquitousItem(
                        destinationData,
                        destinationURL
                    )
                } else {
                    if destinationData == sourceData {
                        try fileAccess.copyItem(
                            at: sourceURL,
                            to: destinationURL
                        )
                    } else {
                        try fileAccess.write(at: destinationURL) {
                            try destinationData.write(to: $0, options: .withoutOverwriting)
                        }
                    }
                }

                guard destinationData
                    == (try fileAccess.data(at: destinationURL)) else {
                    throw DocumentMigrationError.couldNotVerify(
                        sourceURL.lastPathComponent
                    )
                }

                operations.append(
                    MigrationOperation(
                        pair: DocumentMigrationPair(
                            sourceURL: sourceURL,
                            destinationURL: destinationURL
                        ),
                        sourceDigest: SHA256.hash(data: sourceData),
                        destinationDigest: SHA256.hash(data: destinationData)
                    )
                )
            }
        } catch {
            for operation in operations.reversed() {
                guard let digest = operation.destinationDigest else { continue }
                try? fileAccess.removeUnchangedFile(at: operation.pair.destinationURL, matching: digest)
            }
            for directory in createdDestinationDirectories.reversed() {
                try? fileAccess.removeEmptyDirectory(at: directory)
            }
            throw error
        }

        var cleanupFailures: [URL] = []
        for operation in operations {
            do {
                if let digest = operation.destinationDigest {
                    guard try SHA256.hash(data: fileAccess.data(at: operation.pair.destinationURL)) == digest else {
                        throw DocumentMigrationError.couldNotVerify(operation.pair.destinationURL.lastPathComponent)
                    }
                }
                try fileAccess.removeUnchangedFile(at: operation.pair.sourceURL, matching: operation.sourceDigest)
            } catch {
                cleanupFailures.append(operation.pair.sourceURL)
            }
        }

        for sourceFolder in sourceDirectories.reversed() {
            do {
                try fileAccess.removeEmptyDirectory(at: sourceFolder)
            } catch {
                cleanupFailures.append(sourceFolder)
            }
        }

        return DocumentMigrationResult(
            migrated: operations.map(\.pair),
            cleanupFailures: cleanupFailures
        )
    }

    private func relativePath(of fileURL: URL, beneath directoryURL: URL) -> String {
        let rootPath = directoryURL.standardizedFileURL.path
        let filePath = fileURL.standardizedFileURL.path
        let prefix = rootPath.hasSuffix("/") ? rootPath : rootPath + "/"
        guard filePath.hasPrefix(prefix) else {
            return fileURL.lastPathComponent
        }
        return String(filePath.dropFirst(prefix.count))
    }

    private func mappedRelativePath(
        _ relativePath: String,
        assetDirectoryRenames: [String: String]
    ) -> String {
        for oldPath in assetDirectoryRenames.keys.sorted(by: { $0.count > $1.count }) {
            guard let newPath = assetDirectoryRenames[oldPath] else { continue }
            if relativePath == oldPath { return newPath }
            if relativePath.hasPrefix(oldPath + "/") {
                return newPath + relativePath.dropFirst(oldPath.count)
            }
        }
        return relativePath
    }

	private func rewrittenDocumentData(
		_ data: Data, sourceURL: URL, root: URL, assetDirectoryRenames: [String: String]
	) throws -> Data {
		guard Document.isMarkdown(sourceURL), !assetDirectoryRenames.isEmpty else { return data }
		var markdown = String(decoding: data, as: UTF8.self)
		guard markdown.utf8.elementsEqual(data) else { return data }
		let parent = (relativePath(of: sourceURL, beneath: root) as NSString).deletingLastPathComponent
		for (oldPath, newPath) in assetDirectoryRenames where (oldPath as NSString).deletingLastPathComponent == parent {
			let old = (oldPath as NSString).lastPathComponent
			guard DocumentAssets.directoryNames(in: markdown).contains(old) else { continue }
			markdown = try DocumentAssets.rewriteReferences(in: markdown, from: old, to: (newPath as NSString).lastPathComponent)
		}
		return Data(markdown.utf8)
	}

    private func availableURL(for proposedURL: URL) -> URL {
        guard fileManager.fileExists(atPath: proposedURL.path) else {
            return proposedURL
        }

        let directory = proposedURL.deletingLastPathComponent()
        let pathExtension = proposedURL.pathExtension
        let baseName = proposedURL.deletingPathExtension().lastPathComponent
        var counter = 2

        while true {
            var candidate = directory.appendingPathComponent(
                "\(baseName) \(counter)"
            )
            if !pathExtension.isEmpty {
                candidate.appendPathExtension(pathExtension)
            }
            if !fileManager.fileExists(atPath: candidate.path) {
                return candidate
            }
            counter += 1
        }
    }

    private func isRegularFile(at url: URL) -> Bool {
        (try? fileManager.attributesOfItem(atPath: url.path)[.type] as? FileAttributeType) == .typeRegular
    }
}

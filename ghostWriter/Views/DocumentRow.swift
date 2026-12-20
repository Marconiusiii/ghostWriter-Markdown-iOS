//
//  DocumentRow.swift
//  ghostWriter
//
//  One file in the library. LibraryView places this content inside a native NavigationLink
//  that opens the editor and carries the document's accessibility actions.
//
//  The accessibility label is written as a single sentence rather than letting
//  three separate Text views be read as disconnected fragments. Hearing
//  "Meeting notes, modified yesterday, created 3 March" is far better than
//  "Meeting notes" then "yesterday" then "3 March" with no idea which is which.
//

import SwiftUI

struct FileListVerbosity: Equatable {
    var creationDates = true
    var modifiedDates = true
    var compilationStatus = true
}

enum LibraryCompilationStatus: Equatable {
    case included, excluded

    var label: String {
        self == .included ? String(localized: "Included in Compilations") : String(localized: "Excluded from Compilations")
    }

    var symbol: String {
        self == .included ? "checkmark.circle" : "minus.circle"
    }
}

struct LibraryDocumentPresentation: Identifiable, Equatable {
    let document: Document
    let isPinned: Bool
	let included: Bool
	let inclusionActionLabel: String
    let verbosity: FileListVerbosity
    let compilationStatus: LibraryCompilationStatus?
    let modifiedDescription: String
    let createdDescription: String
    let accessibilityLabel: String
    let accessibilityHint: String

	var id: URL { document.id }

    init(document: Document, isPinned: Bool, verbosity: FileListVerbosity = .init(), included: Bool = true) {
		self.included = included
		self.inclusionActionLabel = DocumentLibraryMetadataStore.inclusionActionLabel(included: included)
        self.verbosity = verbosity
        self.compilationStatus = verbosity.compilationStatus ? (included ? .included : .excluded) : nil
        self.document = document
        self.isPinned = isPinned
        self.modifiedDescription = DateFormatting.short(document.modified)
        self.createdDescription = DateFormatting.short(document.created)

        let pinDescription = isPinned ? "Pinned, " : ""
        let statusDescription = document.availability.statusDescription
            .map { ", \($0)" } ?? ""
        var label = "\(pinDescription)\(document.displayName)"
        if verbosity.modifiedDates { label += ", modified \(DateFormatting.spoken(document.modified))" }
        if verbosity.creationDates { label += ", created \(DateFormatting.spoken(document.created))" }
        if let compilationStatus { label += ", \(compilationStatus.label)" }
        self.accessibilityLabel = label + statusDescription
        self.accessibilityHint = document.availability.isAvailable
            ? "Opens in the editor"
            : "Downloads this document and opens it when ready"
    }
}

struct LibraryFolderPresentation: Identifiable, Equatable {
    let folder: LibraryFolder
    let itemCount: Int
	let compilationStatus: LibraryCompilationStatus?
	let inclusionActionLabel: String
	let accessibilityLabel: String

	init(folder: LibraryFolder, itemCount: Int, included: Bool, showStatus: Bool) {
		self.folder = folder
		self.itemCount = itemCount
		self.compilationStatus = showStatus ? (included ? .included : .excluded) : nil
		self.inclusionActionLabel = DocumentLibraryMetadataStore.inclusionActionLabel(included: included)
		self.accessibilityLabel = LibraryLocalizedText.folderDescription(name: folder.displayName, count: itemCount)
			+ (compilationStatus.map { ", " + $0.label } ?? "")
	}

    var id: URL { folder.url }
}

// Group once per store revision. A folder visit only needs its own children.
struct LibraryDirectoryIndex {
	let documents: [URL: [Document]]
	let folders: [URL: [LibraryFolder]]

	init(documents: [Document], folders: [LibraryFolder]) {
		self.documents = Dictionary(grouping: documents) {
			$0.id.deletingLastPathComponent().standardizedFileURL
		}
		self.folders = Dictionary(grouping: folders) {
			$0.url.deletingLastPathComponent().standardizedFileURL
		}
	}

	func count(in folder: URL) -> Int {
		documents[folder, default: []].count + folders[folder, default: []].count
	}
}

enum LibraryManualRow: Identifiable, Equatable {
	case document(LibraryDocumentPresentation)
	case folder(LibraryFolderPresentation)

	var id: URL {
		switch self {
		case .document(let row): row.id
		case .folder(let row): row.id
		}
	}

	var url: URL {
		switch self {
		case .document(let row): row.document.url
		case .folder(let row): row.folder.url
		}
	}

	var isPinned: Bool {
		if case .document(let row) = self { return row.isPinned }
		return false
	}
}

struct LibraryPresentationSnapshot: Equatable {
	static let empty = LibraryPresentationSnapshot(documents: [], folders: [], currentItemCount: 0)

	let documents: [LibraryDocumentPresentation]
	let folders: [LibraryFolderPresentation]
	let currentItemCount: Int
	let manualOrder: [URL]
	let pinnedRows: [LibraryManualRow]
	let unpinnedRows: [LibraryManualRow]
	let directoryActionLabel: String

	init(documents: [LibraryDocumentPresentation], folders: [LibraryFolderPresentation],
		currentItemCount: Int, manualOrder: [URL] = [], directoryActionLabel: String = "") {
		self.documents = documents
		self.folders = folders
		self.currentItemCount = currentItemCount
		self.manualOrder = manualOrder
		self.directoryActionLabel = directoryActionLabel
		var pinned = [LibraryManualRow]()
		var unpinned = [LibraryManualRow]()
		if !manualOrder.isEmpty {
			var rows = [URL: LibraryManualRow]()
			for row in folders { rows[row.folder.url] = .folder(row) }
			for row in documents { rows[row.document.url] = .document(row) }
			for url in manualOrder {
				guard let row = rows[url] else { continue }
				if row.isPinned { pinned.append(row) } else { unpinned.append(row) }
			}
		}
		pinnedRows = pinned
		unpinnedRows = unpinned
	}

	func replacingDocument(_ document: Document) -> Self {
		guard let index = documents.firstIndex(where: { $0.id == document.id }) else { return self }
		let row = documents[index]
		var updated = documents
		updated[index] = LibraryDocumentPresentation(document: document, isPinned: row.isPinned,
			verbosity: row.verbosity, included: row.included)
		var order = manualOrder
		if row.document.url != document.url, let position = order.firstIndex(of: row.document.url) {
			order[position] = document.url
		}
		return Self(documents: updated, folders: folders, currentItemCount: currentItemCount,
			manualOrder: order, directoryActionLabel: directoryActionLabel)
	}

	static func build(
		documents: [Document], including editorDocument: Document? = nil,
		folders: [LibraryFolder], currentDirectory: URL, query: String,
		searchIndex: DocumentSearchIndex, sort: DocumentSort,
		metadata: DocumentLibraryMetadataStore, verbosity: FileListVerbosity = .init()
	) -> Self {
		build(index: LibraryDirectoryIndex(documents: documents, folders: folders),
			including: editorDocument, currentDirectory: currentDirectory, query: query,
			searchIndex: searchIndex, sort: sort, metadata: metadata, verbosity: verbosity)
	}

	static func build(
		index: LibraryDirectoryIndex, including editorDocument: Document? = nil,
		currentDirectory: URL, query: String, searchIndex: DocumentSearchIndex,
		sort: DocumentSort, metadata: DocumentLibraryMetadataStore, verbosity: FileListVerbosity
	) -> Self {
		let directory = currentDirectory.standardizedFileURL
		var children = index.documents[directory, default: []]
		let folders = index.folders[directory, default: []]
		// A newly created document may precede the next store scan.
		if let editorDocument, editorDocument.id.deletingLastPathComponent().standardizedFileURL == directory {
			if let position = children.firstIndex(where: { $0.id == editorDocument.id }) {
				if children[position] != editorDocument { children[position] = editorDocument }
			} else {
				children.append(editorDocument)
			}
		}

		let matches = children.filter {
			query.isEmpty || searchIndex.matches(documentURL: $0.url, displayName: $0.displayName, query: query)
		}
		let visibleFolders = folders.filter {
			query.isEmpty || $0.displayName.localizedCaseInsensitiveContains(query)
		}.sorted { $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending }
		let folderRows = visibleFolders.map {
			LibraryFolderPresentation(folder: $0, itemCount: index.count(in: $0.url),
				included: metadata.isIncludedByDefault($0.url), showStatus: verbosity.compilationStatus)
		}

		// Order the mixed list once. Preserve the original interleaving for drag moves.
		let pinnedIDs = Set(matches.lazy.filter { metadata.isPinned($0.url) }.map(\.id))
		let order: [URL]
		let sorted: [Document]
		if sort.field == .manual {
			order = metadata.manuallyOrdered(visibleFolders.map(\.url) + matches.map(\.url))
			let byURL = Dictionary(uniqueKeysWithValues: matches.map { ($0.url, $0) })
			sorted = order.compactMap { byURL[$0] }
		} else {
			order = []
			sorted = sort.sorted(matches, metadata: metadata, pinnedIDs: pinnedIDs)
		}
		var documentRows = sorted.map {
			LibraryDocumentPresentation(document: $0, isPinned: pinnedIDs.contains($0.id),
				verbosity: verbosity, included: metadata.isIncludedByDefault($0.url))
		}
		if sort.field == .manual {
			documentRows = documentRows.filter(\.isPinned) + documentRows.filter { !$0.isPinned }
		}
		return Self(documents: documentRows, folders: folderRows, currentItemCount: children.count + folders.count,
			manualOrder: order, directoryActionLabel: metadata.inclusionActionLabel(for: directory))
	}
}

struct DocumentRow: View {
    let presentation: LibraryDocumentPresentation
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            titleLayout {
                Text(presentation.document.displayName)
                    .font(.headline)
                    .foregroundStyle(Color.ghostText)

                if presentation.isPinned {
                    Label("Pinned", systemImage: "pin.fill")
                        .font(.caption)
                        .foregroundStyle(Color.ghostAccent)
                }
            }

            metadataLayout {
                if presentation.verbosity.modifiedDates {
                    Label(presentation.modifiedDescription, systemImage: "pencil")
                }
                if presentation.verbosity.creationDates {
                    Label(presentation.createdDescription, systemImage: "calendar")
                }
                if let status = presentation.compilationStatus {
                    Image(systemName: status.symbol)
                        .accessibilityHidden(true)
                }
            }
            .font(.caption)
            .foregroundStyle(Color.ghostMuted)
            .labelStyle(.titleAndIcon)

            if let status = presentation.document.availability.statusDescription {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(Color.ghostMuted)
            }
        }
        .padding(.vertical, 4)
        // LibraryView supplies the label and hint on the native NavigationLink.
    }

    private var metadataLayout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            return AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
        }
        return AnyLayout(HStackLayout(spacing: 12))
    }

    private var titleLayout: AnyLayout {
        if dynamicTypeSize.isAccessibilitySize {
            return AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
        }
        return AnyLayout(HStackLayout(spacing: 8))
    }
}

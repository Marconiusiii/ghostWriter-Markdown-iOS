//
//  LibraryView.swift
//  ghostWriter
//
//  The home screen.
//
//  Everything here is laid out top to bottom in the order it should be read:
//  the app heading first, then Settings, then the sort and search controls
//  together, then the document list. There is no navigation title and no
//  `.searchable` modifier, because both place chrome outside the view's own
//  order — the navigation bar is read before the content regardless of where it
//  appears in code, and `.searchable` puts the field wherever the system likes.
//  Building these as ordinary views is what makes reading order match code
//  order without a single accessibility ordering trick.
//

import Combine
import SwiftUI
import UIKit
import UniformTypeIdentifiers

// Each list observes its own rows. Looking up an editor's originating directory
// must not invalidate every list in the navigation stack.
@Observable
private final class LibraryDirectoryRows {
	var snapshot = LibraryPresentationSnapshot.empty
	var hasHelpManual = false
	@ObservationIgnored var visibleFolderLinks: Set<URL> = []
}

private enum LibraryRoute: Hashable {
	case folder(URL)
	case document(URL)
}

@Observable
private final class LibraryNavigation {
	let iCloudMonitor = ICloudDocumentMonitor()
	let welcomeExperience = WelcomeExperience()
	let newDocumentRequests = PassthroughSubject<Void, Never>()
	var newDocumentEnabled = false
	var path: [LibraryRoute] = []
	var searchIndex = DocumentSearchIndex.empty
	var searchIndexRevision = 0
	var openedDocument: DocumentSession?
	var renderingSession: RenderedDocumentSession?
	// Only a visible directory records its path. Documents and sheets leave it
	// intact, and recording it never invalidates a view or changes navigation.
	@ObservationIgnored var presentedDirectoryPath: [LibraryRoute] = []

	// The parent may reactivate before or after its child disappears. Keep
	// both events outside view observation and consume them only at the link.
	let folderDepartures = PassthroughSubject<Void, Never>()
	@ObservationIgnored private var departedFolder: URL?
	@ObservationIgnored private var returningFolder: URL?

	func folderDidDisappear(_ url: URL) {
		guard documentID == nil, folder == url || !path.contains(.folder(url)) else { return }
		guard presentedDirectoryPath.last == .folder(url) || returningFolder == url else { return }
		departedFolder = url
		folderDepartures.send(())
	}

	func takeFolderReturn(in directory: URL?, visibleLinks: Set<URL>) -> URL? {
		guard documentID == nil, folder == directory, path == presentedDirectoryPath,
			let child = returningFolder, departedFolder == child,
			visibleLinks.contains(child) else { return nil }
		clearFolderReturn()
		return child
	}

	func clearFolderReturn() {
		departedFolder = nil
		returningFolder = nil
	}

	func folderEntryTarget(for directory: URL?) -> URL? {
		guard documentID == nil, folder == directory else { return nil }
		let previous = presentedDirectoryPath
		guard previous != path else { return nil }
		presentedDirectoryPath = path

		if previous.count == path.count + 1, previous.starts(with: path),
			case let .folder(child) = previous.last {
			returningFolder = child
			return nil
		}
		clearFolderReturn()
		return path.count == previous.count + 1 && path.starts(with: previous) ? directory : nil
	}

	@ObservationIgnored var presentations: [URL?: LibraryDirectoryRows] = [:]
	@ObservationIgnored var indexedSources: [DocumentSearchSource]?
	@ObservationIgnored private var cachedIndex: (revision: Int, index: LibraryDirectoryIndex)?

	func index(for store: DocumentStore) -> LibraryDirectoryIndex {
		let revision = store.libraryPresentationRevision
		if let cachedIndex, cachedIndex.revision == revision { return cachedIndex.index }
		let index = LibraryDirectoryIndex(documents: store.documents, folders: store.folders)
		cachedIndex = (revision, index)
		return index
	}

	var documentID: URL? {
		if case let .document(id) = path.last { return id }
		return nil
	}

	var folder: URL? {
		for case let .folder(url) in path.reversed() { return url }
		return nil
	}
}

struct LibraryView: View {
	@State private var navigation = LibraryNavigation()

	var body: some View {
		LibraryDirectoryView(navigation: navigation, folderScreen: nil)
	}
}

private struct LibraryDirectoryView: View {
	@Bindable var navigation: LibraryNavigation
	let folderScreen: LibraryFolderScreen?
	private var currentFolderURL: URL? { folderScreen?.url }

    @Environment(DocumentStorage.self) private var storage
    @Environment(DocumentStore.self) private var store
    @Environment(AppSettings.self) private var settings
    @Environment(DocumentLibraryMetadataStore.self) private var libraryMetadata
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled

	private var iCloudMonitor: ICloudDocumentMonitor { navigation.iCloudMonitor }
    @State private var searchText = ""
    @State private var libraryEditMode = EditMode.inactive
    @State private var creationSettingsFolder: LibraryFolder?
    @State private var countFolder: LibraryFolder?
    @State private var countDocument: Document?
    @State private var itemOrigin: URL?
    @State private var compilationFolder: LibraryFolder?
    @State private var pendingHTMLCopyConfirmation = false
    @State private var copyStatusMessage = ""
    @State private var copyStatusTask: Task<Void, Never>?
    @State private var showingSettings = false
    @State private var showingRecentlyDeleted = false
    @State private var renamingDocument: Document?
    @State private var pendingDeletion: Document?
    @State private var pendingRename: LibraryItem?
    @State private var newName = ""
    @State private var shareItems: [Any] = []
    @State private var showingShare = false
    @State private var showingNewDocument = false
    @State private var showingNewFolder = false
    @State private var showingImporter = false
    @State private var showingPowerPointImportOptions = false
    @State private var pendingImportURLs: [URL] = []
    @State private var pendingImportDestination: URL?
    @State private var pendingImportOptions: PowerPointImportOptions?
    @State private var pendingImportAccess: [URL] = []
    @State private var isImporting = false
    @State private var importNotice: String?
	@State private var importedDocumentToOpen: Document?
    @State private var configuredStorageLocation: DocumentStorageChoice?
    @State private var renamingFolder: LibraryFolder?
    @State private var pendingFolderDeletion: LibraryFolder?
    @State private var movingItem: LibraryItem?
    @State private var appLaunchActionGate = AppLaunchActionGate()
	private var welcomeExperience: WelcomeExperience { navigation.welcomeExperience }
    @State private var showingWelcome = false
    @State private var pendingHelpManual = false
    @State private var preparingHelpManual = false
    @State private var welcomeDocumentURL: URL?
    @State private var welcomePreparationFailed = false
    @State private var isPreparingWelcomeDocument = false
    @State private var welcomeDismissalAction: WelcomeDismissalAction?
	@State private var directoryRows = LibraryDirectoryRows()
	@State private var preparedIdentity: LibraryPresentationIdentity?
	private var libraryPresentation: LibraryPresentationSnapshot { directoryRows.snapshot }
    @State private var searchAnnounceTask: Task<Void, Never>?
    @State private var libraryActivityTask: Task<Void, Never>?
    @State private var documentOpenTask: Task<Void, Never>?
    @State private var openingDocumentURL: URL?
    @State private var pendingDocumentActions:
        [URL: PendingDocumentAction] = [:]
    @State private var downloadTasks:
        [URL: Task<Void, Never>] = [:]
    @FocusState private var searchFocused: Bool
    @AccessibilityFocusState(for: .voiceOver) private var focusedLibraryItem: URL?
    @AccessibilityFocusState(for: .voiceOver) private var focusedLibraryButton: LibraryButton?
    @State private var submittedDocumentName = false

    private enum LibraryButton: Hashable {
        case settings, newDocument, newFolder, importDocument, deleted
    }

    private enum PendingDocumentAction {
        case open
        case render
        case share
        case duplicate
    }

    private enum WelcomeDismissalAction {
        case explore(URL)
        case library
    }

    private struct LibraryPresentationIdentity: Equatable {
        let storeRevision: Int
        let metadataRevision: Int
        let searchIndexRevision: Int
        let directory: URL
        let query: String
        let sort: DocumentSort
        let calendarDay: Date
        let verbosity: FileListVerbosity
    }

	private var directoryList: some View {
		List {
			header
			if isImporting { ProgressView("Importing documents…").ghostRows() }
			documentArea
			if currentFolderURL == nil,
				!directoryRows.hasHelpManual,
				trimmedSearch.isEmpty || "ghostWriter Help Manual".localizedCaseInsensitiveContains(trimmedSearch) {
				Button(action: openHelpManualFromLibrary) {
					Text("ghostWriter Help Manual").ghostLibraryRowLabel()
				}
				.disabled(preparingHelpManual)
				.listRowInsets(EdgeInsets())
				.ghostRows()
			}
			if canReorder || libraryEditMode.isEditing {
				FileOrderEditButton(editMode: $libraryEditMode, libraryRow: true)
					.listRowInsets(EdgeInsets())
			}
			list
		}
		.environment(\.editMode, $libraryEditMode)
		.listStyle(.plain)
		.listRowSpacing(0)
		.environment(\.defaultMinListRowHeight, 44)
		.ghostColumn(maxWidth: 920)
		.ghostScreen()
		// The heading below is the screen's title, so the bar is hidden
		// rather than duplicating it above the content.
		.navigationBarHidden(true)
		.task(id: libraryIsActive) {
			guard !Task.isCancelled, libraryIsActive else { return }
			if let heading = navigation.folderEntryTarget(for: currentFolderURL) {
				if voiceOverEnabled { focusedLibraryItem = heading }
			} else {
				restoreDepartedFolder()
			}
		}
		.onReceive(navigation.folderDepartures) { _ in
			restoreDepartedFolder()
		}
		.onReceive(navigation.newDocumentRequests) { _ in
			guard canUseLibraryCommands else { return }
			newDocument()
		}
	}

	// Only the root owns the stack, storage monitor, launch actions and index.
	// Each directory keeps its own List, search, edit mode and sheet bindings.
	private var libraryStack: some View {
		NavigationStack(path: $navigation.path) {
			directoryList
				.navigationDestination(for: LibraryRoute.self) { route in
					switch route {
					case .folder(let url):
						LibraryFolderDestination(url: url, onDeparture: navigation.folderDidDisappear) { screen in
							LibraryDirectoryView(navigation: navigation, folderScreen: screen)
						}
					case .document(let id):
						let folder = navigation.folder
						LibraryDocumentDestination(
							url: destinationURL(for: id, in: folder),
							preparedSession: navigation.openedDocument,
							renderingSession: navigation.renderingSession,
							prepareForClose: { await prepareLibraryRowForEditorReturn($0, in: folder) }
						)
					}
				}
		}
		// Publish once per stack. A covered directory must never clear its child's command.
		.focusedSceneValue(\.newLibraryDocument, navigation.documentID == nil
			&& navigation.newDocumentEnabled
			? navigation.newDocumentRequests : nil)
		.onChange(of: navigation.openedDocument?.id) { _, id in
			guard let id, navigation.documentID == nil else { return }
			navigation.path.append(.document(id))
		}
		.onChange(of: navigation.documentID) { _, document in
			if document != nil {
				navigation.clearFolderReturn()
				suspendLibraryActivityForDocumentPresentation()
			} else {
				navigation.openedDocument = nil
				navigation.renderingSession = nil
				libraryActivityTask = Task {
					await resumeLibraryActivityAfterDocumentPresentation()
				}
			}
		}
		.onChange(of: navigation.path) { old, path in
			guard old.count > path.count, case .folder = old.last else { return }
			let folders = Set(path.compactMap { route -> URL? in
				if case let .folder(url) = route { return url }
				return nil
			})
			navigation.presentations = navigation.presentations.filter { folder, _ in
				folder.map(folders.contains) ?? true
			}
		}
		.onAppear {
			if settings.renderSoundEnabled {
				RenderSound.shared.prepare()
			}
			if welcomeExperience.shouldPresent {
				showingWelcome = true
			}
		}
		.onChange(of: settings.renderSoundEnabled) { _, isEnabled in
			if isEnabled {
				RenderSound.shared.prepare()
			}
		}
		.task(id: storage.selectedLocation) {
			await configureSelectedStorage()
		}
		.onChange(of: iCloudMonitor.revision) { _, _ in
			guard navigation.documentID == nil,
					storage.selectedLocation == .iCloud else { return }
			libraryActivityTask?.cancel()
			libraryActivityTask = Task {
				await store.applyICloudSnapshotAsynchronously(
					iCloudMonitor.snapshots
				)
				guard !Task.isCancelled, navigation.documentID == nil else { return }
				await prepareWelcomeDocumentIfNeeded()
				performAppLaunchBehaviorIfReady()
			}
		}
		.task(id: navigation.documentID == nil ? store.libraryPresentationRevision : nil) {
			guard navigation.documentID == nil else { return }
			let sources = searchSources
			guard navigation.indexedSources != sources else { return }
			let buildTask = Task.detached(priority: .utility) {
				DocumentSearchIndex.build(from: sources)
			}
			let rebuilt = await withTaskCancellationHandler {
				await buildTask.value
			} onCancel: {
				buildTask.cancel()
			}
			guard !Task.isCancelled, navigation.documentID == nil else { return }
			navigation.indexedSources = sources
			navigation.searchIndex = rebuilt
			navigation.searchIndexRevision &+= 1
		}
		.onChange(of: scenePhase) { _, phase in
			if phase == .active, navigation.documentID == nil {
				libraryActivityTask?.cancel()
				libraryActivityTask = Task {
					await configureSelectedStorage()
				}
			}
		}
		.fullScreenCover(isPresented: $showingWelcome, onDismiss: {
			finishWelcomeDismissal()
		}) {
			WelcomeView(
				documentReady: welcomeDocumentURL != nil,
				preparationFailed: welcomePreparationFailed,
				onExplore: exploreWelcomeDocument,
				onContinue: continueFromWelcome
			)
		}
	}

	@ViewBuilder private var browser: some View {
		if currentFolderURL == nil {
			libraryStack
		} else {
			directoryList
		}
	}

	var body: some View {
		browser
		// Inactive directories report nil and cannot overwrite the active directory's availability.
		.onChange(of: libraryIsActive ? canUseLibraryCommands : nil, initial: true) { _, enabled in
			guard let enabled, libraryIsActive, navigation.newDocumentEnabled != enabled else { return }
			navigation.newDocumentEnabled = enabled
		}
		.onChange(of: searchText) { _, _ in
			libraryEditMode = .inactive
			scheduleSearchAnnouncement()
		}
		.onChange(of: navigation.searchIndexRevision) { _, _ in
			if libraryIsActive, !trimmedSearch.isEmpty { scheduleSearchAnnouncement() }
		}
		.onChange(of: store.libraryPresentationRevision) { _, _ in
			if libraryIsActive { completePendingDocumentActions() }
		}
		.onChange(of: libraryIsActive) { _, active in
			if active {
				completePendingDocumentActions()
			} else {
				searchAnnounceTask?.cancel()
				libraryEditMode = .inactive
			}
		}
		.task(id: libraryIsActive ? libraryPresentationIdentity : nil) {
			guard !Task.isCancelled else { return }
			rebuildLibraryPresentation()
		}
		.onChange(of: currentDirectory) { _, _ in
			libraryEditMode = .inactive
		}
        .onChange(of: currentSort) { _, _ in libraryEditMode = .inactive }
        .sheet(item: $creationSettingsFolder, onDismiss: restoreItemFocus) { folder in
            NavigationStack {
                Form {
                    FolderCreationPicker(selection: Binding(
                        get: { libraryMetadata.creationMode(in: folder.url) },
                        set: { libraryMetadata.setCreationMode($0, in: folder.url) }
                    ))
                }
                .ghostScreen()
                .navigationTitle("New document settings")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { creationSettingsFolder = nil }
                    }
                    .ghostToolbarItem()
                }
            }
        }
        .sheet(item: $countFolder, onDismiss: restoreItemFocus) { folder in FolderCountView(folder: folder) }
        .sheet(item: $countDocument, onDismiss: restoreItemFocus) { document in
            DocumentCountView(document: document)
        }
        .sheet(item: $compilationFolder, onDismiss: finishCompilationPresentation) { folder in
            CompilationExportView(directory: folder.url, onHTMLCopied: {
                pendingHTMLCopyConfirmation = true
            })
        }
        .safeAreaInset(edge: .bottom) {
            if !copyStatusMessage.isEmpty {
                Text(copyStatusMessage)
                    .font(.footnote)
                    .foregroundStyle(Color.ghostMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color.panelBackground)
            }
        }
        .sheet(isPresented: $showingRecentlyDeleted, onDismiss: {
            restoreLibraryButton(.deleted)
        }) {
            RecentlyDeletedView()
        }
        .sheet(isPresented: $showingNewDocument, onDismiss: {
            // Creation opens the editor asynchronously, possibly after dismissal.
            if !submittedDocumentName { restoreLibraryButton(.newDocument) }
            submittedDocumentName = false
        }) {
            NewDocumentView { name in
                submittedDocumentName = true
                createDocument(named: name)
            }
        }
        .sheet(isPresented: $showingNewFolder, onDismiss: {
            restoreLibraryButton(.newFolder)
        }) {
            NewFolderView { name, mode in
                if let folder = store.createFolder(named: name, in: currentDirectory) {
                    libraryMetadata.setCreationMode(mode, in: folder.url)
                }
            }
        }
        .sheet(item: $movingItem, onDismiss: restoreItemFocus) { item in
            MoveLibraryItemView(
                itemName: item.displayName,
                rootDirectory: store.directory,
                folders: store.folders,
                excludedURLs: excludedMoveDestinations(for: item),
                onMove: { destination in move(item, to: destination) }
            )
        }
        .sheet(isPresented: $showingShare, onDismiss: restoreItemFocus) {
            ShareSheet(items: shareItems)
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: importContentTypes,
            allowsMultipleSelection: true,
            onCompletion: handleImport,
            onCancellation: { restoreLibraryButton(.importDocument) }
        )
        .sheet(isPresented: $showingPowerPointImportOptions, onDismiss: finishPowerPointImportOptions) {
            PowerPointImportOptionsView(options: settings.powerPointImportOptions) { options in
                settings.powerPointImportOptions = options
                pendingImportOptions = options
            }
        }
        .sheet(item: $renamingDocument, onDismiss: finishRenamePresentation) { item in
            RenameItemView(title: "Rename Document", fieldLabel: "Document name", name: $newName,
                onCancel: { renamingDocument = nil },
                onRename: { pendingRename = .document(item); renamingDocument = nil })
        }
        .alert("Delete Document?", isPresented: deleteBinding) {
            Button("Cancel", role: .cancel) { cancelDelete() }
            Button("Delete", role: .destructive) {
                commitDelete()
            }
        } message: {
            Text(
                pendingDeletion.map {
                    "\($0.displayName) will move to Deleted, where it can be restored or deleted permanently."
                } ?? ""
            )
        }
        .sheet(item: $renamingFolder, onDismiss: finishRenamePresentation) { item in
            RenameItemView(title: "Rename Folder", fieldLabel: "Folder name", name: $newName,
                onCancel: { renamingFolder = nil },
                onRename: { pendingRename = .folder(item); renamingFolder = nil })
        }
        .alert("Delete Folder?", isPresented: folderDeleteBinding) {
            Button("Cancel", role: .cancel) { cancelFolderDelete() }
            Button("Delete", role: .destructive) { commitFolderDelete() }
        } message: {
            Text(
                pendingFolderDeletion.map {
                    "\($0.displayName) and everything inside it will move to Deleted."
                } ?? ""
            )
        }
        .alert("ghostWriter Error", isPresented: errorBinding) {
            Button("OK") { dismissError() }
        } message: {
            Text(store.lastError ?? String(localized: "An unknown error occurred."))
        }
        .alert("Document Import", isPresented: importNoticeBinding) {
            Button("OK") { dismissImportNotice() }
        } message: {
            Text(importNotice ?? "The documents were imported.")
        }
    }

    // MARK: - Header

    /// The screen's reading order, written in the order it should be heard:
    /// app heading, Settings, New Document, New Folder, Import, Deleted,
    /// then the Documents heading and its list controls.
    private var header: some View {
		let deletedCount = store.recentlyDeletedDocuments.count + store.recentlyDeletedFolders.count
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                Text(dynamicTypeSize.isAccessibilitySize ? "ghostWriter\nMarkdown" : "ghostWriter Markdown")
                    .font(.title.bold())
                    .lineLimit(2)
                    .minimumScaleFactor(0.65)
                    .accessibilityLabel("ghostWriter Markdown")
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(Color.ghostAccent)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .ghostHeaderCell(.leading, inset: 16, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)

                Button {
                    showingSettings = true
                } label: {
                    Label("Settings", systemImage: "gearshape")
                        .labelStyle(.iconOnly)
                        .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize)
                        .fixedSize(horizontal: true, vertical: false)
                        .ghostHeaderCell(.trailing, inset: 16, alignment: .top)
                }
                .keyboardShortcut(shortcut(",", modifiers: .command))
                .accessibilityFocused($focusedLibraryButton, equals: .settings)
                .sheet(isPresented: $showingSettings, onDismiss: {
                    if pendingHelpManual {
                        pendingHelpManual = false
                        openHelpManualFromLibrary()
                    } else {
                        restoreLibraryButton(.settings)
                    }
                }) {
                    SettingsView(onOpenHelpManual: { pendingHelpManual = true })
                }
            }
            .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 0) {
                // New Document is the primary action, so it comes straight after
                // Settings rather than being buried among the list filters.
                Button {
                    newDocument()
                } label: {
                    Label("New", systemImage: "square.and.pencil")
                        .labelStyle(.iconOnly)
                        .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize, primary: true)
                        .ghostHeaderCell(.leading, inset: 16)
                }
                .disabled(!store.storageAvailable)
                .accessibilityLabel("New document")
                .accessibilityFocused($focusedLibraryButton, equals: .newDocument)

                Button {
                    showingNewFolder = true
                } label: {
                    Label("New Folder", systemImage: "folder.badge.plus")
                        .labelStyle(.iconOnly)
                        .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize)
                        .ghostHeaderCell()
                }
                .disabled(!store.storageAvailable)
                .accessibilityFocused($focusedLibraryButton, equals: .newFolder)

                Button {
                    showingImporter = true
                } label: {
                    Label("Import", systemImage: "square.and.arrow.down")
                        .labelStyle(.iconOnly)
                        .ghostActionIcon(accessibilitySize: dynamicTypeSize.isAccessibilitySize)
                        .ghostHeaderCell()
                }
                .disabled(!store.storageAvailable)
                .accessibilityLabel("Import document")
                .accessibilityFocused($focusedLibraryButton, equals: .importDocument)
                .disabled(isImporting)
                .accessibilityHint("Copies Markdown, plain-text, Word, or PowerPoint documents into ghostWriter")
                // Command-Shift-I belongs to Insert while the editor is open.
                .keyboardShortcut(canUseLibraryCommands ? KeyboardShortcut("i", modifiers: [.command, .shift]) : nil)

                Button {
                    showingRecentlyDeleted = true
                } label: {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 2) {
                            Image(systemName: "trash").imageScale(.small)
                            deletedBadge(deletedCount)
                        }
                        VStack(spacing: 0) {
                            Image(systemName: "trash").font(.system(size: 20))
                            deletedBadge(deletedCount)
                        }
                    }
                    .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 30 : 22, weight: .medium))
                    .ghostActionLabel()
                    .ghostHeaderCell(.trailing, inset: 16)
                }
                .disabled(!store.storageAvailable)
                .accessibilityLabel("Deleted, \(LibraryLocalizedText.itemCount(deletedCount))")
                .accessibilityFocused($focusedLibraryButton, equals: .deleted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .buttonStyle(.plain)
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private func restoreLibraryButton(_ button: LibraryButton) {
        guard voiceOverEnabled, libraryIsActive else { return }
        focusedLibraryButton = button
    }

    private func deletedBadge(_ count: Int) -> some View {
        Text(count, format: .number)
            .font(.caption2.bold())
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 4)
            .background(Color.controlFill, in: Capsule())
            .foregroundStyle(Color.white)
            .accessibilityHidden(true)
    }

    private func finishCompilationPresentation() {
        restoreItemFocus()
        guard pendingHTMLCopyConfirmation else { return }
        pendingHTMLCopyConfirmation = false
        let message = String(localized: "HTML copied to clipboard.")
        copyStatusTask?.cancel()
        copyStatusMessage = message
        AccessibilityNotification.Announcement(NSAttributedString(
            string: message, attributes: [.accessibilitySpeechQueueAnnouncement: true]
        )).post()
        copyStatusTask = Task {
            do { try await Task.sleep(for: .seconds(4)) }
            catch { return }
            copyStatusMessage = ""
        }
    }

    /// Two clearly separated groups under their own headings, rather than two
    /// pickers whose options run together as one undifferentiated list.
    private var sortMenu: some View {
        return Menu {
            Section("Sort By") {
                Picker("Sort By", selection: sortFieldBinding) {
                    ForEach(DocumentSortField.allCases) { field in
                        Text(field.label).tag(field)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            if currentSort.field != .manual {
                Section("Sort Order") {
                    Picker("Sort Order", selection: sortDirectionBinding) {
                        ForEach(SortDirection.allCases) { direction in
                            Text(direction.label(for: currentSort.field)).tag(direction)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
            }
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down")
                .ghostActionLabel()
                .padding(.horizontal, 16)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(currentSort.spokenDescription)
    }

    @ViewBuilder
    private var searchField: some View {
        LabeledContent {
            TextField("", text: $searchText)
                .ghostField()
                .accessibilityLabel("Search")
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($searchFocused)
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Dismiss") { searchFocused = false }
                            .accessibilityLabel("Dismiss keyboard")
                    }
                }
        } label: {
            Text("Search")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.ghostText)
                .accessibilityHidden(true)
        }
        .labeledContentStyle(ReflowingLabeledContentStyle())
        .ghostLibraryTextRow()

        if !trimmedSearch.isEmpty {
            Button(action: clearSearch) {
                Label("Clear Search", systemImage: "xmark.circle.fill")
                    .ghostActionLabel()
                    .padding(.horizontal, 16)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Clears the search and shows all items")
        }
    }

    /// Clears the query, restores the full list, and puts focus back on the
    /// field — the Clear button itself is about to disappear, so leaving focus
    /// on it would strand VoiceOver on nothing.
    private func clearSearch() {
        searchText = ""
        searchFocused = true

        announceCount()
    }

    /// Waits for typing to settle, then says how many documents match. Firing
    /// on every keystroke would talk over the letters being typed.
    private func scheduleSearchAnnouncement() {
        searchAnnounceTask?.cancel()
        guard libraryIsActive else { return }
        searchAnnounceTask = Task {
            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled, libraryIsActive else { return }
            announceCount()
        }
    }

    private func toggleCompilationInclusion(for url: URL) {
        let confirmation = libraryMetadata.toggleDefaultInclusion(for: url)
        UIAccessibility.post(notification: .announcement, argument: confirmation)
    }

    private func announceCount() {
		let count = libraryPresentation.documents.count + libraryPresentation.folders.count
        UIAccessibility.post(notification: .announcement, argument: LibraryLocalizedText.showingItems(count))
    }

    // MARK: - List

    /// "Documents" is the heading. The count is ordinary text beneath the
    /// search field, where it doubles as the search result announcement.
    private var documentArea: some View {
        // Separate native List rows keep Sort independent of changing headings,
        // counts, and search content during a selection update.
        Group {
            Text(currentFolderHeading)
                .font(.title2.bold())
                .foregroundStyle(Color.ghostAccent)
                .ghostLibraryTextRow()
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($focusedLibraryItem, equals: currentDirectory)
                .contextMenu {
                    if let currentFolderURL {
                        Button("New document settings") { presentFolderAction(.settings, for: LibraryFolder(url: currentFolderURL)) }
                        Button("Total Word Count") { presentFolderAction(.count, for: LibraryFolder(url: currentFolderURL)) }
						Button(libraryPresentation.directoryActionLabel) { toggleCompilationInclusion(for: currentFolderURL) }
                        Button("Export Compilation…") {
                            presentFolderAction(.compile, for: LibraryFolder(url: currentFolderURL))
                        }
                    }
                }
                .accessibilityActions {
                    if let currentFolderURL {
                        Button("New document settings") { presentFolderAction(.settings, for: LibraryFolder(url: currentFolderURL)) }
                        Button("Total Word Count") { presentFolderAction(.count, for: LibraryFolder(url: currentFolderURL)) }
						Button(libraryPresentation.directoryActionLabel) { toggleCompilationInclusion(for: currentFolderURL) }
                        Button("Export Compilation…") {
                            presentFolderAction(.compile, for: LibraryFolder(url: currentFolderURL))
                        }
                    }
                }

			if let folderScreen {
				Button { folderScreen.dismiss() } label: {
                    Text("Back to \(parentFolderName)")
                        .ghostActionLabel()
                        .padding(.horizontal, 16)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            sortMenu
            searchField

            Text(countDescription)
                .ghostLibraryTextRow()
                .font(.subheadline)
                .foregroundStyle(Color.ghostMuted)
                .accessibilityAddTraits(.updatesFrequently)
        }
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    @ViewBuilder
    private var list: some View {
        if !store.storageAvailable {
            unavailableLibrary
        } else if libraryPresentation.currentItemCount == 0 {
            EmptyView()
        } else if libraryPresentation.documents.isEmpty
                    && libraryPresentation.folders.isEmpty {
            noSearchResults
        } else {
            documentList
        }
    }

    @ViewBuilder
    private var documentList: some View {
        if currentSort.field == .manual {
			manualRows(libraryPresentation.pinnedRows)
			manualRows(libraryPresentation.unpinnedRows)
        } else {
            // No section header here: the count heading above this list is the
            // heading for it, and repeating it would be a second announcement of
            // the same thing.
            ForEach(libraryPresentation.folders) { presentation in
                libraryFolderRow(presentation)
                .listRowInsets(EdgeInsets())
                .ghostRows()
            }

            ForEach(libraryPresentation.documents) { presentation in
                libraryDocumentRow(presentation)
                .listRowInsets(EdgeInsets())
                .ghostRows()
            }
        }
    }

    private var canReorder: Bool {
        currentSort.field == .manual && trimmedSearch.isEmpty
            && libraryPresentation.currentItemCount > 1
    }

	private func manualRows(_ items: [LibraryManualRow]) -> some View {
		let canMove = canReorder
		return ForEach(items) { item in
			Group {
				switch item {
				case .folder(let row): libraryFolderRow(row)
				case .document(let row): libraryDocumentRow(row)
				}
			}
			.moveDisabled(!canMove)
			.listRowInsets(EdgeInsets())
			.ghostRows()
		}
		.onMove { offsets, destination in
			guard canReorder else { return }
			var reordered = items
			reordered.move(fromOffsets: offsets, toOffset: destination)
			let group = Set(items.map(\.url))
			var iterator = reordered.makeIterator()
			let merged = libraryPresentation.manualOrder.map { url in
				group.contains(url) ? (iterator.next()?.url ?? url) : url
			}
			libraryMetadata.setManualOrder(merged, in: currentDirectory)
			rebuildLibraryPresentation()
		}
	}

    private func libraryFolderRow(
        _ presentation: LibraryFolderPresentation
    ) -> some View {
        let folder = presentation.folder
		let primaryRow = NavigationLink(value: LibraryRoute.folder(folder.url)) {
            FolderRow(
                folder: folder,
                itemCount: presentation.itemCount,
                compilationStatus: presentation.compilationStatus
            )
            .lineLimit(nil)
            .fixedSize(horizontal: false, vertical: true)
            .ghostLibraryRowLabel()
        }
        .buttonStyle(.plain)

		.accessibilityLabel(presentation.accessibilityLabel)
		.accessibilityFocused($focusedLibraryItem, equals: folder.url)
		.onAppear {
			directoryRows.visibleFolderLinks.insert(folder.url)
			restoreDepartedFolder()
		}
		.onDisappear {
			directoryRows.visibleFolderLinks.remove(folder.url)
		}

		let accessibleRow = primaryRow
            .accessibilityAction(named: "New document settings") { presentFolderAction(.settings, for: folder) }
            .accessibilityAction(named: "Total Word Count") { presentFolderAction(.count, for: folder) }
			.accessibilityAction(named: presentation.inclusionActionLabel) { toggleCompilationInclusion(for: folder.url) }
            .accessibilityAction(named: "Export Compilation…") {
                presentFolderAction(.compile, for: folder)
            }
            .accessibilityAction(named: "Rename") {
                beginRename(folder)
            }
            .accessibilityAction(named: "Move") {
                beginMove(.folder(folder))
            }
            .accessibilityAction(named: "Delete") {
                beginDelete(folder)
            }

        let leadingSwipeRow = accessibleRow
            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                if !voiceOverEnabled {
                    Button {
                        beginRename(folder)
                    } label: {
                        Label("Rename", systemImage: "pencil")
                    }
                    .tint(Color.controlFill)
                }
            }

        let swipeRow = leadingSwipeRow
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                if !voiceOverEnabled {
                    Button(role: .destructive) {
                        beginDelete(folder)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        beginMove(.folder(folder))
                    } label: {
                        Label("Move", systemImage: "folder")
                    }
                    .tint(Color.controlFill)
                }
            }

        return swipeRow.contextMenu {
            Button("New document settings") { presentFolderAction(.settings, for: folder) }
            Button("Total Word Count") { presentFolderAction(.count, for: folder) }
			Button(presentation.inclusionActionLabel) { toggleCompilationInclusion(for: folder.url) }
            Button("Export Compilation…") { presentFolderAction(.compile, for: folder) }
            Button {
                beginRename(folder)
            } label: {
                Label("Rename", systemImage: "pencil")
            }

            Button {
                beginMove(.folder(folder))
            } label: {
                Label("Move", systemImage: "folder")
            }

            Button(role: .destructive) {
                beginDelete(folder)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private func libraryDocumentRow(
        _ presentation: LibraryDocumentPresentation
    ) -> some View {
        let document = presentation.document
		let primaryRow = NavigationLink(value: LibraryRoute.document(document.id)) {
            DocumentRow(presentation: presentation)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .ghostLibraryRowLabel()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(presentation.accessibilityLabel)
        .accessibilityHint(presentation.accessibilityHint)
		.accessibilityFocused($focusedLibraryItem, equals: document.id)

        let commonActions = primaryRow
            .accessibilityActions {
                if voiceOverEnabled {
                    Button(presentation.isPinned ? "Unpin" : "Pin") {
                        togglePin(document)
                    }
                    if case .failed = document.availability {
                        Button("Retry Download") {
                            retryDownload(document)
                        }
                    }
                }
                if store.usesICloudStorage {
                    Button("Sync") {
                        synchronize(document)
                    }
                }
            }
			.accessibilityAction(named: presentation.inclusionActionLabel) { toggleCompilationInclusion(for: document.url) }
            .accessibilityAction(named: "Render") {
                render(document)
            }
            .accessibilityAction(named: "Word Count") { showWordCount(document) }
            .accessibilityAction(named: "Share") {
                share(document)
            }
            .accessibilityAction(named: "Rename") {
                beginRename(document)
            }

        let accessibleRow = commonActions
            .accessibilityAction(named: "Move") {
                beginMove(.document(document))
            }
            .accessibilityAction(named: "Duplicate") {
                duplicate(document)
            }
            .accessibilityAction(named: "Delete") {
                beginDelete(document)
            }

        let leadingSwipeRow = accessibleRow
            .swipeActions(edge: .leading, allowsFullSwipe: false) {
                if !voiceOverEnabled {
                    Button {
                        togglePin(document)
                    } label: {
                        Label(
                            presentation.isPinned ? "Unpin" : "Pin",
                            systemImage: presentation.isPinned ? "pin.slash" : "pin"
                        )
                    }
                    .tint(Color.controlFill)

                    if case .failed = document.availability {
                        Button {
                            retryDownload(document)
                        } label: {
                            Label("Retry Download", systemImage: "arrow.clockwise")
                        }
                        .tint(Color.controlFill)
                    }
                }
            }

        let swipeRow = leadingSwipeRow
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                if !voiceOverEnabled {
                    Button(role: .destructive) {
                        beginDelete(document)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }

                    Button {
                        share(document)
                    } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .tint(Color.controlFill)
                }
            }

        return swipeRow.contextMenu {
			Button(presentation.inclusionActionLabel) { toggleCompilationInclusion(for: document.url) }
            if store.usesICloudStorage {
                Button {
                    synchronize(document)
                } label: {
                    Label("Sync", systemImage: "arrow.triangle.2.circlepath")
                }

                Divider()
            }

            if case .failed = document.availability {
                Button {
                    retryDownload(document)
                } label: {
                    Label("Retry Download", systemImage: "arrow.clockwise")
                }

                Divider()
            }

            Button {
                togglePin(document)
            } label: {
                Label(
                    presentation.isPinned ? "Unpin" : "Pin",
                    systemImage: presentation.isPinned ? "pin.slash" : "pin"
                )
            }

            Divider()

            Button {
                render(document)
            } label: {
                Label("Render", systemImage: "doc.richtext")
            }

            Button("Word Count") { showWordCount(document) }

            Button {
                share(document)
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
            }

            Button {
                beginRename(document)
            } label: {
                Label("Rename", systemImage: "pencil")
            }

            Button {
                beginMove(.document(document))
            } label: {
                Label("Move", systemImage: "folder")
            }

            Button {
                duplicate(document)
            } label: {
                Label("Duplicate", systemImage: "doc.on.doc")
            }

            Button(role: .destructive) {
                beginDelete(document)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    private enum FolderAction { case settings, count, compile }

    private func presentFolderAction(_ action: FolderAction, for folder: LibraryFolder) {
        itemOrigin = folder.url
        switch action {
        case .settings: creationSettingsFolder = folder
        case .count: countFolder = folder
        case .compile: compilationFolder = folder
        }
    }

    private func showWordCount(_ document: Document) {
        guard libraryIsActive, itemOrigin == nil else { return }
        itemOrigin = document.url
        countDocument = document
    }

	private func restoreDepartedFolder() {
		guard let child = navigation.takeFolderReturn(in: currentFolderURL,
			visibleLinks: directoryRows.visibleFolderLinks), voiceOverEnabled else { return }
		focusedLibraryItem = child
	}

    // Sheet item bindings clear before dismissal. Keep the originating URL
    // separately and only restore a heading or row still in this Library.
    private func restoreItemFocus() {
        guard let url = itemOrigin else { return }
        itemOrigin = nil
		guard voiceOverEnabled, libraryIsActive else { return }
		if currentFolderURL == url || visibleFolders.contains(where: { $0.url == url }) {
			focusedLibraryItem = url
		} else {
			let id = Document.identity(for: url)
			guard libraryPresentation.documents.contains(where: { $0.id == id }) else { return }
			focusedLibraryItem = id
		}
    }

    private var libraryIsActive: Bool {
		navigation.documentID == nil && navigation.folder == currentFolderURL
    }

    private var unavailableLibrary: some View {
        Text(
            "Your selected document library is unavailable. Open Settings to check iCloud Drive or choose On This Device."
        )
        .font(.body)
        .foregroundStyle(Color.ghostMuted)
        .ghostLibraryTextRow()
        .listRowInsets(EdgeInsets())
    }

    private var noSearchResults: some View {
        Text("No items match \(trimmedSearch).")
            .font(.body)
            .foregroundStyle(Color.ghostMuted)
            .ghostLibraryTextRow()
            .listRowInsets(EdgeInsets())
    }

    // MARK: - Data

    private var trimmedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var searchSources: [DocumentSearchSource] {
        store.documents.map {
            DocumentSearchSource(
                url: $0.url,
                displayName: $0.displayName,
                modified: $0.modified,
                byteCount: $0.byteCount
            )
        }
    }

    private var currentSort: DocumentSort {
        libraryMetadata.sort(in: currentDirectory, fallback: settings.sort)
    }

    private var currentDirectory: URL {
        currentFolderURL ?? store.directory
    }

    private var libraryPresentationIdentity: LibraryPresentationIdentity {
        LibraryPresentationIdentity(
            storeRevision: store.libraryPresentationRevision,
            metadataRevision: libraryMetadata.libraryPresentationRevision,
			searchIndexRevision: trimmedSearch.isEmpty ? 0 : navigation.searchIndexRevision,
            directory: currentDirectory,
            query: trimmedSearch,
            sort: currentSort,
            calendarDay: Calendar.current.startOfDay(for: .now),
            verbosity: fileListVerbosity
        )
    }

    private var visibleDocuments: [Document] {
        libraryPresentation.documents.map(\.document)
    }

    private var visibleFolders: [LibraryFolder] {
        libraryPresentation.folders.map(\.folder)
    }

    private var fileListVerbosity: FileListVerbosity {
        FileListVerbosity(
            creationDates: settings.fileListShowsCreationDates,
            modifiedDates: settings.fileListShowsModifiedDates,
            compilationStatus: settings.fileListShowsCompilationStatus
        )
    }

	private func rebuildLibraryPresentation() {
		guard libraryIsActive else { return }
		updateLibraryRows()
	}

	private func updateLibraryRows(including document: Document? = nil) {
		let identity = libraryPresentationIdentity
		guard document != nil || preparedIdentity != identity else { return }
		let index = navigation.index(for: store)
		let updated = LibraryPresentationSnapshot.build(
			index: index, including: document, currentDirectory: identity.directory,
			query: identity.query, searchIndex: navigation.searchIndex, sort: identity.sort,
			metadata: libraryMetadata, verbosity: identity.verbosity
		)
		navigation.presentations[currentFolderURL] = directoryRows
		if currentFolderURL == nil {
			let manualID = Document.identity(for: HelpManualDocument.libraryURL(in: store.directory))
			let hasManual = index.documents[identity.directory.standardizedFileURL, default: []].contains { $0.id == manualID }
			if directoryRows.hasHelpManual != hasManual { directoryRows.hasHelpManual = hasManual }
		}
		if updated != libraryPresentation { directoryRows.snapshot = updated }
		if preparedIdentity != identity { preparedIdentity = identity }
	}

    private var currentFolderHeading: String {
        currentFolderURL?.lastPathComponent ?? String(localized: "Documents")
    }

    private var parentFolderName: String {
        guard let currentFolderURL else { return String(localized: "Documents") }
        let parent = currentFolderURL.deletingLastPathComponent()
        return parent.standardizedFileURL == store.directory.standardizedFileURL
            ? String(localized: "Documents")
            : parent.lastPathComponent
    }

    private var countDescription: String {
		let count = libraryPresentation.documents.count + libraryPresentation.folders.count
        return trimmedSearch.isEmpty
            ? LibraryLocalizedText.itemCount(count)
            : LibraryLocalizedText.showingItems(count)
    }

    // MARK: - Actions

    private func openHelpManualFromLibrary() {
        guard !preparingHelpManual else { return }
        preparingHelpManual = true
        Task {
            defer { preparingHelpManual = false }
            do {
                let url = try await HelpManualDocument.installIfNeeded(in: store)
                await store.refreshAsynchronously()
				let id = Document.identity(for: url)
				guard let document = store.documents.first(where: { $0.id == id }) ?? Document(fileURL: url) else {
                    throw WordThemeError.invalid(String(localized: "The ghostWriter Help Manual could not be opened."))
                }
                searchText = ""
                searchFocused = false
                libraryEditMode = .inactive
                rebuildLibraryPresentation()
                open(document)
            } catch { store.lastError = error.localizedDescription }
        }
    }

    private func open(_ document: Document) {
        perform(.open, with: document)
    }

	private func openAvailable(_ document: Document) {
		let url = document.id
        guard openingDocumentURL != url else { return }
        documentOpenTask?.cancel()

        openingDocumentURL = url
        documentOpenTask = Task {
            guard let text = try? await store.textAsynchronously(
                for: document
            ), !Task.isCancelled,
              openingDocumentURL == url else {
                if openingDocumentURL == url {
                    openingDocumentURL = nil
                    documentOpenTask = nil
                }
                return
            }
            openingDocumentURL = nil
            documentOpenTask = nil

            libraryMetadata.recordOpened(document.url)

			beginEditing(DocumentSession(document: document, text: text))
        }
    }

    private func render(_ document: Document) {
        perform(.render, with: document)
    }

    private func renderAvailable(_ document: Document) {
        guard libraryIsActive else { return }
        Task {
            guard let text = try? await store.textAsynchronously(for: document) else {
                return
            }

            guard !Task.isCancelled, libraryIsActive,
					visibleDocuments.contains(where: { $0.id == document.id }) else { return }
            if settings.renderSoundEnabled {
                RenderSound.shared.play()
            }
            let session = RenderedDocumentSession(
                title: document.displayName,
                markdown: text,
                documentURL: document.url
            )
			navigation.renderingSession = session
			navigation.path.append(.document(document.id))
        }
    }

    private var canUseLibraryCommands: Bool {
        settings.keyboardShortcutsEnabled && store.storageAvailable && libraryIsActive
            && !showingNewDocument && !showingNewFolder && !showingSettings
            && !showingRecentlyDeleted && !showingImporter && !showingPowerPointImportOptions
            && !showingWelcome && !preparingHelpManual && !showingShare && !isImporting
			&& creationSettingsFolder == nil && countFolder == nil && itemOrigin == nil && compilationFolder == nil && navigation.renderingSession == nil
            && renamingDocument == nil && renamingFolder == nil && movingItem == nil
            && pendingDeletion == nil && pendingFolderDeletion == nil
    }

    /// Uses the writer's selected New Document flow. Asking for a title remains
    /// the default; the date option skips the naming sheet and uses the same
    /// safe creation path directly.
    private func newDocument() {
        switch libraryMetadata.creationMode(in: currentDirectory) ?? settings.newDocumentCreationMode {
        case .askForTitle:

            showingNewDocument = true
        case .useTodaysDate:

            createDocument(named: NewDocumentTitle.today())
        }
    }

    /// Creates the file with the chosen name and opens it.
    private func createDocument(named name: String) {
        Task {
            guard let url = await store.createDocument(
                named: name,
                contents: "",
                in: currentDirectory
            ) else { return }

            store.refresh()
            guard let document = Document(fileURL: url) else { return }
            libraryMetadata.recordOpened(url)

			beginEditing(DocumentSession(document: document, text: ""))
        }
    }

    private func beginRename(_ folder: LibraryFolder) {
        newName = folder.displayName
        itemOrigin = folder.url
        renamingFolder = folder
    }

    private func commitFolderRename(_ folder: LibraryFolder) {
        let proposedURL = folder.url.deletingLastPathComponent()
            .appendingPathComponent(DocumentStore.sanitize(newName), isDirectory: true)
        let metadataPairs = store.documentMovePairs(
            fromFolder: folder.url,
            toFolder: proposedURL
        )
        let renamedURL = store.rename(folder, to: newName)
        renamingFolder = nil
        if let renamedURL {
            libraryMetadata.migrateManualOrder(from: folder.url, to: renamedURL)
            migrateFolderMetadata(
                metadataPairs,
                replacingProposedRoot: proposedURL,
                with: renamedURL
            )
        }
    }

    private func beginDelete(_ folder: LibraryFolder) {
        itemOrigin = folder.url
        pendingFolderDeletion = folder
    }

    private func cancelFolderDelete() {
        pendingFolderDeletion = nil
        restoreItemFocus()
    }

    private func commitFolderDelete() {
        guard let folder = pendingFolderDeletion else { return }
        itemOrigin = nil
        let proposedDeletedURL = store.recentlyDeletedDirectory
            .appendingPathComponent(folder.displayName, isDirectory: true)
        let metadataPairs = store.documentMovePairs(
            fromFolder: folder.url,
            toFolder: proposedDeletedURL
        )
        guard let deletedURL = store.moveToRecentlyDeleted(folder) else {
            pendingFolderDeletion = nil
            return
        }
        libraryMetadata.migrateManualOrder(from: folder.url, to: deletedURL)
        migrateFolderMetadata(
            metadataPairs,
            replacingProposedRoot: proposedDeletedURL,
            with: deletedURL
        )
        pendingFolderDeletion = nil
    }

    private func move(_ item: LibraryItem, to destination: URL) {
        itemOrigin = nil
        let oldURL = item.url
        let proposedFolderURL = destination.appendingPathComponent(
            item.displayName,
            isDirectory: true
        )
        let folderMetadataPairs: [DocumentMigrationPair]
        if case .folder(let folder) = item {
            folderMetadataPairs = store.documentMovePairs(
                fromFolder: folder.url,
                toFolder: proposedFolderURL
            )
        } else {
            folderMetadataPairs = []
        }
        guard let movedURL = store.move(item, to: destination) else { return }
        switch item {
        case .document:
            EditorPositionStore.shared.migratePosition(from: oldURL, to: movedURL)
            libraryMetadata.migrateMetadata(from: oldURL, to: movedURL)
        case .folder:
            libraryMetadata.migrateManualOrder(from: oldURL, to: movedURL)
            migrateFolderMetadata(
                folderMetadataPairs,
                replacingProposedRoot: proposedFolderURL,
                with: movedURL
            )
        }
    }

    private func beginMove(_ item: LibraryItem) {
        itemOrigin = item.url
        movingItem = item
    }

    private func migrateFolderMetadata(
        _ pairs: [DocumentMigrationPair],
        replacingProposedRoot proposedRoot: URL,
        with actualRoot: URL
    ) {
        for pair in pairs {
            let relativeComponents = pair.destinationURL.pathComponents
                .dropFirst(proposedRoot.pathComponents.count)
            let actualDestination = relativeComponents.reduce(actualRoot) {
                $0.appendingPathComponent($1)
            }
            EditorPositionStore.shared.migratePosition(
                from: pair.sourceURL,
                to: actualDestination
            )
            libraryMetadata.migrateMetadata(
                from: pair.sourceURL,
                to: actualDestination
            )
        }
    }

    private func excludedMoveDestinations(for item: LibraryItem) -> Set<URL> {
        var excluded: Set<URL> = [item.url.deletingLastPathComponent().standardizedFileURL]
        if case .folder(let folder) = item {
            excluded.insert(folder.url.standardizedFileURL)
            for candidate in store.folders where candidate.url.pathComponents.starts(
                with: folder.url.pathComponents
            ) {
                excluded.insert(candidate.url.standardizedFileURL)
            }
        }
        return excluded
    }

    private func beginRename(_ document: Document) {
        newName = document.displayName
        itemOrigin = document.url
        renamingDocument = document
    }

    private func commitRename(_ document: Document) {
        let renamedURL = store.rename(at: document.url, to: newName)
        renamingDocument = nil
        if let renamedURL {
            libraryMetadata.migrateMetadata(
                from: document.url,
                to: renamedURL
            )
        }
    }

    private func duplicate(_ document: Document) {
        perform(.duplicate, with: document)
    }

    private func duplicateAvailable(_ document: Document) {
        Task {
            _ = await store.duplicate(document)
        }
    }

    private func togglePin(_ document: Document) {
        libraryMetadata.togglePin(for: document.url)
    }

    private func share(_ document: Document) {
        perform(.share, with: document)
    }

    private func shareAvailable(_ document: Document) {
        guard let text = try? store.text(for: document) else { return }
        do {
            let url = try ShareItemBuilder.makeFile(
                title: document.displayName,
                markdown: text,
                format: .markdown,
                usesSmartPunctuation: settings.usesSmartPunctuation,
                thematicSeparator: settings.thematicSeparator
            )
            itemOrigin = document.url
            shareItems = [url]

            showingShare = true
        } catch {
            store.lastError = String(localized: "Could not prepare \(document.displayName) for sharing. \(error.localizedDescription)")
        }
    }

    private func cancelDelete() {
        pendingDeletion = nil
        restoreItemFocus()
    }

    private func beginDelete(_ document: Document) {
        itemOrigin = document.url
        pendingDeletion = document
    }

    private func commitDelete() {
        guard let document = pendingDeletion else { return }
        itemOrigin = nil
        guard let deletedURL = store.moveToRecentlyDeleted(document) else {
            pendingDeletion = nil
            return
        }
        EditorPositionStore.shared.migratePosition(
            from: document.url,
            to: deletedURL
        )
        libraryMetadata.migrateMetadata(
            from: document.url,
            to: deletedURL
        )
        pendingDeletion = nil
    }

    private func finishRenamePresentation() {
        guard let item = pendingRename else {
            restoreItemFocus()
            return
        }
        itemOrigin = nil
        pendingRename = nil
        switch item {
        case .document(let document): commitRename(document)
        case .folder(let folder): commitFolderRename(folder)
        }
    }

    private var deleteBinding: Binding<Bool> {
        Binding(
            get: { pendingDeletion != nil },
            set: {
                if !$0, pendingDeletion != nil {
                    cancelDelete()
                }
            }
        )
    }

    private var folderDeleteBinding: Binding<Bool> {
        Binding(
            get: { pendingFolderDeletion != nil },
            set: { if !$0, pendingFolderDeletion != nil { cancelFolderDelete() } }
        )
    }

    private var errorBinding: Binding<Bool> {
        Binding(
			get: { libraryIsActive && store.lastError != nil },
            set: {
                if !$0, store.lastError != nil {
                    dismissError()
                }
            }
        )
    }

    private var importNoticeBinding: Binding<Bool> {
        Binding(
            get: { importNotice != nil },
            set: { if !$0 { dismissImportNotice() } }
        )
    }

    private var sortFieldBinding: Binding<DocumentSortField> {
        Binding(
            get: { currentSort.field },
            set: { field in
                var updatedSort = currentSort
                updatedSort.field = field
                libraryMetadata.setSort(updatedSort, in: currentDirectory)
            }
        )
    }

    private var sortDirectionBinding: Binding<SortDirection> {
        Binding(
            get: { currentSort.direction },
            set: { direction in
                var updatedSort = currentSort
                updatedSort.direction = direction
                libraryMetadata.setSort(updatedSort, in: currentDirectory)
            }
        )
    }

    private var importContentTypes: [UTType] {
        ["md", "markdown", "mdown", "txt", "docx", "pptx"].compactMap {
            UTType(filenameExtension: $0)
        }
    }

    private func shortcut(
        _ key: KeyEquivalent,
        modifiers: EventModifiers
    ) -> KeyboardShortcut? {
		settings.keyboardShortcutsEnabled && libraryIsActive
            ? KeyboardShortcut(key, modifiers: modifiers)
            : nil
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard !isImporting else { return }
            if urls.contains(where: { $0.pathExtension.lowercased() == "pptx" }) {
                pendingImportURLs = urls
                pendingImportDestination = currentDirectory
                pendingImportOptions = nil
                // Retain picker access while the writer chooses import options.
                pendingImportAccess = urls.filter { $0.startAccessingSecurityScopedResource() }
                showingPowerPointImportOptions = true
            } else {
                performImport(urls, into: currentDirectory)
            }
        case .failure(let error):
            let nsError = error as NSError
            if nsError.code != NSUserCancelledError {
                store.lastError = String(localized: "Could not import the selected files. \(error.localizedDescription)")
            }
        }
    }

    private func finishPowerPointImportOptions() {
        let urls = pendingImportURLs
        let destination = pendingImportDestination
        let access = pendingImportAccess
        let options = pendingImportOptions
        pendingImportURLs = []
        pendingImportDestination = nil
        pendingImportAccess = []
        pendingImportOptions = nil
        guard let options else {
            access.forEach { $0.stopAccessingSecurityScopedResource() }

            return
        }
        performImport(urls, into: destination, options: options, scopedAccess: access)
    }

    private func performImport(
        _ urls: [URL],
        into destination: URL?,
        options: PowerPointImportOptions = PowerPointImportOptions(),
        scopedAccess: [URL] = []
    ) {
        isImporting = true
        Task {
            defer {
                scopedAccess.forEach { $0.stopAccessingSecurityScopedResource() }
                isImporting = false
            }
            let importResult = await store.importDocuments(
                from: urls, into: destination, powerPointOptions: options
            )
            if importResult.failedFileNames.isEmpty {
				let document = urls.count == 1 ? importResult.imported.first : nil
				if !importResult.notices.isEmpty {
					importedDocumentToOpen = document
					importNotice = importResult.notices.joined(separator: " ")
				} else if let document {
					open(document)
				}
            } else {
                // Keep successful-file conversion notices visible in partial batches.
                if !importResult.notices.isEmpty, let failure = store.lastError {
                    store.lastError = failure + " " + importResult.notices.joined(separator: " ")
                }
            }
        }
    }

    private func dismissError() {
        store.lastError = nil
    }

    private func dismissImportNotice() {
		importNotice = nil
		if let document = importedDocumentToOpen {
			importedDocumentToOpen = nil
			open(document)
		}
    }

    private func configureSelectedStorage() async {
		iCloudMonitor.stop()
		guard navigation.documentID == nil else { return }
		if configuredStorageLocation != storage.selectedLocation {
			navigation.clearFolderReturn()
			navigation.presentedDirectoryPath.removeAll()
			navigation.path.removeAll()
			navigation.presentations.removeAll()
			navigation.indexedSources = nil
			preparedIdentity = nil
			configuredStorageLocation = storage.selectedLocation
        }

        let directory = await storage.prepareCurrentLocation()
		guard navigation.documentID == nil else {
            iCloudMonitor.stop()
            return
        }
        libraryMetadata.useLibraryRoot(directory)
        EditorPositionStore.shared.useLibraryRoot(directory)
        guard storage.selectedLocation == .iCloud else {
            downloadTasks.values.forEach { $0.cancel() }
            downloadTasks = [:]
            pendingDocumentActions = [:]
            store.clearICloudSnapshot()
            await store.useDirectoryAsynchronously(
                directory,
                usesICloudStorage: false
            )
            await prepareWelcomeDocumentIfNeeded()
            performAppLaunchBehaviorIfReady()
            return
        }

        await store.useDirectoryAsynchronously(
            directory,
            usesICloudStorage: true
        )
        if let directory {
            iCloudMonitor.start(rootDirectory: directory)
        } else {
            await prepareWelcomeDocumentIfNeeded()
        }
        performAppLaunchBehaviorIfReady()
    }

	private func destinationURL(for id: URL, in folder: URL?) -> URL {
		let openedDocument = navigation.openedDocument
		let renderingSession = navigation.renderingSession
		if let openedDocument, openedDocument.id == id { return openedDocument.document.url }
		if let renderingSession, Document.identity(for: renderingSession.documentURL) == id {
			return renderingSession.documentURL
		}
		return navigation.presentations[folder]?.snapshot.documents.first { $0.id == id }?.document.url ?? id
	}

	private func beginEditing(_ session: DocumentSession) {
		guard libraryIsActive else { return }
		updateLibraryRows(including: session.document)
		navigation.renderingSession = nil
		navigation.openedDocument = session
	}

    private func suspendLibraryActivityForDocumentPresentation() {
		navigation.indexedSources = nil
        iCloudMonitor.stop()
        libraryActivityTask?.cancel()
        libraryActivityTask = nil
        store.cancelPendingRefresh()
        searchAnnounceTask?.cancel()
        searchAnnounceTask = nil
    }

	private func prepareLibraryRowForEditorReturn(_ url: URL, in folder: URL?) async {
		guard let document = await store.refreshDocumentMetadata(at: url) else { return }
		if let rows = navigation.presentations[folder], rows.snapshot.documents.contains(where: { $0.id == document.id }) {
			let updated = rows.snapshot.replacingDocument(document)
			if updated != rows.snapshot { rows.snapshot = updated }
		} else if folder == nil {
			updateLibraryRows(including: document)
		}
	}

	private func resumeLibraryActivityAfterDocumentPresentation() async {
		guard navigation.documentID == nil else { return }
		if configuredStorageLocation != storage.selectedLocation {
			await configureSelectedStorage()
		} else {
			if storage.selectedLocation == .iCloud { iCloudMonitor.start(rootDirectory: store.directory) }
			await store.refreshAsynchronously()
		}
	}

    private func performAppLaunchBehaviorIfReady() {
        guard !appLaunchActionGate.hasPerformed else { return }
        guard !welcomeExperience.shouldPresent else { return }

        if storage.selectedLocation == .iCloud,
           case .available = storage.iCloudAvailability,
           iCloudMonitor.revision == 0,
           settings.appLaunchBehavior == .openLastDocument {
            // Remote-only documents do not necessarily appear in the local
            // directory until the metadata query completes its first gather.
            return
        }

        guard appLaunchActionGate.begin() else { return }

        switch settings.appLaunchBehavior {
        case .showLibrary:
            return
        case .startNewDocument:
            guard store.storageAvailable else { return }
            newDocument()
        case .openLastDocument:
            guard store.storageAvailable,
                  let document = libraryMetadata.mostRecentlyOpenedDocument(
                    in: store.documents
                  ) else {
                return
            }
            open(document)
        }
    }

    private func prepareWelcomeDocumentIfNeeded() async {
        if store.storageAvailable {
            do { _ = try await HelpManualDocument.installIfNeeded(in: store) }
            catch { store.lastError = error.localizedDescription }
        }
        guard !isPreparingWelcomeDocument else { return }
        guard !welcomeExperience.hasInstalledDocument
                || welcomeExperience.shouldPresent else {
            return
        }
        guard store.storageAvailable else {
            if welcomeExperience.shouldPresent {
                welcomePreparationFailed = true
            }
            return
        }

        isPreparingWelcomeDocument = true
        defer { isPreparingWelcomeDocument = false }
        welcomePreparationFailed = false
        let url = await welcomeExperience.installDocumentIfNeeded(
            in: store,
            markdown: try WelcomeDocument.bundledMarkdown()
        )
        welcomeDocumentURL = url
        if url == nil, welcomeExperience.shouldPresent {
            welcomePreparationFailed = true
        }
    }

    private func exploreWelcomeDocument() {
        guard let welcomeDocumentURL else { return }
        welcomeExperience.complete()
        _ = appLaunchActionGate.begin()
        welcomeDismissalAction = .explore(welcomeDocumentURL)
        showingWelcome = false
    }

    private func continueFromWelcome() {
        welcomeExperience.complete()
        _ = appLaunchActionGate.begin()
        welcomeDismissalAction = .library
        showingWelcome = false
    }

    private func finishWelcomeDismissal() {
        let action = welcomeDismissalAction
        welcomeDismissalAction = nil

        switch action {
        case .explore(let url):
            store.refresh()
			let id = Document.identity(for: url)
			guard let document = store.documents.first(where: { $0.id == id }) else {
                return
            }
            open(document)
        case .library, nil:
            break
        }
    }

    private func perform(
        _ action: PendingDocumentAction,
        with document: Document
    ) {
        guard document.availability.isAvailable else {
            pendingDocumentActions[
				document.id
            ] = action
            beginDownload(document)
            return
        }
        performAvailable(action, with: document)
    }

    private func retryDownload(_ document: Document) {
		let url = document.id
        if pendingDocumentActions[url] == nil {
            pendingDocumentActions[url] = .open
        }
        beginDownload(document)
    }

    private func synchronize(_ document: Document) {
		let url = document.id
        guard downloadTasks[url] == nil else { return }

        downloadTasks[url] = Task {
            let succeeded = await store.synchronizeWithICloud(document)
            downloadTasks[url] = nil
            if succeeded {
                UIAccessibility.post(
                    notification: .announcement,
                    argument: "\(document.displayName) synced."
                )
            }
        }
    }

    private func beginDownload(_ document: Document) {
		let url = document.id
        guard downloadTasks[url] == nil else { return }

        downloadTasks[url] = Task {
            let succeeded = await store.requestDownload(for: document)
            downloadTasks[url] = nil
            if succeeded {
                completePendingDocumentActions()
            }
        }
    }

    private func completePendingDocumentActions() {
        let ready = pendingDocumentActions.compactMap {
            url, action -> (URL, PendingDocumentAction, Document)? in
            guard let document = store.documents.first(where: {
				$0.id == url
            }), document.availability.isAvailable else {
                return nil
            }
            return (url, action, document)
        }

        for (url, action, document) in ready {
            pendingDocumentActions[url] = nil
            performAvailable(action, with: document)
        }
    }

    private func performAvailable(
        _ action: PendingDocumentAction,
        with document: Document
    ) {
        switch action {
        case .open:
            openAvailable(document)
        case .render:
            renderAvailable(document)
        case .share:
            shareAvailable(document)
        case .duplicate:
            duplicateAvailable(document)
        }
    }
}

/// Pairs a document with its loaded text, so the editor receives both at once.
struct DocumentSession: Identifiable, Hashable {
    let document: Document
    let text: String

	var id: URL { document.id }
}

struct RenderedDocumentSession {
    let title: String
    let markdown: String
    let documentURL: URL
}

/// Both entry points navigate to the file URL. The destination captures the
/// requested content for its lifetime, including the Back transition while
/// LibraryView clears its pending presentation data.
private struct LibraryDocumentDestination: View {
    let url: URL
    let prepareForClose: (URL) async -> Void
    let preparedSession: DocumentSession?
    @State private var renderingSession: RenderedDocumentSession?

    init(
        url: URL,
        preparedSession: DocumentSession?,
        renderingSession: RenderedDocumentSession?,
        prepareForClose: @escaping (URL) async -> Void
    ) {
        self.prepareForClose = prepareForClose
        self.url = url
        self.preparedSession = preparedSession
        _renderingSession = State(initialValue:
            renderingSession?.documentURL == url ? renderingSession : nil
        )
    }

    var body: some View {
        if let renderingSession {
            RenderedHTMLView(
                title: renderingSession.title,
                markdown: renderingSession.markdown,
                documentURL: renderingSession.documentURL,
                presentation: .navigation
            )
        } else {
            LibraryEditorDestination(url: url, preparedSession: preparedSession,
                                     prepareForClose: prepareForClose)
        }
    }
}

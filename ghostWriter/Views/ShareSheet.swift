//
//  ShareSheet.swift
//  ghostWriter
//
//  Wraps UIActivityViewController. The system share sheet is fully accessible
//  already, so this is a thin bridge rather than anything custom.
//

import SwiftUI
import UIKit
import UniformTypeIdentifiers
import LinkPresentation

/// Supplies the system share sheet with a complete filename for its preview
/// while continuing to hand the selected activity the original file URL.
final class ShareFileActivityItemSource: NSObject, UIActivityItemSource {
    let fileURL: URL

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    func activityViewControllerPlaceholderItem(
        _ activityViewController: UIActivityViewController
    ) -> Any {
        fileURL
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        itemForActivityType activityType: UIActivity.ActivityType?
    ) -> Any? {
        fileURL
    }

    func activityViewControllerLinkMetadata(
        _ activityViewController: UIActivityViewController
    ) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = fileURL.lastPathComponent
        return metadata
    }

    func activityViewController(
        _ activityViewController: UIActivityViewController,
        dataTypeIdentifierForActivityType activityType: UIActivity.ActivityType?
    ) -> String {
        UTType(filenameExtension: fileURL.pathExtension)?.identifier
            ?? UTType.data.identifier
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let activityItems = items.map { item -> Any in
            guard let url = item as? URL, url.isFileURL else { return item }
            return ShareFileActivityItemSource(fileURL: url)
        }
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        let files = items.compactMap { $0 as? URL }
        controller.completionWithItemsHandler = { _, _, _, _ in
            TemporaryExportFiles.finish(files)
        }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

enum HTMLSourceClipboard {
    /// Read the same complete document used for file export off the main thread.
    static func copyFile(_ url: URL) async throws {
        let source = try await Task.detached(priority: .userInitiated) {
            defer { TemporaryExportFiles.finish([url]) }
            return try String(contentsOf: url, encoding: .utf8)
        }.value
        try Task.checkCancellation()
        copy(source)
    }

    static func copy(_ source: String, to pasteboard: UIPasteboard = .general) {
        pasteboard.string = source
    }
}

nonisolated struct SharePreparationState {
    private(set) var hasStarted = false

    /// Claim this presentation's export before any asynchronous work begins.
    /// Waiting for options does not consume the claim. Once started, it remains
    /// claimed through completion or failure until a new share is presented.
    mutating func beginIfReady(_ ready: Bool) -> Bool {
        guard ready, !hasStarted else { return false }
        hasStarted = true
        return true
    }
}

/// The editor's Share destination.
///
/// `ShareLink` presents the system sheet itself and reports nothing back when
/// it closes, so there is no point at which the app can restore VoiceOver
/// focus — it fell to the first element on screen, the Back button. The system
/// sheet also offers no Close button, leaving the two-finger scrub as the only
/// way out. Presenting the activity controller inside a sheet the app owns
/// fixes both: Close is an ordinary button, and dismissal is observable.
struct EditorShareView: View {
    let format: EditorView.EditorShareFormat
    let title: String
    let fileName: String
    let markdown: String
    let sourceDirectory: URL?
    let documentLanguage: String
    var initialHTMLStyle: HTMLExportStyle = .standard
    let onClose: () -> Void
    let onHTMLCopied: () -> Void

    @Environment(DocumentStore.self) private var store
    @Environment(AppSettings.self) private var settings

    @State private var fileURL: URL?
    @State private var failureMessage: String?
    @State private var preparation = SharePreparationState()

    /// Set once the writer has confirmed the export options. Formats that need
    /// none begin preparing immediately; PowerPoint and the braille formats
    /// wait here. One task starts when the selected format is ready.
    ///
    /// The two braille formats ask for different things: eBraille carries
    /// metadata a BRF file has nowhere to put, and BRF needs a page geometry
    /// eBraille leaves to the reading system.
    @State private var eBrailleMetadata: EBrailleMetadata?
    @State private var brfOptions: BRFExportOptions?
    @State private var contentsConfirmed = false
    @State private var includesTableOfContents = false
    @State private var htmlStyle = HTMLExportStyle.standard
    @State private var htmlOutput = HTMLExportOutput.completeDocument
    @State private var copiesHTMLSource = false
    @State private var wordConfirmed = false
    @State private var wordStylesheet = ""
    @State private var powerPointOptions: PowerPointExportOptions?

    var body: some View {
        Group {
            if let failureMessage {
                // Only this state needs a Close button of its own. There is no
                // activity controller here to supply one, and without it the
                // sheet would be a dead end.
                NavigationStack {
                    ScrollView {
                        Text(failureMessage)
                            .font(.body)
                            .foregroundStyle(Color.ghostText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                    }
                    .ghostColumn()
                    .ghostScreen()
                    .navigationTitle(copiesHTMLSource ? String(localized: "Copy Failed") : String(localized: "Share Failed"))
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close", action: onClose)
                        }
                        .ghostToolbarItem()
                    }
                }

            } else if (format == .html || format == .pdf), !contentsConfirmed {
                NavigationStack {
                    Form {
                        if format == .html { HTMLExportOptions(output: $htmlOutput, style: $htmlStyle) }
                        Toggle("Table of Contents", isOn: $includesTableOfContents)
                            .ghostFilledControlTint()
                            .ghostControlRows()
                        Section {
                            Button { contentsConfirmed = true } label: {
                                Text("Export and share…").ghostActionLabel(primary: true, surface: .panelBackground)
                            }
                            .buttonStyle(.plain)
                            .listRowInsets(EdgeInsets())
                            if format == .html {
                                Button("Copy HTML Source") {
                                    copiesHTMLSource = true
                                    contentsConfirmed = true
                                }
                            }
                            Button("Cancel", role: .cancel, action: onClose)
                        }
                        .ghostControlRows()
                    }
                    .ghostControlList()
                    .navigationTitle(format == .html ? String(localized: "HTML export") : String(localized: "PDF export"))
                    .navigationBarTitleDisplayMode(.inline)
                }
            } else if format == .word, !wordConfirmed {
                NavigationStack {
                    Form {
                        WordStylesheetPicker(selection: $wordStylesheet)
                        Section {
                            Button {
                                settings.wordStylesheetFilename = wordStylesheet
                                wordConfirmed = true
                            } label: {
                                Text("Export and share…").ghostActionLabel(primary: true, surface: .panelBackground)
                            }
                            .buttonStyle(.plain)
                            .listRowInsets(EdgeInsets())
                            Button("Cancel", role: .cancel, action: onClose)
                        }
                        .ghostControlRows()
                    }
                    .ghostControlList()
                    .navigationTitle("Word export")
                    .navigationBarTitleDisplayMode(.inline)
                    .onAppear { wordStylesheet = settings.wordStylesheetFilename }
                }
            } else if format == .eBraille, eBrailleMetadata == nil {
                EBrailleOptionsView(
                    settings: settings,
                    documentTitle: title,
                    documentLanguage: documentLanguage,
                    onCancel: onClose,
                    onExport: { metadata in
                        eBrailleMetadata = metadata
                    }
                )
            } else if format == .brf, brfOptions == nil {
                BRFOptionsView(
                    settings: settings,
                    documentLanguage: documentLanguage,
                    onCancel: onClose,
                    onExport: { options in
                        brfOptions = options
                    }
                )
            } else if format == .powerPoint, powerPointOptions == nil {
                PowerPointOptionsView(
                    settings: settings,
                    onCancel: onClose,
                    onExport: { options in
                        powerPointOptions = options
                    }
                )
            } else if let fileURL {
                // UIActivityViewController supplies its own Close button, in
                // the right place — after the document name and before the
                // sharing destinations. Wrapping this in a navigation stack
                // would add a second one.
                ShareSheet(items: [fileURL])
            } else {
                ProgressView("Preparing \(format.label)…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ghostColumn()
                    .ghostScreen()
            }
        }
        .onAppear { if !contentsConfirmed { htmlStyle = initialHTMLStyle } }
        .task(id: isReadyToPrepare) {
            await prepareFile()
        }
    }

    private var isReadyToPrepare: Bool {
        switch format {
        case .html, .pdf: return contentsConfirmed
        case .word: return wordConfirmed
        case .eBraille: return eBrailleMetadata != nil
        case .brf: return brfOptions != nil
        case .powerPoint: return powerPointOptions != nil
        default: return true
        }
    }

    /// Conversion and file writing happen off the main thread. A large Word
    /// export is real work, and doing it inline would freeze the sheet as it
    /// appeared.
    private func prepareFile() async {
        guard !Task.isCancelled,
              fileURL == nil, failureMessage == nil,
              preparation.beginIfReady(isReadyToPrepare) else { return }

        let format = format
        let title = title
        let fileName = fileName
        let markdown = markdown
        let sourceDirectory = sourceDirectory
        let documentLanguage = documentLanguage
        let metadata = eBrailleMetadata
        let brf = brfOptions
        let stylesheet = wordStylesheet
        let libraryRoot = store.directory
        let powerPoint = powerPointOptions
        let usesSmartPunctuation = settings.usesSmartPunctuation
        let thematicSeparator = settings.thematicSeparator
        let includesTableOfContents = includesTableOfContents
        let htmlStyle = htmlStyle
        let htmlOutput = htmlOutput

        let result = await Task.detached(priority: .userInitiated) { () -> Result<URL, Error> in
            do {
                var word = WordExportOptions()
                if format == .word { word.theme = try await WordStylesheetLoader.loadSelection(stylesheet, in: libraryRoot) }
                return .success(
                    try await EditorShareFileWriter.write(
                        format: format,
                        title: title,
                        fileName: fileName,
                        markdown: markdown,
                        sourceDirectory: sourceDirectory,
                        documentLanguage: documentLanguage,
                        eBrailleMetadata: metadata,
                        brfOptions: brf,
                        powerPointOptions: powerPoint,
                        wordOptions: word,
                        usesSmartPunctuation: usesSmartPunctuation,
                        thematicSeparator: thematicSeparator,
                        includesTableOfContents: includesTableOfContents,
                        htmlStyle: htmlStyle,
                        htmlOutput: htmlOutput
                    )
                )
            } catch {
                return .failure(error)
            }
        }.value

        switch result {
        case .success(let url):
            if copiesHTMLSource {
                do {
                    try await HTMLSourceClipboard.copyFile(url)
                    onHTMLCopied()
                    onClose()
                } catch is CancellationError { }
                catch {
                    failureMessage = String(localized: "Could not copy HTML. Try Copy HTML Source again. \(error.localizedDescription)")
                }
            } else {
                fileURL = url
            }
        case .failure(let error):
            failureMessage = copiesHTMLSource
                ? String(localized: "Could not copy HTML. Try Copy HTML Source again. \(error.localizedDescription)")
                : "\(title) could not be prepared for sharing. \(error.localizedDescription)"
        }
    }
}

/// Writes the shared document to a uniquely named temporary directory, so two
/// shares of the same document cannot overwrite one another mid-transfer.
nonisolated enum EditorShareFileWriter {
    static func write(
        format: EditorView.EditorShareFormat,
        title: String,
        fileName: String,
        markdown: String,
        sourceDirectory: URL?,
        documentLanguage: String = DocumentLanguage.resolvedTag(""),
        eBrailleMetadata: EBrailleMetadata? = nil,
        brfOptions: BRFExportOptions? = nil,
        powerPointOptions: PowerPointExportOptions? = nil,
        wordOptions: WordExportOptions? = nil,
        usesSmartPunctuation: Bool = false,
        thematicSeparator: ThematicSeparator = .none,
        includesTableOfContents: Bool = false,
        htmlStyle: HTMLExportStyle = .standard,
        htmlOutput: HTMLExportOutput = .completeDocument
    ) async throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "ghostWriter-Share-\(UUID().uuidString)",
                isDirectory: true
            )
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        let safeName = fileName.isEmpty ? "Document" : fileName

        let originalTitle = title
        let title = usesSmartPunctuation ? SmartPunctuation.convert([.init(text: title)])[0] : title
        var preparedDocument: ExportDocument?
        if usesSmartPunctuation && format != .word {
            var document = MarkdownDocumentParser.parse(markdown, preservingHTML: format == .epub)
            document.blocks = try SmartPunctuation.blocks(document.blocks)
            preparedDocument = document
        }

        switch format {
        case .markdown:
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("md")
            let contents = usesSmartPunctuation ? try SmartPunctuation.markdown(markdown) : markdown
            try contents.write(to: url, atomically: true, encoding: .utf8)
            return url
        case .plainText:
            // Not the markdown source. This option used to hand over the raw
            // text, which meant the recipient got hashes and asterisks read
            // aloud as punctuation — the least readable of the formats, under
            // the name that promised the most readable.
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("txt")
            let contents = PlainTextWriter.write(title: title, markdown: markdown, preparedDocument: preparedDocument, thematicSeparator: thematicSeparator)
            try contents.write(to: url, atomically: true, encoding: .utf8)
            return url
        case .html:
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("html")
            let contents = ShareItemBuilder.contents(
                title: title,
                markdown: usesSmartPunctuation ? try SmartPunctuation.markdown(markdown) : markdown,
                format: .html,
                sourceDirectory: sourceDirectory,
                documentLanguage: documentLanguage,
                includesTableOfContents: includesTableOfContents,
                htmlStyle: htmlStyle,
                htmlOutput: htmlOutput
            )
            try contents.write(to: url, atomically: true, encoding: .utf8)
            return url
        case .word:
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("docx")
            let data = try MarkdownToWordConverter.convert(
                title: originalTitle,
                markdown: markdown,
                sourceDirectory: sourceDirectory,
                documentLanguage: documentLanguage,
                theme: wordOptions?.theme,
                usesSmartPunctuation: usesSmartPunctuation,
                thematicSeparator: thematicSeparator
            )
            try data.write(to: url, options: .atomic)
            return url
        case .powerPoint:
            guard let powerPointOptions else {
                throw PowerPointExportError.couldNotCreateDocument
            }
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("pptx")
            let data = try await PowerPointWriter.writeLoadingImages(
                title: title,
                markdown: markdown,
                theme: powerPointOptions.theme,
                font: powerPointOptions.font,
                sourceDirectory: sourceDirectory,
                documentLanguage: documentLanguage,
                preparedDocument: preparedDocument
            )
            try data.write(to: url, options: .atomic)
            return url
        case .pdf:
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("pdf")
            let data = try TaggedPDFWriter.write(
                title: title,
                markdown: markdown,
                sourceDirectory: sourceDirectory,
                documentLanguage: documentLanguage,
                preparedDocument: preparedDocument,
                includesTableOfContents: includesTableOfContents
            )
            try data.write(to: url, options: .atomic)
            return url
        case .epub:
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("epub")
            let data = try EPUBWriter.write(
                title: title,
                markdown: markdown,
                sourceDirectory: sourceDirectory,
                documentLanguage: documentLanguage,
                preparedDocument: preparedDocument
            )
            try data.write(to: url, options: .atomic)
            return url
        case .eBraille:
            // .ebrl is the packaged eBraille extension. The metadata is
            // required, so its absence is a programming error rather than
            // something to paper over with defaults.
            guard let eBrailleMetadata else {
                throw BrailleTranslationError.tablesMissing
            }
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("ebrl")
            let data = try await EBrailleWriter.write(
                title: title,
                markdown: markdown,
                metadata: eBrailleMetadata,
                translator: LiblouisBridge.shared,
                sourceDirectory: sourceDirectory,
                documentLanguage: documentLanguage,
                preparedDocument: preparedDocument
            )
            try data.write(to: url, options: .atomic)
            return url
        case .brf:
            // The page geometry is written into the file, so it has to be
            // chosen before the file exists.
            guard let brfOptions else {
                throw BrailleTranslationError.tablesMissing
            }
            let url = directory.appendingPathComponent(safeName)
                .appendingPathExtension("brf")
            let data = try await BRFWriter.write(
                markdown: markdown,
                title: title,
                grade: brfOptions.grade,
                pageSetup: brfOptions.pageSetup,
                outputPurpose: brfOptions.outputPurpose,
                includeBraillePageNumbers: brfOptions.includeBraillePageNumbers,
                translator: LiblouisBridge.shared,
                documentLanguage: documentLanguage,
                preparedDocument: preparedDocument
            )
            try data.write(to: url, options: .atomic)
            return url
        }
    }
}

/// Builds the temporary files offered when sharing a document. Writing real
/// files rather than sharing raw strings means the receiving app gets a
/// properly named document with the right type.
enum ShareItemBuilder {

    nonisolated enum Format: String, CaseIterable, Identifiable {
        case markdown
        case plainText
        case html

        var id: String { rawValue }

        var label: String {
            switch self {
            case .markdown: return String(localized: "Markdown")
            case .plainText: return String(localized: "Plain Text")
            case .html: return String(localized: "HTML")
            }
        }

        var fileExtension: String {
            switch self {
            case .markdown: return "md"
            case .plainText: return "txt"
            case .html: return "html"
            }
        }
    }

    /// Writes the document in the requested format to a temporary file. Errors
    /// are thrown so the presenting view can explain what failed rather than
    /// making the Share action appear unresponsive.
    static func makeFile(
        title: String,
        markdown: String,
        format: Format,
        sourceDirectory: URL? = nil,
        documentLanguage: String = DocumentLanguage.resolvedTag(""),
        usesSmartPunctuation: Bool = false,
        thematicSeparator: ThematicSeparator = .none
    ) throws -> URL {
        let contents = contents(
            title: title,
            markdown: usesSmartPunctuation ? try SmartPunctuation.markdown(markdown) : markdown,
            format: format,
            sourceDirectory: sourceDirectory,
            documentLanguage: documentLanguage,
            thematicSeparator: thematicSeparator
        )

        let safeName = DocumentStore.sanitize(title)
        let url = try TemporaryExportFiles.directory()
            .appendingPathComponent(safeName)
            .appendingPathExtension(format.fileExtension)

        try contents.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    /// Produces the exact bytes represented by each share format. Keeping this
    /// separate from presentation lets ShareLink generate its file only when the
    /// system actually begins a transfer.
    nonisolated static func contents(
        title: String,
        markdown: String,
        format: Format,
        sourceDirectory: URL? = nil,
        documentLanguage: String = DocumentLanguage.resolvedTag(""),
        thematicSeparator: ThematicSeparator = .none,
        includesTableOfContents: Bool = false,
        htmlStyle: HTMLExportStyle = .standard,
        htmlOutput: HTMLExportOutput = .completeDocument
    ) -> String {
        switch format {
        case .markdown:
            return markdown
        case .plainText:
            return PlainTextWriter.write(title: title, markdown: markdown, thematicSeparator: thematicSeparator)
        case .html:
            return HTMLTemplate.exportDocument(
                title: title,
                language: documentLanguage,
                style: htmlStyle,
                output: htmlOutput,
                body: MarkdownRenderer.html(
                    from: markdown,
                    title: title,
                    sourceDirectory: sourceDirectory,
                    embedLocalImages: true,
                    includesTableOfContents: includesTableOfContents,
                    identifiesHeadings: true
                )
            )
        }
    }
}

/// ShareLink uses these concrete types so the system receives the real content
/// type instead of having to infer it from an untyped `[Any]` activity item.
nonisolated struct MarkdownShareFile: Transferable {
    let fileName: String
    let contents: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: markdownType) { item in
            SentTransferredFile(
                try writeShareFile(
                    named: item.fileName,
                    fileExtension: "md",
                    contents: item.contents
                )
            )
        }
    }

    private static let markdownType =
        UTType(filenameExtension: "md", conformingTo: .plainText) ?? .plainText
}

nonisolated struct PlainTextShareFile: Transferable {
    let fileName: String
    let contents: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .plainText) { item in
            SentTransferredFile(
                try writeShareFile(
                    named: item.fileName,
                    fileExtension: "txt",
                    contents: item.contents
                )
            )
        }
    }
}

nonisolated struct HTMLShareFile: Transferable {
    let fileName: String
    let contents: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .html) { item in
            SentTransferredFile(
                try writeShareFile(
                    named: item.fileName,
                    fileExtension: "html",
                    contents: item.contents
                )
            )
        }
    }
}

nonisolated struct WordShareFile: Transferable {
    var thematicSeparator = ThematicSeparator.none
    let fileName: String
    let title: String
    let markdown: String
    var sourceDirectory: URL? = nil

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: wordType) { item in
            let data = try MarkdownToWordConverter.convert(
                title: item.title,
                markdown: item.markdown,
                sourceDirectory: item.sourceDirectory,
                thematicSeparator: item.thematicSeparator
            )
            let directory = FileManager.default.temporaryDirectory
                .appendingPathComponent(
                    "ghostWriter-Word-\(UUID().uuidString)",
                    isDirectory: true
                )
            try FileManager.default.createDirectory(
                at: directory,
                withIntermediateDirectories: true
            )
            let url = directory
                .appendingPathComponent(item.fileName)
                .appendingPathExtension("docx")
            try data.write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }

    private static let wordType = UTType(
        filenameExtension: "docx",
        conformingTo: .data
    ) ?? .data
}

nonisolated private func writeShareFile(
    named fileName: String,
    fileExtension: String,
    contents: String
) throws -> URL {
    let url = try TemporaryExportFiles.directory()
        .appendingPathComponent(DocumentStore.sanitize(fileName))
        .appendingPathExtension(fileExtension)
    try contents.write(to: url, atomically: true, encoding: .utf8)
    return url
}

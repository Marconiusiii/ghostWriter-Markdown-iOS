//
//  RenderedHTMLView.swift
//  ghostWriter
//
//  Presents the rendered markdown as real HTML in a web view. This is
//  deliberately a separate screen rather than a pane beside the editor: it
//  gives the whole display to the rendered document, which matters for anyone
//  reading at a large text size.
//
//  Rendering to HTML rather than to SwiftUI views is the point. A web view
//  exposes genuine headings, lists, links, and tables, so VoiceOver's rotor can
//  navigate the document by heading or by link the way it would any web page.
//

import SwiftUI
import WebKit

struct RenderedHTMLView: View {
    let title: String
    let markdown: String
    var documentURL: URL?
    var baseStyle: HTMLExportStyle? = nil
    var presentation: Presentation = .standalone
    /// Supplied only by the development preview so expansion reuses the same
    /// native document instead of loading a second copy of its HTML.
    var webViewStorage: HTMLWebView.Storage?

    enum Presentation {
        case standalone
        case navigation
        case embedded
    }

    @Environment(DocumentLibraryMetadataStore.self) private var libraryMetadata
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        switch presentation {
        case .embedded:
            HTMLWebView(html: html, baseURL: documentURL?.deletingLastPathComponent(), storage: webViewStorage)
        case .navigation:
            renderedContent
                .toolbar(.visible, for: .navigationBar)
        case .standalone:
            NavigationStack {
                renderedContent
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Back") { dismiss() }
                        }
                        .ghostToolbarItem()
                    }
            }
        }
    }

    private var renderedContent: some View {
        HTMLWebView(
            html: html,
            baseURL: documentURL?.deletingLastPathComponent()
        )
        .ignoresSafeArea(edges: .bottom)
        .ghostScreen()
        .navigationTitle("Rendered")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var html: String {
        HTMLTemplate.document(
            title: title,
            body: MarkdownRenderer.html(
                from: markdown,
                title: title,
                sourceDirectory: documentURL?.deletingLastPathComponent(),
                embedLocalImages: true
            ),
            baseFontPointSize: baseFontPointSize,
            baseStyle: baseStyle ?? documentURL.map { libraryMetadata.baseStyle(for: $0) } ?? .ghostWriter
        )
    }

    private var baseFontPointSize: CGFloat {
        // Reading the SwiftUI value makes the HTML regenerate when Dynamic Type
        // changes while the preview is open. UIFont then supplies the matching
        // platform point size for the web document.
        _ = dynamicTypeSize
        return UIFont.preferredFont(forTextStyle: .body).pointSize
    }
}

struct HTMLWebView: UIViewControllerRepresentable {
    let html: String
    let baseURL: URL?
    var storage: Storage?

    @MainActor final class Storage {
        var webView: WKWebView?
        var loadedHTML: String?
        var loadedBaseURL: URL?
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIViewController(context: Context) -> WebViewController {
        if let webView = storage?.webView {
            context.coordinator.loadedHTML = storage?.loadedHTML
            context.coordinator.loadedBaseURL = storage?.loadedBaseURL
            webView.navigationDelegate = context.coordinator
            return WebViewController(webView: webView)
        }
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        // No JavaScript is needed to display rendered markdown, and disabling
        // it means a document containing a script tag cannot run it.
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = UIColor(named: "PageBackground") ?? .systemBackground
        storage?.webView = webView

        return WebViewController(webView: webView)
    }

    func updateUIViewController(_ controller: WebViewController, context: Context) {
        let webView = controller.webView
        // A new snapshot can replace the storage while SwiftUI retains this
        // representable. Keep that storage attached even when HTML is unchanged.
        storage?.webView = webView
        storage?.loadedHTML = html
        storage?.loadedBaseURL = baseURL
        guard context.coordinator.loadedHTML != html
                || context.coordinator.loadedBaseURL != baseURL else { return }
        context.coordinator.loadedHTML = html
        context.coordinator.loadedBaseURL = baseURL
        webView.loadHTMLString(html, baseURL: baseURL)
    }

    final class WebViewController: UIViewController {
        let webView: WKWebView

        init(webView: WKWebView) {
            self.webView = webView
            super.init(nibName: nil, bundle: nil)
        }

        required init?(coder: NSCoder) { nil }

        override func loadView() {
            view = UIView()
            view.addSubview(webView)
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            // A retained preview moves between two native presentations. Keep
            // its last viewport until the destination has a usable size:
            // WebKit loses its reading position when laid out at zero size.
            // The departing controller must not resize the new host's view.
            guard webView.superview === view,
                  view.bounds.width > 0, view.bounds.height > 0 else { return }
            webView.frame = view.bounds
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var loadedHTML: String?
        var loadedBaseURL: URL?

        /// Links inside a rendered document open in Safari rather than
        /// navigating away inside the sheet, which would strand the user in a
        /// web browser with no way back to their note.
        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            guard navigationAction.navigationType == .linkActivated,
                  let url = navigationAction.request.url else {
                decisionHandler(.allow)
                return
            }

            if url.fragment != nil, let current = webView.url,
               url.absoluteString.components(separatedBy: "#").first == current.absoluteString.components(separatedBy: "#").first {
                decisionHandler(.allow)
                return
            }
            decisionHandler(.cancel)
            UIApplication.shared.open(url)
        }
    }
}

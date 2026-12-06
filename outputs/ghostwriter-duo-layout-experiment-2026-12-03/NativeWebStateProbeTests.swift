import UIKit
import WebKit
import Testing
@testable import ghostWriter

/// Development investigation; not an implementation of paragraph anchoring.
@MainActor @Suite(.serialized)
struct NativeWebStateProbeTests {
    @Test func interactionStateKeepsPassageAcrossWidthChange() async throws {
        let url = try #require(Bundle.main.url(forResource: "Welcome to ghostWriter Markdown", withExtension: "md"))
        let markdown = try String(contentsOf: url, encoding: .utf8)
        let html = HTMLTemplate.document(title: "Trial", body: MarkdownRenderer.html(from: markdown), baseFontPointSize: 17)
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let host = UIViewController()
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        func makeWebView(width: CGFloat) -> WKWebView {
            let configuration = WKWebViewConfiguration()
            configuration.websiteDataStore = .nonPersistent()
            configuration.defaultWebpagePreferences.allowsContentJavaScript = false
            let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: width, height: 500), configuration: configuration)
            host.view.addSubview(webView)
            return webView
        }
        let source = makeWebView(width: 360)
        source.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
        try await waitForDocument(source)
        // Test-only DOM measurement in an isolated content world. The app does
        // not run this script or enable document-provided JavaScript.
        let measurement = "Array.from(document.querySelectorAll('h2')).find(h => h.textContent === 'Make Lists').getBoundingClientRect().top"
        let originalTop = try #require(try await source.evaluateJavaScript(measurement, in: nil, contentWorld: .defaultClient) as? Double)
        source.scrollView.setContentOffset(CGPoint(x: 0, y: originalTop), animated: false)
        try await Task.sleep(for: .milliseconds(300))
        let before = try #require(try await source.evaluateJavaScript(measurement, in: nil, contentWorld: .defaultClient) as? Double)
        let state = try #require(source.interactionState)
        source.removeFromSuperview()
        let restored = makeWebView(width: 720)
        restored.interactionState = state
        try await waitForDocument(restored)
        let after = try #require(try await restored.evaluateJavaScript(measurement, in: nil, contentWorld: .defaultClient) as? Double)
        print("Native restoration heading offset before=\(before), after=\(after), sourceY=\(source.scrollView.contentOffset.y), restoredY=\(restored.scrollView.contentOffset.y)")
        #expect(abs(after - before) < 24)
    }

    private func waitForDocument(_ view: WKWebView) async throws {
        for _ in 0..<60 {
            if !view.isLoading, view.scrollView.contentSize.height > 1000 {
                try await Task.sleep(for: .milliseconds(300))
                return
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        Issue.record("Native web view did not restore a readable document")
    }
}

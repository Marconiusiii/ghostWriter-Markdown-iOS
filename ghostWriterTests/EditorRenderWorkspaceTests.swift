import SwiftUI
import Testing
import UIKit
import WebKit
@testable import ghostWriter

@MainActor
@Suite(.serialized)
struct EditorRenderWorkspaceTests {
    @available(iOS 27.1, *)
    @MainActor @Observable final class Model {
        var snapshot: EditorRenderSnapshot?
        var expanded = false
        var editor: UITextView?
        var creations = 0
        var storage = HTMLWebView.Storage()
    }

    @available(iOS 27.1, *)
    private struct EditorProbe: UIViewRepresentable {
        let model: Model
        func makeUIView(context: Context) -> UITextView {
            let view = UITextView()
            view.text = "Original paragraph"
            model.editor = view
            model.creations += 1
            return view
        }
        func updateUIView(_ view: UITextView, context: Context) {}
    }

    @available(iOS 27.1, *)
    private struct WorkspaceHost: View {
        @Bindable var model: Model
        var body: some View {
            EditorRenderWorkspace(snapshot: $model.snapshot) {
                EditorProbe(model: model)
            }
        }
    }

    @Test func openingAndClosingPreviewKeepsNativeEditorAndUndo() async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let host = UIHostingController(rootView: WorkspaceHost(model: model))
        let window = makeWindow(host)
        defer { window.isHidden = true }
        try await Task.sleep(for: .milliseconds(200))
        let editor = try #require(model.editor)
        editor.becomeFirstResponder()
        editor.selectedRange = NSRange(location: editor.text.utf16.count, length: 0)
        editor.insertText(" with an edit")
        let selection = editor.selectedRange
        #expect(editor.undoManager?.canUndo == true)
        editor.resignFirstResponder()

        model.snapshot = EditorRenderSnapshot(title: "Trial", markdown: editor.text, documentURL: nil)
        try await Task.sleep(for: .milliseconds(300))
        #expect(model.creations == 1)
        #expect(model.editor === editor)
        #expect(editor.selectedRange == selection)
        model.snapshot = nil
        try await Task.sleep(for: .milliseconds(300))
        #expect(model.creations == 1)
        #expect(model.editor === editor)
        #expect(editor.text == "Original paragraph with an edit")
        #expect(editor.selectedRange == selection)
        #expect(editor.undoManager?.canUndo == true)
        editor.undoManager?.undo()
        #expect(editor.text == "Original paragraph")
    }

    @available(iOS 27.1, *)
    private struct ReadingHost: View {
        let model: Model
        let html: String
        var body: some View {
            // Different branches deliberately recreate the representable, as
            // happens when moving between the split pane and a native cover.
            if model.expanded {
                VStack { HTMLWebView(html: html, baseURL: nil, storage: model.storage) }
            } else {
                HStack { HTMLWebView(html: html, baseURL: nil, storage: model.storage) }
            }
        }
    }

    @Test(arguments: [true, false])
    func textEntryClosesOnlyCalendarPreview(calendar: Bool) async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let host = UIHostingController(rootView: WorkspaceHost(model: model)
            .frame(width: calendar ? 600 : 900, height: calendar ? 900 : 600)
            .environment(\.horizontalSizeClass, .regular))
        // These fixed-size workspaces test both shapes within one Simulator
        // window. Do not extend them into that window's unrelated safe areas.
        host.safeAreaRegions = []
        let window = makeWindow(host)
        defer { window.isHidden = true }
        try await Task.sleep(for: .milliseconds(300))
        let editor = try #require(model.editor)
        editor.selectedRange = NSRange(location: 8, length: 0)
        let selection = editor.selectedRange
        model.snapshot = EditorRenderSnapshot(title: "Trial", markdown: editor.text, documentURL: nil)
        try await Task.sleep(for: .milliseconds(300))

        #expect(editor.becomeFirstResponder())
        try await Task.sleep(for: .milliseconds(700))
        #expect((model.snapshot == nil) == calendar)
        #expect(model.editor === editor)
        #expect(model.creations == 1)
        #expect(editor.selectedRange == selection)
        #expect(editor.text == "Original paragraph")
        editor.resignFirstResponder()
        try await Task.sleep(for: .milliseconds(500))
        // Dismissing the keyboard does not reopen a stale calendar preview.
        #expect((model.snapshot == nil) == calendar)
    }

    @Test func previewReattachmentKeepsWebViewAndReadingOffset() async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let storage = model.storage
        let html = "<html><head><meta name='viewport' content='width=device-width, initial-scale=1'></head><body><h1>Trial</h1><p style='margin-top:1200px'>Reading position</p><p style='margin-top:1200px'>End</p></body></html>"
        let host = UIHostingController(rootView: ReadingHost(model: model, html: html))
        let window = makeWindow(host)
        defer { window.isHidden = true }
        for _ in 0..<100 {
            if let webView = storage.webView, !webView.isLoading,
               webView.scrollView.contentSize.height > 1800 { break }
            try await Task.sleep(for: .milliseconds(100))
        }
        let webView = try #require(storage.webView)
        #expect(webView.scrollView.contentSize.height > 1800)
        webView.scrollView.setContentOffset(CGPoint(x: 0, y: 1000), animated: false)
        model.storage = HTMLWebView.Storage()
        try await Task.sleep(for: .milliseconds(300))
        #expect(model.storage.webView === webView)
        for expanded in [true, false] {
            model.expanded = expanded
            try await Task.sleep(for: .milliseconds(300))
            #expect(model.storage.webView === webView)
            #expect(abs(webView.scrollView.contentOffset.y - 1000) < 2)
            #expect(storage.loadedHTML == html)
            #expect(!webView.isLoading)
        }
    }

    private func makeWindow(_ controller: UIViewController) -> UIWindow {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let window = scene.map { UIWindow(windowScene: $0) } ?? UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 1000))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        return window
    }
}

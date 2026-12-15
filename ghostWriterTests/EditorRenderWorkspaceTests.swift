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
        var splitEnabled = true
        var editor: UITextView?
        var creations = 0
        var storage = HTMLWebView.Storage()
        var workspaceSize: CGSize?
        var initialText = "Original paragraph"
        @ObservationIgnored lazy var session = EditorTextSession(initialText: initialText)
    }

    @available(iOS 27.1, *)
    private struct EditorProbe: UIViewRepresentable {
        let model: Model
        func makeUIView(context: Context) -> UITextView {
            let view = MarkdownEditorTextView.makeTextKit1()
            model.session.attach(view)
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
            EditorRenderWorkspace(snapshot: $model.snapshot, splitEnabled: model.splitEnabled, session: model.session) {
                EditorProbe(model: model)
            }
            .frame(width: model.workspaceSize?.width, height: model.workspaceSize?.height)
        }
    }

    @Test func splitRequiresDivisionRegionAndRegularWidth() {
        #expect(EditorRenderLayout.supportsSplit(hasDivisionRegion: true, horizontalSizeClass: .regular))
        #expect(!EditorRenderLayout.supportsSplit(hasDivisionRegion: false, horizontalSizeClass: .regular))
        #expect(!EditorRenderLayout.supportsSplit(hasDivisionRegion: true, horizontalSizeClass: .compact))
        #expect(!EditorRenderLayout.supportsSplit(hasDivisionRegion: false, horizontalSizeClass: .compact))
        #expect(!EditorRenderLayout.supportsSplit(hasDivisionRegion: true, horizontalSizeClass: nil))
    }

    @Test(arguments: [true, false], [true, false])
    func fullScreenReturnPreservesEditingAndUnicodeSelection(active: Bool, selectsText: Bool) async throws {
        let host = UIViewController()
        let editor = MarkdownEditorTextView.makeTextKit1()
        host.view = editor
        let session = EditorTextSession(initialText: "Meet 👻 at the café.")
        session.attach(editor)
        let window = makeWindow(host)
        defer { window.isHidden = true }
        if active { #expect(editor.becomeFirstResponder()) }
        let name = (editor.text as NSString).range(of: "👻")
        let selection = selectsText ? name : NSRange(location: NSMaxRange(name), length: 0)
        editor.selectedRange = selection
        let position = session.pauseForRender()
        #expect(!editor.isFirstResponder)
        let cover = UIHostingController(rootView: RenderedHTMLView(
            title: "Trial", markdown: editor.text, documentURL: nil)
            .environment(DocumentLibraryMetadataStore()))
        cover.modalPresentationStyle = .fullScreen
        await withCheckedContinuation { continuation in
            host.present(cover, animated: false) { continuation.resume() }
        }
        editor.selectedRange = NSRange(location: 0, length: 0)
        await withCheckedContinuation { continuation in
            cover.dismiss(animated: false) { continuation.resume() }
        }
        let shouldFocusEditor = session.returnFromRender(position)
        #expect(shouldFocusEditor == active)
        #expect(editor.isFirstResponder == active)
        #expect(editor.selectedRange == selection)
        if active {
            editor.insertText(selectsText ? "Jonas" : " and Jonas")
            #expect(editor.text == (selectsText ? "Meet Jonas at the café." : "Meet 👻 and Jonas at the café."))
        }
    }

    @Test func landscapeRefreshAndCloseKeepLatestInsertionPoint() async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let host = UIHostingController(rootView: WorkspaceHost(model: model)
            .environment(DocumentLibraryMetadataStore())
            .frame(width: 900, height: 600)
            .environment(\.horizontalSizeClass, .regular))
        host.safeAreaRegions = []
        let window = makeWindow(host)
        defer { window.isHidden = true }
        try await Task.sleep(for: .milliseconds(300))
        let editor = try #require(model.editor)
        #expect(editor.becomeFirstResponder())
        editor.selectedRange = NSRange(location: 8, length: 0)
        for insertion in [" first", " second"] {
            model.snapshot = EditorRenderSnapshot(title: "Trial", markdown: editor.text, documentURL: nil)
            try await Task.sleep(for: .milliseconds(300))
            #expect(editor.isFirstResponder)
            editor.insertText(insertion)
        }
        model.snapshot = nil
        try await Task.sleep(for: .milliseconds(300))
        #expect(editor.isFirstResponder)
        #expect(editor.text == "Original first second paragraph")
        #expect(editor.selectedRange == NSRange(location: 21, length: 0))
        #expect(editor.undoManager?.canUndo == true)
    }

    @Test(arguments: [true, false])
    func losingSplitSpaceKeepsReviewAndEditor(reopenBeforeDismissal: Bool) async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let host = UIHostingController(rootView: WorkspaceHost(model: model)
            .environment(DocumentLibraryMetadataStore())
            .environment(\.horizontalSizeClass, .regular))
        let window = makeWindow(host)
        defer { window.isHidden = true }
        try await Task.sleep(for: .milliseconds(300))
        let editor = try #require(model.editor)
        editor.selectedRange = NSRange(location: 5, length: 0)
        let snapshot = EditorRenderSnapshot(title: "Trial", markdown: editor.text, documentURL: nil)
        model.snapshot = snapshot
        try await Task.sleep(for: .milliseconds(300))
        model.splitEnabled = false
        try await Task.sleep(for: .milliseconds(700))
        let cover = try #require(host.presentedViewController)
        #expect(model.snapshot?.id == snapshot.id)
        #expect(model.editor === editor)
        #expect(model.creations == 1)
        #expect(editor.selectedRange.location == 5)
        if reopenBeforeDismissal {
            model.splitEnabled = true
            try await Task.sleep(for: .milliseconds(200))
            #expect(model.snapshot?.id == snapshot.id)
        }
        await withCheckedContinuation { continuation in
            cover.dismiss(animated: false) { continuation.resume() }
        }
        try await Task.sleep(for: .milliseconds(300))
        #expect((model.snapshot != nil) == reopenBeforeDismissal)
        #expect(model.editor === editor)
        #expect(model.creations == 1)
        #expect(editor.text == "Original paragraph")
    }

    @Test func openingAndClosingPreviewKeepsNativeEditorAndUndo() async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let host = UIHostingController(rootView: WorkspaceHost(model: model)
            .environment(DocumentLibraryMetadataStore()))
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

    @Test func resizingAndModalReviewKeepEditorTextSelectionAndUndo() async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let url = try #require(Bundle.main.url(forResource: "Welcome to ghostWriter Markdown", withExtension: "md"))
        model.initialText = try String(contentsOf: url, encoding: .utf8)
        model.workspaceSize = CGSize(width: 720, height: 950)
        let host = UIHostingController(rootView: WorkspaceHost(model: model)
            .environment(DocumentLibraryMetadataStore())
            .environment(\.horizontalSizeClass, .regular))
        host.safeAreaRegions = []
        let window = makeWindow(host)
        defer { window.isHidden = true }
        try await Task.sleep(for: .milliseconds(300))
        let editor = try #require(model.editor)
        editor.becomeFirstResponder()
        let anchor = (editor.text as NSString).range(of: "## Make Lists")
        #expect(anchor.location != NSNotFound)
        editor.selectedRange = NSRange(location: anchor.location, length: 0)
        editor.insertText("Trial edit.\n\n")
        let text = editor.text
        let selection = editor.selectedRange
        editor.resignFirstResponder()
        try await Task.sleep(for: .milliseconds(400))
        model.snapshot = EditorRenderSnapshot(title: "Trial", markdown: text ?? "", documentURL: url)
        try await Task.sleep(for: .milliseconds(300))
        editor.scrollRangeToVisible(selection)

        var observedSizes: [CGSize] = []
        for size in [CGSize(width: 1000, height: 720), CGSize(width: 400, height: 850), CGSize(width: 720, height: 950)] {
            model.workspaceSize = size
            try await Task.sleep(for: .milliseconds(300))
            #expect(model.creations == 1)
            #expect(model.editor === editor)
            #expect(editor.text == text)
            #expect(editor.selectedRange == selection)
            #expect(editor.undoManager?.canUndo == true)
            if !observedSizes.contains(editor.bounds.size) { observedSizes.append(editor.bounds.size) }
            let point = CGPoint(x: editor.textContainerInset.left, y: editor.contentOffset.y + editor.textContainerInset.top)
            if let position = editor.closestPosition(to: point) {
                print("Editor resize \(size), native bounds \(editor.bounds.size): first visible UTF16 offset=\(editor.offset(from: editor.beginningOfDocument, to: position)), selection=\(selection.location)")
            }
        }
        #expect(observedSizes.count > 1)

        // This controller has its own SwiftUI root, separate from the split workspace.
        let cover = UIHostingController(rootView: RenderedHTMLView(title: "Trial", markdown: text ?? "", documentURL: url)
            .environment(DocumentLibraryMetadataStore()))
        cover.modalPresentationStyle = .fullScreen
        await withCheckedContinuation { continuation in
            host.present(cover, animated: false) { continuation.resume() }
        }
        await withCheckedContinuation { continuation in
            cover.dismiss(animated: false) { continuation.resume() }
        }
        #expect(model.creations == 1)
        #expect(editor.text == text)
        #expect(editor.selectedRange == selection)
        #expect(editor.undoManager?.canUndo == true)
        editor.undoManager?.undo()
        #expect(editor.text == model.initialText)
    }

    @Test func calendarReturnKeepsCaretAndRespectsSubsequentMovement() throws {
        let host = UIViewController()
        let editor = MarkdownEditorTextView.makeTextKit1()
        host.view = editor
        let session = EditorTextSession(initialText: "First line. Second line.")
        session.attach(editor)
        let window = makeWindow(host)
        defer { window.isHidden = true }
        #expect(editor.becomeFirstResponder())
        let caret = NSRange(location: 11, length: 0)
        editor.selectedRange = caret
        let position = session.pauseForRender()
        #expect(editor.selectedRange == caret)
        #expect(session.closeCalendarPreview(position))
        #expect(editor.isFirstResponder)
        editor.insertText(" More.")
        #expect(editor.text == "First line. More. Second line.")
        let next = session.pauseForRender()
        #expect(editor.becomeFirstResponder())
        editor.selectedRange = NSRange(location: 2, length: 0)
        #expect(!session.closeCalendarPreview(next))
        #expect(editor.selectedRange.location == 2)
    }

    @Test(arguments: [true, false], [true, false])
    func voiceOverResumesDismissedSelectionOnce(escape: Bool, selectsText: Bool) throws {
        let host = UIViewController()
        let editor = MarkdownEditorTextView.makeTextKit1()
        host.view = editor
        let session = EditorTextSession(initialText: "Meet 👻 at the café.")
        let coordinator = MarkdownTextView(session: session, smartListsEnabled: true,
            voiceOverVerbosity: .light, editorFontDesign: .system, keyboardShortcutsEnabled: true,
            headingSwipeNavigationEnabled: true, pendingCursorOffset: .constant(nil),
            pendingFindRequest: .constant(nil)).makeCoordinator()
        editor.delegate = coordinator
        session.attach(editor)
        editor.onDismissKeyboard = { session.dismissKeyboard() }
        let window = makeWindow(host)
        defer { window.isHidden = true }
        #expect(editor.becomeFirstResponder())
        let name = (editor.text as NSString).range(of: "👻")
        let saved = selectsText ? name : NSRange(location: NSMaxRange(name), length: 0)
        editor.selectedRange = saved
        if escape {
            let command = try #require(editor.keyCommands?.first { $0.input == UIKeyCommand.inputEscape })
            let action = try #require(command.action)
            #expect(UIApplication.shared.sendAction(action, to: editor, from: command, for: nil))
        } else {
            coordinator.handleDismissKeyboard()
        }
        #expect(!editor.isFirstResponder)
        // The phone trace still had the correct selection before activation.
        // Also exercise a native selection change while the editor is inactive.
        if escape {
            editor.selectedRange = NSRange(location: 2, length: 0)
            coordinator.textViewDidChangeSelection(editor)
        }
        _ = session.snapshot()
        #expect(session.resumeDismissedEditorForVoiceOver(editor))
        #expect(editor.isFirstResponder)
        #expect(editor.selectedRange == saved)
        editor.selectedRange = NSRange(location: 0, length: 0)
        #expect(!session.resumeDismissedEditorForVoiceOver(editor))
        #expect(editor.selectedRange.location == 0)
        #expect(session.revision == 0)
        editor.selectedRange = saved
        coordinator.handleDismissKeyboard()
        editor.selectedRange = NSRange(location: 0, length: 0)
        session.updateNativeSelection(editor.selectedRange)
        #expect(!session.resumeDismissedEditorForVoiceOver(editor))
        #expect(editor.becomeFirstResponder())
        #expect(editor.selectedRange.location == 0)
        editor.selectedRange = saved
        coordinator.handleDismissKeyboard()
        editor.selectedRange = NSRange(location: 0, length: 0)
        #expect(editor.becomeFirstResponder())
        #expect(editor.selectedRange.location == 0)
        editor.resignFirstResponder()
        #expect(!session.resumeDismissedEditorForVoiceOver(editor))
        withExtendedLifetime(coordinator) {}
    }

    @Test(arguments: [true, false])
    func keyboardFramesCloseOnlyCalendarPreview(calendar: Bool) async throws {
        guard #available(iOS 27.1, *) else { return }
        let model = Model()
        let host = UIHostingController(rootView: WorkspaceHost(model: model)
            .environment(DocumentLibraryMetadataStore())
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

        // UIKit sends these zero-height show notifications during rotation even
        // when text entry has ended. They must not discard a review snapshot.
        NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification,
            object: window.screen, userInfo: [UIResponder.keyboardFrameEndUserInfoKey:
                CGRect(x: 0, y: window.screen.bounds.height, width: window.screen.bounds.width, height: 0)])
        try await Task.sleep(for: .milliseconds(100))
        #expect(model.snapshot != nil)

        #expect(editor.becomeFirstResponder())
        // A hosted component becoming first responder does not always present
        // the Simulator keyboard. Exercise the notification contract explicitly;
        // actual software-keyboard presentation is checked in the app.
        NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification,
            object: window.screen, userInfo: [UIResponder.keyboardFrameEndUserInfoKey:
                CGRect(x: 0, y: window.screen.bounds.height - 300, width: window.screen.bounds.width, height: 300)])
        try await Task.sleep(for: .milliseconds(300))
        #expect((model.snapshot == nil) == calendar)
        #expect(model.editor === editor)
        #expect(model.creations == 1)
        #expect(editor.selectedRange == selection)
        #expect(editor.text == "Original paragraph")
        editor.resignFirstResponder()
        NotificationCenter.default.post(name: UIResponder.keyboardDidHideNotification, object: window.screen)
        try await Task.sleep(for: .milliseconds(100))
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

    @available(iOS 27.1, *)
    private struct ModalReadingHost: View {
        @Bindable var model: Model
        let html: String
        @State private var previewIsExpanded = false
        var body: some View {
            VStack {
                if !previewIsExpanded {
                    HTMLWebView(html: html, baseURL: nil, storage: model.storage)
                        .frame(width: 360, height: 500)
                }
            }
            .onChange(of: model.expanded) { _, expanded in
                if expanded { previewIsExpanded = true }
            }
            .fullScreenCover(isPresented: $model.expanded, onDismiss: {
                previewIsExpanded = false
            }) {
                HTMLWebView(html: html, baseURL: nil, storage: model.storage)
            }
        }
    }

    @Test func nativeFullScreenCoverPreservesReadingPassage() async throws {
        guard #available(iOS 27.1, *) else { return }
        let url = try #require(Bundle.main.url(forResource: "Welcome to ghostWriter Markdown", withExtension: "md"))
        let markdown = try String(contentsOf: url, encoding: .utf8)
        let html = HTMLTemplate.document(title: "Trial", body: MarkdownRenderer.html(from: markdown), baseFontPointSize: 17)
        let model = Model()
        let host = UIHostingController(rootView: ModalReadingHost(model: model, html: html))
        let window = makeWindow(host)
        defer { window.isHidden = true }
        for _ in 0..<100 {
            if let view = model.storage.webView, !view.isLoading, view.scrollView.contentSize.height > 1000 { break }
            try await Task.sleep(for: .milliseconds(100))
        }
        let webView = try #require(model.storage.webView)
        let measurement = "Array.from(document.querySelectorAll('h2')).find(h => h.textContent === 'Make Lists').getBoundingClientRect().top"
        let initialTop = try #require(try await webView.evaluateJavaScript(measurement, in: nil, contentWorld: .defaultClient) as? Double)
        webView.scrollView.setContentOffset(CGPoint(x: 0, y: initialTop), animated: false)
        for expanded in [false, true, false] {
            model.expanded = expanded
            try await Task.sleep(for: .milliseconds(800))
            #expect(model.storage.webView === webView)
            #expect(!webView.isLoading)
            let top = try #require(try await webView.evaluateJavaScript(measurement, in: nil, contentWorld: .defaultClient) as? Double)
            // Allow ordinary line-sized reflow, but catch the former jump to
            // the end of the document during native presentation handoff.
            #expect(abs(top) < 24)
            print("Native modal: expanded=\(expanded), bounds=\(webView.bounds), content=\(webView.scrollView.contentSize), offset=\(webView.scrollView.contentOffset), Make Lists top=\(top)")
        }
    }

    // Diagnostic only: records native reflow without correcting scroll or focus.
    @Test func reportPreviewPassageAcrossWidthChanges() async throws {
        let url = try #require(Bundle.main.url(forResource: "Welcome to ghostWriter Markdown", withExtension: "md"))
        let markdown = try String(contentsOf: url, encoding: .utf8)
        let html = HTMLTemplate.document(title: "Trial", body: MarkdownRenderer.html(from: markdown), baseFontPointSize: 17)
        let host = UIViewController()
        let window = makeWindow(host)
        defer { window.isHidden = true }
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 360, height: 500), configuration: configuration)
        host.view.addSubview(webView)
        webView.loadHTMLString(html, baseURL: url.deletingLastPathComponent())
        for _ in 0..<100 {
            if !webView.isLoading, webView.scrollView.contentSize.height > 1000 { break }
            try await Task.sleep(for: .milliseconds(100))
        }
        #expect(webView.scrollView.contentSize.height > 1000)
        let headingTop = "Array.from(document.querySelectorAll('h2')).find(h => h.textContent === 'Make Lists').getBoundingClientRect().top"
        let y = try #require(try await webView.evaluateJavaScript(headingTop, in: nil, contentWorld: .defaultClient) as? Double)
        webView.scrollView.setContentOffset(CGPoint(x: 0, y: y), animated: false)
        for width in [360.0, 720.0, 360.0] {
            webView.frame.size.width = width
            webView.layoutIfNeeded()
            try await Task.sleep(for: .milliseconds(500))
            let top = try #require(try await webView.evaluateJavaScript(headingTop, in: nil, contentWorld: .defaultClient) as? Double)
            let passage = try await webView.evaluateJavaScript("Array.from(document.querySelectorAll('h1,h2,p,li,pre,table')).find(e => e.getBoundingClientRect().bottom > 0)?.textContent?.slice(0,100)", in: nil, contentWorld: .defaultClient)
            let scroll = webView.scrollView
            print("Preview reflow: width=\(width), viewport=\(scroll.bounds.height), contentHeight=\(scroll.contentSize.height), offset=\(scroll.contentOffset.y), Make Lists top=\(top), passage=\(String(describing: passage))")
        }
        // Separate a width change from the temporary removal and zero-sized
        // layout that can occur when a representable changes presentation.
        for zeroSize in [false, true] {
            let anchorY = try #require(try await webView.evaluateJavaScript(headingTop, in: nil, contentWorld: .defaultClient) as? Double)
            webView.scrollView.setContentOffset(CGPoint(x: 0, y: webView.scrollView.contentOffset.y + anchorY), animated: false)
            webView.removeFromSuperview()
            if zeroSize {
                webView.frame = .zero
                webView.layoutIfNeeded()
                try await Task.sleep(for: .milliseconds(300))
            }
            webView.frame = CGRect(x: 0, y: 0, width: 720, height: 700)
            host.view.addSubview(webView)
            webView.layoutIfNeeded()
            try await Task.sleep(for: .milliseconds(500))
            let top = try #require(try await webView.evaluateJavaScript(headingTop, in: nil, contentWorld: .defaultClient) as? Double)
            print("Preview reattachment: zeroSize=\(zeroSize), bounds=\(webView.bounds), content=\(webView.scrollView.contentSize), offset=\(webView.scrollView.contentOffset), Make Lists top=\(top)")
        }
    }
}

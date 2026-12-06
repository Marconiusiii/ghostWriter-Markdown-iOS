import SwiftUI

/// Development-only comparison; no persisted user preference or device detection.
enum EditorRenderExperiment {
    case baseline, split, sheet

    static var current: Self {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-DuoRenderSplit") { return .split }
        if ProcessInfo.processInfo.arguments.contains("-DuoRenderSheet") { return .sheet }
        #endif
        return .baseline
    }
}

struct EditorRenderSnapshot: Identifiable {
    let id = UUID()
    let title: String
    let markdown: String
    let documentURL: URL?
}

/// Composition of Apple's arrangement and ordinary controls, not a custom layout.
@available(iOS 27.1, *)
struct EditorRenderWorkspace<Editor: View>: View {
    @Binding var snapshot: EditorRenderSnapshot?
    @ViewBuilder var editor: () -> Editor
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var webViewStorage = HTMLWebView.Storage()
    @State private var showingExpandedPreview = false
    // Keep the embedded representable detached until the cover has dismissed.
    @State private var previewIsExpanded = false
    @State private var isCalendarLayout = false
    @State private var keyboardIsVisible = false

    private var splitAxes: Axis.Set {
        guard snapshot != nil, horizontalSizeClass != .compact else { return [] }
        if isCalendarLayout {
            return keyboardIsVisible ? [] : .vertical
        }
        return [.horizontal, .vertical]
    }

    var body: some View {
        ArrangementView {
            editor()
                .accessibilityElement(children: .contain)
        } secondary: {
            if let snapshot, !previewIsExpanded, !(isCalendarLayout && keyboardIsVisible) {
                VStack(spacing: 0) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 16) {
                            closeButton.fixedSize()
                            previewHeading.fixedSize()
                            Spacer(minLength: 0)
                            expandButton.fixedSize()
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            closeButton
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 16) {
                                    previewHeading.fixedSize()
                                    Spacer(minLength: 0)
                                    expandButton.fixedSize()
                                }
                                VStack(alignment: .leading, spacing: 8) {
                                    previewHeading
                                    expandButton
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding()
                    RenderedHTMLView(title: snapshot.title, markdown: snapshot.markdown,
                                     documentURL: snapshot.documentURL, presentation: .embedded,
                                     webViewStorage: webViewStorage)
                }
                .background(Color.pageBackground)
                .accessibilityElement(children: .contain)
            }
        }
        .arrangementViewStyle(.split.axes(splitAxes))
        .background {
            // Measure the workspace before keyboard avoidance, so the keyboard
            // cannot turn calendar mode into a landscape arrangement.
            Color.clear
                .onGeometryChange(for: Bool.self) { geometry in
                    geometry.size.height > geometry.size.width
                } action: { isCalendar in
                    isCalendarLayout = isCalendar
                    if isCalendar && keyboardIsVisible && !previewIsExpanded { snapshot = nil }
                }
                .ignoresSafeArea(.keyboard)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
            // UIKit may update the underlying editor's keyboard during a
            // rotation. An expanded review owns this snapshot until dismissal.
            guard !previewIsExpanded else { return }
            // Rotation can send a show notification for a zero-height keyboard.
            // That is not text entry and must not discard the rendered snapshot.
            guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            guard frame.height > 0, frame.width > 0 else {
                keyboardIsVisible = false
                return
            }
            keyboardIsVisible = true
            if isCalendarLayout { snapshot = nil }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
            keyboardIsVisible = false
        }
        .onChange(of: snapshot?.id) { _, _ in
            webViewStorage = HTMLWebView.Storage()
        }
        .fullScreenCover(isPresented: $showingExpandedPreview, onDismiss: {
            keyboardIsVisible = false
            previewIsExpanded = false
        }) {
            if let snapshot {
                VStack(spacing: 0) {
                    HStack {
                        Button("Return to Split View") { showingExpandedPreview = false }
                        Spacer()
                        Text("Rendered").accessibilityAddTraits(.isHeader)
                    }
                    .padding()
                    RenderedHTMLView(title: snapshot.title, markdown: snapshot.markdown,
                                     documentURL: snapshot.documentURL, presentation: .embedded,
                                     webViewStorage: webViewStorage)
                }
                .background(Color.pageBackground)
            }
        }
    }

    private var previewHeading: some View {
        Text("Rendered").accessibilityAddTraits(.isHeader)
    }

    private var expandButton: some View {
        Button("Expand", systemImage: "arrow.up.left.and.arrow.down.right") {
            keyboardIsVisible = false
            previewIsExpanded = true
            showingExpandedPreview = true
        }
    }

    private var closeButton: some View {
        Button("Close Preview") { snapshot = nil }
    }
}

import SwiftUI

enum EditorRenderLayout {
    static func supportsSplit(hasDivisionRegion: Bool, horizontalSizeClass: UserInterfaceSizeClass?) -> Bool {
        hasDivisionRegion && horizontalSizeClass == .regular
    }
}

struct EditorRenderSnapshot: Identifiable {
    let id = UUID()
    let title: String
    let markdown: String
    let documentURL: URL?
    var baseStyle: HTMLExportStyle = .ghostWriter
}

/// Composition of Apple's arrangement and ordinary controls, not a custom layout.
@available(iOS 27.1, *)
struct EditorRenderWorkspace<Editor: View>: View {
    @Binding var snapshot: EditorRenderSnapshot?
    var splitEnabled = true
    let session: EditorTextSession
    var onResumeEditing: () -> Void = {}
    @State private var calendarPosition: EditorTextSession.RenderPosition?
    @State private var expandedPosition: EditorTextSession.RenderPosition?
    @ViewBuilder var editor: () -> Editor
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var webViewStorage = HTMLWebView.Storage()
    @State private var showingExpandedPreview = false
    // Keep the embedded representable detached until the cover has dismissed.
    @State private var previewIsExpanded = false
    @State private var isCalendarLayout = false
    @State private var keyboardIsVisible = false
    // The cover retains its dismissal callback from presentation. Read current
    // availability from state so reopening while reviewing is respected.
    @State private var splitSpaceIsAvailable = true

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var splitAxes: Axis.Set {
        guard splitEnabled, snapshot != nil, horizontalSizeClass != .compact else { return [] }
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
            if let snapshot, splitEnabled, !previewIsExpanded, !(isCalendarLayout && keyboardIsVisible) {
                VStack(spacing: 0) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 0) {
                            closeButton
                            previewHeading.fixedSize(horizontal: true, vertical: false)
                            expandButton
                        }
                        VStack(alignment: .leading, spacing: 0) {
                            closeButton
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 0) {
                                    previewHeading.fixedSize(horizontal: true, vertical: false)
                                    expandButton
                                }
                                VStack(alignment: .leading, spacing: 0) {
                                    previewHeading.frame(maxWidth: .infinity, alignment: .leading)
                                    expandButton
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .background(Color.panelBackground)
                    RenderedHTMLView(title: snapshot.title, markdown: snapshot.markdown,
                                     documentURL: snapshot.documentURL, baseStyle: snapshot.baseStyle, presentation: .embedded,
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
                    if isCalendar && keyboardIsVisible && !previewIsExpanded { discardPreviewForTyping() }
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
            guard session.keyboardOccupiesContent(frame) else {
                keyboardIsVisible = false
                return
            }
            keyboardIsVisible = true
            if isCalendarLayout { discardPreviewForTyping() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
            keyboardIsVisible = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UITextView.textDidBeginEditingNotification)) { note in
            guard let view = note.object as? UITextView, session.ownsEditor(view) else { return }
            calendarPosition = nil
        }
        .onChange(of: snapshot?.id) { _, id in
            webViewStorage = HTMLWebView.Storage()
            if id != nil, isCalendarLayout, keyboardIsVisible, !previewIsExpanded {
                if calendarPosition == nil { calendarPosition = session.pauseForRender() }
            }
        }
        .onChange(of: splitEnabled, initial: true) { _, enabled in
            splitSpaceIsAvailable = enabled
            // Keep an open review available when the inner display gives way
            // to a compact display, without moving or recreating the editor.
            if !enabled, snapshot != nil, !previewIsExpanded {
                expandPreview()
            }
        }
        .fullScreenCover(isPresented: $showingExpandedPreview, onDismiss: {
            keyboardIsVisible = false
            previewIsExpanded = false
            if session.returnFromRender(expandedPosition) { onResumeEditing() }
            expandedPosition = nil
            if !splitSpaceIsAvailable { closePreview() }
        }) {
            if let snapshot {
                VStack(spacing: 0) {
                    let layout = dynamicTypeSize.isAccessibilitySize || horizontalSizeClass == .compact
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                        : AnyLayout(HStackLayout(spacing: 0))
                    layout {
                        if splitEnabled {
                            Button { showingExpandedPreview = false } label: {
                                Text("Return to Split View").ghostActionLabel(surface: .panelBackground)
                                    .ghostHeaderCell(.leading)
                            }
                            .buttonStyle(.plain)
                        } else {
                            Button { showingExpandedPreview = false } label: {
                                Text("Back").ghostActionLabel(surface: .panelBackground)
                                    .ghostHeaderCell(.leading)
                            }
                            .buttonStyle(.plain)
                        }
                        previewHeading.frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .background(Color.panelBackground)
                    RenderedHTMLView(title: snapshot.title, markdown: snapshot.markdown,
                                     documentURL: snapshot.documentURL, baseStyle: snapshot.baseStyle, presentation: .embedded,
                                     webViewStorage: webViewStorage)
                }
                .background(Color.pageBackground)
            }
        }
    }

    private var previewHeading: some View {
        Text("Rendered")
            .ghostHeading()
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityAddTraits(.isHeader)
    }

    private var expandButton: some View {
        Button {
            expandPreview()
        } label: {
            Label("Expand", systemImage: "arrow.up.left.and.arrow.down.right")
                .ghostActionLabel(surface: .panelBackground)
                .ghostHeaderCell(.trailing)
        }
        .buttonStyle(.plain)
    }

    private func expandPreview() {
        expandedPosition = session.pauseForRender()
        keyboardIsVisible = false
        previewIsExpanded = true
        showingExpandedPreview = true
    }

    private func discardPreviewForTyping() {
        calendarPosition = nil
        snapshot = nil
    }

    private func closePreview() {
        snapshot = nil
        if session.closeCalendarPreview(calendarPosition) { onResumeEditing() }
        calendarPosition = nil
    }

    private var closeButton: some View {
        Button {
            closePreview()
        } label: {
            Text("Close Preview").ghostActionLabel(surface: .panelBackground)
                .ghostHeaderCell(.leading)
        }
        .buttonStyle(.plain)
    }
}

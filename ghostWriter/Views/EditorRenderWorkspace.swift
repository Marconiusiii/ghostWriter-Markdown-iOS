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

    var body: some View {
        ArrangementView {
            editor()
        } secondary: {
            if let snapshot {
                VStack(spacing: 0) {
                    HStack {
                        Text("Rendered")
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Button("Close") { self.snapshot = nil }
                    }
                    .padding()
                    RenderedHTMLView(title: snapshot.title, markdown: snapshot.markdown,
                                     documentURL: snapshot.documentURL, presentation: .embedded)
                }
                .background(Color.pageBackground)
            }
        }
        .arrangementViewStyle(.split)
    }
}

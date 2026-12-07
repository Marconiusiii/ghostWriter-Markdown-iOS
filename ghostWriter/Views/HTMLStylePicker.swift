import SwiftUI

nonisolated enum HTMLExportStyle: String, CaseIterable, Identifiable, Sendable {
    case none
    case standard
    case ghostWriter

    var id: Self { self }
}

struct HTMLStylePicker: View {
    @Binding var selection: HTMLExportStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("HTML style")
                .accessibilityHidden(true)
            Picker("HTML style", selection: $selection) {
                Text("None").tag(HTMLExportStyle.none)
                Text("Standard").tag(HTMLExportStyle.standard)
                Text(verbatim: "ghostWriter").tag(HTMLExportStyle.ghostWriter)
            }
            .pickerStyle(.wheel)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("HTML style")
        }
    }
}

nonisolated enum HTMLExportOutput: String, CaseIterable, Identifiable, Sendable {
    case completeDocument
    case contentOnly

    var id: Self { self }
}

struct HTMLExportOptions: View {
    @Binding var output: HTMLExportOutput
    @Binding var style: HTMLExportStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("HTML output")
                .accessibilityHidden(true)
            Picker("HTML output", selection: $output) {
                Text("Complete document").tag(HTMLExportOutput.completeDocument)
                Text("Content only").tag(HTMLExportOutput.contentOnly)
            }
            .pickerStyle(.wheel)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("HTML output")
        }
        if output == .completeDocument {
            HTMLStylePicker(selection: $style)
        }
    }
}

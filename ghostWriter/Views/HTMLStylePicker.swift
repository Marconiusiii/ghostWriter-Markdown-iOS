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

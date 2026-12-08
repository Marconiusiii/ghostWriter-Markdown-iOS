import SwiftUI

struct DocumentBaseStyleView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selection: HTMLExportStyle
    let onSave: (HTMLExportStyle) -> Void

    init(initialStyle: HTMLExportStyle, onSave: @escaping (HTMLExportStyle) -> Void) {
        _selection = State(initialValue: initialStyle)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Base style", selection: $selection) {
                    Text("Standard").tag(HTMLExportStyle.standard)
                    Text(verbatim: "ghostWriter").tag(HTMLExportStyle.ghostWriter)
                    Text("None").tag(HTMLExportStyle.none)
                }
                .pickerStyle(.wheel)
                Button("Save") { onSave(selection) }
            }
            .navigationTitle("Base style")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
            }
        }
    }
}

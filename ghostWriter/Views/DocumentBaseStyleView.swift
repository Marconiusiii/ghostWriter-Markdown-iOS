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
                NativeMenuPicker(
                    title: "Base style",
                    selection: $selection,
                    options: [.standard, .ghostWriter, .none],
                    optionLabel: \.label
                )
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

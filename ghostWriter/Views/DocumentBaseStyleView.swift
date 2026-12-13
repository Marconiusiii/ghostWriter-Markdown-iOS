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
                .ghostControlRows()
                Button { onSave(selection) } label: {
                    Text("Save").ghostActionLabel(primary: true, surface: .panelBackground)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets())
                .ghostRows()
            }
            .ghostControlList()
            .navigationTitle("Base style")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                .ghostToolbarItem()
            }
        }
    }
}

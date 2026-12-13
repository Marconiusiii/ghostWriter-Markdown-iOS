import SwiftUI

/// Uses the List's native edit mode and reordering behavior.
struct FileOrderEditButton: View {
    @Binding var editMode: EditMode
    var libraryRow = false

    var body: some View {
        Button {
            editMode = editMode.isEditing ? .inactive : .active
        } label: {
            let title = Text(editMode.isEditing ? "Done Editing" : "Edit")
            if libraryRow {
                title.ghostLibraryRowLabel()
            } else {
                title
            }
        }
        .tint(Color.ghostAccent)
        .ghostRows()
        .accessibilityLabel(editMode.isEditing ? "Done Editing" : "Edit Document Order")
        .accessibilityInputLabels(editMode.isEditing
            ? ["Done Editing", "Done"]
            : ["Edit", "Edit Files", "Edit Documents", "Edit Document Order", "Edit File Order"])
    }
}

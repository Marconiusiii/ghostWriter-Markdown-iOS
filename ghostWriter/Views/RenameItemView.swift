import SwiftUI

struct RenameItemView: View {
    let title: LocalizedStringKey
    let fieldLabel: LocalizedStringKey
    @Binding var name: String
    let onCancel: () -> Void
    let onRename: () -> Void
    @FocusState private var nameFieldFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                VStack(alignment: .leading, spacing: 6) {
                    Text(fieldLabel)
                        .font(.subheadline)
                        .accessibilityHidden(true)
                    TextField("", text: $name)
                        .ghostField()
                        .focused($nameFieldFocused)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                        .accessibilityLabel(fieldLabel)
                }
                .ghostRows()
                Button("Rename", action: onRename)
                    .ghostProminentButtonStyle()
                    .ghostRows()
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { nameFieldFocused = true }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                .ghostToolbarItem()
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Dismiss") { nameFieldFocused = false }
                        .accessibilityLabel("Dismiss keyboard")
                }
            }
        }
    }
}

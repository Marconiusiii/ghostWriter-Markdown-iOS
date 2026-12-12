import SwiftUI

/// A labeled native menu picker. Each option's value is also its stable identity.
struct NativeMenuPicker<Selection: Hashable>: View {
    let title: LocalizedStringKey
    @Binding var selection: Selection
    let options: [Selection]
    let optionLabel: (Selection) -> String

    var body: some View {
        Picker(title, selection: $selection) {
            ForEach(options, id: \.self) { option in
                Text(verbatim: optionLabel(option)).tag(option)
            }
        }
        .pickerStyle(.menu)
    }
}

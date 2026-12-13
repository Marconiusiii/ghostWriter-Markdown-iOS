import SwiftUI

/// A labeled native menu picker. Each option's value is also its stable identity.
struct NativeMenuPicker<Selection: Hashable>: View {
    let title: LocalizedStringKey
    @Binding var selection: Selection
    let options: [Selection]
    let optionLabel: (Selection) -> String

    var body: some View {
        Picker(selection: $selection) {
            ForEach(options, id: \.self) { option in
                Text(verbatim: optionLabel(option)).tag(option)
            }
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.ghostText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .pickerStyle(.menu)
        .labeledContentStyle(.automatic)
        .tint(Color.ghostAccent)
        .multilineTextAlignment(.leading)
        .lineLimit(nil)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .ghostControlRows()
    }
}

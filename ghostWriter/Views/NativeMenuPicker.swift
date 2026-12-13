import SwiftUI

/// A labeled native menu picker. Each option's value is also its stable identity.
struct NativeMenuPicker<Selection: Hashable>: View {
    let title: LocalizedStringKey
    @Binding var selection: Selection
    let options: [Selection]
    let optionLabel: (Selection) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(Color.ghostText)
                .accessibilityHidden(true)
            // The menu reports a single-line height even when its selection wraps.
            // Measure the current value with space for the menu indicator and insets.
            Text(verbatim: optionLabel(selection))
                .padding(.leading, 12)
                .padding(.trailing, 52)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .hidden()
                .overlay(alignment: .leading) {
                    Picker(title, selection: $selection) {
                        ForEach(options, id: \.self) { option in
                            Text(verbatim: optionLabel(option)).tag(option)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Color.ghostAccent)
                    .labelsHidden()
                    .multilineTextAlignment(.leading)
                    .frame(maxHeight: .infinity)
                }
        }
        .ghostRows()
    }
}

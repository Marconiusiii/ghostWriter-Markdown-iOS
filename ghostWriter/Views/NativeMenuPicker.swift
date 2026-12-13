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
        .labeledContentStyle(PickerRowLayout(value: optionLabel(selection)))
        .tint(Color.ghostAccent)
        .multilineTextAlignment(.leading)
        .lineLimit(nil)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .ghostControlRows()
    }
}

/// The menu reports a single line even when its selected value wraps.
/// Reserve the wrapped text height while keeping the native label and menu.
private struct PickerRowLayout: LabeledContentStyle {
    let value: String
    @ScaledMetric private var indicatorWidth: CGFloat = 28

    func makeBody(configuration: Configuration) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                configuration.label.fixedSize()
                Spacer(minLength: 0)
                configuration.content.fixedSize()
            }
            VStack(alignment: .leading, spacing: 0) {
                configuration.label
                ZStack(alignment: .leading) {
                    Text(verbatim: value)
                        .padding(.trailing, indicatorWidth)
                        .fixedSize(horizontal: false, vertical: true)
                        .hidden()
                    configuration.content.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }
            }
        }
    }
}

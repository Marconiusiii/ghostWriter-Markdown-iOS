import SwiftUI

extension View {
    /// Use on the content inside each navigation destination and app-owned sheet.
    func ghostScreen() -> some View {
        modifier(GhostScreen())
    }

    /// Limit line length inside the scrollable surface, keeping the background full width.
    func ghostColumn(maxWidth: CGFloat = 720) -> some View {
        frame(maxWidth: maxWidth, alignment: .leading)
            .frame(maxWidth: .infinity)
    }

    /// Apply to a Section or row, since List owns the space outside its rows.
    func ghostRows() -> some View {
        listRowBackground(Color.panelBackground)
            .listRowSeparatorTint(Color.ghostBorder)
    }

    func ghostField() -> some View {
        modifier(GhostField())
    }

    func ghostSecondaryButtonStyle() -> some View {
        buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .tint(Color.accentSoft)
            .foregroundStyle(Color.ghostAccent)
            .overlay {
                Capsule().strokeBorder(Color.ghostBorder).allowsHitTesting(false)
            }
    }

    func ghostHeading() -> some View {
        font(.headline)
            .foregroundStyle(Color.ghostAccent)
    }
}

private struct GhostScreen: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content
            .tint(Color.ghostAccent)
            .scrollContentBackground(.hidden)
            .background(Color.pageBackground.ignoresSafeArea())
            .presentationBackground(Color.pageBackground)
            .toolbarBackground(Color.panelBackground, for: .navigationBar, .bottomBar)
            .toolbarBackground(.visible, for: .navigationBar, .bottomBar)
            .listSectionSeparatorTint(contrast == .increased || reduceTransparency ? Color.ghostBorder : nil)
    }
}

private struct GhostField: ViewModifier {
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .foregroundStyle(Color.ghostText)
            .tint(Color.ghostAccent)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(minHeight: 44)
            .background(Color.editorBackground, in: RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(Color.ghostBorder, lineWidth: contrast == .increased ? 2 : 1)
                    .allowsHitTesting(false)
            }
    }
}

extension ToolbarContent {
    /// Keep native placement and interaction on an opaque navigation bar.
    @ToolbarContentBuilder
    func ghostToolbarItem() -> some ToolbarContent {
        if #available(iOS 26, *) {
            sharedBackgroundVisibility(.hidden)
        } else {
            self
        }
    }
}

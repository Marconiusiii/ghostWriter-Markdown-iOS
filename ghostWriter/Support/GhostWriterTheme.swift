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

    // Scope these defaults to screens with consecutive controls. Keep the
    // normal row insets for prose, library rows and unrelated forms.
    func ghostControlList() -> some View {
        self
            .environment(\.defaultMinListRowHeight, 44)
            .listRowSpacing(0)
            .listSectionSpacing(0)
            .ghostColumn()
            .ghostScreen()
    }

    func ghostControlRows() -> some View {
        self
            .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
            .ghostRows()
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

    // Keep the visual inset inside each native button's label.
    func ghostActionLabel(
        primary: Bool = false, fillsWidth: Bool = true, surface: Color = .pageBackground
    ) -> some View {
        self
            .padding(.horizontal, 8)
            .frame(minWidth: 40, maxWidth: fillsWidth ? .infinity : nil, minHeight: 40)
            .foregroundStyle(primary ? Color.white : Color.ghostAccent)
            .background(primary ? Color.controlFill : Color.accentSoft, in: Capsule())
            .overlay { Capsule().strokeBorder(Color.ghostBorder) }
            .padding(2)
            .background(surface)
    }

    func ghostActionIcon(accessibilitySize: Bool, primary: Bool = false, surface: Color = .pageBackground) -> some View {
        self
            .font(.system(size: accessibilitySize ? 30 : 22, weight: .medium))
            .frame(height: 40)
            .ghostActionLabel(primary: primary, surface: surface)
    }

    // Stretch the native label to the height of its row while keeping the
    // artwork at its intrinsic height. The parent row uses its ideal height.
    func ghostHeaderCell(_ edges: Edge.Set = [], inset: CGFloat = 12, alignment: Alignment = .center) -> some View {
        self
            .padding(edges, inset)
            .frame(minHeight: 44, maxHeight: .infinity, alignment: alignment)
            .contentShape(Rectangle())
    }

    func ghostLibraryTextRow() -> some View {
        self
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(.horizontal, 16)
            .contentShape(Rectangle())
    }

    func ghostLibraryRowLabel() -> some View {
        ghostLibraryTextRow()
            .background(Color.panelBackground)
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

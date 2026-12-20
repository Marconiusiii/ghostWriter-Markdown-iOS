import SwiftUI

struct LibraryFolderScreen {
	let url: URL
	let dismiss: DismissAction
}

struct LibraryFolderDestination<Content: View>: View {
	let url: URL
	let onDeparture: (URL) -> Void
	@ViewBuilder let content: (LibraryFolderScreen) -> Content
	@Environment(\.dismiss) private var dismiss

	var body: some View {
		// Resolve dismissal inside this stack entry so both Back and Escape
		// return to its immediate parent, including in nested folders.
		content(LibraryFolderScreen(url: url, dismiss: dismiss))
			.accessibilityAction(.escape) { dismiss() }
			.onDisappear { onDeparture(url) }
	}
}

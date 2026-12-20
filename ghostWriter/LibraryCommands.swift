import Combine
import SwiftUI

struct NewLibraryDocumentKey: FocusedValueKey {
	typealias Value = PassthroughSubject<Void, Never>
}
extension FocusedValues {
	var newLibraryDocument: NewLibraryDocumentKey.Value? {
		get { self[NewLibraryDocumentKey.self] }
		set { self[NewLibraryDocumentKey.self] = newValue }
	}
}

struct LibraryCommands: Commands {
	@FocusedValue(\.newLibraryDocument) private var newDocument
	var body: some Commands {
		CommandGroup(replacing: .newItem) {
			Button("New Document") { newDocument?.send(()) }
				.keyboardShortcut("n", modifiers: .command)
				.disabled(newDocument == nil)
		}
	}
}

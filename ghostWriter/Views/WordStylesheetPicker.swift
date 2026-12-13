import SwiftUI

struct WordStylesheetPicker: View {
    @Binding var selection: String
    @Environment(DocumentStore.self) private var store
    @State private var choices: [WordStylesheetLoader.Choice] = []
    @State private var loading = true
    @State private var failure: String?

    private var filenames: [String] {
        var names = [""] + choices.filter { $0.error == nil }.map(\.filename)
        if !names.contains(selection) { names.append(selection) }
        return names
    }

    private func stylesheetName(_ filename: String) -> String {
        if filename.isEmpty { return String(localized: "Standard Word output") }
        if let choice = choices.first(where: { $0.filename == filename && $0.error == nil }) {
            return choice.name
        }
        return String(localized: "\(filename) — unavailable")
    }

    var body: some View {
        Group {
            NativeMenuPicker(
                title: "Word stylesheet",
                selection: $selection,
                options: filenames,
                optionLabel: stylesheetName
            )
            .ghostRows()
            .task {
                do {
                    let root = store.directory
                    let work = Task.detached { try await WordStylesheetLoader.choices(in: root) }
                    choices = try await withTaskCancellationHandler { try await work.value } onCancel: { work.cancel() }
                } catch is CancellationError { return }
                catch { failure = error.localizedDescription }
                loading = false
            }
            if loading { ProgressView("Checking stylesheets…") }
            if let failure { Text(failure) }
            ForEach(choices.filter { $0.error != nil }) { choice in
                Text("\(choice.filename): \(choice.error ?? "")")
            }
        }
    }

}

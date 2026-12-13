import SwiftUI

struct PowerPointImportOptionsView: View {
    let onImport: (PowerPointImportOptions) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var options: PowerPointImportOptions

    init(options: PowerPointImportOptions, onImport: @escaping (PowerPointImportOptions) -> Void) {
        _options = State(initialValue: options)
        self.onImport = onImport
    }

    var body: some View {
        NavigationStack {
            Form {
                Text("Choose what to include and exclude from the import.")
                    .ghostRows()
                Section("Include") {
                    Toggle("Slide text", isOn: $options.slideText)
                        .ghostFilledControlTint()
                    Toggle("Tables", isOn: $options.tables)
                        .ghostFilledControlTint()
                    Toggle("Images", isOn: $options.images)
                        .ghostFilledControlTint()
                    Toggle("Speaker notes", isOn: $options.speakerNotes)
                        .ghostFilledControlTint()
                    Toggle("Text formatting", isOn: $options.textFormatting)
                        .ghostFilledControlTint()
                    Toggle("Links", isOn: $options.links)
                        .ghostFilledControlTint()
                    Toggle("Hidden slides", isOn: $options.hiddenSlides)
                        .ghostFilledControlTint()
                }
                .ghostRows()
                Section {
                    DisclosureGroup("Additional options") {
                        Toggle("Decorative images", isOn: $options.decorativeImages)
                            .ghostFilledControlTint()
                            .disabled(!options.images)
                        Toggle("Slide numbers", isOn: $options.slideNumbers)
                            .ghostFilledControlTint()
                        Toggle("Dates", isOn: $options.dates)
                            .ghostFilledControlTint()
                        Toggle("Headers and footers", isOn: $options.footers)
                            .ghostFilledControlTint()
                    }
                }
                .ghostRows()
                Section {
                    Button("Import as Markdown") {
                        onImport(options)
                        dismiss()
                    }
                    .ghostProminentButtonStyle()
                    Button("Cancel", role: .cancel) { dismiss() }
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle("PowerPoint Import")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

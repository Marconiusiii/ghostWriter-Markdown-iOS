import SwiftUI

struct AcknowledgementsView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("Spanish translation") {
                    Text("Thank you to Jose María Ortiz and Mónica Montes for helping with the Spanish translation.")
                }
                .ghostRows()

                Section("German and Swiss German translations") {
                    Text("Thank you to Jonas Pauchard for helping with the German and Swiss German translations.")
                }
                .ghostRows()

                Section("Dutch translation") {
                    Text("Thank you to Jaap Wortel for helping with the Dutch translation.")
                }
                .ghostRows()

                Section("ZIPFoundation") {
                    Link(
                        "Project website",
                        destination: URL(string: "https://github.com/weichsel/ZIPFoundation")!
                    )
                    .tint(Color.ghostLink)
                    Text(license(named: "ZIPFoundation", fallback: zipFoundationFallback))
                        .textSelection(.enabled)
                }
                .ghostRows()

                Section("liblouis") {
                    Text("Braille translation for eBraille and Braille Ready Format export. Version 3.39.0, built from the upstream release source for iOS.")
                    Link(
                        "Project website",
                        destination: URL(string: "https://github.com/liblouis/liblouis")!
                    )
                    .tint(Color.ghostLink)
                    Text("liblouis is free software licensed under the GNU Lesser General Public License, version 2.1 or later. The project website provides the corresponding upstream source. Distribution of an app that statically links this library may require additional materials or permissions; this acknowledgement is not a claim that every distribution obligation is satisfied.")
                        .textSelection(.enabled)
                    Text(license(named: "liblouis", fallback: liblouisFallback))
                        .textSelection(.enabled)
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
            .navigationTitle("Acknowledgements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Back") { dismiss() }
                }
                .ghostToolbarItem()
            }
        }
    }

    private let zipFoundationFallback = "ZIPFoundation is available under the MIT License."

    private let liblouisFallback = "liblouis is available under the GNU Lesser General Public License, version 2.1 or later."

    private func license(named name: String, fallback: String) -> String {
        let bundledURL = Bundle.main.url(
            forResource: name,
            withExtension: "txt",
            subdirectory: "Licenses"
        ) ?? Bundle.main.url(forResource: name, withExtension: "txt")
        guard let bundledURL,
              let text = try? String(contentsOf: bundledURL, encoding: .utf8) else {
            return fallback
        }
        return text
    }
}

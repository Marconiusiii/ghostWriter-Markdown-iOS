import SwiftUI

nonisolated enum HTMLExportStyle: String, CaseIterable, Identifiable, Sendable {
    case none
    case standard
    case ghostWriter

    var id: Self { self }

    var label: String {
        switch self {
        case .none: return String(localized: "None")
        case .standard: return String(localized: "Standard")
        case .ghostWriter: return "ghostWriter"
        }
    }
}

struct HTMLStylePicker: View {
    @Binding var selection: HTMLExportStyle

    var body: some View {
        NativeMenuPicker(
            title: "HTML style",
            selection: $selection,
            options: HTMLExportStyle.allCases,
            optionLabel: \.label
        )
    }
}

nonisolated enum HTMLExportOutput: String, CaseIterable, Identifiable, Sendable {
    case completeDocument
    case contentOnly

    var id: Self { self }
}

struct HTMLExportOptions: View {
    @Binding var output: HTMLExportOutput
    @Binding var style: HTMLExportStyle

    var body: some View {
        NativeMenuPicker(
            title: "HTML output",
            selection: $output,
            options: HTMLExportOutput.allCases,
            optionLabel: { output in
                output == .completeDocument ? String(localized: "Complete document") : String(localized: "Content only")
            }
        )
        if output == .completeDocument {
            HTMLStylePicker(selection: $style)
        }
    }
}

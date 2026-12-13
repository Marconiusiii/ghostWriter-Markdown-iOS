//
//  PowerPointOptionsView.swift
//  ghostWriter
//
//  Presentation theme and font choices before export.
//

import SwiftUI

struct PowerPointOptionsView: View {
    let settings: AppSettings
    let onCancel: () -> Void
    let onExport: (PowerPointExportOptions) -> Void

    @State private var theme: PowerPointTheme
    @State private var font: PowerPointFont

    init(
        settings: AppSettings,
        onCancel: @escaping () -> Void,
        onExport: @escaping (PowerPointExportOptions) -> Void
    ) {
        self.settings = settings
        self.onCancel = onCancel
        self.onExport = onExport
        _theme = State(initialValue: settings.powerPointTheme)
        _font = State(initialValue: settings.powerPointFont)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NativeMenuPicker(
                        title: "Presentation theme",
                        selection: $theme,
                        options: PowerPointTheme.allCases,
                        optionLabel: \.label
                    )

                    NativeMenuPicker(
                        title: "Font family",
                        selection: $font,
                        options: PowerPointFont.allCases,
                        optionLabel: \.rawValue
                    )
                }
                .ghostControlRows()

                Section {
                    Button(action: export) {
                        Text("Export and share…").ghostActionLabel(primary: true, surface: .panelBackground)
                    }
                    .buttonStyle(.plain)
                    .listRowInsets(EdgeInsets())
                    Button("Cancel", role: .cancel, action: onCancel)
                }
                .ghostControlRows()
            }
            .ghostControlList()
            .navigationTitle("PowerPoint export")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func export() {
        settings.powerPointTheme = theme
        settings.powerPointFont = font
        onExport(PowerPointExportOptions(theme: theme, font: font))
    }
}

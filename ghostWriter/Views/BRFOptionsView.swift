//
//  BRFOptionsView.swift
//  ghostWriter
//
//  Collects the page geometry a BRF export needs.
//
//  BRF stores finished braille pages: the line width and page depth are written
//  into the file and cannot be changed by whatever reads it. A file wrapped for
//  40 cells reads badly on a 32-cell display, so these are asked rather than
//  assumed. The braille grade is asked for the same reason it is for eBraille.
//
//  BRF has no metadata container. This export creates practical UEB BRF for
//  displays and straightforward embossed pages, not a production transcription.
//

import SwiftUI

struct BRFOptionsView: View {
    @Environment(AppSettings.self) private var settings

    let onCancel: () -> Void
    let onExport: (BRFExportOptions) -> Void

    @State private var grade: BrailleGrade
    @State private var outputPurpose: BRFWriter.OutputPurpose = .brailleDisplay
    @State private var includeBraillePageNumbers = true
    @State private var layout: Layout
    @State private var cellsPerLine: Int
    @State private var linesPerPage: Int

    enum Layout: String, CaseIterable, Identifiable {
        case standard
        case custom

        var id: String { rawValue }
        var label: String {
            switch self {
            case .standard: return String(localized: "Common page, 40 cells by 25 lines")
            case .custom: return String(localized: "Custom braille page")
            }
        }
    }

    /// Widths and depths real braille hardware uses.
    private static let cellChoices = [20, 24, 27, 30, 32, 34, 38, 40, 42]
    private static let lineChoices = [6, 8, 10, 20, 24, 25, 26, 28, 30]

    init(
        settings: AppSettings,
        documentLanguage: String,
        onCancel: @escaping () -> Void,
        onExport: @escaping (BRFExportOptions) -> Void
    ) {
        self.onCancel = onCancel
        self.onExport = onExport
        _grade = State(initialValue: BrailleGrade.suggested(
            for: documentLanguage,
            englishDefault: settings.eBrailleGrade
        ))
        _layout = State(
            initialValue: settings.brfCellsPerLine == 40
                && settings.brfLinesPerPage == 25 ? .standard : .custom
        )
        _cellsPerLine = State(initialValue: settings.brfCellsPerLine)
        _linesPerPage = State(initialValue: settings.brfLinesPerPage)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NativeMenuPicker(title: "Braille code", selection: $grade,
                                     options: BrailleGrade.allCases, optionLabel: \.displayName)
                }
                .ghostControlRows()

                Section {
                    BRFPurposePicker(selection: $outputPurpose)
                } footer: {
                    Text("Embossed pages use the selected number of cells and lines. Paper and margins are set in your embossing software.")
                        .foregroundStyle(Color.ghostMuted)
                }
                .ghostControlRows()

                if outputPurpose == .embossedPages {
                    Section {
                        Toggle(
                            "Include braille page numbers",
                            isOn: $includeBraillePageNumbers
                        )
                        .ghostFilledControlTint()
                    } footer: {
                        Text("Page numbers appear at the bottom right.")
                            .foregroundStyle(Color.ghostMuted)
                    }
                    .ghostControlRows()
                }

                Section {
                    NativeMenuPicker(
                        title: "Layout",
                        selection: $layout,
                        options: Layout.allCases,
                        optionLabel: \.label
                    )
                }
                .ghostControlRows()

                if layout == .custom {
                    Section {
                        NativeMenuPicker(title: "Cells per line", selection: $cellsPerLine,
                                         options: Self.cellChoices, optionLabel: { String($0) })

                        NativeMenuPicker(title: "Lines per page", selection: $linesPerPage,
                                         options: Self.lineChoices, optionLabel: { String($0) })
                    } footer: {
                        if outputPurpose == .brailleDisplay {
                            Text("Match these dimensions to your braille display.")
                                .foregroundStyle(Color.ghostMuted)
                        } else {
                            Text("Match the cells per line and lines per page to the layout selected in your embossing software.")
                                .foregroundStyle(Color.ghostMuted)
                        }
                    }
                    .ghostControlRows()
                }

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
            .navigationTitle("Braille Ready Format")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func export() {
        settings.eBrailleGrade = grade
        let pageSetup = layout == .standard
            ? BRFWriter.PageSetup.standard
            : BRFWriter.PageSetup(
                cellsPerLine: cellsPerLine,
                linesPerPage: linesPerPage
            )
        settings.brfCellsPerLine = pageSetup.cellsPerLine
        settings.brfLinesPerPage = pageSetup.linesPerPage

        onExport(
            BRFExportOptions(
                grade: grade,
                pageSetup: pageSetup,
                outputPurpose: outputPurpose,
                includeBraillePageNumbers: includeBraillePageNumbers
            )
        )
    }
}

/// What a BRF export needs: the braille code, and the page it is written for.
nonisolated struct BRFExportOptions: Equatable, Sendable {
    let grade: BrailleGrade
    let pageSetup: BRFWriter.PageSetup
    let outputPurpose: BRFWriter.OutputPurpose
    let includeBraillePageNumbers: Bool
}

struct BRFPurposePicker: View {
    @Binding var selection: BRFWriter.OutputPurpose

    var body: some View {
        NativeMenuPicker(
            title: "Use",
            selection: $selection,
            options: [.brailleDisplay, .embossedPages],
            optionLabel: { purpose in
                switch purpose {
                case .brailleDisplay: return String(localized: "Braille display")
                case .embossedPages: return String(localized: "Embossed Output")
                }
            }
        )
    }
}

//
//  TableInsertionView.swift
//  ghostWriter
//
//  A short, linear form for choosing a Markdown table's dimensions.
//

import SwiftUI

struct TableInsertionView: View {
    let onInsert: (Int, Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var columns = 2
    @State private var rows = 3

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Insert Table")
                        .font(.title)
                        .foregroundStyle(Color.ghostAccent)
                        .accessibilityAddTraits(.isHeader)

                    Text(
                        "Choose how many columns and rows you want. "
                        + "The first row will name the columns."
                    )
                }
                .ghostRows()

                Section {
                    NativeMenuPicker(
                        title: "Columns",
                        selection: $columns,
                        options: Array(1...12),
                        optionLabel: { $0 == 1 ? String(localized: "1 column") : String(localized: "\($0) columns") }
                    )

                    NativeMenuPicker(
                        title: "Rows",
                        selection: $rows,
                        options: Array(2...20),
                        optionLabel: { String(localized: "\($0) rows") }
                    )
                }
                .ghostRows()

                Section {
                    Button("Insert Table") {
                        onInsert(columns, rows)
                        dismiss()
                    }
                    .ghostProminentButtonStyle()

                    Button("Cancel", role: .cancel) {
                        dismiss()
                    }
                }
                .ghostRows()
            }
            .ghostColumn()
            .ghostScreen()
        }
    }
}

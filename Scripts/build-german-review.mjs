import fs from "node:fs/promises";
import path from "node:path";
import { Workbook, SpreadsheetFile } from "@oai/artifact-tool";

const output = path.resolve(process.argv[2] ?? "outputs/ghostwriter-german-localization");
const manifest = JSON.parse(await fs.readFile(path.join(output, "review.json"), "utf8"));
const workbook = Workbook.create();
const previewDir = process.argv[3];
for (const name of ["Interface", "Help", "Welcome"]) {
    const rows = manifest.records.filter(row => row.sheet === name);
    if (!rows.length) continue;
    const sheet = workbook.worksheets.add(name);
    sheet.getRange("A1").values = [[`${name}: review the German translation`]];
    sheet.getRange("A2:H2").values = [manifest.headers];
    const values = rows.map(row => [row.id, row.context, row.english, row.german, row.correction ?? "", row.status, row.notes,
        (row.english.match(/%(?:\d+\$)?(?:[-+ #0]*\d*(?:\.\d+)?)?(?:ll|l|z)?[@diuoxXfFeEgGcCsSp%]/g) ?? []).join(", ")]);
    sheet.getRange(`A3:H${rows.length + 2}`).values = values.map(row => row.map(value => value.startsWith("=") ? "'" + value : value));
    const table = sheet.tables.add(`A2:H${rows.length + 2}`, true, `German${name}`);
    table.showFilterButton = false;
    table.showTotals = false;
    const used = sheet.getRange(`A1:H${rows.length + 2}`);
    used.format.font = { name: "Arial", size: 11, color: "#000000" };
    used.format.wrapText = true;
    used.format.verticalAlignment = "top";
    used.setNumberFormat("@");
    const widths = [205, 230, 380, 380, 320, 125, 250, 140];
    for (let col = 0; col < widths.length; col++) {
        sheet.getRange(`${String.fromCharCode(65 + col)}1:${String.fromCharCode(65 + col)}${rows.length + 2}`).format.columnWidthPx = widths[col];
    }
    sheet.getRange(`F3:F${rows.length + 2}`).dataValidation = {
        rule: { type: "list", values: ["Needs review", "Approved", "Changed", "Question"] }
    };
    used.format.autofitRows();
    for (let row = 3; row <= rows.length + 2; row++) {
        const range = sheet.getRange(`A${row}:H${row}`);
        range.format.rowHeight = range.format.rowHeight + 6;
    }
    sheet.getRange("A1:H1").format.rowHeight = 48;
    sheet.getRange("A2:H2").format.fill = "#E8E8E8";
    sheet.freezePanes.unfreeze();
}
workbook.recalculate();
console.log((await workbook.inspect({ kind: "match", searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#NUM!|#SPILL!", options: { useRegex: true, maxResults: 10 }, maxChars: 1500 })).ndjson);
for (const sheet of workbook.worksheets.items) {
    console.log((await workbook.inspect({ kind: "table", range: `${sheet.name}!A1:H4`, include: "values,formulas", tableMaxRows: 4, tableMaxCols: 8, maxChars: 1000 })).ndjson);
    if (previewDir) {
        await fs.mkdir(previewDir, { recursive: true });
        const image = await workbook.render({ sheetName: sheet.name, range: "A1:H5", scale: 1, format: "png" });
        await fs.writeFile(path.join(previewDir, `${sheet.name}.png`), new Uint8Array(await image.arrayBuffer()));
    }
}
const file = await SpreadsheetFile.exportXlsx(workbook);
await file.save(path.join(output, "ghostWriter-German-review.xlsx"));
console.log(`Saved ${manifest.records.length} review entries.`);

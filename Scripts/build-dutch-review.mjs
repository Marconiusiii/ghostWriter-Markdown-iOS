import fs from "node:fs/promises";
import path from "node:path";
import assert from "node:assert/strict";
import { Workbook, SpreadsheetFile, FileBlob } from "@oai/artifact-tool";

const output = path.resolve(process.argv[2] ?? "outputs/ghostwriter-dutch-localization");
const { headers, states, records } = JSON.parse(await fs.readFile(path.join(output, "review.json"), "utf8"));
if (!records.length) throw new Error("No entries need review.");
const book = Workbook.create();
const expected = new Map();
const widths = [246, 400, 400, 360, 152, 280];
for (const name of ["Interface", "Help", "Welkom"]) {
    const items = records.filter(r => r.sheet === name);
    if (!items.length) continue;
    const sheet = book.worksheets.add(name);
    const end = items.length + 2;
    const title = name + " - Controleer de Nederlandse vertaling. Kies een status in E. Zet bij Gewijzigd de hele tekst in D en bij Vraag je vraag in F. Laat A tot en met C en codes zoals %@ en %lld intact.";
    const rows = items.map(r => [r.context, r.english, r.dutch, r.correction ?? "", r.status ?? states[0], r.notes ?? ""]);
    expected.set(name, rows);
    const used = sheet.getRange("A1:F" + end);
    used.setNumberFormat("@");
    sheet.getRange("A1").values = [[title]];
    sheet.getRange("A2:F2").values = [headers];
    sheet.getRange("A3:F" + end).values = rows.map(row => row.map(t => t.startsWith("=") ? "'" + t : t));
    const table = sheet.tables.add("A2:F" + end, true, "Vertaling" + name);
    table.style = "TableStyleLight1";
    table.showFilterButton = false;
    table.showTotals = false;
    table.showBandedRows = false;
    used.format.font = { name: "Arial", size: 12, color: "#111111" };
    used.format.wrapText = true;
    used.format.verticalAlignment = "top";
    used.format.horizontalAlignment = "left";
    widths.forEach((width, i) => {
        const col = "ABCDEF"[i];
        sheet.getRange(col + "1:" + col + end).format.columnWidthPx = width;
    });
    sheet.getRange("A2:F2").format.fill = "#DAE9F2";
    sheet.getRange("A2:F2").format.rowHeight = 25;
    sheet.getRange("A1").format.rowHeight = 160;
    sheet.getRange("E3:E" + end).dataValidation = {rule: {type: "list", values: states}};
    // Allow for wrapping when Excel uses a different font metric.
    rows.forEach((row, i) => {
        const lines = Math.max(...row.map((value, j) => value.split("\n").reduce((n, line) =>
            n + Math.max(1, Math.ceil(line.length / Math.floor((widths[j] - 18) / 9))), 0)));
        sheet.getRange("A" + (i+3) + ":F" + (i+3)).format.rowHeight = Math.min(405, 18 * lines + 9);
    });
    sheet.freezePanes.unfreeze();
}
book.recalculate();
const file = path.join(output, "ghostWriter-Dutch-review.xlsx");
await (await SpreadsheetFile.exportXlsx(book)).save(file);
const reopened = await SpreadsheetFile.importXlsx(await FileBlob.load(file));
assert.deepEqual(reopened.worksheets.items.map(s => s.name), [...expected.keys()]);
for (const [name, rows] of expected) {
    const sheet = reopened.worksheets.getItem(name);
    const actual = sheet.getRange("A3:F" + (2+rows.length)).values;
    assert.deepEqual(actual.map(row => row.map(v => v ?? "")), rows);
    assert.equal(sheet.tables.items.length, 1);
    console.log((await reopened.inspect({kind: "table", range: name+"!A1:F4",
        include: "values,formulas", tableMaxRows: 4, tableMaxCols: 6, maxChars: 450})).ndjson);
}
console.log((await reopened.inspect({kind:"match", searchTerm:"#REF!|#DIV/0!|#VALUE!|#NAME\\?|#NUM!|#SPILL!",
    options:{useRegex:true,maxResults:5},maxChars:500})).ndjson);
console.log("Verified " + records.length + " rows in " + file);

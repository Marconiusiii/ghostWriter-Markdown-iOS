import fs from 'node:fs/promises';
import path from 'node:path';
import { Workbook, SpreadsheetFile } from '@oai/artifact-tool';

const output = path.resolve(process.argv[2]);
const previewDir = process.argv[3];
const manifest = JSON.parse(await fs.readFile(path.join(output, 'review.json'), 'utf8'));
const workbook = Workbook.create();
const widths = [240, 460, 460, 120, 240];

for (const name of ['Interface', 'Help', 'Welcome']) {
    const records = manifest.records.filter(row => row.sheet === name);
    if (!records.length) continue;
    const sheet = workbook.worksheets.add(name);
    sheet.showGridLines = false;
    sheet.getRange('A1:E1').values = [[
        `${name}: Spanish review`,
        'Edit Spanish directly. Set Status to Approved, Changed, or Question. Add questions in Feedback.',
        'Keep placeholders such as %@ and %lld, JSON field names, and Markdown symbols unchanged.',
        '', 'Return this XLSX workbook.'
    ]];
    sheet.getRange('A2:E2').values = [manifest.headers];
    const values = records.map(row => [
        row.item + (row.context ? '\n' + row.context : ''),
        row.english, row.spanish, 'Needs review', ''
    ]);
    sheet.getRange(`A3:E${records.length + 2}`).values = values;
    const table = sheet.tables.add(`A2:E${records.length + 2}`, true, `Spanish${name}`);
    table.showFilterButton = false;
    table.showTotals = false;
    const range = sheet.getRange(`A1:E${records.length + 2}`);
    range.setNumberFormat('@');
    range.format.font = { name: 'Arial', size: 11, color: '#111111', bold: false };
    range.format.wrapText = true;
    range.format.verticalAlignment = 'top';
    widths.forEach((width, index) => {
        sheet.getRange(`${String.fromCharCode(65 + index)}1:${String.fromCharCode(65 + index)}${records.length + 2}`).format.columnWidthPx = width;
    });
    range.format.autofitRows();
    for (let index = 0; index < values.length; index++) {
        // Word wrapping needs room for both languages and intentional newlines.
        const lines = Math.max(...values[index].map((text, col) => String(text).split('\n')
            .reduce((sum, line) => sum + Math.max(1, Math.ceil(line.length / Math.floor(widths[col] / 7.5))), 0)));
        sheet.getRange(`A${index + 3}:E${index + 3}`).format.rowHeight = Math.min(409, Math.max(34, lines * 14 + 12));
    }
    sheet.getRange('A1:E1').format.rowHeight = 66;
    sheet.getRange('A2:E2').format.rowHeight = 26;
    sheet.getRange('A2:E2').format.fill = '#E8E8E8';
    sheet.getRange(`D3:D${records.length + 2}`).dataValidation = {
        rule: { type: 'list', values: ['Needs review', 'Approved', 'Changed', 'Question'] }
    };
    sheet.freezePanes.unfreeze();
}
workbook.recalculate();
console.log((await workbook.inspect({kind: 'workbook,sheet,table', maxChars: 2000, tableMaxRows: 2, tableMaxCols: 5})).ndjson);
if (previewDir) {
    await fs.mkdir(previewDir, { recursive: true });
    for (const sheet of workbook.worksheets.items) {
        const records = manifest.records.filter(row => row.sheet === sheet.name);
        const longest = records.reduce((best, row, index) => row.spanish.length > records[best].spanish.length ? index : best, 0) + 3;
        for (const [label, range] of [['start', 'A1:E5'], ['longest', `A${longest}:E${longest}`]]) {
            const preview = await workbook.render({sheetName: sheet.name, range, scale: 1, format: 'png'});
            await fs.writeFile(path.join(previewDir, `${sheet.name}-${label}.png`), new Uint8Array(await preview.arrayBuffer()));
        }
    }
}
const file = await SpreadsheetFile.exportXlsx(workbook);
await file.save(path.join(output, 'ghostWriter-Spanish-followup.xlsx'));
console.log(`Saved ${manifest.records.length} outstanding entries.`);

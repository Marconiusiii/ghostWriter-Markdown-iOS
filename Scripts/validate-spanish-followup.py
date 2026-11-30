#!/usr/bin/env python3
"""Validate a simplified Spanish workbook, without importing or writing files."""
import argparse
from collections import Counter
import importlib.util
import json
from pathlib import Path
import re
import openpyxl

ROOT = Path(__file__).resolve().parents[1]
DEFAULT = ROOT / 'outputs/ghostwriter-spanish-followup-simple-2026-11-28'
spec = importlib.util.spec_from_file_location('german_review', Path(__file__).with_name('german-localization-review.py'))
review = importlib.util.module_from_spec(spec)
spec.loader.exec_module(review)


def context_label(record):
    return record['item'] + ('\n' + record['context'] if record['context'] else '')


def validate_rows(records, sheets, headers):
    expected = {context_label(row): row for row in records}
    if len(expected) != len(records):
        raise ValueError('Duplicate manifest item labels.')
    if set(sheets) != {row['sheet'] for row in records}:
        raise ValueError('Unexpected or missing worksheets.')
    seen, counts = set(), Counter()
    for name, rows in sheets.items():
        if rows[1] != headers:
            raise ValueError(f'Unexpected columns in {name}.')
        for values in rows[2:]:
            if not any(value is not None and value != '' for value in values):
                continue
            if len(values) != 5:
                raise ValueError(f'Unexpected columns in {name}.')
            label, english, spanish, status, feedback = values
            if label not in expected or label in seen:
                raise ValueError(f'Duplicate or unknown item: {label}')
            record = expected[label]
            if record['sheet'] != name or record['english'] != english:
                raise ValueError(f'English source or worksheet changed: {record["item"]}')
            if status not in ('Needs review', 'Approved', 'Changed', 'Question'):
                raise ValueError(f'Unknown status: {record["item"]}')
            if not isinstance(spanish, str) or not spanish.strip():
                raise ValueError(f'Empty Spanish: {record["item"]}')
            if review.placeholder_arguments(record['key']) != review.placeholder_arguments(spanish):
                raise ValueError(f'Placeholder mismatch: {record["item"]}')
            for pattern in (r'https?://[^\s)]+', r'\[\^[^\]]+\]', r'\{\{[^}]+\}\}', r'</?u>'):
                if Counter(re.findall(pattern, english)) != Counter(re.findall(pattern, spanish)):
                    raise ValueError(f'Protected syntax changed: {record["item"]}')
            if '"tactile"' in english and '"tactile"' not in spanish:
                raise ValueError(f'Tactile image marker changed: {record["item"]}')
            # Generated labels concatenate identifiers after their final space.
            if english.endswith(' ') and not spanish.endswith(' '):
                raise ValueError(f'Required final space missing: {record["item"]}')
            if 'Markdown Reference example:' in record['context']:
                pattern = r'^(\s*(?:#{1,6} |[-*] (?:\[[ xX]\] )?|\d+\. |>+ ))'
                marker = re.match(pattern, english)
                if marker and not spanish.startswith(marker[1]):
                    raise ValueError(f'Markdown prefix changed: {record["item"]}')
            seen.add(label)
            counts[status] += 1
    if seen != set(expected):
        raise ValueError('Workbook is missing review items.')
    return counts


def validate(workbook_path, manifest_path):
    manifest = json.loads(manifest_path.read_text())
    book = openpyxl.load_workbook(workbook_path, read_only=True, data_only=False)
    sheets = {}
    try:
        for sheet in book:
            rows = []
            for cells in sheet:
                if any(cell.data_type == 'f' for cell in cells):
                    raise ValueError(f'Formula found in {sheet.title}.')
                rows.append([cell.value for cell in cells])
            sheets[sheet.title] = rows
    finally:
        book.close()
    counts = validate_rows(manifest['records'], sheets, manifest['headers'])
    catalog = json.loads((ROOT / 'ghostWriter/Localizable.xcstrings').read_text())['strings']
    for record in manifest['records']:
        if record['kind'] == 'catalog':
            live = catalog.get(record['key'])
            if live is None:
                raise ValueError(f'Source removed since handoff: {record["item"]}')
            english = live.get('localizations', {}).get('en', {}).get('stringUnit', {}).get('value', record['key'])
            spanish = live.get('localizations', {}).get('es', {}).get('stringUnit', {}).get('value', '')
            if english != record['english'] or spanish != record['current_spanish']:
                raise ValueError(f'App source or translation changed since handoff: {record["item"]}')
    print(f'Validated {len(manifest["records"])} entries: {dict(counts)}. No files changed.')
    return counts


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('workbook', type=Path, nargs='?', default=DEFAULT / 'ghostWriter-Spanish-followup.xlsx')
    parser.add_argument('--manifest', type=Path, default=DEFAULT / 'review.json')
    args = parser.parse_args()
    try:
        validate(args.workbook, args.manifest)
    except (ValueError, KeyError) as error:
        parser.exit(1, str(error) + '\n')

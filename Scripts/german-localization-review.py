#!/usr/bin/env python3
"""Prepare German review data, or validate/import a returned workbook.

prepare writes review.json for build-german-review.mjs. import is read-only
unless --apply is supplied. Requires openpyxl only for reading returned XLSX.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
from swiss_german import sync_resources, swiss_text

ROOT = Path(__file__).resolve().parents[1]
CATALOG = Path("ghostWriter/Localizable.xcstrings")
WELCOME = Path("ghostWriter/Resources/Welcome to ghostWriter Markdown.md")
GERMAN_WELCOME = Path("ghostWriter/de.lproj/Welcome to ghostWriter Markdown.md")
LEDGER = Path("Documentation/German translation review.json")
DEFAULT_OUTPUT = ROOT / "outputs/ghostwriter-german-localization"
HEADERS = ["Stable ID", "Context", "English source", "German draft", "Correction", "Review status", "Notes", "Placeholders"]
OPTIONAL_HEADERS = {"German (CH, ss instead of ß)", "Your response", "Next step"}
PRINTF = re.compile(r"%(?:\d+\$)?(?:[-+ #0]*\d*(?:\.\d+)?)?(?:ll|l|z)?[@diuoxXfFeEgGcCsSp%]")


def digest(text):
    return hashlib.sha256(text.encode()).hexdigest()


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2, separators=(",", " : ")) + "\n", encoding="utf-8")


def placeholder_arguments(text):
    """Compare argument positions and types, allowing explicit argument order."""
    arguments = Counter()
    next_position = 1
    for token in PRINTF.findall(text):
        if token == "%%":
            arguments[(0, "%")] += 1
            continue
        position = re.match(r"%(\d+)\$", token)
        if position:
            index = int(position[1])
            token = "%" + token[position.end():]
        else:
            index = next_position
            next_position += 1
        arguments[(index, token)] += 1
    return arguments


def help_keys(root):
    """Read the same paragraph boundaries and code fences as the manual builder."""
    result = set()
    in_code = False
    for block in (root / "ghostWriter/Resources/ghostWriter Help Manual.md").read_text().strip().split("\n\n"):
        if block.startswith("```") or in_code:
            if block.count("```") % 2:
                in_code = not in_code
            continue
        result.add(re.sub(r"^#+ ", "", block))
    return result


def records(root):
    catalog = read_json(root / CATALOG)
    active_help = help_keys(root)
    missing = active_help - catalog["strings"].keys()
    if missing:
        raise ValueError("Help text missing from catalog: " + sorted(missing)[0])
    result = []
    for key, entry in catalog["strings"].items():
        if not key or (entry.get("extractionState") == "stale" and key not in active_help):
            continue
        german = entry.get("localizations", {}).get("de", {}).get("stringUnit", {}).get("value")
        if not german:
            raise ValueError("Missing German translation: " + key)
        english = entry.get("localizations", {}).get("en", {}).get("stringUnit", {}).get("value", key)
        result.append(dict(id="DE-" + digest("catalog:" + key)[:16], kind="catalog", key=key,
            sheet="Help" if key in active_help else "Interface", english=english, german=german,
            context=entry.get("comment", "") or ("Help text" if key in active_help else "App text")))
    source = (root / WELCOME).read_text().strip().split("\n\n")
    translated = (root / GERMAN_WELCOME).read_text().strip().split("\n\n")
    if len(source) != len(translated):
        raise ValueError("Welcome paragraph counts differ; reconcile before preparing review.")
    for index, (english, german) in enumerate(zip(source, translated)):
        result.append(dict(id="DE-" + digest(f"welcome:{index}:{english}")[:16], kind="welcome",
            key=str(index), sheet="Welcome", english=english, german=german, context=f"Welcome document, block {index + 1}"))
    return result


def prepare(args):
    rows = records(args.root)
    ledger = read_json(args.root / LEDGER) if (args.root / LEDGER).exists() else {}
    for row in rows:
        previous = ledger.get(row["id"], {})
        approved = previous.get("status") == "Approved" and previous.get("english") == row["english"] and previous.get("german") == row["german"]
        row["status"] = "Approved" if approved else (previous.get("status", "Needs review") if previous.get("english") == row["english"] and previous.get("status") != "Approved" else "Needs review")
        row["notes"] = previous.get("notes", "") if previous.get("english") == row["english"] else ""
        row["correction"] = previous.get("german", "") if previous.get("english") == row["english"] and previous.get("german") != row["german"] else ""
    if not args.include_approved:
        rows = [r for r in rows if r["status"] != "Approved"]
    args.output.mkdir(parents=True, exist_ok=True)
    write_json(args.output / "review.json", {"version": 1, "headers": HEADERS, "records": rows})
    print(f"Prepared {len(rows)} review entries.")


def import_review(args):
    import openpyxl
    manifest = read_json(args.manifest)
    expected = {r["id"]: r for r in manifest["records"]}
    if len(expected) != len(manifest["records"]):
        raise ValueError("Duplicate manifest IDs.")
    current = {r["id"]: r for r in records(args.root)}
    book = openpyxl.load_workbook(args.workbook, read_only=True, data_only=False)
    accepted, pending, seen = [], [], set()
    information_only = 0
    compact = manifest.get("layout") == "compact-followup"
    if compact and set(book.sheetnames) != {"Answers", "Review"}:
        raise ValueError("Expected Answers and Review worksheets.")
    for sheet in book:
        rows = sheet.iter_rows()
        next(rows)
        headers = [c.value for c in next(rows)]
        if compact and sheet.title == "Answers":
            if headers != ["Reference", "Question", "Answer"]:
                raise ValueError("Unexpected columns in Answers.")
            answers = {a[0]: a for a in manifest["answers"]}
            found = set()
            for cells in rows:
                if all(c.value is None for c in cells):
                    continue
                values = [c.value for c in cells]
                if any(c.data_type == "f" for c in cells) or values[0] in found or values != answers.get(values[0]):
                    raise ValueError("Answers changed; enter translation feedback on Review.")
                found.add(values[0])
            if found != set(answers):
                raise ValueError("Workbook is missing answers.")
            continue
        if compact:
            if headers not in (["Item", "English", "German", "Status", "Feedback"],
                               ["Item", "English", "German", "Status", "Feedback", "German (Swiss spelling)"]):
                raise ValueError("Unexpected columns in Review.")
            labels = {r["item"]: r["id"] for r in expected.values()}
            if len(labels) != len(expected):
                raise ValueError("Duplicate review item labels.")
        elif headers[:len(HEADERS)] != HEADERS or any(h not in OPTIONAL_HEADERS for h in headers[len(HEADERS):]) or len(set(headers)) != len(headers):
            raise ValueError(f"Unexpected columns in {sheet.title}.")
        for cells in rows:
            if all(c.value is None for c in cells):
                continue
            if any(c.data_type == "f" for c in cells[:len(HEADERS)]):
                raise ValueError(f"Formula in review row {sheet.title}!{cells[0].row}.")
            if compact:
                label, english, correction, status, notes = [c.value for c in cells[:5]]
                identifier = labels.get(label)
                draft = expected.get(identifier, {}).get("german")
                if notes == "No feedback yet":
                    notes = ""
            else:
                identifier, context, english, draft, correction, status, notes, placeholders = [c.value for c in cells[:len(HEADERS)]]
            if identifier in seen or identifier not in expected:
                raise ValueError(f"Duplicate or unknown ID: {identifier}")
            seen.add(identifier)
            original = expected[identifier]
            if compact:
                notes = "\n\n".join(part for part in (original.get("notes", ""), notes) if part)
            if english != original.get("workbook_english", original["english"]) or draft != original["german"]:
                raise ValueError(f"Source/draft edited: {identifier}")
            # Follow-up workbooks retain answered/retired questions as context,
            # without allowing those historical rows to overwrite current text.
            if original.get("review_only"):
                if status != original["status"] or correction != (original.get("correction") or None):
                    raise ValueError(f"Answered question changed; use its current review entry: {identifier}")
                information_only += 1
                continue
            live = current.get(identifier)
            if live is None or any(live[k] != original[k] for k in ("english", "german", "key", "kind")):
                raise ValueError(f"Source or draft changed since this workbook was prepared: {identifier}")
            if status not in ("Needs review", "Approved", "Changed", "Question"):
                raise ValueError(f"Unknown review status: {identifier}")
            if status == "Changed" and not correction:
                raise ValueError(f"Changed requires a correction: {identifier}")
            translation = correction if compact or correction else draft
            if not isinstance(translation, str) or not translation.strip():
                raise ValueError(f"Empty translation: {identifier}")
            format_source = original["key"] if original["kind"] == "catalog" else english
            if placeholder_arguments(format_source) != placeholder_arguments(translation):
                raise ValueError(f"Placeholder mismatch: {identifier}")
            if compact and len(headers) == 6:
                swiss = cells[5].value
                if not isinstance(swiss, str) or swiss != swiss_text(translation):
                    raise ValueError(f"Swiss translation differs from generation rules: {identifier}")
            item = dict(live, german=translation, status="Approved" if status in ("Approved", "Changed") else status, notes=notes or "")
            if original.get("workbook_english"):
                item["notes"] += "\n\nReviewed against earlier English wording: " + original["workbook_english"]
            (accepted if item["status"] == "Approved" else pending).append(item)
    if seen != set(expected):
        raise ValueError("Workbook is missing review rows.")
    print(f"Validated {len(seen)} entries: {len(accepted)} approved, {len(pending)} pending.")
    if information_only:
        print(f"Retained {information_only} answered or retired questions for reference only.")
    if not args.apply:
        print("Read-only check. Use --apply to import approved translations.")
        return
    catalog = read_json(args.root / CATALOG)
    welcome = (args.root / GERMAN_WELCOME).read_text().strip().split("\n\n")
    ledger = read_json(args.root / LEDGER) if (args.root / LEDGER).exists() else {}
    for row in accepted:
        if row["kind"] == "catalog":
            catalog["strings"][row["key"]]["localizations"]["de"]["stringUnit"] = {"state": "translated", "value": row["german"]}
        else:
            welcome[int(row["key"])] = row["german"]
        ledger[row["id"]] = row
    for row in pending:
        ledger[row["id"]] = row
    write_json(args.root / CATALOG, catalog)
    (args.root / GERMAN_WELCOME).write_text("\n\n".join(welcome) + "\n", encoding="utf-8")
    write_json(args.root / LEDGER, ledger)
    sync_resources(args.root)
    print("Imported approved translations. Regenerate the Help manual before building.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    sub = parser.add_subparsers(dest="command", required=True)
    make = sub.add_parser("prepare")
    make.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    make.add_argument("--include-approved", action="store_true")
    review = sub.add_parser("import")
    review.add_argument("workbook", type=Path)
    review.add_argument("--manifest", type=Path, default=DEFAULT_OUTPUT / "review.json")
    review.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    try:
        (prepare if args.command == "prepare" else import_review)(args)
    except (ValueError, KeyError) as error:
        parser.exit(1, str(error) + "\n")


if __name__ == "__main__":
    main()

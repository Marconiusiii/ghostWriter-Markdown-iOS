#!/usr/bin/env python3
"""Build the private source snapshot and validate returned Dutch workbooks."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "ghostWriter"
CAT = APP / "Localizable.xcstrings"
STORE = APP / "Store/SupportGhostWriter.storekit"
WELCOME = "Welcome to ghostWriter Markdown.md"
LEDGER = ROOT / "Documentation/Dutch translation review.json"
OUTPUT = ROOT / "outputs/ghostwriter-dutch-localization"
HEADERS = ["Context", "Engels", "Nederlands", "Voorstel", "Status", "Opmerkingen"]
STATES = ["Te beoordelen", "Goedgekeurd", "Gewijzigd", "Vraag"]
FORMAT = re.compile(r"%((?:[1-9]\d*\$)?)(lld|ld|lf|@|d|f|u|%)")
STORE_DESCRIPTION = "Help keep ghostWriter writing and haunting."


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def save(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2, separators=(",", " : ")) + "\n", encoding="utf-8")


def formats(s):
    result = Counter()
    index = 0
    for pos, kind in FORMAT.findall(s):
        if not pos and kind != "%":
            index += 1
        result[(int(pos[:-1]) if pos else index, kind)] += 1
    return result


def validate(original, proposed):
    if not proposed.strip() or formats(original) != formats(proposed) or proposed.count("%") != original.count("%"):
        raise ValueError("Check text and placeholders: " + original[:60])
    protected = r"\{\{[^{}]*\}\}|https?://[^\s)\]]+|</?[a-z][^>\n]*>|" + r"^#{1,6} |^[-*] (?:\[[ x]\] )?|^\d+\. |^\x60{3}\w*|\||\x60+|\*+|~~|\[\^[^\]]+\]"
    if Counter(re.findall(protected, original, re.M)) != Counter(re.findall(protected, proposed, re.M)):
        raise ValueError("Check Markdown, links or template fields: " + original[:60])
    if original.endswith(" ") != proposed.endswith(" "):
        raise ValueError("Preserve trailing space: " + original)


def manual():
    text = (APP / "Resources/ghostWriter Help Manual.md").read_text().strip()
    result = {}
    section = "Handleiding"
    for block in re.findall(r"^\x60{3}[^\n]*\n.*?^\x60{3}$|^[^\n].*?(?=\n\n|\Z)", text, re.M | re.S):
        if block.startswith("\x60\x60\x60html\n"):
            block = block[8:-4]
        elif block.startswith("\x60\x60\x60"):
            continue
        key = re.sub(r"^#+ ", "", block)
        result.setdefault(key, section)
        if key != block:
            section = key
    return result


def context(files):
    for pattern, name in [
        ("Acknowledgements", "Dankwoord"), ("SupportStore", "Steun"),
        ("WhyGhost", "Het verhaal"), ("MarkdownReference", "Markdown-naslagwerk"),
        ("Braille|BRF|Liblouis", "Braille"), ("PowerPoint", "PowerPoint"),
        ("Word[A-Z]", "Word"), ("DocumentStatus", "Statusbalk"),
        ("Settings|AppLaunch", "Instellingen"), ("Library|DocumentStore|DocumentRow", "Bibliotheek"),
        ("Editor|MarkdownTextView|LineNavigation|Outline", "Editor"),
        ("Insertion|InsertActions", "Invoegen"), ("Export|Share|HTML|Compilation", "Export"),
        ("Import", "Import"), ("Folder", "Mappen"), ("Welcome", "Welkomstscherm"),
        ("Document|ICloud", "Documenten")]:
        if any(re.search(pattern, f) for f in files):
            return name
    return "Interface"


def records():
    strings = read(CAT)["strings"]
    topics = manual()
    if topics.keys() - strings.keys():
        raise ValueError("Missing Help entries: " + str(topics.keys() - strings.keys()))
    sources = {p.stem: p.read_text().replace('\\"', '"').replace("\\n", "\n")
               for p in APP.rglob("*.swift")}
    rows = []
    def add(key, sheet, label, english, dutch, kind="catalog"):
        identifier = hashlib.sha256((kind + ":" + key).encode()).hexdigest()[:20]
        rows.append(dict(id=identifier, key=key, sheet=sheet, context=label, english=english,
                         dutch=dutch, kind=kind))

    for key, entry in strings.items():
        if not key or entry.get("extractionState") == "stale":
            continue
        loc = entry.get("localizations", {})
        english = loc.get("en", {}).get("stringUnit", {}).get("value", key)
        dutch = loc["nl"]["stringUnit"]["value"]
        if formats(english) != formats(dutch):
            raise ValueError("Format mismatch: " + key)
        if english == dutch and (not re.search("[A-Za-z]", FORMAT.sub("", english))
                or english.startswith(("![", "[home]", "[Marconius]", "\x60", "let note ="))):
            continue
        if key in topics:
            title = topics[key]
            label = strings[title]["localizations"]["nl"]["stringUnit"]["value"] if title in strings else title
            add(key, "Help", label, english, dutch)
            continue
        literal = '"' + key + '"'
        files = [file for file, source in sources.items() if literal in source]
        if not files and FORMAT.search(key):
            chunks = FORMAT.split(key)[::3]
            match = re.compile('"' + r'\\\([^"\n]*?\)'.join(map(re.escape, chunks)) + '"')
            files = [file for file, source in sources.items() if match.search(source)]
        # Retired manual Help paragraphs can remain in the catalog after a rewrite.
        if entry.get("extractionState") == "manual" and not files and key != STORE_DESCRIPTION and not FORMAT.search(key):
            continue
        label = context(files) if len(files) < 3 else "Algemeen"
        if key == STORE_DESCRIPTION or (label != "Het verhaal" and re.search(r"haunt|support spirits|support options|your support|support was recorded|verify this support", key, re.I)):
            label = "Steun"
        if key in {"Markdown Editor", "Indent", "Outdent", "Dismiss keyboard", "Dismiss Keyboard"}:
            label = "Toetsenbord en editor"
        add(key, "Interface", label, english, dutch)
    order = {key: i for i, key in enumerate(topics)}
    rows.sort(key=lambda r: (0, r["context"], r["english"].casefold()) if r["sheet"] == "Interface"
              else (1, order[r["key"]]))
    source, target = [(APP / folder / WELCOME).read_text().strip().split("\n\n")
                      for folder in ["Resources", "nl.lproj"]]
    if len(source) != len(target):
        raise ValueError("Welcome blocks differ")
    section = "Welkomstdocument"
    for index, (english, dutch) in enumerate(zip(source, target)):
        if english.startswith("#"):
            section = dutch.lstrip("# ")
        if english != dutch:
            add(str(index), "Welkom", section, english, dutch, "welcome")
    return rows


def prepare(folder, include_approved):
    ledger = read(LEDGER) if LEDGER.exists() else {}
    pending = []
    for row in records():
        prior = ledger.get(row["id"], {})
        if prior.get("english") == row["english"] and prior.get("dutch") == row["dutch"]:
            if prior.get("status") == STATES[1] and not include_approved:
                continue
            row.update(status=prior["status"], notes=prior["notes"], correction=prior.get("correction", ""))
        pending.append(row)
    folder.mkdir(exist_ok=True, parents=True)
    save(folder / "review.json", dict(headers=HEADERS, states=STATES, records=pending))
    print(Counter(r["sheet"] for r in pending))


def validate_rows(snapshot, current, rows):
    expected = {(r["sheet"], r["context"], r["english"], r["dutch"]): r for r in snapshot}
    if len(expected) != len(snapshot):
        raise ValueError("Ambiguous review rows")
    live = {r["id"]: r for r in current}
    changes = {}
    for sheet, fields in rows:
        if len(fields) != len(HEADERS) or not all(isinstance(x, str) for x in fields):
            raise ValueError("Expected six text columns")
        label, english, draft, correction, status, notes = fields
        original = expected.pop((sheet, label, english, draft), None)
        if original is None:
            raise ValueError("Modified or duplicate review row: " + english[:70])
        item = live.get(original["id"])
        if not item or any(original[k] != item[k] for k in ("english", "dutch", "key", "kind")):
            raise ValueError("Source or draft changed: " + english[:70])
        if status not in STATES or (status == STATES[2] and not correction.strip()):
            raise ValueError("Check review status or correction: " + english[:70])
        if status == STATES[1] and correction and correction != draft:
            raise ValueError("Use Gewijzigd for corrections: " + english[:70])
        if status == STATES[2]:
            validate(draft, correction)
            if item["kind"] == "welcome" and "\n\n" in correction:
                raise ValueError("Keep Welcome paragraphs separate")
            item = dict(item, dutch=correction)
            status, correction = STATES[1], ""
        changes[item["id"]] = dict(item, status=status, notes=notes, correction=correction)
    if expected:
        raise ValueError("Missing review rows")
    return changes


def read_rows(path, snapshot):
    from openpyxl import load_workbook
    book = load_workbook(path, read_only=True, data_only=False, keep_links=False)
    try:
        if set(book.sheetnames) != {row["sheet"] for row in snapshot}:
            raise ValueError("Unexpected sheets")
        for sheet in book:
            rows = sheet.iter_rows()
            title = next(rows)
            if any(c.data_type == "f" for c in title) or [c.value for c in next(rows)] != HEADERS:
                raise ValueError("Unexpected headers")
            for cells in rows:
                if any(c.data_type in ("f", "e") for c in cells):
                    raise ValueError("Formula or error in " + sheet.title)
                if any(c.value is not None for c in cells):
                    yield sheet.title, [c.value if c.value is not None else "" for c in cells]
    finally:
        book.close()


def apply_changes(changes):
    catalog = read(CAT)
    welcome = APP / "nl.lproj" / WELCOME
    blocks = welcome.read_text().strip().split("\n\n")
    for row in changes.values():
        if row["status"] != STATES[1]:
            continue
        if row["kind"] == "welcome":
            blocks[int(row["key"])] = row["dutch"]
        else:
            catalog["strings"][row["key"]]["localizations"]["nl"]["stringUnit"]["value"] = row["dutch"]
    def translation(key):
        return catalog["strings"][key]["localizations"]["nl"]["stringUnit"]["value"]
    config = read(STORE)
    for product in config["products"]:
        for loc in product["localizations"]:
            if loc["locale"] == "nl_NL":
                loc["displayName"] = translation(product["referenceName"])
                loc["description"] = translation(STORE_DESCRIPTION)
    save(CAT, catalog)
    welcome.write_text("\n\n".join(blocks) + "\n")
    if config != read(STORE):
        save(STORE, config)
    subprocess.run([sys.executable, "-B", str(ROOT / "Scripts/generate-help-manual.py")], check=True)
    ledger = read(LEDGER) if LEDGER.exists() else {}
    save(LEDGER, {**ledger, **changes})


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="command", required=True)
    prep = commands.add_parser("prepare")
    prep.add_argument("--output", type=Path, default=OUTPUT)
    prep.add_argument("--include-approved", action="store_true")
    review = commands.add_parser("import")
    review.add_argument("workbook", type=Path)
    review.add_argument("--manifest", type=Path, default=OUTPUT / "review.json")
    review.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    if args.command == "prepare":
        prepare(args.output, args.include_approved)
    else:
        snapshot = read(args.manifest)["records"]
        changes = validate_rows(snapshot, records(), read_rows(args.workbook, snapshot))
        print(Counter(row["status"] for row in changes.values()))
        if args.apply:
            apply_changes(changes)

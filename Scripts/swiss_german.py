"""Derive Swiss written German from the reviewed German spelling conventions.

The translator's de-CH column uses these substitutions only. Keep code spans
and fenced examples literal, and retain each German string's review state.
"""
from copy import deepcopy
import json
from pathlib import Path
import re


def swiss_text(text):
    def prose(value):
        value = value.replace("ß", "ss").replace("ẞ", "SS").replace("„", "«").replace("“", "»")
        # Reviewed integer limits only: do not reinterpret decimals or versions.
        return re.sub(r"(?<![\w.])(?:150\.000|4\.096)(?![\w.])",
                      lambda match: match[0].replace(".", "'"), value)

    def inline(value):
        # A closing delimiter must have exactly the opening backtick run length.
        pattern = re.compile(r"(?<!`)(`+)(?!`)(.*?)(?<!`)\1(?!`)", re.S)
        result, start = [], 0
        for match in pattern.finditer(value):
            result.extend((prose(value[start:match.start()]), match[0]))
            start = match.end()
        return "".join(result) + prose(value[start:])

    result, pending = [], []
    fence = None
    for line in text.splitlines(keepends=True):
        if fence:
            result.append(line)
            if re.fullmatch(r" {0,3}" + re.escape(fence[0]) + "{" + str(len(fence)) + r",}[ \t]*\r?\n?", line):
                fence = None
            continue
        opening = re.match(r" {0,3}(`{3,}|~{3,})(.*)", line)
        if opening and not (opening[1][0] == "`" and "`" in opening[2]):
            result.append(inline("".join(pending)))
            pending = []
            fence = opening[1]
            result.append(line)
        else:
            pending.append(line)
    return "".join(result) + inline("".join(pending))


def swiss_localization(german):
    """Preserve metadata and any plural/device variation structure."""
    localized = deepcopy(german)

    def visit(node):
        if isinstance(node, dict):
            if "stringUnit" in node:
                node["stringUnit"]["value"] = swiss_text(node["stringUnit"]["value"])
            for key, child in node.items():
                if key != "stringUnit":
                    visit(child)
    visit(localized)
    return localized


def sync_resources(root):
    root = Path(root)
    path = root / "ghostWriter/Localizable.xcstrings"
    catalog = json.loads(path.read_text(encoding="utf-8"))
    for entry in catalog["strings"].values():
        translations = entry.get("localizations", {})
        if "de" in translations:
            translations["de-CH"] = swiss_localization(translations["de"])
    path.write_text(json.dumps(catalog, ensure_ascii=False, indent=2, separators=(",", " : ")) + "\n", encoding="utf-8")
    folder = root / "ghostWriter/de-CH.lproj"
    folder.mkdir(exist_ok=True)
    name = "Welcome to ghostWriter Markdown.md"
    (folder / name).write_text(swiss_text((root / "ghostWriter/de.lproj" / name).read_text(encoding="utf-8")), encoding="utf-8")

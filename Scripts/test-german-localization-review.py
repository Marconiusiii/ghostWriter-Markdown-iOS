#!/usr/bin/env python3
"""Exercise returned-workbook validation in temporary copies only."""
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from zipfile import ZipFile
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/german-localization-review.py"
OUTPUT = ROOT / "outputs/ghostwriter-german-localization"
NAMESPACE = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
spec = importlib.util.spec_from_file_location("german_review", SCRIPT)
review = importlib.util.module_from_spec(spec)
spec.loader.exec_module(review)


class GermanReviewTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="german-review-test-")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        for filename in ["ghostWriter/Localizable.xcstrings", "ghostWriter/Resources/Welcome to ghostWriter Markdown.md",
                         "ghostWriter/Resources/ghostWriter Help Manual.md", "ghostWriter/de.lproj/Welcome to ghostWriter Markdown.md"]:
            target = self.root / filename
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / filename, target)
        (self.root / "Documentation").mkdir()
        self.manifest = json.loads((OUTPUT / "review.json").read_text())
        # Reconstruct the handoff baseline so these tests stay useful after an
        # actual reviewed workbook has been imported into the working project.
        catalog_path = self.root / "ghostWriter/Localizable.xcstrings"
        catalog = json.loads(catalog_path.read_text())
        welcome = (self.root / review.GERMAN_WELCOME).read_text().strip().split("\n\n")
        for row in self.manifest["records"]:
            if row["kind"] == "catalog":
                entry = catalog["strings"].setdefault(row["key"], {})
                entry["extractionState"] = "manual"
                entry.setdefault("localizations", {})["de"] = {"stringUnit": {"state": "needs_review", "value": row["german"]}}
            else:
                welcome[int(row["key"])] = row["german"]
        catalog_path.write_text(json.dumps(catalog))
        (self.root / review.GERMAN_WELCOME).write_text("\n\n".join(welcome) + "\n")

    def modified_workbook(self, changes):
        target = self.root / "returned.xlsx"
        with ZipFile(OUTPUT / "ghostWriter-German-review.xlsx") as source, ZipFile(target, "w") as destination:
            for entry in source.infolist():
                data = source.read(entry)
                if entry.filename == "xl/worksheets/sheet1.xml":
                    tree = ET.fromstring(data)
                    for address, text in changes.items():
                        row_id = "".join(c for c in address if c.isdigit())
                        row = tree.find(f"{{{NAMESPACE}}}sheetData/{{{NAMESPACE}}}row[@r='{row_id}']")
                        cell = row.find(f"{{{NAMESPACE}}}c[@r='{address}']")
                        if cell is None:
                            cell = ET.SubElement(row, f"{{{NAMESPACE}}}c", {"r": address})
                        for child in list(cell):
                            cell.remove(child)
                        cell.set("t", "inlineStr")
                        ET.SubElement(ET.SubElement(cell, f"{{{NAMESPACE}}}is"), f"{{{NAMESPACE}}}t").text = text
                    data = ET.tostring(tree)
                destination.writestr(entry, data)
        return target

    def run_import(self, workbook, apply=False, manifest=None):
        command = [sys.executable, str(SCRIPT), "--root", str(self.root), "import", str(workbook), "--manifest", str(manifest or OUTPUT / "review.json")]
        return subprocess.run(command + (["--apply"] if apply else []), text=True, capture_output=True)

    def test_read_only_does_not_write(self):
        before = (self.root / "ghostWriter/Localizable.xcstrings").read_bytes()
        result = self.run_import(OUTPUT / "ghostWriter-German-review.xlsx")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(before, (self.root / "ghostWriter/Localizable.xcstrings").read_bytes())
        self.assertFalse((self.root / "Documentation/German translation review.json").exists())

    def test_approval_is_imported_and_omitted_from_next_review(self):
        result = self.run_import(self.modified_workbook({"F3": "Approved"}), apply=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        ledger = json.loads((self.root / "Documentation/German translation review.json").read_text())
        self.assertEqual(sum(r["status"] == "Approved" for r in ledger.values()), 1)
        output = self.root / "next"
        result = subprocess.run([sys.executable, str(SCRIPT), "--root", str(self.root), "prepare", "--output", str(output)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(len(json.loads((output / "review.json").read_text())["records"]), len(review.records(self.root)) - 1)

    def test_positional_placeholders_preserve_argument_identity(self):
        self.assertEqual(review.placeholder_arguments("%@: %@"), review.placeholder_arguments("%1$@: %2$@"))
        self.assertEqual(review.placeholder_arguments("%@ %lld"), review.placeholder_arguments("%2$lld %1$@"))
        self.assertNotEqual(review.placeholder_arguments("%@ %lld"), review.placeholder_arguments("%2$@ %1$lld"))
        self.assertNotEqual(review.placeholder_arguments("%@ %@"), review.placeholder_arguments("%1$@ %1$@"))

    def test_optional_swiss_column_is_ignored(self):
        result = self.run_import(self.modified_workbook({"I2": "German (CH, ss instead of ß)", "I3": "Swiss suggestion"}))
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_answered_question_cannot_overwrite_live_translation(self):
        first = next(r for r in self.manifest["records"] if r["sheet"] == "Interface")
        first.update(review_only=True, status="Resolved", correction="")
        manifest = self.root / "followup.json"
        manifest.write_text(json.dumps(self.manifest))
        result = self.run_import(self.modified_workbook({"F3": "Resolved"}), apply=True, manifest=manifest)
        self.assertEqual(result.returncode, 0, result.stderr)
        ledger = json.loads((self.root / review.LEDGER).read_text())
        self.assertNotIn(first["id"], ledger)
        before = (self.root / review.CATALOG).read_bytes()
        result = self.run_import(self.modified_workbook({"F3": "Changed", "E3": "Replacement"}), apply=True, manifest=manifest)
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(before, (self.root / review.CATALOG).read_bytes())

    def test_positional_correction_can_be_imported(self):
        rows = [r for r in self.manifest["records"] if r["sheet"] == "Interface"]
        index = next(i for i, row in enumerate(rows, 3) if row["key"] == "%@: %@")
        result = self.run_import(self.modified_workbook({f"E{index}": "%1$@: %2$@", f"F{index}": "Changed"}), apply=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        catalog = json.loads((self.root / review.CATALOG).read_text())
        self.assertEqual(catalog["strings"]["%@: %@"]["localizations"]["de"]["stringUnit"]["value"], "%1$@: %2$@")

    def test_unknown_extra_column_is_rejected(self):
        result = self.run_import(self.modified_workbook({"I2": "Unexpected column"}))
        self.assertNotEqual(result.returncode, 0)

    def test_active_help_is_reviewed_even_when_marked_stale(self):
        key = "Attached images can be up to 10 MiB and 40 megapixels each. Reduce larger images before inserting them."
        path = self.root / review.CATALOG
        catalog = json.loads(path.read_text())
        catalog["strings"][key]["extractionState"] = "stale"
        path.write_text(json.dumps(catalog))
        row = next(r for r in review.records(self.root) if r["key"] == key)
        self.assertEqual(row["sheet"], "Help")

    def test_missing_help_translation_is_rejected(self):
        path = self.root / review.CATALOG
        catalog = json.loads(path.read_text())
        del catalog["strings"][next(iter(review.help_keys(self.root)))]["localizations"]["de"]
        path.write_text(json.dumps(catalog))
        with self.assertRaises(ValueError):
            review.records(self.root)

    def test_modified_source_and_duplicate_ids_are_rejected(self):
        first = next(r for r in self.manifest["records"] if r["sheet"] == "Interface")
        for changes in [{"C3": "Changed source"}, {"A4": first["id"]}]:
            before = (self.root / "ghostWriter/Localizable.xcstrings").read_bytes()
            result = self.run_import(self.modified_workbook(changes), apply=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(before, (self.root / "ghostWriter/Localizable.xcstrings").read_bytes())

    def test_placeholder_loss_is_rejected(self):
        rows = [r for r in self.manifest["records"] if r["sheet"] == "Interface"]
        index = next(i for i, row in enumerate(rows, 3) if "%lld" in row["key"])
        result = self.run_import(self.modified_workbook({f"E{index}": "Ohne Platzhalter", f"F{index}": "Changed"}), apply=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Placeholder mismatch", result.stderr)


if __name__ == "__main__":
    unittest.main()

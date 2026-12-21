"""Run with python3 -B Scripts/test-dutch-localization-review.py. Requires openpyxl."""
import importlib.util
from pathlib import Path
import shutil
import tempfile
import unittest

spec = importlib.util.spec_from_file_location("review", Path(__file__).with_name("dutch-localization-review.py"))
review = importlib.util.module_from_spec(spec)
spec.loader.exec_module(review)


class DutchReviewTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.snapshot = review.read(review.OUTPUT / "review.json")["records"]
        cls.rows = list(review.read_rows(review.OUTPUT / "ghostWriter-Dutch-review.xlsx", cls.snapshot))
        cls.live = review.records()

    def test_saved_workbook(self):
        result = review.validate_rows(self.snapshot, self.live, reversed(self.rows))
        self.assertEqual(len(result), len(self.snapshot))
        self.assertEqual(len(result), len(self.rows))

    def test_reject_wrong_rows(self):
        for rows in [self.rows[:-1], self.rows + self.rows[:1]]:
            with self.assertRaises(ValueError):
                review.validate_rows(self.snapshot, self.live, rows)
        with self.assertRaises(ValueError):
            review.validate_rows(self.snapshot, [], self.rows)

    def test_unsafe_corrections(self):
        for a, b in [("Map %@", "Map"), ("%lld regels", "%@ regels"), ("{{title}}", "{{titel}}"),
                     ("## Kop", "Kop"), ("Terug naar ", "Terug naar"), ("**Vet**", "Vet")]:
            with self.assertRaises(ValueError):
                review.validate(a, b)

    def test_corrections_and_followup(self):
        rows = []
        seen = set()
        for sheet, fields in self.rows:
            row = fields.copy()
            if sheet not in seen:
                seen.add(sheet)
                row[3] = row[2].rstrip() + " test" + (" " if row[2].endswith(" ") else "")
                row[4] = "Gewijzigd"
            elif row[1] == "Cancel":
                row[4] = "Goedgekeurd"
            elif row[1] == "Save":
                row[4:] = ["Vraag", "Is dit de knoptekst?"]
            rows.append((sheet, row))
        changes = review.validate_rows(self.snapshot, self.live, rows)
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for folder in ("Scripts", "Documentation", "ghostWriter"):
                (root / folder).mkdir()
            # Exercise the actual manual generator and ledger without touching the project.
            for file in ["Scripts/generate-help-manual.py", "Scripts/swiss_german.py",
                         "ghostWriter/Localizable.xcstrings", "ghostWriter/Store/SupportGhostWriter.storekit",
                         "ghostWriter/Resources/ghostWriter Help Manual.md",
                         *["ghostWriter/" + locale + "/" + review.WELCOME for locale in ("Resources", "nl.lproj", "de.lproj")]]:
                (root / file).parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(review.ROOT / file, root / file)
            for source in review.APP.rglob("*.swift"):
                dest = root / source.relative_to(review.ROOT)
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(source, dest)
            module = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(module)
            module.ROOT, module.APP = root, root / "ghostWriter"
            module.STORE = module.APP / "Store/SupportGhostWriter.storekit"
            module.CAT = module.APP / "Localizable.xcstrings"
            module.LEDGER = root / "Documentation/Dutch translation review.json"
            module.apply_changes(changes)
            by_id = {r["id"]: r for r in module.records()}
            for uid, row in changes.items():
                self.assertEqual(by_id[uid]["dutch"], row["dutch"])
            module.prepare(root, False)
            pending = module.read(root / "review.json")["records"]
            self.assertEqual({r["id"] for r in pending}, {uid for uid, r in changes.items() if r["status"] != "Goedgekeurd"})
            self.assertTrue(any(r.get("notes") == "Is dit de knoptekst?" for r in pending))


if __name__ == "__main__":
    unittest.main()

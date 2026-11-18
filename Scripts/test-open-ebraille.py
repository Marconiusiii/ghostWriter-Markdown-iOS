#!/usr/bin/env python3
"""Regression tests for publication extraction. Does not launch a browser."""
from pathlib import Path
import runpy
import stat
import tempfile
import unittest
import warnings
import zipfile

preview = runpy.run_path(str(Path(__file__).with_name("open-ebraille.py")))


class PublicationTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="ghostWriter-preview-test-")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        self.output = self.root / "output"
        self.output.mkdir()
        self.source = self.root / "publication.ebrl"

    def archive(self, entries):
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", UserWarning)
            with zipfile.ZipFile(self.source, "w") as archive:
                for name, data in entries:
                    archive.writestr(name, data)

    def test_valid_publication(self):
        self.archive([("index.html", "<h1>Notes</h1><p>A useful note.</p>")])
        preview["extract"](self.source, self.output)
        self.assertEqual(preview["content_path"](self.output), self.output / "index.html")

    def test_archive_escape(self):
        for name in ["../escape.html", "%2e%2e/escape.html", "/escape.html", "file:///escape.html"]:
            with self.subTest(name=name):
                self.archive([(name, "escape")])
                with self.assertRaises(ValueError):
                    preview["extract"](self.source, self.output)
                self.assertFalse((self.root / "escape.html").exists())

    def test_symlink(self):
        entry = zipfile.ZipInfo("index.html")
        entry.create_system = 3
        entry.external_attr = (stat.S_IFLNK | 0o777) << 16
        self.archive([(entry, "../outside.html")])
        with self.assertRaises(ValueError):
            preview["extract"](self.source, self.output)

    def test_duplicate_path(self):
        self.archive([("index.html", "first"), ("./index.html", "second")])
        with self.assertRaises(ValueError):
            preview["extract"](self.source, self.output)

    def test_escaping_spine(self):
        for href in ["../outside.html", "file:///outside.html", "https://example.com/page.html"]:
            (self.output / "package.opf").write_text(
                '<package xmlns="http://www.idpf.org/2007/opf"><manifest>'
                f'<item id="page" href="{href}" media-type="text/html"/>'
                '</manifest><spine><itemref idref="page"/></spine></package>'
            )
            with self.subTest(href=href), self.assertRaises(ValueError):
                preview["content_path"](self.output)

    def test_xml_entities(self):
        (self.output / "package.opf").write_text(
            '<!DOCTYPE package [<!ENTITY secret SYSTEM "file:///etc/passwd">]>'
            '<package>&secret;</package>'
        )
        with self.assertRaises(ValueError):
            preview["content_path"](self.output)

    def test_actual_extraction_budget(self):
        self.archive([("index.html", "a" * 100)])
        function = preview["extract"]
        previous = function.__globals__["MAX_TOTAL"]
        try:
            function.__globals__["MAX_TOTAL"] = 50
            with self.assertRaises(ValueError):
                function(self.source, self.output)
        finally:
            function.__globals__["MAX_TOTAL"] = previous


if __name__ == "__main__":
    unittest.main()

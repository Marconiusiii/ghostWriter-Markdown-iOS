#!/usr/bin/env python3
"""Safely unpack an eBraille publication for local review."""
import argparse
from pathlib import Path, PurePosixPath
import shutil
import stat
import subprocess
import tempfile
from urllib.parse import unquote, urlsplit
import zipfile
import xml.etree.ElementTree as ET

MAX_FILE = 128 * 1024 * 1024
MAX_TOTAL = 96 * 1024 * 1024
MAX_PART = 32 * 1024 * 1024


def local_path(root, value):
    decoded = unquote(value)
    parts = PurePosixPath(decoded).parts
    if (not parts or decoded.startswith("/") or "\\" in decoded
            or urlsplit(decoded).scheme or ".." in parts
            or any(ord(char) < 32 for char in decoded)):
        raise ValueError("Publication contains an unsafe file path.")
    target = (root / decoded).resolve()
    if not target.is_relative_to(root.resolve()) or target == root.resolve():
        raise ValueError("Publication file is outside its folder.")
    return target


def extract(source, root):
    if source.stat().st_size > MAX_FILE:
        raise ValueError("Publication exceeds the file limit of about 134 MB.")
    with zipfile.ZipFile(source) as archive:
        entries = archive.infolist()
        if len(entries) > 4096:
            raise ValueError("Publication exceeds the 4,096-entry limit.")
        seen = set()
        total = 0
        for entry in entries:
            target = local_path(root, entry.filename)
            if target in seen:
                raise ValueError("Publication contains duplicate paths.")
            seen.add(target)
            mode = entry.external_attr >> 16
            kind = stat.S_IFMT(mode)
            if kind not in (0, stat.S_IFREG, stat.S_IFDIR) or stat.S_ISLNK(mode):
                raise ValueError("Publication contains a link or special file.")
            if entry.is_dir():
                target.mkdir(parents=True, exist_ok=True)
                continue
            if entry.file_size > MAX_PART or total + entry.file_size > MAX_TOTAL:
                raise ValueError("Publication exceeds the extraction limit.")
            target.parent.mkdir(parents=True, exist_ok=True)
            size = 0
            with archive.open(entry) as incoming, target.open("xb") as outgoing:
                while chunk := incoming.read(65536):
                    size += len(chunk)
                    total += len(chunk)
                    if size > MAX_PART or total > MAX_TOTAL:
                        raise ValueError("Publication exceeds the extraction limit.")
                    outgoing.write(chunk)


def content_path(root):
    target = root / "index.html"
    package = root / "package.opf"
    if package.is_file():
        if package.stat().st_size > 8 * 1024 * 1024:
            raise ValueError("Publication metadata exceeds the limit of about 8 MB.")
        data = package.read_bytes()
        decoded = data.decode("utf-8-sig")
        if "<!DOCTYPE" in decoded.upper() or "<!ENTITY" in decoded.upper():
            raise ValueError("Publication metadata contains an unsupported declaration.")
        document = ET.fromstring(data)
        ns = "{http://www.idpf.org/2007/opf}"
        manifest = {item.get("id"): item for item in document.findall(f".//{ns}item")}
        for reference in document.findall(f".//{ns}itemref"):
            item = manifest.get(reference.get("idref"))
            if item is None:
                raise ValueError("Publication spine references a missing item.")
            if item.get("media-type") not in ("application/xhtml+xml", "text/html"):
                continue
            target = local_path(root, item.get("href", ""))
            break
    if target.suffix.lower() not in (".html", ".xhtml", ".htm") or not target.is_file():
        raise ValueError("Publication has no readable HTML entry point.")
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("publication", type=Path)
    parser.add_argument("--extract-only", action="store_true")
    args = parser.parse_args()
    root = Path(tempfile.mkdtemp(prefix="ghostWriter-eBraille-"))
    try:
        extract(args.publication, root)
        target = content_path(root)
        print(f"Extracted publication: {root}")
        print(f"Content: {target}")
        if not args.extract_only:
            subprocess.run(["open", str(target)], check=True)
    except Exception:
        shutil.rmtree(root)
        raise


if __name__ == "__main__":
    main()

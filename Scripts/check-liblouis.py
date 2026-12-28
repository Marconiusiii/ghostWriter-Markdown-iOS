#!/usr/bin/env python3
"""Compare the iOS build pin with the latest published stable Liblouis release."""
import json
import re
import sys
from http.client import HTTPException
from pathlib import Path
from urllib.request import Request, urlopen

BUILD = Path(__file__).resolve().parents[1] / "Vendor/liblouis/build-liblouis.sh"
API = "https://api.github.com/repos/liblouis/liblouis/releases/latest"
RELEASES = "https://github.com/liblouis/liblouis/releases"


def version(value):
    if not isinstance(value, str) or not re.fullmatch(r"v?[0-9]+\.[0-9]+\.[0-9]+", value):
        raise ValueError("Expected a numeric major.minor.patch version")
    return tuple(map(int, value.lstrip("v").split(".")))


def check():
    pin = re.findall(r'^VERSION="([^"]+)"$', BUILD.read_text(), re.MULTILINE)
    if len(pin) != 1:
        raise ValueError("Expected one VERSION in the iOS build script")
    current = version(pin[0])
    request = Request(API, headers={"Accept": "application/vnd.github+json",
                                    "User-Agent": "ghostWriter-liblouis-check"})
    with urlopen(request, timeout=20) as response:
        release = json.load(response)
    if not isinstance(release, dict) or release.get("draft") is not False or release.get("prerelease") is not False:
        raise ValueError("Expected a published stable release")
    tag = release.get("tag_name")
    latest = version(tag)
    if current < latest:
        print(f"Liblouis update available. iOS pins {pin[0]}. Review {RELEASES}/tag/{tag}")
        return 1
    if current > latest:
        raise ValueError(f"Published release {tag} is older than local pin {pin[0]}")
    print(f"Liblouis {pin[0]} is current. {RELEASES}/tag/{tag}")
    return 0


def main():
    try:
        return check()
    except (OSError, ValueError, HTTPException) as error:
        print(f"Unable to check Liblouis. {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())

# liblouis

Braille translation for ghostWriter's eBraille and BRF exports. The app ships
grade 1 and grade 2 Unified English Braille, US English (EBAE), and Spanish braille tables, plus
German Basisschrift (grade 0), Vollschrift (grade 1), and Kurzschrift (grade 2), and Dutch six-dot uncontracted braille (nl-NL-g0.utb).

## Version

Liblouis [3.40.0](https://github.com/liblouis/liblouis/releases/tag/v3.40.0), released 1 December 2026.

The rebuild script verifies the release tarball against its pinned SHA-256 before extraction.

## Check for updates

Run `python3 Scripts/check-liblouis.py` from the repository root to compare the
iOS version of Liblouis with the latest stable release on GitHub. The script
exits with code 0 when the version is current, 1 when an update is available,
or 2 when the check fails. An available update includes a link to the release.

Review the upstream release and update VERSION and SHA256 together in
`build-liblouis.sh`. Run `bash Vendor/liblouis/build-liblouis.sh` to rebuild
both slices, the Swift module header and the bundled tables. To use an already
downloaded release, set LIBLOUIS_ARCHIVE to its path. The same checksum applies.
Update the acknowledgements and translations, inspect the table changes and
test all supported braille codes in both BRF and eBraille before release.

## What is here

- `liblouis.xcframework` — static library, arm64 device and arm64 simulator
- `tables/` — the English, Spanish, German, and Dutch tables and their shared dependencies
- `LICENSE-LGPL-2.1.txt` — the licence the library and tables are under
- `build-liblouis.sh` — regenerates everything above

## Licensing

The liblouis library is LGPL 2.1 or later. The bundled table files retain their
upstream copyright and licence notices; check those notices when changing the
table set.

liblouis also ships command line tools under GPL 3. Those are **not** built and
**not** shipped. `build-liblouis.sh` builds only `liblouis/` and `gnulib/`,
never `tools/`. Distributors must still meet the LGPL obligations that apply to
the statically linked library, including any required source and relinking
materials. This file is technical provenance, not legal advice.

Attribution and the full licence text are surfaced in the app's licence screen
alongside ZIPFoundation.

## Build configuration

Configured `--enable-static --disable-shared --without-yaml --disable-ucs4`,
minimum iOS 17.

`--disable-ucs4` pins `widechar` to 16 bits. That matters: it makes liblouis
speak UTF-16, which is Swift's native string representation, so the bridge
hands over `String.utf16` directly with no conversion layer.

The release tarball ships a pre-generated `configure`, so `automake` is not
needed to build this.

Do not add `-fembed-bitcode-marker`. Bitcode is no longer supported and current
linkers misparse the flag.

## Notes for the Swift side

Two things are easy to get wrong.

**Table location.** `lou_setDataPath` is deprecated as of 3.38 and does not
reliably work. Set the `LOUIS_TABLEPATH` environment variable instead, pointing
at the bundled `tables/` directory.

**Output encoding.** By default liblouis emits ASCII braille, the old BRF
convention where a cell is a printable ASCII character. eBraille requires real
Unicode braille patterns in U+2800–U+28FF. Pass `dotsIO | ucBrl` as the
translation mode to get them. Without it the export looks like it works and is
silently wrong.

## Tables

Tables must always come from the same release as the library. The table
language evolves, and tables from an older liblouis fail to compile — the
0.10.20-era tables previously used elsewhere use a `uplow` opcode that 3.38
has removed.

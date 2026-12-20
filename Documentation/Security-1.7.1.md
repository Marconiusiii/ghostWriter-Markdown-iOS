# Security remediation for 1.7.1

Review date: 18 November 2026. Branch: 1.7.1. Baseline: b6b07bc.

## Scope and status

This record covers the approved security findings in the native Apple app, document converters, vendored braille library, and supporting scripts. It records implementation and automated verification, not a certification of the app or its exported documents.

## Remediation register

| Finding | Severity | Implementation | Verification |
| --- | --- | --- | --- |
| F1: Word linked images could read unrelated local files | High | WordToMarkdownConverter uses BoundedFile containment, resolves symlinks, restricts supported image formats, and validates image content. | Source-relative image succeeds; absolute, parent, encoded-parent, symlink escape, and disguised text inputs are rejected. |
| F2: Attachment lifecycle could remove another document's images | High | DocumentAssets discovers parsed image references, preserves shared assets during deletion, copies shared assets during moves, and gives destination collisions new names. Unreadable sibling documents cause assets to be preserved. Attachment copying and sharing reject symlinks. | Prose and code references do not claim assets; shared-image move preserves both documents; sharing rejects symlink content. |
| F3: Duplicate Word relationship IDs and extreme list numbers could crash | Medium | Duplicate relationship IDs produce an import error. Markdown list markers accept at most nine digits. Word list increments avoid integer overflow and nesting is bounded. | Duplicate IDs fail safely; Int.max Markdown marker remains ordinary text and exports to PDF. |
| F4: Word archive and XML limits were incomplete | Medium | Input reads are bounded. Extraction checks actual bytes, CRC, duplicate paths, entry type, and entry count. XML limits depth, nodes, and text and rejects entity declarations. XML and embedded media share the total extraction allowance. | Falsified size, checksum mismatch, entities, and excessive depth are rejected. |
| F5: Local images were decoded before resource checks | Medium | Bounded reads precede image decoding. Image headers are checked before raster decoding. Shared exporters use aggregate byte, count, and raster-pixel budgets. Existing supported Word/PDF raster types are retained. | Existing image/export suites plus new boundary tests; physical-device peak memory remains unmeasured. |
| F6: Bundled liblouis lacked upstream memory-safety fixes | Medium | Rebuilt liblouis 3.39.0 for arm64 device and simulator; updated bundled tables and acknowledgements. | Build script completed; braille tests included in the app suite. |
| F7: Exported hyperlinks accepted unsafe schemes | Medium | PDF, Word, and PowerPoint use the existing safe-link filter. Rejected destinations retain their visible text. | PDF/Word JavaScript links and PowerPoint file links are omitted; HTTPS links remain. |
| F8: SVG validation missed CDATA and presentation attributes | Low | CSS checks include CDATA and every attribute. SVG XML has size/depth/node bounds; entity declarations and xml:base are rejected. | External CSS and fill URLs rejected; internal fragment paint reference accepted. |
| F9: Website data and temporary exports persisted unnecessarily | Low | Render uses nonpersistent WebKit storage. Launch clears the former default WebKit store. Share completion removes managed export folders. Launch expires managed export folders older than seven days. | Cleanup preserves originals and recent exports; removes finished and expired exports. Real share destinations still require device checks. |
| F10: eBraille preview helper trusted archive paths | Medium | Python zipfile extraction enforces containment, forbids symlinks/special files and duplicate paths, and bounds extraction. The spine must resolve to local HTML. XML entities are rejected. | Seven script tests exercise valid content, archive escapes, symlinks, duplicate paths, escaping spine references, entities, and extraction budget. Browser launching is excluded from tests. |
| F11: liblouis build executed an unverified download | Low | HTTPS-only download and pinned SHA-256 verification precede extraction and build. | Rebuild verified the release tarball checksum. |
| F12: Published privacy copy described outdated behavior | Medium | Updated local appStore/gwPrivacy/index.html for iCloud, remote images, PowerPoint downloads, exports, feedback, temporary storage, and Recently Deleted. | Local copy reviewed against source. Live publication and App Store Connect reconciliation remain pending. |

## Resource limits and compatibility

- Markdown, text, and Word import reads: 134,217,728 bytes (about 134 MB). PowerPoint retains its separate package limits.
- Word archive: 4,096 entries, 33,554,432 bytes (about 34 MB) per extracted entry, 100,663,296 bytes (about 101 MB) total selected XML and media.
- Word XML: 64 levels, 150,000 elements, 8,388,608 bytes (about 8 MB) text per part.
- Shared image validation: 10,485,760 bytes (about 10 MB) and 40 million raster pixels per image.
- Shared operation budget: 128 image loads, 41,943,040 bytes (about 42 MB) compressed image data, 80 million raster pixels. PowerPoint additionally retains its existing 32-source limit and download/rasterization limits.
- Managed temporary exports: removal after share completion/cancellation, with launch-time expiry after seven days for remaining managed folders. Unrecognized legacy temporary filenames are left for system cleanup to avoid deleting unrelated files.

Large or malformed files can now fail import earlier. Unavailable, unsupported, or over-budget images follow the exporter's existing fallback behavior. Word linked images must remain within the source document's directory. Relative document links and internal destinations remain supported. The liblouis upgrade includes upstream UEB table corrections, so braille output should receive a representative reading check.

Help and both Markdown manual copies describe the new user-facing limits and Word linked-image requirement. New Spanish strings are supplied with needs_review status.

## Automated verification

- Simulator unit tests: 696 passed across 68 suites, including 14 new security tests. Result: /tmp/gw-security-build/Logs/Test; console log: /tmp/gw-security-tests6.log.
- Unsigned device Release build succeeded after the filename helper concurrency warning was corrected. Log: /tmp/gw-security-release2.log. The remaining App Intents metadata notice reports that the app has no AppIntents dependency.
- eBraille preview helper: seven tests passed with `python3 Scripts/test-open-ebraille.py`.
- Both liblouis device and simulator slices rebuilt successfully from the checksum-verified 3.39.0 release. Build log: /tmp/gw-security-liblouis.log.
- String catalog parses, generated Help copies match, shell syntax checks pass, and `git diff --check` passes.

## Release checks still required

1. Publish the reviewed privacy page and reconcile the App Store Connect privacy answers with the actual release. The appStore directory is ignored by Git; its privacy source was updated locally and has not been published.
2. Inspect the signed distribution archive's effective entitlements and production configuration. Unsigned builds cannot verify signing or provisioning.
3. Test protected-file behavior on a locked physical device, iCloud storage, Files providers, and actual network requests for remote images.
4. Check share completion and cancellation with Files and representative receiving apps, including delayed transfers.
5. Test Render, export controls, and imported documents with VoiceOver on a physical device. Automated source and unit checks do not establish assistive-technology usability.
6. Verify real App Store support transactions and the device behavior affected by the liblouis upgrade.

Dedicated secret and vulnerability scanners were unavailable during the audit. The audit's pattern-based source/history inspection is not a Gitleaks, TruffleHog, Semgrep, or OSV scan. Those tools are useful additional release checks; they do not replace the file-boundary regression tests.

Production release recommendation: Not ready until the privacy publication and distribution/device checks above are completed. The source fixes and automated results alone are insufficient to approve a production release.

## References

- [Apple: nonpersistent WebKit storage](https://developer.apple.com/documentation/webkit/wkwebsitedatastore/nonpersistent())
- [Apple: removing website data](https://developer.apple.com/documentation/webkit/wkwebsitedatastore/removedata(oftypes:modifiedsince:completionhandler:))
- [Apple: share completion handler](https://developer.apple.com/documentation/uikit/uiactivityviewcontroller/completionwithitemshandler-swift.typealias)
- [liblouis 3.39.0 release and memory-safety fixes](https://github.com/liblouis/liblouis/releases/tag/v3.39.0)
- [OWASP Mobile Application Security Verification Standard](https://mas.owasp.org/MASVS/)

# Duo layout baseline, 3 December 2026

## Scope

Approved baseline of the unchanged app on the clean duo branch, before implementing native editor/preview experiments. No application source files were changed.

## Confirmed results

- Xcode 27.2, build 27B52.
- CoreSimulator reports an available iOS 27.2 Duo-specific runtime: com.apple.CoreSimulator.SimRuntime.iOS-27-2-iPhone19-4.
- Duo device: EC63CE8F-48A4-40FC-B605-9C970CBCE7E7.
- The unchanged Debug build succeeded for that destination. Derived data: /private/tmp/ghostwriter-duo-derived. Build log: /private/tmp/ghostwriter-duo-build.log.
- The build emitted an App Intents metadata warning because the target has no AppIntents.framework dependency; it did not fail compilation.
- Simulator boot succeeded. App installation and launch succeeded; simctl returned process ID 15464.
- Initial CoreSimulator connection errors occurred under sandbox restrictions. An inventory query outside the sandbox succeeded. Those errors are not evidence of a Simulator crash.

## Interface inspection failure

The first Device Hub binding timed out. A second binding returned an iPad Pro 13-inch (M5) window, not the Duo interface. Requesting its accessibility state and screenshot then timed out and reset the computer-use session.

No Duo screenshot or usable interface inspection was obtained. No device reset, data erasure, runtime download, or repeated UI recovery loop was attempted.

Successful launch establishes only that the system accepted the app launch. It does not establish a responsive editor, correct layout, or successful rendering.

## Unverified

- Outer-display, book, calendar, and partially folded layouts.
- On-screen keyboard position and remaining editor space.
- Native rendered-view behavior and keyboard dismissal.
- Editing, selection, undo, snapshot, and scroll preservation during resizing.
- Large text, touch exploration, and spoken VoiceOver behavior.

## Decision

Pause the layout implementation at the baseline checkpoint. Do not infer pane geometry or keyboard placement from documentation alone. Resume with reliable Device Hub observation before implementing the approved split and temporary-preview comparisons. The original implementation approval remains applicable to that scope.

## Apple guidance

- https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo
- https://developer.apple.com/iphone-duo/prepare/
- https://developer.apple.com/documentation/xcode/interacting-with-your-app-in-device-hub

## Resumed assessment: observed results

A fresh Device Hub binding succeeded after the user authorized resuming. The earlier inspection failure no longer blocked this session. The app opened its bundled Welcome document, and the keyboard's first-use introduction was dismissed. No VoiceOver operation was performed.

### Unmodified baseline

- Closed outer display: header and action rows remain above the editor. With the software keyboard present, only a short strip of document text is visible between the header and status bar.
- Open flat book orientation: keyboard extends across the bottom; the editor spans the available width above it.
- Open calendar orientation: keyboard appears at the bottom, reducing the available editor height.
- Partially folded calendar: the keyboard occupies most of the lower region. The editor remains above it with a relatively short visible text area.
- Existing full-screen Render dismisses the keyboard. The HTML initially appeared blank while loading, then visibly displayed the Welcome document correctly. A temporary blank capture was not treated as a rendering failure.

### Development-only split experiment

Launch argument: -DuoRenderSplit. Enabled only in Debug. Uses Apple's ArrangementView with its default split style, the existing native editor, and the existing HTML renderer. No manual screen division or hinge geometry was added.

Render captures immutable Markdown, title, and document URL, ends text entry, and reveals the preview. The existing full-screen presentation is requested when the horizontal size class is compact.

Observed in partially folded calendar orientation: after Render, the editor occupies the top region and the preview the bottom region. When the editor is activated and the keyboard returns, the native arrangement switches to left/right panes above the keyboard. This gives a narrow, shallow editor. It demonstrates that physical orientation alone does not determine the arrangement axis.

Observed in partially folded book orientation with the keyboard: editor left, preview right, keyboard key groups split across the bottom with a center gap. Both panes are visible, but the existing editor header consumes a substantial part of the editor's height.

Known experimental defect: the default arrangement reserves secondary space before the first render and after closing the preview even though the conditional secondary content is empty. This experiment is not suitable as a shipping default. Do not solve it by moving the editor between conditional parent containers without checking native editor identity, selection, and undo preservation.

### Development-only sheet experiment

Launch argument: -DuoRenderSheet. Enabled only in Debug. Uses a standard SwiftUI sheet and the existing standalone RenderedHTMLView. Render captures the snapshot and ends text entry.

- Partially folded book pose: system sheet appears within one side, over a dimmed editor.
- Flat open book pose: sheet centers on the inner display, with the editor visible but dimmed behind it.
- Closing and rotating retains the rendered document; the sheet adapts to the outer display.
- No background editor interaction or automatic dismissal-on-typing was implemented. A standard modal sheet is not simultaneous editing and preview.

Screenshots were inspected inline during this session; no standalone image files were saved. Descriptions are observed results for these particular Simulator states, not claims about every supported pose or physical-device behavior.

## Implementation and verification

Changed EditorView.swift and RenderedHTMLView.swift. Added EditorRenderWorkspace.swift and EditorRenderSnapshotTests.swift. Normal launches and Release builds select the baseline behavior; neither experiment is a persisted setting.

- Experiment Debug build passed.
- One focused Swift Testing test passed: a rendered snapshot keeps its captured Markdown while native UITextView content and selection change; a subsequent snapshot captures updated text.
- git diff --check passed.
- Test runner emitted existing actor-isolation warnings in unrelated test sources and a runtime build-version parsing diagnostic, but completed successfully with one Swift Testing test executed.
- Actual undo across folding, comprehensive caret/scroll preservation, large accessibility text sizes, and physical/spoken VoiceOver checks remain unverified. The snapshot unit test does not establish these behaviors.
- At this experiment stage, no production settings, animation, automatic preview dismissal, or toolbar redesign was added. The subsequently approved shared toolbar is recorded below.

## Recommendation from this experiment

A temporary native rendered presentation is the simpler initial option for maximizing editing space. Persistent split preview needs further work on secondary visibility, stable behavior around keyboard appearance, and editor header/toolbars. Preserve full-screen reading as an option. Decide the desired behavior with the user before introducing permanent settings or changing navigation.

## Shared editor toolbar follow-up

### Approved Render placement beside the heading

Render now follows the document heading in a native HStack at the trailing edge. Back remains above it. Outline, Insert, and File Actions retain equal flexible columns in the row below. Heading semantics, full accessible name, and action handlers are unchanged.

The arm64 Simulator build and diff check passed. On iPhone 18 Pro, the Welcome title wrapped to two lines at Text Size 3 with the keyboard hidden. At Text Size 7 with the keyboard visible, the title visually truncated while its full accessible name remained present, and Render and all three lower actions remained visible. Device Hub exposed Back, heading, Render, Outline, Insert, and File Actions in order. Activating Render opened the Rendered screen. Text Size was restored to 3. This placement was not separately rechecked on Duo or iPad, and spoken VoiceOver remains unverified.

### Approved single-row correction

The subsequent approved correction replaces the left-aligned two-row/vertical action layouts with one HStack. Each native button receives an equal flexible column. Back and the explicit document heading remain above it; Render, Outline, Insert, and File Actions remain directly present in that order. Button names, handlers, and minimum label dimensions are unchanged.

The arm64 Simulator build and diff check passed. Device Hub screenshots showed all four controls evenly distributed across one row on the open Duo and iPhone 18 Pro, with the keyboard visible, at Text Size settings 3 and 7. The accessibility tree exposed Back, the document heading, and the four named buttons in the intended order. Text Size was restored to 3. The long heading visually truncated at the larger iPhone text size but retained its full accessible name. Spoken VoiceOver and physical touch exploration were not tested. Changing the Duo hinge slider to 0 did not visibly produce the closed outer display, so closed-Duo verification remains incomplete; the slider was restored to 180. No alternative layout was introduced in response.

### Rejected toolbar history

This toolbar implementation was rejected by the user and removed. It changed the approved control order, removed the explicit screen heading, and hid actions in overflow. The correction restores the original header and action-row hierarchy exactly, with only icon presentation and minimum 44-point label dimensions added to the four action buttons. Back, the heading, all action names and handlers, and the existing heading context actions are restored. The corrected arm64 Simulator build and source comparison passed; spoken VoiceOver behavior has not been retested. The observations below describe the rejected implementation, not the current interface.

Replaced the stacked editor heading and action rows with a native navigation toolbar shared by iPhone, iPad, and Duo. Render retains visible text in the leading area. Outline, Insert, and File Actions use their existing labeled native controls with icon presentation in the trailing area. The system controls overflow. Back continues to call the existing guarded close action. Compilation inclusion is available from the native document-title menu and File Actions.

### Observed final layout

- iPhone 18 Pro, iOS 27.2, keyboard visible: Render stays visible. Back follows it, then the truncated document title and the native overflow menu. The editor begins immediately below that row. Secondary actions overflow rather than compressing their touch targets.
- The system overflow menu exposed the action names, and Render successfully opened the rendered document during testing.
- Increasing Device Hub Text Size from 3 to 7 enlarged the text and wrapped the status line. Render remained readable and visible. Restored Text Size to 3 afterward. This was one larger-text check, not every Dynamic Type category.
- iPad Pro 13-inch (M5), landscape: Render, Back, and title appear at the leading side; Outline, Insert, and File Actions icons appear at the trailing side in the same row.
- Open Duo in calendar orientation with keyboard visible: Render, Back, title, and all three secondary icons fit in one row. Tapping Render on the final build opened the Rendered screen.
- Native ordering places Render before Back in these observed layouts. The document title truncates on narrower displays.

### Verification and limits

- Final Debug build succeeded.
- All 10 focused tests across EditorSaveControllerTests, HelpManualEditingTests, and EditorRenderSnapshotTests passed.
- No new interface strings were introduced; existing action labels and handlers were retained.
- Device Hub did not expose the visible toolbar controls consistently in its accessibility tree. Its menu inspection and visual captures do not verify spoken VoiceOver navigation. VoiceOver was not operated.
- Final toolbar checks covered the states above. Closed Duo, every fold angle, translated long labels, and all Dynamic Type categories were not exhaustively rechecked after the final placement adjustment.
- Existing development-only split and sheet experiments remain available. Their earlier limitations still apply; no shipping preview mode or new settings were selected.

## Preview trial, 5 December 2026

### Scope and implementation

The approved follow-up remains behind the Debug-only -DuoRenderSplit argument. Normal launches and Release retain the baseline. The approved Library and editor icon controls were not changed in this trial.

- Native ArrangementView uses an empty set of split axes before Render, after Close Preview, and at compact horizontal size. This removes the previously reserved empty secondary space and prevents an existing snapshot from stacking above/below the editor on the outer display.
- Render retains the existing snapshot and keyboard-dismissal behavior. The preview remains a snapshot, not live rendering.
- Added native Expand, Return to Split View, and Close Preview buttons. Expand uses fullScreenCover; the existing native web view is reused between embedded and expanded presentations.
- Fixed a storage handoff defect found in the app: replacing snapshot storage while SwiftUI retained the representable left expansion without the original web view. updateUIView now attaches the retained view even when its HTML is unchanged.
- No pane geometry, accessibility traversal override, automatic dismissal on editing, or persisted setting was added.

### Observed layouts

- Open book before first Render: editor occupies the available width; no empty preview pane is reserved.
- Partially folded book after Render: keyboard disappears, editor is left, rendered document is right.
- Partially folded calendar after Render: editor is above the fold and rendered document below.
- Calendar with preview open and editor activated: the software keyboard occupies most of the bottom region; the native arrangement changes to left/right panes above it. The editor becomes narrow and shallow. Close Preview restores the full editor width above the keyboard. Render then dismisses the keyboard and restores top/bottom review.
- Expand fills the inner display in both book and calendar; Return to Split View restores the panes. Close Preview restores the full available editor area.
- Fold an existing split preview to the outer portrait display: editor alone after the compact-width correction. Render on that display opens the existing full-screen Rendered view with Back. Reopening the device makes the captured preview available again.
- Text Size 7: controls remain present in book and calendar. The book preview header wraps Rendered and Expand awkwardly; the calendar document title truncates visually. Full heading text remains exposed in Device Hub. Text Size was restored to 3.

### Remaining limitations and findings

1. Reading position across width changes is not solved. Reusing WKWebView avoids restarting the document, and the same-size component test preserves its numeric scroll offset. In the actual book expansion, reflow moved the visible passage from Make Lists to Try It Yourself. Return did not restore the original passage. Do not describe this as successful paragraph-position preservation.
2. The native keyboard-driven arrangement does not deliver the proposed full-width calendar editor while leaving the preview open. This needs a separate decision about hiding preview during text entry or another documented native option; no custom layout was substituted.
3. Device Hub exposed preview header controls between the editor Back button and document heading in book mode. This is an accessibility-order concern, not verified spoken VoiceOver behavior. VoiceOver was not toggled or operated. No sort-priority, focus, or grouping workaround was added.
4. Larger-text preview headers need further native layout evaluation. This is not ready as a shipping default.
5. Native editor identity, text, selection, and undo were verified for opening and closing preview in a hosted component test. That does not establish complete caret, editor scroll, undo, or VoiceOver behavior through every fold/resize/full-screen transition. Actual app resizing also changed the visible editor passage; comprehensive editor reading-position preservation remains unverified.

### Build and test evidence

- Final build-for-testing succeeded with Xcode 27.2 for Duo iOS 27.2.
- Simulator initially selected Sign to Run Locally even with an explicit identity. For the final runs, the app dylibs, unit-test bundle, and app bundle were signed with the user's Apple Development certificate after building, then tested with test-without-building. codesign verified the Apple Development authority and team 4FL3XZDQ9P. No disabled-signing test run is used as final evidence.
- Final test process exited 0. All 12 tests across EditorRenderWorkspaceTests, EditorRenderSnapshotTests, EditorSaveControllerTests, and HelpManualEditingTests passed.
- Added tests exercise editor identity/selection/undo across preview open/close and native web-view reuse/offset across representable recreation, including replacement of snapshot storage. The latter is deliberately limited to unchanged width.
- Build log: /private/tmp/ghostwriter-duo-preview-test-products.log.
- Test log: /private/tmp/ghostwriter-duo-preview-certified-tests.log.
- Final result bundle: /private/tmp/ghostwriter-duo-derived/Logs/Test/Test-ghostWriter-2026.12.05_21-31-20--0800.xcresult.
- Screenshots were inspected inline. No standalone captures were saved. Device Hub remained usable during these checks.

### Guidance consulted

- https://developer.apple.com/documentation/swiftui/arrangementview
- https://developer.apple.com/documentation/swiftui/splitarrangementviewstyle/axes(_:)
- https://developer.apple.com/design/human-interface-guidelines/designing-for-iphone-duo
- https://developer.apple.com/videos/play/tech-talks/111463/

The axes API documents primary-only presentation for excluded axes. The system selects the split direction from available space; orientation alone does not guarantee a particular arrangement with the keyboard present.

## Calendar keyboard correction, 5 December 2026

This approved correction supersedes the earlier calendar keyboard limitation. It remains development-only.

- Calendar preview supports only the native vertical split axis. A keyboard-independent background geometry observation identifies the tall workspace; the editor retains ordinary keyboard avoidance.
- keyboardWillShowNotification closes the calendar snapshot. While the keyboard is showing or hiding, calendar preview is excluded. Render captures the next snapshot, dismisses the keyboard, and reveals the preview after keyboardDidHideNotification.
- Rotating from book into calendar with the keyboard active also closes the snapshot. Dismissing the keyboard alone does not restore the old preview.
- Book behavior, shared editor controls, and Library controls are unchanged.

Observed on the partially folded Duo Simulator: Render produced editor above/preview below with no keyboard. Tapping the editor closed the preview and showed a full-width editor above the keyboard. Book text entry retained its side-by-side preview. Rotation from that book state into calendar closed the preview. Dismiss left the calendar preview closed. No document text was changed during these checks.

The native text-entry regression test checks both workspace shapes, editor identity, text, and selection. Its first book case failed because the fixed-size test workspace expanded into the portrait host window's safe areas. The harness now disables those unrelated safe areas; the actual app keeps keyboard avoidance and was checked separately in Device Hub.

Apple references:
- https://developer.apple.com/documentation/swiftui/splitarrangementviewstyle/axes(_:)
- https://developer.apple.com/documentation/uikit/uiresponder/keyboardwillshownotification
- https://developer.apple.com/documentation/swiftui/view/ongeometrychange(for:of:action:)

The prior reading-position, larger-text header, and cross-pane VoiceOver findings are outside this correction and remain open. Spoken VoiceOver and physical-device behavior were not tested.

Final verification: build-for-testing succeeded; test-without-building exited 0 with 13 tests in four suites passing, including both cases of the new text-entry test. App and test products were signed with the user's Apple Development certificate. git diff --check passed. Logs: /private/tmp/ghostwriter-duo-calendar-build.log and /private/tmp/ghostwriter-duo-calendar-tests.log. Result bundle: /private/tmp/ghostwriter-duo-derived/Logs/Test/Test-ghostWriter-2026.12.05_21-49-49--0800.xcresult.

## Preview readability and state follow-up, 5 December 2026

### Changes

- The preview header uses native ViewThatFits. It keeps heading, Expand, and Close Preview on one row when they fit; otherwise the controls move below the heading, with a vertical button arrangement when needed. Labels and actions remain directly present in the same order. No new interface strings were added.
- Full-screen rotation checks exposed a blank review: calendar keyboard handling could clear the snapshot behind the cover. Expanded review now retains its snapshot, ignores underlying keyboard-show notifications, and resets the keyboard flag when entering/leaving the cover. A subsequent check confirmed calendar-to-book-to-calendar rotation, Return to Split View, and resuming calendar text entry.

### Native reading-position investigation

Apple's WKWebView interactionState was tested using the bundled Welcome document, production MarkdownRenderer/HTMLTemplate output, JavaScript-disabled page content, and the same loadHTMLString/baseURL loading approach as the app. A snapshot from a 360-point-wide native view was restored to a new 720-point-wide native view. The destination did not restore a readable document within the bounded wait. The target heading was absent. This did not establish paragraph restoration and the approach was not adopted.

NativeWebStateProbeTests.swift in this output directory preserves the investigation source outside the normal test target. Its isolated-world JavaScript measures a heading only in the test; no script-based anchoring was added to the app. The initial probe used the callback API accidentally; it was corrected to WebKit's async contentWorld overload before the documented failed restoration result. Investigation log: /private/tmp/ghostwriter-duo-state-tests.log. The final regression suite excludes this unsuccessful candidate.

### Extended editor checks

The hosted editor fixture now uses MarkdownEditorTextView's TextKit 1 factory. The new check loads the Welcome text, inserts one trial edit, captures selection, opens preview, changes workspace sizes, presents/dismisses a native full-screen rendered controller, and performs native Undo. Text, selection, editor identity, and undo passed. Native editor bounds changed among approximately 500 by 720, 400 by 405, and 720 by 455 points. The sampled first visible UTF-16 offset remained 1114 in that hosted test.

This is a component test of the native editor and presentation lifecycle, not proof of every actual app fold or scroll transition. In the actual app, the editor's visible passage still moved during rotation/expanded-return checks. Full reading-position preservation remains unresolved for both the editor workflow and rendered preview.

### Simulator observations

- Text Size 3: calendar preview header fits on one row.
- Text Size 7, book: Rendered is on its own row; Expand and Close Preview share the next row without the previous broken-word wrapping.
- Text Size 10, book: heading and both controls occupy separate readable lines. Expand opens a wider full-screen document and Return remains visible.
- Final corrected build: expanded review survives rotation to book and back to calendar. Return restores the top/bottom panes. Tapping the editor closes preview and shows the keyboard below the full-width editor.
- Device Hub still interleaves editor and preview elements by their on-screen positions in book mode. No accessibility grouping, sort-priority, or focus workaround was added. Actual VoiceOver swipe order and touch exploration remain unverified.
- The hinge slider accepted zero but did not visibly switch to the outer closed display in this pass. It was restored to 123.3278121948242. A new closed-display result is not claimed.
- Text Size was restored to 3. Screenshots were inspected inline. No document text was edited during the UI checks.

Apple references: https://developer.apple.com/documentation/swiftui/viewthatfits and https://developer.apple.com/documentation/webkit/wkwebview/interactionstate.

Final build succeeded. The final regression run exited 0 with 14 tests across four suites passing after the rotation correction. App and test bundles were signed with the user's Apple Development identity. Build log: /private/tmp/ghostwriter-duo-state-build.log. Test log: /private/tmp/ghostwriter-duo-state-final-tests.log. Result bundle: /private/tmp/ghostwriter-duo-derived/Logs/Test/Test-ghostWriter-2026.12.05_22-18-30--0800.xcresult. git diff --check passed.

## Approved pane containment and scroll diagnostic, 5 December 2026

The user explicitly approved an exception to the no-grouping rule for native accessibility containment of each experimental pane. EditorRenderWorkspace now applies accessibilityElement(children: .contain) separately to the editor and preview. Controls remain individual children and the visual layout is unchanged. Normal launch and Release still use the baseline workspace.

### VoiceOver navigation

Before the change, actual simulated swipe gestures with VoiceOver enabled moved its visible focus outline from Back to Rendered. Reverse traversal from Render visited the document heading, Close Preview, Expand, Rendered, and Back. This goes beyond the earlier flattened inspection list, but does not verify physical-device behavior or speech output.

After the change, individual forward swipe gestures visibly visited Back, document heading, Render, Outline, Insert, File Actions, the native editor scroll indicator, Markdown Editor, Status Bar, Rendered, Expand, and Close Preview. No extra pane stop appeared in this sequence. This verifies the requested book-mode ordering in the Simulator.

VoiceOver was restored to off. The follow-up rotation through the native Controls menu produced Calendar orientation with the preview closed. Attempts to reopen it through an accessibility click and a coordinate click did not produce a visible preview in this pass. Consequently Calendar swipe verification is incomplete; neither a containment regression nor a tooling-only cause has been established. No additional behavior was changed to compensate.

### Scroll measurements

The new test-only diagnostic uses production-rendered Welcome HTML, a single WKWebView, disabled document JavaScript, and isolated-world DOM measurement. It changes width without detaching the web view or correcting its scroll offset. The viewport remains 500 points tall.

| Width | Content height | Scroll offset | Make Lists heading position |
| --- | --- | --- | --- |
| 360 | 7043 | 2072.33 | 0.39 |
| 720 | 5032 | 1370.67 | -0.39 |
| 360 | 7043 | 2072.33 | 0.39 |

Make Lists remained the first visible passage. Native WebKit reflow therefore preserves this anchor in the isolated width-change case. The prior large actual-app jump cannot be attributed to width changes alone. Percentage-based restoration is not justified by this result; presentation/reattachment and intermediate layout sizes remain candidates for further isolation.

The existing editor resize diagnostic observed first-visible UTF-16 offsets 630, 999, and 999 across its three workspace sizes. Text, selection, identity, and undo checks passed. This demonstrates some native editor viewport movement, not data loss or complete passage preservation. Neither diagnostic implements a scroll correction.

### Verification

Build-for-testing succeeded. App dylibs, test bundle, and app were signed with the user's Apple Development certificate, team 4FL3XZDQ9P, and codesign verification passed. The focused EditorRenderWorkspaceTests run passed all five test functions (including the two calendar/book parameter cases). Logs: /private/tmp/ghostwriter-duo-containment-build.log and /private/tmp/ghostwriter-duo-containment-tests.log. Screenshots were inspected inline; no image files were generated. No new user-facing strings were added.


## Native transition corrections, 5 December 2026

### Keyboard and rotation

App diagnostics established that UIKit sent keyboardWillShowNotification with a zero-height end frame during rotation even though the keyboard was hidden. The previous handler marked the keyboard visible, and entering Calendar then discarded the snapshot. The handler now requires a nonempty end frame before treating the notification as text entry. Expanded review retains its existing guard. The parameterized Calendar/book test sends this empty-frame notification, makes the editor first responder, and supplies a nonempty keyboard frame to verify the Calendar-only dismissal contract.

The corrected app was checked in Device Hub: Render dismisses the Calendar keyboard and opens the lower preview; Calendar-to-book-to-Calendar rotation retains preview; tapping the Calendar editor closes preview and shows the keyboard; Render opens it again. Calendar remains a vertical arrangement.

### Web view presentation lifecycle

The diagnostic separated ordinary width reflow, removal/reattachment, zero-sized layout, and a real SwiftUI fullScreenCover. Removal alone retained the measured Make Lists heading. Passing the WKWebView through zero size moved the heading roughly 2961 points above the viewport. The original production bridge also reproduced a large jump through the real full-screen cover.

HTMLWebView now embeds its native WKWebView through UIViewControllerRepresentable. The controller lays out the web view when its own bounds are nonempty and the web view still belongs to it. During handoff, the departing controller cannot resize the destination's web view, and a temporary empty container does not collapse the retained viewport. HTML caching, disabled page JavaScript, native scrolling, and link handling remain in place. This shared bridge also hosts standalone rendering; the Duo workspace itself is still gated by the Debug launch argument.

The same Make Lists passage was measured using production-rendered Welcome HTML:

| Stage | Previous heading position | Corrected heading position |
| --- | --- | --- |
| Embedded, 360 by 500 | 0.39 points | 0.39 points |
| Expanded, 669 by 835 | -2988.83 points | 0.17 points |
| Returned, 360 by 500 | -4135.61 points | 0.39 points |

The full-screen regression now asserts that this heading stays within 24 points of the viewport top, in addition to checking web-view identity and absence of a reload. Isolated-world JavaScript is used only for measurement in tests. No production JavaScript, percentage-based scroll restoration, or focus correction was added.

### Actual app checks and remaining limits

- Calendar expansion and return retained the passage around Use the Editor, with a small shift of lines above it.
- Book expansion and return retained the mid-document passage around Add Emphasis. Subsequent rotation to Calendar kept that passage visible and kept preview open.
- A separate book expansion near the end moved from just before Use the Editor to Your Documents and iCloud, which is the next section after its explanatory paragraph and bullet list. Return retained that later position. This residual shift is larger than the mid-document result; exact passage retention everywhere is not claimed. No extra scroll compensation was introduced.
- Editor text remained at the Quote Someone passage across the observed rotations and expansions. The UI check did not edit document text. Component tests separately cover selection, text, editor identity, and Undo.
- Preview header order remains Close Preview, Rendered, Expand. On the corrected build, individual simulated VoiceOver swipe gestures visibly visited Status Bar, Close Preview, Rendered, Expand, then the rendered document heading. These are Simulator focus observations, not physical-device testing.
- Closed-display verification remains incomplete. The Device Hub hinge slider accepted zero through both its value setter and a pointer drag, but the visible device remained on the open Calendar display. The native Device and More Actions menus did not expose a separate fold command. Temporary screenshot unavailability was resolved by dismissing the still-open Device menu. The hinge value was restored to 123.3278121948242; VoiceOver was restored to off; Text Size stayed at 3.
- No new interface strings were added. The approved controls and their order were retained.

Apple references used for the native correction:

- https://developer.apple.com/documentation/uikit/uiresponder/keyboardwillshownotification
- https://developer.apple.com/documentation/swiftui/uiviewcontrollerrepresentable
- https://developer.apple.com/documentation/uikit/uiviewcontroller/viewdidlayoutsubviews()

Initial corrected verification passed 16 tests in four suites using the user's Apple Development identity. Logs: /private/tmp/ghostwriter-duo-container-build.log and /private/tmp/ghostwriter-duo-container-tests.log. The former failing measurements are in /private/tmp/ghostwriter-duo-transition-fix-tests.log. Final verification with the explicit passage assertion is recorded below.


### Final verification

The final build-for-testing succeeded. All 16 tests in four suites passed in 14.662 seconds, including the explicit full-screen passage assertion. App dylibs, test bundle, and app were signed with the user's Apple Development identity; deep signing verification passed. Final logs: /private/tmp/ghostwriter-duo-final-build.log and /private/tmp/ghostwriter-duo-final-tests.log.

An intermediate run failed the Calendar keyboard fixture because becoming first responder produced no keyboard-show notification. A trace confirmed that only the test's synthetic zero-height event arrived (/private/tmp/ghostwriter-duo-keyboard-probe-tests.log). The test now supplies both empty and nonempty frames explicitly and verifies dismissal and non-reopening, while keeping native editor identity, text, and selection checks. It does not claim to automate software-keyboard presentation. The final normal-launch UI check also showed the Simulator's software keyboard hidden; Device > Keyboard > Toggle Software Keyboard restored it visibly. This is an environment-dependent keyboard presentation state, separately covered by the actual-app interaction observations above.

Normal launch without the Duo argument was checked because the HTMLWebView bridge is shared: Render showed the standard full-screen document with Back and Rendered in the native navigation bar; Back returned to the editor. No document text was changed. The app was then relaunched with -DuoRenderSplit. VoiceOver is off, Text Size is 3, and the hinge slider has its original value. git diff --check passed. No Git commit was created.


## Production preparation, 6 December 2026

### Activation and transition policy

The approved production path replaces the Debug-only experiment switches. On iOS 27.1 and later, the editor queries GeometryProxy.reservedRegions(kind: .division, options: .includeInactive). A division region plus regular horizontal size class enables the split preview. Including inactive regions allows the inner display to retain this behavior when flat. Ordinary phones and iPads without a division region use the existing full-screen rendering flow. No device-model names or screen-size thresholds select the layout.

The native editor remains inside a stable ArrangementView hierarchy on supported OS versions. A lost split capability moves an existing review to the native full-screen cover. The cover offers Back when split space is unavailable, and Return to Split View when it is available again. Dismissing while compact closes that review; reopening before dismissal allows return to the existing snapshot. Rendering still captures a snapshot and ends text entry.

Apple references:

- https://developer.apple.com/videos/play/tech-talks/111463/ (reserved division regions, inactive regions, and native arrangements)
- https://developer.apple.com/documentation/xcode/interacting-with-your-app-in-device-hub (Closed, Partially Open, and Open controls)

### Translation review

These entries are included in Localizable.xcstrings with contextual comments and needs_review state. They are draft translations, not translator approvals. Existing approved translations were not rewritten.

| English | German | Swiss German | Spanish |
| --- | --- | --- | --- |
| Close Preview | Vorschau schließen | Vorschau schliessen | Cerrar vista previa |
| Expand | Vergrößern | Vergrössern | Ampliar |
| Return to Split View | Zur geteilten Ansicht | Zur geteilten Ansicht | Volver a la vista dividida |

### Proposed TestFlight notes

This build adds an editor and rendered preview layout for iPhone Duo. Press Render to review your document beside the editor in book orientation or below it in Calendar orientation. Render hides the keyboard; starting to edit in Calendar closes the preview. Expand opens full-screen review.

Please try opening and closing the phone while editing and reviewing, switching orientations, and using Expand and Return to Split View. Check that your text and editing position remain usable. If you use VoiceOver or larger text, please also check the controls and navigation order. Tell me the steps you took and the orientation you were using if something behaves unexpectedly.

Known limitation: expanding near the end of a document can shift the visible passage. Physical-device results are still needed.


### Release verification findings

The initial normal iOS Release build succeeded using Apple Development: Marco Salsiccia (AAUGAJQNP3), team 4FL3XZDQ9P, and the existing team provisioning profile. The build identifies itself as 1.9.0 (13), minimum iOS 17.6. Signature verification succeeded with access to the certificate trust settings. German and Swiss draft strings were confirmed in the compiled Localizable.strings. The existing project exclusion of es.lproj remains in place, so Spanish is prepared in the source catalog but is not included in the app bundle.

The optimized Release test build needs ENABLE_TESTABILITY=YES because the tests use @testable import; this is a command-line test-build setting only. The normal device Release build keeps its existing settings. The first new transition test found that the native cover's retained onDismiss callback used the split availability from presentation time. Current availability is now held in state, allowing a review opened on the inner display, continued on the outer display, and reopened before dismissal to return to split preview correctly. Both compact dismissal and reopen-before-dismissal are covered by the test.

On the initial production Simulator build, launched without any experiment arguments, Render opened the Calendar split preview. The refreshed Device Hub exposed the documented Closed, Partially Open, and Open buttons. Closing while reviewing visibly moved the document into full-screen review on the front display. Back returned to the front-display editor; Partially Open returned to the inner-display editor with the document still present. This supersedes the earlier inability to exercise the Closed button. The corrected-build results follow below.

### Final production verification

- The final normal device Release build succeeded; deep, strict signature verification passed with the existing signing identity and team. Log: /private/tmp/ghostwriter-duo-device-final-build.log.
- All 18 tests in four suites passed on the optimized, signed Release test build, including both closing and reopening transition cases. Logs: /private/tmp/ghostwriter-duo-production-corrected-build.log and /private/tmp/ghostwriter-duo-production-corrected-tests.log.
- Normal launches without experiment arguments on iPhone 18 Pro and iPad Pro 13-inch showed the single editor, standard full-screen Render, and successful Back navigation.
- On the final Duo build, Calendar Render dismissed the visible software keyboard and presented the preview below the editor. Closing moved review to the front screen; reopening before dismissal changed Back to Return to Split View. That button restored the lower preview and retained the editor.
- Rotation to book placed the editor on the left and preview on the right. Text Size 7 wrapped the preview header while retaining Close Preview, Rendered, and Expand. Text Size was restored to 3.
- Individual simulated VoiceOver swipes visibly moved from the editor status to Close Preview, then Rendered, then Expand in book orientation. VoiceOver was restored to off. This verifies those observed Simulator focus transitions, not physical-device usability or speech output.
- The previously recorded near-end reading-position shift remains. Physical Duo results are still outstanding. No Settings options were added.
- git diff --check passed. No archive, distribution export, upload, or Git commit was performed.

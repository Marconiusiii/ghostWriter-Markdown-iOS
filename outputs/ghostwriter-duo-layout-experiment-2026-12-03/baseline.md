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

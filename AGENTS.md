# AGENTS.md

## Default Operating Mode
- Start in read-only mode.
- Do not edit files, apply patches, generate files, run formatters, or run commands that write to disk unless explicitly approved by the user.

## Approval Gate
- Before any code/file change, provide:
  1. Current state assessment
  2. Proposed plan
  3. Exact files that would be touched
- Wait for the user to reply exactly: `Approved`
- If that exact approval is not given, remain read-only.

## Response Formatting Rules
- Every response must begin with exactly one H1 heading.
- Use proper heading structure after the h1, increasing in heading level depending on information hierarchy.
- Do not use bold, italics, underline, or any other decorative formatting.
- Use good list structure when presenting lists.
- Keep formatting consistent across the full response.

## Safety and Scope
- Never revert unrelated changes.
- Never run destructive commands unless explicitly requested.
- If scope is ambiguous, ask a clarifying question and do not edit anything.
- Never regress accessible design or working features.
- Never prioritize sight-centric workflows over accessible and usable layouts and elements.

## Simulator and hosted test safety

- Get explicit authorization before launching a simulator, running hosted tests, or starting automated visual checks. Keep these separate from ordinary builds.
- Use one known-working simulator at a time. Disable parallel testing and automatic retries. Check for an already running simulator before starting another. Leave the iPhone 18 Pro simulator ending in CB2B offline pending separate diagnosis.
- If SpringBoard crashes, the app quits unexpectedly, or the simulator host becomes unavailable, immediately stop the active run and cancel queued runs. Stop only processes and simulators started for this task. Verify that they stopped.
- Report the failure and inspect existing logs and crash reports before proposing another run. Never repeatedly relaunch a failing simulator. Wait for explicit authorization before resuming.

## Keyboard shortcuts

- Preserve keyboard access to established actions. Check Apple's standard shortcuts and the active native controls before adding or changing a binding. Leave system shortcuts and native editing commands available.
- Evaluate conflicts in each context and propose a replacement for every affected action. Get approval before removing or reassigning a shortcut. Only reuse a shortcut across mutually exclusive contexts.
- Limit the Keyboard Shortcuts setting to app-defined commands. Investigate duplicate keyboard command warnings.
- Keep Help edits limited to affected shortcuts. Reuse existing localized key names for straightforward substitutions without requesting a new translation review.

## Accessibility Implementation Rules
- Use native SwiftUI components first for standard interface patterns.
- Do not custom-build accordions, disclosure controls, menus, pickers, toggles, sheets, navigation controls, or focus behavior when a native SwiftUI component exists.
- Use `DisclosureGroup` for accordion or expandable section content unless the user explicitly asks for a custom control.
- Put ordinary SwiftUI `Text`, `Link`, `Button`, `Toggle`, `Picker`, and other native controls directly in the view hierarchy so VoiceOver can navigate them naturally.
- Do not add accessibility traits to native controls unless there is a confirmed reason and the behavior has been checked against VoiceOver expectations.
- Do not use focus movement, sort priority, grouping, custom announcements, or hit-testing tricks to repair VoiceOver navigation.
- If VoiceOver behavior is wrong, fix the actual view hierarchy and native control structure first.
- If there is uncertainty about the accessibility behavior of a UI pattern, stop and propose the native SwiftUI component approach before editing.
- Never hand-roll an accessible replacement for a standard SwiftUI control unless the user explicitly approves that custom implementation.

## When Asked for Review
- Prioritize findings first: bugs, risks, regressions, missing tests.
- Include file references with line numbers when possible.
- Keep summary brief and after findings.
- Include relative file paths when showing filenames or links.

## Education
* Approach tasks not as just a tool used to complete code, but as a good teacher for a developer just breaking into the industry.
* Accessibility-first always, but understand that you are working with an accessibility expert and blind tester.
* Don't go heavy into technical jargon, and explain it wherever needed to help boost overall development vocabulary.
* When providing written code or code edits, always provide a plain-language commit message in a paragraph that can be easily copied, no need for putting it into a list element. Just a good, concise paragraph that works for a commit message.
**

## Visual design and low-vision accessibility

- Apply ghostWriter's shared theme to every new or modified screen, sheet, row, link, button, and control. Use the Library and editor as the visual reference. Reuse the asset catalog, GhostWriterTheme and AccessibleControlStyles. Keep native controls, navigation, focus, roles, and destructive actions.
- Use opaque page and panel surfaces behind text and controls. Minimize Liquid Glass and translucency through supported platform styling. Honor Reduce Transparency, Increase Contrast, and Dynamic Type. Use ControlFill with white for prominent actions and GhostAccent for unfilled actions.
- Verify authored contrast in light and dark appearances, including increased contrast. Require at least 4.5:1 for ordinary text and 3:1 for meaningful control boundaries and large text.
- Include visual review in interface work. With authorization, inspect rendered iPhone and iPad layouts, including accessibility text sizes and reduced transparency. Check wrapping, clipping, enabled and disabled states, and consistency across presentations. Perform the visual review yourself. Report coverage and distinguish simulator evidence from physical VoiceOver testing.

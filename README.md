# ghostWriter Markdown

ghostWriter Markdown is a native Markdown editor for iPhone and iPad, created
by Marco Salsiccia, a blind developer. VoiceOver, braille, keyboard navigation,
and low-vision accessibility guide the design of the editor and its output.

[Download on the App Store](https://apps.apple.com/us/app/ghostwriter-markdown/id6795344477)
or visit the [project website](https://marconius.com/ghostWriter/).
For instructions on using the app, see the [Help Manual](Documentation/Help.md).

## Build and run

The app targets iOS and iPadOS 17.6 or later. To run it in Simulator, use
a Mac with Apple silicon, Xcode, and an installed iPhone or iPad simulator
runtime. The bundled liblouis framework includes arm64 builds for devices
and Simulator.

Clone the repository and open the project in Xcode.

```sh
git clone https://github.com/Marconiusiii/ghostWriter-Markdown-iOS.git
cd ghostWriter-Markdown-iOS
open ghostWriter.xcodeproj
```

1. Let Xcode resolve [ZIPFoundation](https://github.com/weichsel/ZIPFoundation) through Swift Package Manager. The repository includes liblouis and its braille tables.
2. Select the `ghostWriter` scheme and an iPhone or iPad simulator.
3. Press Command-R to build and run. The app opens to the Library after initial setup.

For a quick check, open the included Welcome document and choose Render.
The app uses local storage by default. You can test editing and rendering
without setting up iCloud.

## Run tests

Press Command-U in Xcode to run the unit and interface tests. To run just
the app tests from the repository root, list the available destinations,
then replace `SIMULATOR_ID` with the ID of an installed iOS simulator.

```sh
xcodebuild -project ghostWriter.xcodeproj -scheme ghostWriter -showdestinations
xcodebuild -project ghostWriter.xcodeproj -scheme ghostWriter \
	-destination 'platform=iOS Simulator,id=SIMULATOR_ID' \
	-parallel-testing-enabled NO -only-testing:ghostWriterTests test
```

The [Scripts](Scripts/) directory includes checks for BRF and eBraille files.
Install the liblouis command-line tools with `brew install liblouis` for
back-translation and braille layout checks. Review the output on the intended
reading system as well.

## Source guide

- [ghostWriterApp.swift](ghostWriter/ghostWriterApp.swift) is the application entry point.
- [Views](ghostWriter/Views/) and [Support](ghostWriter/Support/) contain the interface, shared theme, and accessible control styles.
- [Editor](ghostWriter/Editor/) and [Markdown](ghostWriter/Markdown/) handle text editing, navigation, and rendering.
- [Model](ghostWriter/Model/) manages the Library, document storage, and iCloud synchronization.
- [Word](ghostWriter/Word/) contains both Word import and export. [PowerPoint import](ghostWriter/Import/PowerPoint/) handles presentation conversion and package limits.
- [Export](ghostWriter/Export/) contains compilation and output writers, including [PowerPoint](ghostWriter/Export/PowerPoint/) and [braille](ghostWriter/Export/Braille/).
- [ghostWriterTests](ghostWriterTests/) and [ghostWriterUITests](ghostWriterUITests/) contain the app and interface test suites.

## Documentation

- [Compilation export](Documentation/Compilation%20export.md)
- [Word export and custom stylesheets](Documentation/Word%20export.md) and [sample stylesheet](Documentation/word-theme.json)
- [PowerPoint import](Documentation/Help.md#powerpoint-import) and [PowerPoint export](Documentation/Help.md#powerpoint-export)
- [German and Swiss German localization](Documentation/German%20localization.md) and [Spanish translation review](Documentation/Spanish%20localization%20review.md)

The [Help Manual](Documentation/Help.md) is generated from in-app Help.
After editing Help content and its translations, run
`python3 Scripts/generate-help-manual.py` from the repository root and review
the changes to the documentation and bundled resources.

## Contributing and reporting issues

Use [GitHub Issues](https://github.com/Marconiusiii/ghostWriter-Markdown-iOS/issues)
to report a problem. Include the app version, device, OS version, steps to
reproduce, and expected and actual results. For accessibility issues, include
the assistive technology and navigation method you used.

When contributing interface changes, preserve native controls, reading order,
and keyboard access. Describe how you tested the change with VoiceOver,
braille, or larger text where relevant. Identify which checks ran in Simulator
and which ran on a device.

## Privacy

Documents are available in Files and can sync through iCloud Drive if enabled.
The app has no accounts, advertising, or analytics. Rendering a document with
remote images can contact the sites hosting those images.
See the [privacy policy](https://marconius.com/gwPrivacy/).

## License

Copyright 2026 Marco Salsiccia. ghostWriter Markdown is released under the
[MIT License](LICENSE).

The bundled liblouis library is statically linked under the LGPL 2.1 or later.
Before redistributing a build, review the [liblouis licensing and build notes](Vendor/liblouis/README.md)
for source and relinking requirements. The braille tables retain their
upstream license notices.

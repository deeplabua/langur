# Contributing to Langur

Thank you for your interest! Bug reports, translation fixes and small, focused pull requests are welcome.
For anything larger, please open an [issue](https://github.com/deeplabua/langur/issues) first, so that we can agree on
the idea before you spend time on it.

## Reporting a bug

Please include the macOS version, your keyboard layouts, the number of displays, and the steps that lead to the problem.
A screenshot or a short recording helps a lot.

## Building

You need macOS 14 or later and Xcode with Swift 6.

```sh
make -C app run     # build and start
make -C app stop    # quit
make -C app test    # run the tests
```

Options for debugging:

```sh
make -C app build
app/build/Langur.app/Contents/MacOS/Langur --log              # print layout changes and movements
app/build/Langur.app/Contents/MacOS/Langur --language uk      # show a language without switching the layout
app/build/Langur.app/Contents/MacOS/Langur --ui-language de   # interface language for this run only
app/build/Langur.app/Contents/MacOS/Langur --settings general # open a settings section
app/build/Langur.app/Contents/MacOS/Langur --benchmark        # move the character constantly, to measure CPU use
```

## Where things are

- `app/Sources/LangurCore`: logic without AppKit, covered by tests.
- `app/Sources/Langur`: windows, menu, settings, pointer and layout tracking.
- `app/Resources/Characters`: built-in characters.
- `app/Resources/Localization`: interface translations.
- `readme/`: README translations.

## Rules

- **Privacy.** No reading of keystrokes, no network access, no telemetry, no permission prompts.
- **No work at rest.** CPU use is 0 % when nothing moves: no polling and no frequent timers.
- **No third-party dependencies.**
- **English** in code, comments and commit messages. Other languages belong only in the translations.
- Do not copy code from other projects unless its license is compatible with MIT; name the source in the pull request.
- Logic that can live without AppKit goes to `LangurCore`, with a test.

## Translations

The interface is in `app/Resources/Localization/<language>.lproj/Localizable.strings`, the README in
`readme/README.<language>.md`. Corrections from native speakers are especially welcome.

To add an interface language, copy `en.lproj`, translate the values and add the language to the list in
`app/Sources/Langur/Localization.swift`.

## Pull requests

1. Keep each pull request to one change and explain why it is needed.
2. Run `make -C app test`. GitHub Actions runs the tests and the build too.
3. For visible changes, attach a screenshot or a recording.

This repository receives one commit per release from the main development repository. An accepted pull request is
therefore applied there and appears here with the next release; the pull request itself is closed, not merged.

By contributing, you agree that your work is released under the [MIT license](LICENSE).

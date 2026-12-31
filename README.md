<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset=".github/langur-logo.png"><img src=".github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

**English** · [Українська](readme/README.uk.md) · [Русский](readme/README.ru.md) · [Deutsch](readme/README.de.md) · [Español](readme/README.es.md) · [Français](readme/README.fr.md) · [Italiano](readme/README.it.md) · [日本語](readme/README.ja.md) · [한국어](readme/README.ko.md) · [Polski](readme/README.pl.md) · [Português (Brasil)](readme/README.pt-BR.md) · [Türkçe](readme/README.tr.md) · [简体中文](readme/README.zh-Hans.md)

A small macOS utility that shows your current keyboard layout next to the mouse pointer, so you notice the wrong layout before you type a sentence in it.

**Status: early prototype.** There are no ready-made builds yet.
If you need a finished tool today, look at [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- A small ball with eyes follows the pointer and carries a label: `EN`, `RU`, `UK` or any other input language.
- Each layout has its own color. Prefer just the label? Choose it in the settings.
- Changes as soon as the layout changes.
- Clicks pass through the character and the label.
- The interface is available in 13 languages.
- No permissions, no network, no telemetry. Langur does not read your keystrokes.

## Build and run

Requires macOS 14 or later and Xcode with Swift 6.

```sh
make -C app run     # build and start
make -C app stop    # quit
make -C app test    # run the tests
```

To quit, you can also click the layout code in the menu bar and choose the last item.

## Support

Langur is free and open source. If it helps you, you can star the repository or chip in through the [monobank jar](https://send.monobank.ua/jar/9wBZrcAJ2P). It supports a Ukrainian developer. Thank you 💙💛

Want to help with code or translations? See [CONTRIBUTING.md](CONTRIBUTING.md).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## License

[MIT](LICENSE)

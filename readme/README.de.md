<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · **Deutsch** · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Ein kleines macOS-Programm, das die aktuelle Tastaturbelegung neben dem Mauszeiger anzeigt. So bemerkst du die falsche Belegung, bevor du einen ganzen Satz damit tippst.

**Status: früher Prototyp.** Fertige Builds gibt es noch nicht.
Wenn du heute schon ein fertiges Programm brauchst, sieh dir [Input Source Pro](https://github.com/runjuu/InputSourcePro) an.

- Ein kleiner Ball mit Augen folgt dem Mauszeiger und trägt ein Schild: `EN`, `RU`, `UK` oder jede andere Eingabesprache.
- Jede Belegung hat ihre eigene Farbe. Lieber nur das Schild? Wähle es in den Einstellungen.
- Wechselt sofort mit der Tastaturbelegung.
- Klicks gehen durch die Figur und das Schild hindurch.
- Die Oberfläche gibt es in 13 Sprachen.
- Keine Berechtigungen, kein Netzwerk, keine Telemetrie. Langur liest deine Tastatureingaben nicht mit.

## Bauen und starten

Benötigt macOS 14 oder neuer und Xcode mit Swift 6.

```sh
make -C app run     # bauen und starten
make -C app stop    # beenden
make -C app test    # Tests ausführen
```

Zum Beenden kannst du auch in der Menüleiste auf das Kürzel der Belegung klicken und den letzten Eintrag wählen.

## Unterstützen

Langur ist kostenlos und quelloffen. Wenn es dir hilft, gib dem Repository einen Stern oder spende über das [monobank-Sammelkonto](https://send.monobank.ua/jar/9wBZrcAJ2P). Damit unterstützt du einen Entwickler aus der Ukraine. Danke 💙💛

Du möchtest bei Code oder Übersetzungen helfen? Siehe [CONTRIBUTING.md](../CONTRIBUTING.md) (auf Englisch).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Lizenz

[MIT](../LICENSE)

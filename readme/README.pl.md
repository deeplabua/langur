<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · **Polski** · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Małe narzędzie dla macOS, które pokazuje bieżący układ klawiatury obok wskaźnika myszy. Zauważysz zły układ, zanim napiszesz w nim całe zdanie.

**Stan: wczesny prototyp.** Nie ma jeszcze gotowych kompilacji.
Jeśli potrzebujesz gotowego narzędzia już dziś, zobacz [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- Mała kulka z oczami toczy się za wskaźnikiem i nosi etykietę: `EN`, `RU`, `UK` lub dowolny inny język wprowadzania.
- Każdy układ ma własny kolor. Wolisz samą etykietę? Wybierz w ustawieniach.
- Zmienia się od razu razem z układem.
- Kliknięcia przechodzą przez postać i etykietę.
- Interfejs jest dostępny w 13 językach.
- Bez uprawnień, bez sieci, bez telemetrii. Langur nie odczytuje naciśnięć klawiszy.

## Kompilacja i uruchomienie

Wymaga macOS 14 lub nowszego oraz Xcode ze Swift 6.

```sh
make -C app run     # skompiluj i uruchom
make -C app stop    # zakończ
make -C app test    # uruchom testy
```

Aby zakończyć, możesz też kliknąć kod układu na pasku menu i wybrać ostatnią pozycję.

## Wsparcie

Langur jest darmowy i ma otwarty kod. Jeśli ci pomaga, możesz dać repozytorium gwiazdkę lub dorzucić się przez [zbiórkę monobank](https://send.monobank.ua/jar/9wBZrcAJ2P). W ten sposób wspierasz ukraińskiego programistę. Dziękuję 💙💛

Chcesz pomóc przy kodzie lub tłumaczeniach? Zobacz [CONTRIBUTING.md](../CONTRIBUTING.md) (po angielsku).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Licencja

[MIT](../LICENSE)

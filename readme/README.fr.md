<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · **Français** · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Un petit utilitaire macOS qui affiche la disposition de clavier active à côté du pointeur de la souris, pour remarquer la mauvaise disposition avant d’avoir tapé toute une phrase.

**État : premier prototype.** Il n’y a pas encore de version compilée.
Si vous avez besoin d’un outil abouti dès aujourd’hui, essayez [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- Une petite boule avec des yeux suit le pointeur et porte une étiquette : `EN`, `RU`, `UK` ou toute autre langue de saisie.
- Chaque disposition a sa propre couleur. Vous préférez l’étiquette seule ? Choisissez dans les réglages.
- Change en même temps que la disposition.
- Les clics traversent le personnage et l’étiquette.
- L’interface est disponible en 13 langues.
- Aucune autorisation, aucun réseau, aucune télémétrie. Langur ne lit pas vos frappes.

## Compiler et lancer

Nécessite macOS 14 ou version ultérieure et Xcode avec Swift 6.

```sh
make -C app run     # compiler et lancer
make -C app stop    # quitter
make -C app test    # lancer les tests
```

Pour quitter, vous pouvez aussi cliquer sur le code de la disposition dans la barre des menus et choisir le dernier élément.

## Soutien

Langur est gratuit et open source. S’il vous est utile, vous pouvez ajouter une étoile au dépôt ou participer via la [cagnotte monobank](https://send.monobank.ua/jar/9wBZrcAJ2P). Vous soutenez ainsi un développeur ukrainien. Merci 💙💛

Envie d’aider pour le code ou les traductions ? Consultez [CONTRIBUTING.md](../CONTRIBUTING.md) (en anglais).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Licence

[MIT](../LICENSE)

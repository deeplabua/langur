<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · **Русский** · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Небольшая программа для macOS, которая показывает текущую раскладку клавиатуры рядом с указателем мыши. Вы заметите не ту раскладку раньше, чем наберёте в ней целое предложение.

**Состояние: ранний прототип.** Готовых сборок пока нет.
Если готовая программа нужна уже сегодня, посмотрите [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- Маленький шарик с глазами катится за указателем и носит подпись: `EN`, `RU`, `UK` или любой другой язык ввода.
- У каждой раскладки свой цвет. Нужна только подпись? Выберите в настройках.
- Меняется сразу вместе с раскладкой.
- Клики проходят сквозь персонажа и подпись.
- Интерфейс доступен на 13 языках.
- Без разрешений, без сети, без телеметрии. Langur не читает нажатия клавиш.

## Сборка и запуск

Нужны macOS 14 или новее и Xcode со Swift 6.

```sh
make -C app run     # собрать и запустить
make -C app stop    # завершить
make -C app test    # запустить тесты
```

Завершить программу можно и так: щёлкните код раскладки в строке меню и выберите последний пункт.

## Поддержка

Langur бесплатный, его код открыт. Если он вам помогает, поставьте репозиторию звезду или поддержите проект через [банку monobank](https://send.monobank.ua/jar/9wBZrcAJ2P). Так вы поможете украинскому разработчику. Спасибо 💙💛

Хотите помочь с кодом или переводом? Смотрите [CONTRIBUTING.md](../CONTRIBUTING.md) (на английском).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Лицензия

[MIT](../LICENSE)

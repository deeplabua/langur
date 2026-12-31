<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · **Українська** · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Невелика програма для macOS, яка показує поточну розкладку клавіатури біля вказівника миші. Ви помітите не ту розкладку ще до того, як наберете нею ціле речення.

**Стан: ранній прототип.** Готових збірок поки немає.
Якщо готова програма потрібна вже сьогодні, спробуйте [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- Маленька кулька з очима котиться за вказівником і носить підпис: `EN`, `RU`, `UK` чи будь-яку іншу мову введення.
- Кожна розкладка має свій колір. Потрібен лише підпис? Виберіть у налаштуваннях.
- Змінюється одразу разом із розкладкою.
- Кліки проходять крізь персонажа та підпис.
- Інтерфейс доступний 13 мовами.
- Без дозволів, без мережі, без телеметрії. Langur не читає натискання клавіш.

## Збирання та запуск

Потрібні macOS 14 або новіша та Xcode зі Swift 6.

```sh
make -C app run     # зібрати й запустити
make -C app stop    # завершити
make -C app test    # запустити тести
```

Завершити програму можна й так: клацніть код розкладки в рядку меню та виберіть останній пункт.

## Підтримка

Langur безкоштовний, його код відкритий. Якщо він вам допомагає, поставте репозиторію зірку або підтримайте проєкт через [банку monobank](https://send.monobank.ua/jar/9wBZrcAJ2P). Так ви допоможете українському розробнику. Дякую 💙💛

Хочете допомогти з кодом чи перекладом? Дивіться [CONTRIBUTING.md](../CONTRIBUTING.md) (англійською).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Ліцензія

[MIT](../LICENSE)

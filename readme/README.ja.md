<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · **日本語** · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

現在のキーボード配列をマウスポインタのそばに表示する、macOS用の小さなユーティリティです。違う配列のまま文章を入力してしまう前に気づけます。

**状態：初期プロトタイプ。**ビルド済みのアプリはまだありません。
今すぐ完成したツールが必要な場合は、[Input Source Pro](https://github.com/runjuu/InputSourcePro) をご覧ください。

- 目のついた小さなボールがポインタを追いかけ、ラベルを運びます：`EN`、`RU`、`UK`、その他の入力言語。
- 配列ごとに色が異なります。ラベルだけの表示がよければ、設定で選べます。
- 配列を切り替えるとすぐに変わります。
- クリックはキャラクターとラベルを通り抜けます。
- インターフェイスは13言語に対応しています。
- 権限、ネットワーク、テレメトリは一切不要です。Langurはキー入力を読み取りません。

## ビルドと実行

macOS 14以降と、Swift 6対応のXcodeが必要です。

```sh
make -C app run     # ビルドして起動
make -C app stop    # 終了
make -C app test    # テストを実行
```

メニューバーの配列コードをクリックし、一番下の項目を選んで終了することもできます。

## サポート

Langurは無料のオープンソースソフトウェアです。お役に立ったら、リポジトリにスターを付けるか、[monobankの募金ページ](https://send.monobank.ua/jar/9wBZrcAJ2P)からご支援ください。ウクライナの開発者への支援になります。ありがとうございます 💙💛

コードや翻訳を手伝っていただける方は、[CONTRIBUTING.md](../CONTRIBUTING.md)（英語）をご覧ください。

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## ライセンス

[MIT](../LICENSE)

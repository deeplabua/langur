<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · **简体中文**

一款小巧的 macOS 工具，在鼠标指针旁显示当前键盘布局，让你在用错误的布局打完一整句话之前就能发现。

**状态：早期原型。**目前还没有现成的安装包。
如果你今天就需要成熟的工具，可以看看 [Input Source Pro](https://github.com/runjuu/InputSourcePro)。

- 一个长着眼睛的小球跟着指针滚动，带着标签：`EN`、`RU`、`UK` 或任何其他输入语言。
- 每种布局都有自己的颜色。只要标签？可在设置中选择。
- 布局一切换，显示立即改变。
- 点击会穿过角色和标签。
- 界面支持 13 种语言。
- 无需权限，不联网，无遥测。Langur 不会读取你的按键。

## 构建与运行

需要 macOS 14 或更高版本，以及支持 Swift 6 的 Xcode。

```sh
make -C app run     # 构建并启动
make -C app stop    # 退出
make -C app test    # 运行测试
```

你也可以点击菜单栏中的布局代码，然后选择最后一项来退出。

## 支持

Langur 免费且开源。如果它对你有帮助，可以给仓库点个星，或通过 [monobank 募捐罐](https://send.monobank.ua/jar/9wBZrcAJ2P) 支持。这是在支持一位乌克兰开发者。谢谢 💙💛

想参与代码或翻译工作？请查看 [CONTRIBUTING.md](../CONTRIBUTING.md)（英文）。

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## 许可证

[MIT](../LICENSE)

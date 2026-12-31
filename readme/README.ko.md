<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · **한국어** · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

현재 키보드 자판을 마우스 포인터 옆에 표시하는 작은 macOS 유틸리티입니다. 잘못된 자판으로 문장을 다 입력하기 전에 알아차릴 수 있습니다.

**상태: 초기 프로토타입.** 아직 미리 빌드된 앱은 없습니다.
지금 바로 완성된 도구가 필요하다면 [Input Source Pro](https://github.com/runjuu/InputSourcePro)를 살펴보세요.

- 눈이 달린 작은 공이 포인터를 따라다니며 라벨을 보여 줍니다: `EN`, `RU`, `UK` 또는 다른 입력 언어.
- 자판마다 색이 다릅니다. 라벨만 원한다면 설정에서 고르세요.
- 자판을 바꾸면 바로 바뀝니다.
- 클릭은 캐릭터와 라벨을 그대로 통과합니다.
- 인터페이스는 13개 언어를 지원합니다.
- 권한도, 네트워크도, 원격 측정도 없습니다. Langur는 키 입력을 읽지 않습니다.

## 빌드 및 실행

macOS 14 이상과 Swift 6을 지원하는 Xcode가 필요합니다.

```sh
make -C app run     # 빌드 후 실행
make -C app stop    # 종료
make -C app test    # 테스트 실행
```

메뉴 막대에서 자판 코드를 클릭하고 마지막 항목을 선택해 종료할 수도 있습니다.

## 후원

Langur는 무료 오픈 소스입니다. 도움이 되었다면 저장소에 별을 주거나 [monobank 모금함](https://send.monobank.ua/jar/9wBZrcAJ2P)으로 후원해 주세요. 우크라이나 개발자에게 힘이 됩니다. 감사합니다 💙💛

코드나 번역을 돕고 싶다면 [CONTRIBUTING.md](../CONTRIBUTING.md)(영어)를 참고하세요.

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## 라이선스

[MIT](../LICENSE)

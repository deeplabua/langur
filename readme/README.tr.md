<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · **Türkçe** · [简体中文](README.zh-Hans.md)

Geçerli klavye düzenini fare imlecinin yanında gösteren küçük bir macOS aracı. Yanlış düzeni, onunla koca bir cümle yazmadan önce fark edersiniz.

**Durum: erken prototip.** Henüz hazır derleme yok.
Bugün bitmiş bir araca ihtiyacınız varsa [Input Source Pro](https://github.com/runjuu/InputSourcePro) uygulamasına göz atın.

- Gözleri olan küçük bir top imleci izler ve bir etiket taşır: `EN`, `RU`, `UK` veya başka herhangi bir giriş dili.
- Her düzenin kendi rengi vardır. Yalnızca etiketi mi tercih edersiniz? Ayarlardan seçin.
- Düzen değiştiği anda değişir.
- Tıklamalar karakterin ve etiketin içinden geçer.
- Arayüz 13 dilde kullanılabilir.
- İzin yok, ağ yok, telemetri yok. Langur tuş vuruşlarınızı okumaz.

## Derleme ve çalıştırma

macOS 14 veya sonrası ve Swift 6 içeren Xcode gerekir.

```sh
make -C app run     # derle ve başlat
make -C app stop    # çık
make -C app test    # testleri çalıştır
```

Çıkmak için menü çubuğundaki düzen koduna tıklayıp son öğeyi de seçebilirsiniz.

## Destek

Langur ücretsiz ve açık kaynaklıdır. İşinize yarıyorsa depoya yıldız verebilir veya [monobank kumbarası](https://send.monobank.ua/jar/9wBZrcAJ2P) üzerinden katkıda bulunabilirsiniz. Böylece Ukraynalı bir geliştiriciyi desteklersiniz. Teşekkürler 💙💛

Kod veya çeviri konusunda yardım etmek ister misiniz? [CONTRIBUTING.md](../CONTRIBUTING.md) dosyasına bakın (İngilizce).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Lisans

[MIT](../LICENSE)

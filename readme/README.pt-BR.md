<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · **Português (Brasil)** · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Um pequeno utilitário para macOS que mostra o layout de teclado atual ao lado do ponteiro do mouse, para você notar o layout errado antes de digitar uma frase inteira.

**Status: protótipo inicial.** Ainda não há versões compiladas.
Se você precisa de uma ferramenta pronta hoje, veja o [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- Uma bolinha com olhos segue o ponteiro e leva uma etiqueta: `EN`, `RU`, `UK` ou qualquer outro idioma de entrada.
- Cada layout tem sua própria cor. Prefere só a etiqueta? Escolha nos ajustes.
- Muda assim que o layout muda.
- Os cliques atravessam o personagem e a etiqueta.
- A interface está disponível em 13 idiomas.
- Sem permissões, sem rede, sem telemetria. O Langur não lê o que você digita.

## Compilar e executar

Requer macOS 14 ou posterior e Xcode com Swift 6.

```sh
make -C app run     # compilar e iniciar
make -C app stop    # encerrar
make -C app test    # executar os testes
```

Para encerrar, você também pode clicar no código do layout na barra de menus e escolher o último item.

## Apoio

O Langur é gratuito e de código aberto. Se ele ajuda você, dê uma estrela ao repositório ou contribua pelo [cofrinho do monobank](https://send.monobank.ua/jar/9wBZrcAJ2P). Assim você apoia um desenvolvedor ucraniano. Obrigado 💙💛

Quer ajudar com código ou traduções? Veja [CONTRIBUTING.md](../CONTRIBUTING.md) (em inglês).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Licença

[MIT](../LICENSE)

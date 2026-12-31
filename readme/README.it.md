# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · **Italiano** · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Una piccola utility per macOS che mostra il layout di tastiera attivo accanto al puntatore del mouse, così ti accorgi del layout sbagliato prima di scrivere un’intera frase.

**Stato: primo prototipo.** Non ci sono ancora versioni già compilate.
Se ti serve uno strumento completo già oggi, prova [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- Una scimmietta è appesa al puntatore e regge un’etichetta colorata: `EN`, `RU`, `UK` o qualsiasi altra lingua di input.
- Ogni layout ha la sua posa. Puoi scegliere pose, colori e dimensione, oppure tenere solo l’etichetta.
- Cambia appena cambia il layout.
- I clic passano attraverso la scimmietta e l’etichetta.
- L’interfaccia è disponibile in 13 lingue.
- Nessun permesso, nessuna rete, nessuna telemetria. Langur non legge ciò che digiti.

## Compilazione e avvio

Richiede macOS 14 o versioni successive e Xcode con Swift 6.

```sh
make -C app run     # compila e avvia
make -C app stop    # esci
make -C app test    # esegui i test
```

Per uscire puoi anche fare clic sul codice del layout nella barra dei menu e scegliere l’ultima voce.

## Sostegno

Langur è gratuito e open source. Se ti è utile, puoi mettere una stella al repository o contribuire tramite il [salvadanaio monobank](https://send.monobank.ua/jar/9wBZrcAJ2P). Così sostieni uno sviluppatore ucraino. Grazie 💙💛

Vuoi aiutare con il codice o le traduzioni? Leggi [CONTRIBUTING.md](../CONTRIBUTING.md) (in inglese).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Licenza

[MIT](../LICENSE)

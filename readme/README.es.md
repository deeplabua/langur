<p align="center"><picture><source media="(prefers-reduced-motion: reduce)" srcset="../.github/langur-logo.png"><img src="../.github/langur-logo.svg" width="128" height="128" alt="Langur"></picture></p>

# Langur

[![CI](https://img.shields.io/github/actions/workflow/status/deeplabua/langur/ci.yml?branch=main&label=CI&logo=github)](https://github.com/deeplabua/langur/actions/workflows/ci.yml)
[![Version](https://img.shields.io/github/v/tag/deeplabua/langur?label=version&color=e05d44)](https://github.com/deeplabua/langur/tags)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../LICENSE)
[![Stars](https://img.shields.io/github/stars/deeplabua/langur?style=flat&label=Star&logo=github&color=blue)](https://github.com/deeplabua/langur/stargazers)
[![Sponsor](https://img.shields.io/badge/Sponsor-monobank-ea4aaa?logo=githubsponsors&logoColor=white)](https://send.monobank.ua/jar/9wBZrcAJ2P)

[English](../README.md) · [Українська](README.uk.md) · [Русский](README.ru.md) · [Deutsch](README.de.md) · **Español** · [Français](README.fr.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt-BR.md) · [Türkçe](README.tr.md) · [简体中文](README.zh-Hans.md)

Una pequeña utilidad para macOS que muestra la distribución de teclado actual junto al puntero del ratón, para que notes que no es la correcta antes de escribir una frase entera.

**Estado: prototipo inicial.** Todavía no hay versiones compiladas.
Si necesitas una herramienta terminada hoy mismo, prueba [Input Source Pro](https://github.com/runjuu/InputSourcePro).

- Una pequeña bola con ojos sigue al puntero y lleva una etiqueta: `EN`, `RU`, `UK` o cualquier otro idioma de entrada.
- Cada distribución tiene su propio color. ¿Prefieres solo la etiqueta? Elígelo en los ajustes.
- Cambia en cuanto cambia la distribución.
- Los clics atraviesan el personaje y la etiqueta.
- La interfaz está disponible en 13 idiomas.
- Sin permisos, sin red, sin telemetría. Langur no lee lo que tecleas.

## Compilar y ejecutar

Requiere macOS 14 o posterior y Xcode con Swift 6.

```sh
make -C app run     # compilar e iniciar
make -C app stop    # salir
make -C app test    # ejecutar las pruebas
```

Para salir, también puedes hacer clic en el código de la distribución en la barra de menús y elegir la última opción.

## Apoyo

Langur es gratuito y de código abierto. Si te resulta útil, puedes darle una estrella al repositorio o aportar a través de la [hucha de monobank](https://send.monobank.ua/jar/9wBZrcAJ2P). Así apoyas a un desarrollador ucraniano. Gracias 💙💛

¿Quieres ayudar con el código o las traducciones? Consulta [CONTRIBUTING.md](../CONTRIBUTING.md) (en inglés).

DeepLab: [deeplab.tools](https://deeplab.tools) · [X](https://x.com/deeplabtools) · [YouTube](https://www.youtube.com/@deeplabtools) · [LinkedIn](https://www.linkedin.com/company/deeplabua) · [Reddit](https://www.reddit.com/r/AppleAppMakers/)

## Licencia

[MIT](../LICENSE)

# La versión de Mac ya no sale como dañada

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián bajó la versión de Mac y macOS decía que estaba dañada. La descarga estaba entera; lo que no valía era el sello de la aplicación. El ejecutable se llamaba «Andoomjar · Una romería infernal» y, con la tilde, macOS no lo reconoce como el principal y rechaza la app. Comprobado con `codesign`: con ese nombre falla incluso firmada con la herramienta de Apple; llamándolo «Andoomjar», la misma app es válida.

En Mac la aplicación pasa a llamarse `Andoomjar.app`. Partidas y ajustes siguen en su carpeta, que no depende del nombre.

## Dónde está

- `project.godot`: `config/name.macos`.
- `tools/arcade_web/descargas.py`: no monta la descarga si algo del paquete de Mac lleva letras fuera de ASCII.

## Cómo comprobarlo

- En un Mac: `codesign --verify --deep --strict Andoomjar.app` no debe decir nada.
- Sigue sin firma de cuenta de Apple: la primera vez hay que ir a Ajustes del Sistema, Privacidad y seguridad, «Abrir igualmente».

## Al integrar

- Falta comprobar en un Mac el paquete que salga publicado. Los tres sistemas siguen compartiendo el mismo archivo de juego.
- Quien ya tenga la app antigua ha de bajarla otra vez: la actualización automática no cambia la aplicación.

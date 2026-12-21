# Mountains of the Damned llega a escritorio

**Origen** · `codex/mountains-escritorio` · [b73f9df](https://github.com/inthe92/andujar-ultima-noche/commit/b73f9df)

## Qué cambia y por qué

Historia pasa a ser la experiencia principal. La portada muestra el Ayuntamiento y permite iniciar, continuar o cargar una partida. Se incorporan los ajustes gráficos nativos, el guardado local, luces en los tendidos y vehículos y suministros 3D. El renderizador elegido es Forward+.

## Dónde está

- `project.godot`, `export_presets.cfg` y `noche/portada/` controlan el arranque, la configuración, el mando y las partidas.
- El mapa editable sigue en `noche/centro.tscn`. La iluminación está en `noche/ambiente/`.
- La [guía de escritorio de esta rama](https://github.com/inthe92/andujar-ultima-noche/blob/codex/mountains-escritorio/docs/escritorio.md) recoge los perfiles, las pruebas y el empaquetado.

## Cómo comprobarlo

Abre el proyecto con Godot 4.7.2 y pulsa F5. Comprueba la portada, inicia Historia y vuelve a abrir para continuar. Se ejecutó en un Mac M3 y se exportaron las tres plataformas. Falta validar en Windows, Linux y Steam Deck físicos.

## Al integrar

Conserva la escena de entrada `noche/portada/inicio.tscn` y los perfiles nativos. Las partidas se guardan en `user://`. Las partidas del navegador no se importan automáticamente.

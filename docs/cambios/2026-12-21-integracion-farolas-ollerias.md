# Integración de las farolas de Alberto con la salida de Juego Pelotas

**Fecha** · 2026-12-21 · **Origen** · `codex/mountains-escritorio` · [Farolas de Alberto](https://github.com/inthe92/andujar-ultima-noche/commit/3af7b13) y [prólogo de Sebastián](https://github.com/inthe92/andujar-ultima-noche/commit/63a8835)

## Qué cambia y por qué

Se conserva la colocación manual de las farolas 3D de Alberto. La detección del cruce y el hallazgo del agente funcionan con los postes nuevos. Nota reconstruida al integrar ambos cambios.

## Dónde está

`noche/objetos/ollerias/` contiene el modelo, la escena y el material. `noche/centro.tscn` contiene las instancias. `noche/centro.gd` recoge el grupo `farola_ollerias` desde la raíz y desde `Centro/Farolas`. `noche/objetos.gd` aplica las sombras de contacto y `noche/ambiente/dispersion.gd` usa el marcador Luz. `noche/relato.gd` conserva la atenuación individual y añade el hallazgo.

## Cómo comprobarlo

Tras importar con Godot 4.7.2 se repitieron los dos recorridos de Historia con cero fallos. Se revisó Ollerías en Forward+ sobre Mac M3 y se cargaron partidas a ambos lados de la recogida de la pistola.

## Al integrar

Conservar el grupo y el marcador Luz al duplicar farolas. Mantener el hallazgo en su propia escena. Falta validar el rendimiento de las luminarias en Steam Deck.

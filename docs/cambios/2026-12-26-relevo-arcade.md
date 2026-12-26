# Relevo de Arcade y taller de pruebas

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Parte del encargo sólo estaba en una conversación muy larga. Ahora cualquiera puede retomarlo desde el repositorio.

- `docs/memoria/RELEVO-ARCADE.md`: estado, pendientes por orden, decisiones de Sebastián y forma de trabajar.
- `docs/memoria/PROMPTS-PENDIENTES.md`: las láminas que faltan, listas para pegar.
- `tools/taller/`: prepara Godot, pasa las pruebas, saca capturas y recorre la web en un Linux sin pantalla. Trabaja sobre una copia.
- `AGENTS.md` y `docs/memoria/README.md` enlazan al relevo.

## Dónde está

En esas rutas. `tools/` y `docs/` no entran en el juego exportado.

## Cómo comprobarlo

`python3 tools/taller/taller.py preparar` y después `pruebas arcade_subida`. Probado desde cero en Linux: importa el proyecto en menos de un minuto y pasan las suites elegidas.

## Al integrar

Actualizar el relevo al cerrar cada tema. No poner en él claves, correos ni rutas personales.

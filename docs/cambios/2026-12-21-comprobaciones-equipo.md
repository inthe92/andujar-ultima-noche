# Avisos de coincidencias y pruebas de equipo

**Fecha** · 2026-12-21 · **Rama de origen** · `main`

## Qué cambia y por qué

El informe avisa cuando coinciden tareas o archivos entre ramas. El control previo al commit comprueba la presencia y las secciones de una nota nueva y ejecuta las pruebas de campaña si se prepara código del juego.

## Dónde está

`tools/equipo.py` requiere Python 3.9 o posterior y Git. Usa Godot para las pruebas. `AGENTS.md` establece los pasos para ambos equipos.

## Cómo comprobarlo

Se probó `inicio noche/relato.gd` desde la base de main y se detectó la coincidencia con escritorio. `comprobar` valida los archivos preparados. En escritorio se ejecutaron con éxito los dos recorridos de Historia y la prueba de cuerpos en macOS.

## Al integrar

Las pruebas se ejecutan localmente sobre la copia de trabajo. El informe no mezcla archivos. Revisar a mano que cada cambio tenga su nota. El aviso de conflicto sobre commits divergentes necesita Git con merge-tree --write-tree.

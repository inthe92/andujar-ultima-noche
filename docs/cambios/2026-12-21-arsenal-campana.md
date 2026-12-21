# Pistola y escopeta como únicas armas de Historia

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Tras el inicio desarmado se obtienen la pistola y luego la escopeta. Se retiran herramientas, recambios y cargas de la campaña. Se normalizan los guardados previos al cargar, sin sobrescribirlos.

## Dónde está

`noche/historia.gd`, `armas.gd`, `arena.gd`, `portada/archivo.gd`, `tools/prueba_medalla.gd` y `tools/prueba_historia.gd`.

## Cómo comprobarlo

Se simuló un guardado con vareador y repuestos. Al cargar se conservaron el objetivo, 72 de salud, 4 y 17 balas, 5 cartuchos cargados de 11 totales. No se pudieron seleccionar las antiguas armas.

## Al integrar

El motor común y los modos archivados retienen sus armas. Se conservan campos antiguos a cero para compatibilidad. Inés entrega 16 cartuchos en total.

# Pistola e iconos de armas con el mismo dibujo que el resto

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué
La pistola salía de un vídeo y no se parecía a las demás armas. Seba aporta una lámina nueva con doce poses y otra con los doce iconos del arsenal.

- **Pistola:** reposo, dos poses de retroceso y nueve de recarga, colocadas por la muñeca derecha para que no salte entre dibujos. El fogonazo sale con el arma aún en su sitio y la patada llega en el dibujo siguiente. Fogonazo y casquillo reutilizan el arte de la escopeta y del fusil.
- **Recarga:** el arma se aparta hacia la izquierda. Antes acababa detrás del panel de munición.
- **Iconos:** pistola, escopeta, motosierra, fusil, escopeta doble, ballesta, desbrozadora, lanzacohetes, lanzallamas, petardo y bomba en el marcador y en la rueda. Los petardos se cuentan con su dibujo.

No cambian daño, cadencia, cargador ni duración de la recarga.

## Dónde está
- `noche/arcade/recursos_propios/armas/pistola/` y su ficha en `armas_propias.json`. Se regeneran con `tools/importar_pistola_propia.py LÁMINA`, que sustituye a `importar_pistola_video.py`.
- `noche/arcade/recursos_propios/iconos_armas.png`, recorte de la lámina con los márgenes de `REGIONES` en `hud_metal.gd`.
- `noche/arcade/vista_brutal.gd`: `LADO_RECARGA`, `LIMITE_REPOSO` y `GESTO_PESO` de la pistola.

## Cómo comprobarlo
`prueba_arcade_pistola_video.gd`, `prueba_arcade_fpp_borde.gd`, `prueba_arcade_fpp_hd.gd`, `prueba_arcade_hud_armas.gd` y `prueba_arcade_recarga_gesto.gd`. Revisado además con capturas del motor a 1280×800, 1053×486 y 486×1053.

## Al integrar
Afecta a todas las ediciones de Arcade. Las láminas completas permanecen locales.

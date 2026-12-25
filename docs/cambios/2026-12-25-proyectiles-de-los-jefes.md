# Arte de los proyectiles de los jefes

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué

Las balas eran discos dibujados por código y desentonaban. Ahora son láminas aportadas por Seba: calaveras en llamas (se esquivan), ojos (te siguen), almas en hielo (se rompen a tiros) y ola de lava (se salta), de cuatro fotogramas cada una. El aviso es un aro de espinas que se enciende al cerrarse, y al chocar o romperse estallan con el color de la bala. No cambian velocidad, daño ni tamaño de choque.

## Dónde está

- `noche/arcade/recursos_propios/balas_jefes.png` · atlas de 512×768. Se rehace con `tools/preparar_balas.py`; las láminas originales quedan en local.
- `noche/arcade/infierno_balas.gd` y `.gdshader` · siguen siendo un solo lote.
- Web: sección «Aprende lo que te tiran».

## Cómo comprobarlo

1. Llega a un jefe y mira las cuatro clases.
2. `tools/prueba_arcade_infierno.gd`: 0 fallos en las tres partes. Capturas en OpenGL a 1280×720; web a 1366×768 y 390×844.

## Al integrar

No afecta a guardados.

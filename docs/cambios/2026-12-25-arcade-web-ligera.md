# Sacar de la web los recursos que solo usa Historia

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (9da88bd)

## Qué cambia y por qué

La web arranca siempre en Arcade, pero descargaba y mantenía en memoria recursos de Historia por compartir scripts: narración e intro, objetos del inventario, texturas de infectados, atlas antiguos y una farola 3D de 76.226 triángulos que `farolas_2d.gd` descarta al montar la calle. El exportador los retira ahora de su copia temporal. Los originales no se tocan y ni Historia ni las versiones nativas cambian.

| Medido en la exportación 4.7.2 | Antes | Después |
|---|---|---|
| Descarga comprimida | 200,1 MB | 118,0 MB |
| PCK en memoria | 206,4 MB | 124,0 MB |
| Texturas en GPU, en partida | 335 MB | 227 MB |

## Dónde está

`tools/arcade_web/aligerar.py` (nuevo) y su llamada en `copy_project` de `tools/arcade_web/exportar.py`. `FUERA` lista lo que se carga con `load()` y se elimina. `VACIAS` lista lo que un script común ata con `preload()`: la ruta debe existir y se deja una imagen transparente de 4×4. La farola conserva un triángulo con su mismo nodo y material.

## Cómo comprobarlo

1. Ejecuta `python3 tools/arcade_web/exportar.py --godot RUTA`. Debe terminar con `Pages listo` y mostrar `Copia web aligerada`.
2. En Linux, 68 de las 69 suites Arcade pasan sobre la copia aligerada, sin recursos ausentes. La otra, `arcade_rendimiento`, exige los 2,5 millones de triángulos de la farola original y solo tiene sentido con el proyecto completo, donde pasa.
3. Con las imágenes vacías pintadas de magenta se capturaron menú, ajustes, oleadas 1, 5, 10 y 16, ocho armas, muertes, la iglesia de la oleada 20, pausa, derrota y victoria. Ningún píxel magenta. La exportación arranca en Chromium. Sobre ella pasan las 19 pruebas de `prueba_carga.mjs` y `prueba_gyro.mjs`.
4. Pendiente: iPhone y Android reales. La memoria de GPU se midió contando las subidas de texturas en Chromium.

## Al integrar

Si Arcade empieza a usar un recurso de `FUERA` o `VACIAS`, quítalo de la lista. Un patrón que no encuentre archivos detiene la exportación. `aligerar(dst, color=(255,0,255,255))` pinta los vacíos de magenta para localizar usos.

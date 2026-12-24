# Patada, petardo y recurso de remate FPP con arte propio HD

**Fecha** · 2026-12-24
**Rama de origen** · `arcade/ultima-resaca` (b625934)

## Qué cambia y por qué

Se extraen 24 poses auténticas de las tres hojas de Sebastián: ocho de patada (la hoja nueva de fondo magenta, no la hoja con tablero), ocho de lanzamiento de granada y ocho del remate de armadura demoníaca. Se elimina el matte magenta mediante alfa descontaminado, se recorta el blanco de granada y se conserva la transparencia original y el resplandor de remate. Las imágenes se mantienen a dos muestras por punto lógico en lona 320×168, con un anclaje común de pierna/antebrazo bajo HUD. Las tres acciones disponen de encuadre propio horizontal y vertical; no se añade botón táctil.

Los ocho fotogramas de patada corresponden a su reloj de 0,3 s, los siete del lanzamiento a 0,48 s y los ocho del remate a 0,72 s. La octava pose auténtica de granada prepara otra unidad, así que se guarda en el manifiesto sin activarla durante un lanzamiento. Se utiliza únicamente el flag visual `arcade_remate_fx`, que tiene prioridad sobre patada; el equipo que integra la cámara de tercera persona decide cuándo ocultar la vista FPP. Si no está presente el flag o el arte no está disponible, se conserva la acción anterior o la vista del arma. No se toca daño, munición, control, tiempos de simulación, reglas, cámaras ni sonidos.

## Dónde está

- `noche/arcade/recursos_propios/armas/{accion_patada,accion_granada,accion_remate}/` (24 PNG), `armas_propias.json`: offsets y secuencias propias.
- `noche/arcade/vista_brutal.gd`: `accion_visual` elige la pose con los temporizadores existentes y `dibujar` la muestra de forma acotada al canvas/HUD. Reposo, recarga y otras armas conservan los perfiles existentes.
- `tools/importar_acciones_fpp.py`: extractor reproducible (Pillow, NumPy, SciPy): `python3 tools/importar_acciones_fpp.py --patada <magenta.jpeg> --granada <granada.jpeg> --remate <remate.png> --output noche/arcade/recursos_propios --manifest <sets-salida.json>`, añadir las tres claves del resultado a `armas_propias.json`. No se incorporan al repositorio las hojas fuente.
- `tools/prueba_arcade_acciones_fpp.gd`: prueba de las tres acciones en escena real.

## Cómo comprobarlo

Godot 4.7.2 macOS Apple M3. Importación de recursos, prueba headless y prueba real Metal Forward+ en 1280×720 y 486×864, 0 fallos. Q y G probadas desde entrada real hasta lógica existente; granada consume una unidad, patada normal activa su arte, prioridad del temporizador remate comprobada por flag visual inyectado. Capturas revisadas de las tres acciones en ambas orientaciones; se aprecia cada pose limpia sin fondo magenta/blanco, con extremidades ancladas detrás del HUD. 24 texturas, 6.12 MB RGBA descomprimidas, carga perezosa como las armas. No se han probado dispositivo iPhone o Steam Deck físicos ni la nueva cámara externa del remate en este cambio aislado.

## Al integrar

Sólo Arcade. Coordinar con el cambio independiente de simulación/cámara que añade `arcade_remate_fx`. No se modifica la Historia, arma normal, menú, icono, audio, HUD, controles ni botón táctil.

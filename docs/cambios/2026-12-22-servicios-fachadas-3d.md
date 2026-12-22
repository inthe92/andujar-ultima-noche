# Acometidas, aire acondicionado y antenas en fachadas

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se incorporan aparatos de aire acondicionado exteriores compactos de 72 × 48 × 30 cm, con carcasa, hueco, ventilador de cuatro aspas, rejilla de metal, ventilaciones, soportes y mangueras que se introducen en el muro. Las cajas de acometida bajas tienen tapa, junta, cerradura, marca de aviso y cableado guiado al extremo ciego de la fachada. Se añaden antenas Yagi de baja densidad, ancladas detrás de la cornisa.

La selección de paños es estable según sus coordenadas y varía el color y número de accesorios; evita ventanas, toldos, soportales, rótulos bajos y edificios singulares. El shader comparte iluminación nocturna y ruido del escenario para metal, plástico mate y desgaste, sin sprites ni luces nuevas.

## Dónde está

- `noche/detalles_servicios.gd`: geometría y distribución por fachada; inicializar con `preparar(ciudad,nivel)` y llamar `fachada(a,b,h,skin,title)`. Usa `Ciudad.quad` y material propio `servicio_fachada`.
- `noche/detalles_servicios.gdshader`: acabado envejecido.
- No se cambia `centro.tscn`: los accesorios siguen sus marcadores y pertenecen a los lotes espaciales de Ciudad, sin colisiones nuevas.

## Cómo comprobarlo

Prueba headless en Godot 4.7.2/Mac usando los marcadores actuales de `centro.tscn` y un colector temporal de quads en memoria: 37 aparatos de aire, 40 cajas, 40 trazados de cableado y 34 antenas. 11.253 quads (22.506 triángulos), sin coordenadas no finitas. Sin errores de sintaxis; avisos de certificados y recursos de la escena no añadida al árbol al salir. La integración gráfica y capturas se comprueban en el pase conjunto de arquitectura.

## Al integrar

El módulo es independiente, no modifica guardados ni controles. El resto de fachadas y su navegación conservan su comportamiento. Rendimiento real en Steam Deck pendiente. Sin commit ni publicación.

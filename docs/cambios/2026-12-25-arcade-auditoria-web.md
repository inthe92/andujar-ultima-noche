# Arranque web más transparente y recursos no usados

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (7e33722)

## Qué cambia y por qué

La publicación actual descarga 205,0 MB comprimidos y descomprime 250,8 MB de PCK y Wasm. Se recomienda Wi-Fi y se ofrece el modo móvil 720p antes de sufrir pérdida de contexto. Se corrige el texto alternativo del logo. Se excluyen del PCK web cuatro texturas antiguas no referenciadas por ruta ni UID (ofrenda, serpiente, pistola, móvil); los originales se conservan en Git. No se cambian resoluciones predeterminadas ni arte usado. La reducción final exacta depende de la exportación 4.7.2.

## Dónde está

`tools/arcade_web/index.html` y `tools/arcade_web/web.cfg`.

## Cómo comprobarlo

Red pública: portada, manifiesto, JS y créditos devuelven 200. Las 13 pruebas de carga con datos sintéticos y 6 de giro del JS publicado pasan. Verificar nueva exportación y red, integridad de PCK, arranque real, orientación y Safari en dispositivo. El entorno de auditoría no ofrece Chromium funcional ni el exportador 4.7.2; no se afirman FPS ni descarga final nueva.

Revalidado en macOS con Godot 4.7.2: 19 suites dirigidas (ritmo, congelación, checkpoint, menú, cadencia, FPP, pistola, ballesta, demonios, muertes, jefes, cofrade, HUD, entradas de remate, táctil y vertical), todas sin fallos. Exportación pública pendiente de CI.

## Al integrar

El APK sigue siendo beta 7; actualizarlo con el mismo firmante y versión superior cuando esté validada la web. No tocar el cooperativo/Historia. Eliminar grandes recursos de Historia del PCK es una optimización adicional que requiere revisar dependencias y verificar toda la carga; no excluirlos sin pruebas.

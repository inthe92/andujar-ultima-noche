# Interior mapping de escaparates
Estado: En revisión
Responsable: Asistente de Sebastián
Rama: codex/mountains-escritorio (local)
Archivos: noche/interiores.gdshaderinc, noche/fachada.gdshader, noche/ambiente/dispersion.gd, noche/ambiente/luces_cercanas.gd, andujar/materiales/centro_cristales.png, tools/mascaras_cristales.py, tools/prueba_interiores.gd

Habitaciones y mobiliario virtual con paralaje detrás del cristal de cafeterías y comercios. Conserva cristales y reflejos, sin interiores transitables. Prueba real de cámara y 0 fallos; falta validar rendimiento en Deck. [Nota](../../cambios/2026-12-22-interior-mapping-escaparates.md).

## Mobiliario ampliado
Hasta 4 mesas redondas y 8 sillas por cafetería virtual, con tazas y descarte temprano por grupos; dos mesas en locales estrechos. Render y medición corta Mac verificados. [Nota](../../cambios/2026-12-22-interior-cafeteria-amueblado.md).

## Extensión al catálogo urbano
132 huecos de los cinco atlas del Centro (1.223 apariciones de paños clasificadas, incluidas contraventanas opacas). Viviendas, comercios, oficinas, cafés, arcos y vidrieras con profundidad apropiada; sin geometría adicional. Pruebas Godot headless y Metal 0 fallos; pendiente Deck. [Nota](../../cambios/2026-12-22-profundidad-ventanas-centro.md).

## Corrección de perspectiva cercana

Reproducida y corregida la deformación de las tiendas y cafeterías a 38 cm: reconstrucción métrica en texeles y retroceso suave de la cámara virtual. Capturas comparativas en Metal a tres distancias y dos ángulos. [Nota](../../cambios/2026-12-23-perspectiva-cristales-cercanos.md).

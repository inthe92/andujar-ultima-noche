# Terraza Misa de Sie7e: dieciséis mesas en dos filas
**Fecha** · 2026-12-22
**Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se amplía el grupo editable de la plaza de España a dos filas de ocho mesas cuadradas, con tableros girados 45 grados respecto a la fachada. Cada mesa lleva cuatro sillas orientadas al centro. Se sitúan cuatro sombrillas cuadradas de 4,65 m centradas en sendos grupos de cuatro mesas. Se reutilizan los IDs de las piezas anteriores, tres bebidas, dos macetas y la caja. Se deja un paso longitudinal libre junto al soportal; los demás elementos del escenario se conservan.

## Dónde está

Archivos: `noche/centro.tscn`, `noche/atrezzo/Terraza/misa_mobiliario.gd`, `tools/prueba_misa_de_siete.gd`.

## Cómo comprobarlo

Prueba headless y Metal/Forward+ Godot 4.7.2: 16 mesas, 64 sillas, 4 sombrillas, dos filas de ocho, orientación y cuatro sillas por mesa, un grupo de cuatro mesas por sombrilla, colisión y paso comprobados; cero fallos. Soportales: ruta 29 puntos, 0 fallos; puestos de Historia: Inés intacta, ruta 39 puntos, 0 fallos. Captura adicional con las sombrillas temporalmente ocultas exclusivamente para verificar visualmente la distribución. No se modifica la campaña ni otras terrazas. Rendimiento Steam Deck pendiente. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

# Mesas y sillas de Misa de Sie7e según las fotografías
**Fecha** · 2026-12-22
**Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué
Se sustituyen las mesas redondas y las sillas de barrotes de la primera versión por mesas cuadradas de 79 cm con cantos biselados y cuatro patas tubulares curvas, y sillas negras de asiento y respaldo moldeados, hueco lumbar, reposabrazos curvos y patas ligeramente inclinadas. Se conserva el estilo low-poly, una superficie por modelo y la iluminación nocturna. Se extrae de la referencia fotográfica únicamente la impresión blanca de la marca para dos esquinas del tablero. Los vasos y la botella existentes se elevan 7,6 cm hasta el tablero.

## Dónde está
`noche/atrezzo/Terraza/misa_mobiliario.gd`, `misa_mobiliario.gdshader`, nuevo `LogoMesaMisa.png` y su importación. Se mantienen los recursos editables `MesaMisa3D.tscn`, `SillaMisa3D.tscn` y `SombrillaMisa3D.tscn`. En `noche/centro.tscn` solo se ajustan las tres bebidas del grupo TerrazaMisaDeSiete, conservando IDs y ubicaciones horizontales.

## Cómo comprobarlo
`tools/prueba_misa_de_siete.gd -- --centro --visita`, Godot 4.7.2. Comprueba cuatro mesas, ocho sillas, geometría, colisión y paso libre. Prueba gráfica en el motor y vista de cerca. Las demás terrazas no cambian.

Resultados reales: headless y Metal/Forward+ sin fallos; 4 mesas y 8 sillas. Prueba de circulación 15 pilares, 14 vanos, 46 nodos de nav y ruta 29 puntos, 0 fallos. Cambios locales, sin publicar; rendimiento Steam Deck pendiente.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

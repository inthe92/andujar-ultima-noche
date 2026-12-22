# Soportales de Capitán Cortés
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

A partir de la fotografía de Sebastián se sustituye la planta baja plana del tramo largo marcado CAPITÁN CORTÉS por una galería cubierta transitable: 55,88 m, 2,20 m de profundidad y 3,45 m de altura, 15 pilares cuadrados con basa y capitel, 14 vanos, modillones, cornisa corrida, techo, pavimento, muro retranqueado con zócalo, puertas de madera, persianas y rejas. El tramo lateral corto se conserva. Se mantiene la alineación original de las plantas altas y los marcadores del mapa; no se copia la foto como textura.

Los cinco apliques de la galería reutilizan el modelo y los dos focos próximos existentes, sin incrementar el número máximo de focos. Los pilares se integran en el índice de colisión, la pared alta solo bloquea por encima del dintel, los testeros y el muro de fondo cierran el pasaje. Se añade una línea de navegación bajo la cubierta, conectada con la red exterior.

## Dónde está

Archivos: noche/centro.gd, noche/arquitectura.gd, noche/soportales.gd, noche/soportales.gdshader, noche/ambiente/dispersion.gd, noche/ambiente/luces_cercanas.gd, tools/prueba_soportales.gd. No se toca centro.tscn; la geometría se genera a partir del marcador del perímetro y se ve en vista previa actualizada y en partida.

## Cómo comprobarlo

Pruebas: Godot 4.7.2 headless y gráfico Metal Forward+. 15 pilares, 14 huecos accesibles, 5 apliques, 46 nodos de navegación bajo el soportal; ruta de extremo a extremo 29 puntos, 0 fallos. Colisión de pilares/muro, línea de visión debajo del dintel y bloqueo por encima comprobados. Prueba de puestos de Historia 0 fallos, Inés en (-6,0,-88), ruta habitual 39 puntos. Prueba de 18 vehículos de Historia 0 fallos. Capturas reales de frente y bajo la cubierta. Pendiente comprobar Steam Deck. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

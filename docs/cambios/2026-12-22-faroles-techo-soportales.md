# Faroles suspendidos de los soportales
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Se sustituyen los cinco apliques de pared de Capitán Cortés por luminarias suspendidas en el centro del techo. CabezaFarolTecho.res es una malla extraída físicamente de FarolaOllerias.glb por tools/recortar_farol_techo.gd (corte Y=0,535, UV y normales conservadas). Conserva 13.838 triángulos de 76.226 del poste original, no solo un fuste oculto por shader. Se reutilizan las texturas y el shader HDR al cargar y se añade un vástago corto con rosetón en el techo.

Se mantienen los cinco orígenes luminosos, ahora centrados en la galería. Halo, reflejos, iluminación local y reutilización de los dos focos próximos se actualizan para el nuevo grupo farol_soportal; no se incrementa el número de luces dinámicas. No se toca el rótulo original ni las lámparas decorativas pequeñas que reproduce su fotografía.

## Dónde está

Archivos: noche/objetos/ollerias/{CabezaFarolTecho.res,FarolTecho.tscn,farol_techo.gd}, noche/centro.gd, noche/soportales.gd, noche/arquitectura.gd, noche/ambiente/{dispersion,luces_cercanas}.gd, tools/recortar_farol_techo.gd y tools/prueba_soportales.gd.

## Cómo comprobarlo

Pruebas: Godot 4.7.2, headless y tres renders Metal Forward+, 5 faroles de techo con malla recortada, rosetón, luz registrada y altura libre mayor de 2,60 m. 15 pilares, 14 vanos, navegación de extremo a extremo 29 puntos, 0 fallos. Capturas reales de detalle y galería. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

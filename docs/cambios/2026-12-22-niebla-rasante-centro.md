# Bruma rasante en movimiento para el Centro

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se añade una capa baja de niebla en bancos irregulares que transitan por los adoquines, las calles y los jardines. La niebla de profundidad existente permanece con los mismos valores. La nueva capa ocupa hasta aproximadamente 1,17 m, se recorta por la geometría que existe en el depth buffer y se integra únicamente entre el suelo y ese límite. La bruma cercana a los faros, farolas y hogueras recibe color de la textura de iluminación que el juego ya generaba. El movimiento de la textura no sigue a la cámara; se resuelve en coordenadas mundiales.

El efecto es una integración aproximada de volumen en una superficie fullscreen, no decenas de partículas ni una niebla volumétrica nativa adicional. Usa 4, 6 u 8 muestras según perfil de sombras. La opacidad se limita para mantener visible el siguiente tramo de calle. No cambia la niebla general ni añade luces.

## Dónde está

- `noche/ambiente/niebla_rasante.gdshader`: reconstruye el punto visible desde profundidad, integra el volumen bajo y mezcla color frío y cálido.
- `noche/ambiente/niebla_rasante.gd`: una única malla sin sombras, con muestras acotadas según calidad.
- `noche/ambiente/niebla_ruido.png`: textura procedural repetible de 128×128, dos canales de ruido.
- `noche/ambiente/dispersion.gd`: ajustes en el Inspector de Atmosfera → Niebla rasante: activar/desactivar, densidad 0,36, altura 1,17 y velocidad 0,34.
- `tools/prueba_niebla_rasante.gd`: prueba de parámetros, muestras, activación y comparación gráfica en cinco zonas.

## Cómo comprobarlo

Ejecutar Centro en visita libre o Historia y caminar por Valenciana, Jardines o Ollerías. Mantener la cámara quieta para comprobar que la bruma se desplaza independientemente del jugador. Deberían seguir visibles los edificios y los objetos por encima de la capa. Cambiar los ajustes de Atmosfera si se quiere una bruma más ligera.

Prueba en Godot 4.7.2, Forward+ Metal, Mac M3: 0 fallos headless y 0 fallos gráficos, comparativas de antes y después revisadas. Medición corta a 960×540, VSync desactivado, calidad media, dos posiciones fijas, 200 fotogramas por estado: mediana 8,122 ms desactivada frente a 8,109 ms activada; p95 9,335 frente a 9,364 ms. Diferencia dentro del ruido de la prueba; no equivale a rendimiento verificado en Steam Deck ni en combate.

## Al integrar

Sin cambiar escenas, posiciones, colisiones, enemigos, pistas de sonido ni guardados. Se conserva centro.tscn byte por byte y la niebla de profundidad previa. La comprobación de sincronización remota no estaba disponible por red; mantener esta edición local hasta la siguiente subida autorizada.

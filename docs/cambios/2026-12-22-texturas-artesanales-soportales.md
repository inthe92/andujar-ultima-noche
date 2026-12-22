# Texturas específicas de cal y piedra para Capitán Cortés
**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué
El aspecto anterior, excesivamente granulado, se sustituye por dos texturas 512² continuas y pintadas mediante un generador determinista: cal envejecida con zonas intactas, islas de desconchado de bordes definidos, fisuras finas y manchas discretas, y caliza con sedimentación y poros. Se diferencian paredes/pilares, molduras de piedra y zócalo de sillares con juntas, y se suaviza el techo. Proyección métrica con ligera variación para evitar patrones repetitivos; iluminación nocturna ajustada al cálculo de fachadas del Centro. Se conservan las geometrías, rótulos, luminarias y colisiones existentes.

## Dónde está
`andujar/materiales/soportal_estuco.png` y `soportal_caliza.png` (mipmaps, repetición); regeneración: `python3 tools/genera_estuco_soportal.py`. Materiales: `noche/soportales.gd` y `noche/soportales.gdshader`. No requiere dependencias adicionales.

## Cómo comprobarlo
Visita los soportales en la plaza de España. Prueba real Godot 4.7.2 Metal/Forward+ con `tools/prueba_soportales.gd -- --centro --visita`: 15 pilares, 14 vanos, 5 faroles, 46 nodos de navegación y ruta de 29 puntos; cero fallos. Capturas del interior y fachada revisadas en el motor.

## Al integrar
Sin cambios de mapa, partidas o controles. No se ha medido el rendimiento en Steam Deck. Cambios locales al redactar esta nota.

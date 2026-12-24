# Efectos de derrota propios de Arcade

## Qué cambia y por qué
Diez elementos de la hoja de monstruos fantástica original de Sebastián pasan a un atlas 768×576: armadura, cuerno, cadena, ala, garra, pezuña, báculo, humo, chispa y rocas incandescentes. No se añade sangre, quedan fuera los dos recortes no necesarios. Los efectos de derrota son breves, y mantienen las animaciones de ceniza propias.

## Dónde está
`noche/impactos.gd`, atlas y herramienta de importación propia. Sin cambios en daño, munición, IA o Historia.

## Cómo comprobarlo
Prueba dedicado, rendimiento, muertes y táctil con Godot 4.7.2 y mapa real: 118 comprobaciones, 0 fallos. 200 bajas conservan límites de 48 partículas en nativo y 24 en móvil, 0 restos nuevos; las cenizas mantienen su límite y caducidad.

## Al integrar
Elimina material provisional del efecto Arcade sin tocar los recursos de Historia. Aproximadamente 1,69 MiB de textura RGBA adicional; medición GPU y prueba física de iPhone pendientes.

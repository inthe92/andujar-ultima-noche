# Integración de los tres bloques de detalle urbano
**Fecha** · 2026-12-22 · **Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se integran en la arquitectura del Centro los tres módulos desarrollados: relieve de fachadas, equipamiento de servicio y detalles de calzada. Los aires acondicionados, cajas, cables y antenas se reparten por paños ciegos; las tapas, rejillas, bordillos deteriorados y señalización horizontal se colocan en el pavimento según la cota existente. Sin cambios en colisiones ni marcado de la campaña. `noche/arquitectura.gd` invoca los módulos y `noche/centro.gd` mantiene recuentos y posiciones para pruebas visuales.

## Dónde está

Recuento integrado: 510 balcones, 644 marcos, 5 miradores, 336 jardineras; 37 aparatos de aire acondicionado, 40 cajas, 40 conducciones y 34 antenas; 20 alcantarillas, 12 rejillas, 6 bordillos deteriorados, 3 pasos peatonales y 5 marcas laterales. 95 lotes adicionales por material/sector, 250.430 triángulos agrupados. Godot 4.7.2 headless y gráfico Metal/Forward+: cero fallos. Soportales: ruta 29 puntos; Misa de Sie7e: 16 mesas, 64 sillas y 4 sombrillas; Historia: Inés intacta, ruta 39 puntos. No se ha medido rendimiento en Steam Deck. Local al redactar esta nota.

## Cómo comprobarlo

Consultar la comprobación específica y sus resultados descritos en el apartado anterior.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

# Congelar todos los remates y retirar el escudo provisional

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca` (7e33722)

## Qué cambia y por qué

La congelación dependía de que hubiera cámara externa. En web, móvil y jefes había FX pero seguían avanzando los enemigos, proyectiles y reloj. Ahora la ejecución individual congela independientemente de su encuadre y su reloj visual termina incluso en FPP. La pausa y la omisión limpian ambos tipos. En FPP sustituimos provisionalmente la rotura del escudo por la patada original junto a la muerte real de la criatura: queda pendiente el recurso propio de machete antes de cerrar el acabado visual.

## Dónde está

`noche/arena.gd`, `noche/arcade/remate_tercera.gd`, `noche/arcade/vista_brutal.gd`, pruebas `prueba_arcade_congelacion_remate`, `prueba_remate_input_real`, `prueba_remate_tercera` y `prueba_arcade_acciones_fpp`, registrados en `tools/equipo.py`. Las dos pruebas antiguas de jefe aún esperaban que Q/B no ejecutara a un jefe en su estado final; se corrigen según la regla solicitada.

## Cómo comprobarlo

Desde copia de `7e33722` con Godot 4.8 headless: antes, doce pasos de física de 1/60s durante el remate FPP avanzaban 12 ticks y 0,2s; tras el cambio, remate normal escritorio, normal táctil y jefe escritorio congelan 0 ticks y 0s y reanudan tras la secuencia (6 comprobaciones). Pruebas de entrada real, tercera persona y FPP: 0 fallos. Falta ver la versión exportada con 4.7.2 y el arte final de machete.

Revalidado en macOS con Godot 4.7.2: 19 suites dirigidas (ritmo, congelación, checkpoint, menú, cadencia, FPP, pistola, ballesta, demonios, muertes, jefes, cofrade, HUD, entradas de remate, táctil y vertical), todas sin fallos. Exportación pública pendiente de CI.

## Al integrar

Sólo Arcade individual. No se toca la simulación de otros modos ni cooperativo. No publicar como remate de machete terminado: el recurso sigue pendiente. No incluir cambios de importación generados por Godot 4.8 ni recursos privados.

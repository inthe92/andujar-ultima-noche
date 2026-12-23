# Parásitos de cadáveres en Historia

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Seis marcadores de PrimerTestimonio (Romero01, 04, 07, 09, CofradeOfrenda10 y Sanitario_AmbulanciaSiniestradaPlaza01) tienen activada la propiedad editable `liberar_parasitos`. Al terminar la animación de muerte, cada uno genera una sola vez seis gusanos de nueve puntos articulados. No salen de los infectados normales, ni del agente del prólogo, las palomas o el tamborilero. Cada cabeza busca al jugador, las cadenas siguen el pavimento y sortean obstáculos usando la navegación y colisión reales; una rejilla local separa los cuerpos. Los gusanos pueden infligir 7 puntos de daño por grupo al llegar al jugador, con las protecciones existentes, y se retiran tras el contacto; se puede huir. Cada grupo dura un máximo de 18 s, se descarta al alejarse 25 m del origen y se limita a tres grupos simultáneos (162 partículas). Solo Historia. No se toca la serpiente ni el laboratorio anterior.

## Dónde está

- noche/punto_enemigo.gd y noche/centro.tscn: propiedad editable y seis marcadores.
- noche/infectados/enjambre/parasitos.gd: simulación de 30 Hz, persecución y separación.
- noche/infectados/enjambre/piel_historia.gd y piel_historia.gdshader: cubierta tubular 3D con un lote por grupo.
- noche/partida.gd, historia.gd, relato.gd: muerte, estado, presentación y limpieza al reintentar/subir.
- noche/portada/archivo.gd: sexto campo opcional en guardado por infectado marcado; acepta guardados de cuatro o cinco campos anteriores. Los grupos activos son amenazas transitorias, no se reconstituyen al cargar.
- tools/prueba_parasitos.gd: muerte normal y señalada, persecución, contacto, retirada y no duplicación.

## Cómo comprobarlo

Godot 4.7.2 macOS: abrir Historia, avanzar hasta el primer testimonio y matar un enemigo marcado. Prueba focal en mapa real: 0 fallos, seis gusanos, una malla, distancia al jugador reducida de 3,63 a 2,05 m durante la persecución, cero partículas dentro de obstáculos; daño y final verificados. Simulación aislada de un grupo sobre el mapa 0,71 ms/tick en Mac M3. Regresión de impactos 0 fallos, guardado de cadáver 0 fallos. Captura visual en Godot Forward+ Metal. Pendiente valoración manual, ajustar dificultad y prueba física Steam Deck.

## Al integrar

Conservar las posiciones y nombres de marcadores y propiedad de editor; no modificar guardados anteriores ni otras ramas. No publicado/exportado.

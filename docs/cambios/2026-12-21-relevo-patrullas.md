# Relevo de los romeros infectados

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Cuatro agentes rápidos, cuatro sanitarios y cuatro cofrades sustituyen a los doce romeros de Historia. Los agentes rápidos conservan 200 puntos de vida y el límite de daño por impacto. El primer policía muerde por 12 puntos. Los demás sustitutos usan sus ataques y estadísticas habituales. Inés y el tamborilero permanecen. También cambian las siluetas.

## Dónde está

En noche, revisar historia.gd, partida.gd, apariciones.gd, portada/archivo.gd e infectados/{agente_3d,mordisco}.gd. Ficha en docs/memoria/tareas/relevo-patrullas.md.

## Cómo comprobarlo

Pasaron las pruebas de romeros, mordisco, reparto y tamborilero con --centro --solo --historia. Se verificaron 12 sustituciones, cinco tiros de pistola a la cabeza, posiciones, carga de puestos y ataques. La prueba de Historia distingue las guardias fijas de los puestos sustituidos.

## Al integrar

El guardado conserva el número anterior de puesto y el indicador de tamborilero. Al cargar se preservan posición y vida restante. Conservar los GLB del estudio. No cambia el mapa.

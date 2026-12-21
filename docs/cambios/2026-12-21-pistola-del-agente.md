# Rastro hasta el policía y primera pistola

**Fecha** · 2026-12-21 · **Origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

El jugador sale desarmado. El rastro lleva al cadáver de un agente distinto de Ruiz. E o A recoge una pistola con siete balas y sin reserva. Solo entonces aparece la primera amenaza más adelante. Al hablar con Inés se entrega el resto del equipo original para conservar el equilibrio de la campaña.

## Dónde está

- [Hallazgo.tscn](../../noche/suministros/Hallazgo.tscn) separa las manchas, el cuerpo y el arma en nodos editables. `noche/relato.gd` la instancia solo en Historia. `tools/suministros.gd` genera `Pistola.res` y `recogida.gd` la presenta.
- `noche/historia.gd`, `partida.gd`, `arena.gd`, `diario.gd`, `inventario.gd` y `desarrollador.gd` coordinan la recogida, controles y progreso. `noche/portada/archivo.gd` incluye el equipo en la detección de autoguardado.

## Cómo comprobarlo

Se ejecutaron las dos rutas de `tools/prueba_historia.gd` en Mac M3 sin fallos y se inspeccionaron el suelo, el agente y el arma en Forward+. Se guardó y restauró a ambos lados de la recogida. Antes había cero armas y enemigos, después una pistola, siete balas, cero de reserva y un enemigo. Falta prueba física en Windows y Steam Deck.

## Al integrar

El estado se deriva de `p.owned` sin cambiar la numeración de misiones ni la máscara de suministros de Alberto. Las partidas anteriores en la primera calle se desarman. Las que ya pasaron a la siguiente misión conservan el equipo. Si se mueve el arma, comprobar la ruta y el límite de avance por Ollerías.

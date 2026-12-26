# Builds: huecos, familias, mejoras que se van abriendo y dureza por oleada

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `mejoras-1`, desde `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián pidió combos rotos a lo Vampire Survivors, CloverPit y Balatro: mejoras que se alimenten entre sí, que se abran poco a poco, partidas de 30 a 50 minutos y un juego que «parezca difícil hasta que entiendes la mecánica». Lo de antes endurecía la horda según lo que llevaras, así que mejorar no se notaba.

**Mejoras**

- Treinta cartas. Las de arma suben cinco niveles y las de apoyo, tres.
- Cuatro huecos de arma, cuatro de apoyo y un pacto. Completar un mapa da el quinto de arma; completar dos, el quinto de apoyo. Una evolución funde sus dos mitades en un hueco.
- Siete familias y un comodín. Juntar dos de una familia da un premio y juntar cuatro, otro. La carta lo dice cuando toca.
- Se empieza con doce. Las demás se abren llegando lejos en cada mapa, venciendo leyendas o en la Taberna. Quien ya jugaba conserva las que tenía.
- El fuego, las ánimas y las explosiones también ganan con lo que sube tu daño.

**Dureza**

- Sale de la tabla de `actos.gd`: oleada y mapa. Nunca de lo que lleves.
- La oleada 1 trae 14 demonios y la 20, 140. Si limpias antes de tiempo, la calle se vuelve a llenar.
- Los jefes también pegan más según avanza la noche.

**Créditos y Taberna**

- Uno por demonio, 5 por jefe, 10 por jefe grande y 2 por oleada. Los precios bajan igual.
- Los guardados de antes se convierten solos al abrirlos: se puede comprar lo mismo.
- La Bomba Infernal sale una vez por partida y se lleva una oleada sin comprarla; comprada, dos, tres o cuatro.

## Dónde está

- `noche/arcade/actos.gd`: demonios, tiempos, vida y golpe por oleada y mapa.
- `noche/arcade/bendiciones.gd`: cartas, familias, huecos y sorteo. `balas_rotas.gd`: sus efectos.
- `noche/arcade/desbloqueos.gd`: qué mejoras has abierto (`user://arcade-mejoras.json`).
- `noche/arcade/taberna.gd` y `checkpoint.gd`: precios y conversión de guardados.
- `tools/simular_arcade.gd`: jugador automático para medir. No es una prueba.

## Cómo comprobarlo

1. `tools/prueba_arcade_builds.gd` cubre huecos, familias, desbloqueos y conversión.
2. Una partida automática: `MAPA=plaza PLAN=familia MANOS=0.6 SEMILLAS=1,2,3 godot --headless --path . --script res://tools/simular_arcade.gd -- --centro --arcade --solo`. `PLAN` admite `azar`, `familia` y seis builds; `TABERNA=0 TODAS=0` es alguien que empieza.
3. Medido en la Plaza con 48 partidas automáticas (manos 0,6 y media taberna): al azar se cae hacia la 11 o 12, por familias hacia la 18 y con una build a propósito se gana 16 de 36. Las ganadas duran de 18 a 30 minutos; una persona tarda más.
4. El Santuario, con seis partidas: gana cinco. Son pocas para fiarse, pero puede quedarse corto.
5. **El Puente está sin medir.** El jugador automático no sabe moverse entre dos alturas con lava: se quema o se atasca. Lleva la misma tabla que la Plaza con un 15 % más.
6. La Subida tampoco se ha medido. Falta probar todo en aparatos reales y con personas.

## Al integrar

- El cooperativo sube de versión: no se mezcla con la anterior.
- `arcade-taberna.json` pasa a la versión 2 y no vuelve atrás.

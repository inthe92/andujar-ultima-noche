# Mecánicas avanzadas de Brutal Doom, adaptadas a Andújar
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El usuario solicita adaptar Brutal Doom a nuestro mapa conservando los enemigos propios. Las acciones se desarrollan en el motor nativo Godot siguiendo las funciones que anuncia KEYCONF del PK3 aportado, sin ejecutar ni copiar scripts del mod. Se conservan 20 oleadas, créditos, experiencia directa, diez armas progresivas, ocho monstruos Brutal Doom y los romeros lanzadores de flores y medallas.

- Patada Q / B y remate de un enemigo debilitado, que cura y premia; golpe, reacción, enfriamiento y animación real de bota.
- Petardo G / cruceta arriba, proyectil arcade, recompensas limitadas, munición recogible y animación original.
- Esquivas Z/C / cruceta izquierda-derecha, inclinación de cámara y enfriamiento; sprint Shift / L3, agacharse Ctrl / Select, apuntar con botón derecho / LT.
- X / R3 permite doble pistola, doble fusil o doble plasma desde nivel 4: sprites originales, doble consumo y recompensa de daño; recarga R / X, cambio rápido a pistola T, descargar U y soltar reserva O conservando cantidades (solo teclado). No se regala munición.
- Linterna F / cruceta abajo, foco único activable sin sombras. V o E/Y fuera del acceso permite agarrar un infectado humanoide debilitado y soltarlo; el escudo absorbe daño, se rompe al agotarse y se resuelve si es el último enemigo. Indicador y sprite de escudo.
- H/J/K provocaciones con gesto y textos humorísticos; los infectados cercanos se activan. Golpes críticos dan bonus de puntuación. El fuego cruzado entre familias provoca rivalidad.
- Ocho barriles destructibles colocados en puntos navegables, detonaciones de juego y propagación acotada. Potenciadores recogibles: Berserk, megasalud, invulnerabilidad y caos.
- Máximo cuatro petardos, ocho premios y ocho barriles representados en tres MultiMesh. La lámpara está apagada por defecto, sin atlas de sombras. Se conservan los presupuestos anteriores de infectados, cadáveres y efectos.

## Dónde está
`noche/arcade/brutal_acciones.gd`, `director.gd`, `resaca.gd`, `botin_municion.gd`, `vista_brutal.gd`, `hud.gd`; `noche/partida.gd`, `arena.gd`, `armas.gd`, `noche.gd`; importador local de sprites y `tools/prueba_arcade_acciones.gd`.

## Cómo comprobarlo
Abrir Jugar.command. Probar las acciones y la progresión con teclado o mando. Prueba real de Godot 4.7.2: entrada Q, golpe de remate, cámara al agacharse/apuntar, esquiva, dual y consumo de reserva, linterna, petardo y bajas, escudo y su rotura, destrucción de barriles, potenciador, rivalidad por proyectiles y descarga/recogida exacta de reserva. 0 fallos.

## Al integrar
Solo Arcade. El objetivo es trasladar el núcleo de combate y acciones del mod, no ejecutar una réplica íntegra del motor GZDoom. Vehículos pilotables, marines aliados, todos los modos y armas alternativos específicos, interacciones de niveles originales y variantes completas de ejecuciones/desmembramientos no se han portado. No se distribuye el arte del mod, que permanece local e ignorado. Faltan partida humana completa y medición física Steam Deck.

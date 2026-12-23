# Arcade directo: metal, voces espaciales y aviso

**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El arranque normal muestra un aviso único de ficción y humor negro con disculpa irónica, y una pulsación de Intro, clic o A inicia la partida directamente. No hay secuencia cinematográfica ni diálogos de Historia. Se añaden tres bucles metal de David KBD (CC BY 4.0, archivos descargados gratuitamente de la página del autor, crédito en pantalla y en el repositorio). La música entra al jugar, baja respecto a los disparos, alterna cada dos oleadas y se funde sin cortar la partida; pausa y reanuda con el juego. Siete emisores de voz espaciales reutilizables se asignan a zombis vivos, ataques o muertes próximos, con variación de tono, volumen y oclusión. Se reutilizan las muestras CC0 del juego, sin añadir audio de terceros sin licencia.

## Dónde está
- `noche/arcade/banda_sonora.gd`, `noche/arcade/musica/{metal_01,metal_02,metal_03}.ogg`, `CREDITOS.md` del directorio.
- `noche/arcade/voces_zombis.gd`, `noche/arcade/hud.gd`, `noche/arena.gd`.
- `tools/prueba_arcade_audio.gd`, `docs/creditos.md`.

## Cómo comprobarlo
Abrir Jugar.command de Andujar-Arcade. El aviso se confirma directamente; durante la partida suenan guitarra y gruñidos situados en los enemigos. El metal no suena en el aviso y se pausa en Pausa. Prueba real de escena (Godot 4.7.2): 0 fallos; voces siguen al enemigo, ataque/muerte una sola vez, pista inicial, pausa/reanudación, cambio tras dos oleadas y fin sin duplicado. Se comprobó la pantalla de aviso en Metal. Pendiente valoración subjetiva del volumen en juego manual.

## Al integrar
Rama Arcade únicamente. Conservar atribución CC BY 4.0 de David KBD y los créditos CC0 de voces. No incorporar los recursos de Brutal Doom al repositorio ni mezclar el sueño narrativo con Arcade.

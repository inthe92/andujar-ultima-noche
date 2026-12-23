# Enemigos de Brutal Doom en las oleadas
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El usuario solicita añadir monstruos de Brutal Doom. Se conservan los romeros, los portadores de flores y medallas y los Reyes de la Romería de olas 5 y 10. Se integran ocho especies de los sprites reales del PK3 local facilitado por el usuario: zombieman (ola 1), imp (2), pinky (3), escopetero (4), cacodemon (5), revenant (7), barón del infierno (9), Cyberdemon como élite de las olas 15 y 20. Las especies entran progresivamente en una mezcla cada vez más infernal; si no está disponible el archivo local, el juego vuelve a los infectados originales. El límite se mantiene en 36 vivos y 16 proyectiles simultáneos.

457 fotogramas PNG originales, direcciones Doom 1–8 incluyendo pares espejados, animaciones de caminar, ataque, dolor y muerte con offsets del atlas y escalas diferenciadas. Los datos de vida, colisión, velocidad y ataque son propios del Arcade. Los pinkys persiguen a corta distancia; los cacodemonios flotan; los demás portadores tienen proyectiles ficticios de fuego/energía o los ataques del juego. Los proyectiles demoníacos usan pequeñas texturas procedurales sin luces ni partículas volumétricas. Las bajas siguen dando XP, créditos y cajas de munición. Hay 16 cadáveres reutilizables con imagen final original y voces espaciales de zombis originales del PK3 cuando están disponibles; los otros demonios reutilizan voces del juego con tonos diferenciados.

## Dónde está
- `noche/arcade/demonios.gd`, `director.gd`, `resaca.gd`, `voces_zombis.gd`.
- `noche/partida.gd`, `cofradia.gd`, `conducta.gd`, `arena.gd`, `noche.gd`, `impactos.gd`.
- Importación local: `python3 tools/importar_monstruos_brutal.py ruta/al/brutalv21.rar`. No ejecuta código de terceros; sprites y sonidos se guardan bajo `noche/arcade/recursos_brutal/` (ignorado en Git y en exportación).

## Cómo comprobarlo
`Jugar.command` abre Arcade; los enemigos se mezclan a medida que avanzan las olas. Godot 4.7.2 real (headless y Metal): ocho especies, 457 fotogramas precargados, dirección, andar, ataque, muerte, proyectiles efectivos, contacto del pinky, levitación del cacodemonio, Cyberdemon élite y límites de actores/efectos. Captura visual en Plaza de España con las ocho especies. No se garantiza rendimiento sostenido de 120 FPS en esta prueba; se conserva el presupuesto de actores y se evita cargar imágenes durante el combate.

## Al integrar
Solo Arcade, no Historia. No se publican ni distribuyen materiales del mod; los sprites requieren el PK3 aportado localmente por el usuario. Ajustar el balance después de jugar una partida completa.

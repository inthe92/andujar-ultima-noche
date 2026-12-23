# Arsenal de Brutal Doom, XP directa y final de 20 minutos
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El Arcade comienza únicamente con pistola. Las armas se desbloquean automáticamente al elegir las mejoras del nivel correspondiente: escopeta 2, motosierra 4, hacha 5, fusil 6, revólver 8, escopeta doble 10, minigun 12, plasma 15 y BFG 18. Las cinco adicionales tienen fotogramas reales y sonidos del PK3 local facilitado por el usuario (207 fotogramas y 14 sonidos en total); mecánicas arcade propias, no se ejecuta código de Brutal Doom. La campaña conserva sus cinco ranuras, y las nuevas sólo son para Arcade. Los recursos locales siguen ignorados por Git/exportación. Se mantienen los cinco poderes/evoluciones y se añaden cartas de cadencia, disparo explosivo, alcance y recarga.

Ya no existen cristales ni necesidad de recoger XP: cada baja rellena la barra directamente; la carta Devoción sustituye al imán y aumenta XP. Umbral de subida 18 + 8 por nivel anterior frente a 8 + 3. La ofrenda floral y la medalla vuelven a ser proyectiles reales de zombis portadores, usando el material original de `ofrendas.png`, con colisión, gravedad y daño del juego. Los demás son perseguidores de contacto. Se conserva el máximo de 16 proyectiles simultáneos.

Las oleadas distribuyen sus grupos hasta aproximadamente el segundo 55, con máximo 36 enemigos vivos. Se precisan 20 oleadas; el acceso se compra con créditos y requiere haber superado las olas 3/7/12/16. Costes 2.500/6.500/13.000/20.000 CR. Victoria tras superar la ola 20 y llegar a Plaza de España, frente al Ayuntamiento. Desde victoria se puede seguir en infinito (E/Y) o reiniciar (Intro/A). El reloj mide juego activo, no la pausa de elección.

## Dónde está
- `noche/arcade/{director,resaca,zonas,hud,vista_brutal}.gd`, `noche/{armas,partida,arena,noche}.gd`, `noche/viewmodel/vista.gd`.
- `tools/importar_brutal_local.py`, pruebas de arsenal, oleadas, puertas, resaca y sprites.

## Cómo comprobarlo
`Jugar.command` abre Arcade; teclas 1–9/0 y Q o LB/RB para circular por armas adquiridas. La prueba técnica real Godot 4.7.2 valida las diez adquisiciones, bloqueos de arma, ataque/recarga de las cinco adicionales y dos proyectiles de ofrenda. Una simulación ideal de los intervalos, eliminando cada grupo al aparecer, completó 20 oleadas en 1.192,25 s (19:52), 1.249 bajas, nivel 26, con las cuatro compras. No es una partida humana jugada ni una medición de duración garantizada; tiempos de combate y decisiones pueden alargarla. Sin cristales ni efectos nuevos de postprocesado. Las nueve pruebas del equipo pasan, y los diez juegos de sprites y sus fotogramas de ataque/recarga se comprobaron también en Metal.

## Al integrar
Sin publicación remota. Arte Brutal Doom es local del usuario; no se distribuye. El balance se reajustará tras jugar una partida completa, y los 120 FPS sostenidos aún necesitan medición en hardware apropiado.

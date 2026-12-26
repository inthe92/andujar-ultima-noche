# La Subida, a pie

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián decidió que la tercera pantalla se juegue sin carreta propia: es más divertido subir andando. Las carretas quedan como enemigas, siempre en sentido contrario, y la lava sigue subiendo.

- **Barricada:** en cada parada, una fila de carretas ardiendo corta la carretera. Al limpiar la oleada revienta y se abre el tramo siguiente.
- **Lava:** durante la oleada sube despacio y se para a 20 metros de la barricada. Con el paso abierto espera 2,5 segundos y viene detrás, más lenta que quien corre. Ya no se pierde de golpe: quema a quien alcanza.
- **Carretas enemigas:** saltan la barricada desde arriba y cargan cuesta abajo. Una franja roja en el suelo marca por dónde pasan (1,25 s; cuando parpadea ya no corrigen). La que pasa de largo se hunde en la lava y vuelve por arriba con la vida que le quede. Se rompen a tiros, se estrellan contra peñas y muretes, y si te buscan al borde y te quitas, caen al barranco. Son 1, 2, 2 y 3 por oleada.
- **Horda:** además de bajar en filas, los demonios saltan por encima de la barricada o salen del barranco.
- La flecha del arma o de la vida más cercana no señala lo que está tras la barricada o bajo la lava.
- **Se quita** la carreta que se conducía, con su cañón, los linces, la tercera persona, sus texturas y sus sombreadores. Está entera en el commit `cdd3450`, por si se quiere recuperar algo.

## Dónde está

- `noche/arcade/cuesta.gd` (nuevo): paradas, lava, saltos y barra del camino. El director lo guarda en `cuesta`.
- `noche/arcade/barricada.gd` (nuevo): dibujo y explosión. El choque está en `subida.gd` (`barrera`).
- `noche/arcade/carretas_rivales.gd`: carga, franja y vuelta por arriba.
- `noche/arcade/caldera.gd`: los brincos admiten salto en seco desde la barricada.
- `noche/partida.gd`, `arena.gd`, `director.gd`, `hud.gd`, `hud_metal.gd`, `pickups.gd`, `cofres.gd`: enganches.
- `noche/arcade/subida/llama.webp`: la llama de la lámina de Sebastián, ahora suelta.

## Cómo comprobarlo

- `tools/prueba_arcade_subida.gd`: barricada, lava, aviso, carga, vuelta por arriba, choque, barranco, brincos y final.
- `python3 tools/taller/taller.py captura cuesta` saca cada momento; `a_pie` la recorre sola.
- Antes del último cambio de las carretas, el piloto automático acabó el tramo en cinco minutos y medio, ayudado para no morir. Sin ayuda muere en la primera o la segunda oleada: juega mal y no sirve para medir la dificultad. No se ha medido rendimiento con tarjeta gráfica.

## Al integrar

- Sigue siendo el tramo de prueba de cuatro oleadas, «En pruebas», sin guardado ni cooperativo.
- `arcade.carreta` pasa a ser `arcade.cuesta`; ya no existen `conduciendo()` ni `carreta_mando.gd`.

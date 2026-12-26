# Tramo de prueba: La Subida, con carreta

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

El tercer mapa será el camino al Santuario. Antes de construirlo entero se juega un trozo corto para saber si la idea divierte: cuatro oleadas, unos 200 metros de cuesta y unos cuatro minutos.

- **La carreta** sube sola y te lleva encima, pero te bajas cuando quieras. Se para en cada tramo hasta limpiar la oleada, la atascan los demonios que tiene delante y, si la rompen, se arregla quedándose cerca tres segundos.
- **La horda** baja en filas, cada demonio por su calle.
- **Las bolas** rebotan en muros, rocas y demonios. Desde la carreta salen de tres en tres por el cañón. Cada oleada limpia da un tipo nuevo.
- **La lava** sube por detrás. Si alcanza la carreta, se acaba la partida.
- **El aspecto de la carreta:** Sebastián la quiere espectral, como si la hubiera levantado un poder oculto. Son losas de piedra negra que flotan sin tocarse, con signos que laten, costillas góticas rotas, un sudario hecho jirones, un círculo en el suelo y cadenas que tiran sin nadie delante. Su luz avisa: baja al parar, tiembla atascada y casi se apaga rota, con las piezas soltándose. Las ruedas de hueso, el cañón campana, las estelas, el sudario, las llamas con rostro y las texturas de obsidiana, basalto, hueso y lino son de sus láminas.
- **La escritura** son versos reales en paleohebreo, el alfabeto anterior al hebreo cuadrado, de derecha a izquierda y con puntos entre palabras: Salmo 23,4 en el aro que gira en el aire; Génesis 1,2 y 3,19, Isaías 14,9, Salmos 130,1 y 104,20 y Eclesiastés 1,2 en las piedras y en el sudario por dentro. No se usa el nombre de Dios. En el círculo del suelo no hay versos, para que nadie los pise: son signos inventados. El protagonista es un salvador demoníaco y la carreta, lo que lo protege. Las piedras cortan el texto por donde les toca.

El tramo está escondido: en el menú el tercer mapa sigue en «Próximamente». No guarda récords ni partida, ni cuenta para abrir el Santuario.

## Dónde está

- `noche/arcade/subida.gd` (terreno, filas y reparto), `noche/arcade/subida_obra.gd` (dibujo) y `noche/arcade/carreta.gd` (carreta, lava y bolas).
- `noche/arcade/carreta_piedra.gdshader`, `carreta_espectro.gdshader`, `carreta_circulo.gdshader`, `carreta_letras.gdshader`, `carreta_llama.gdshader` y `glifos.gdshaderinc`: su aspecto.
- `noche/arcade/subida/`: piezas y texturas, preparadas con `tools/importar_subida.py`. Las láminas completas no están en el repositorio.
- `noche/arcade/subida/escritura.png`, hecha con `tools/importar_escritura.py`.
- Enganches en `director.gd`, `mapas.gd`, `terreno.gd`, `checkpoint.gd`, `caldera.gd`, `luces_nativas.gd`, `pickups.gd`, `hud.gd`, `hud_metal.gd`, `partida.gd` y `arena.gd`. Sin carreta no hacen nada.

## Cómo comprobarlo

- En la web, añadir `?pruebas` a la dirección. En PC y Steam Deck, opción de lanzamiento `--pruebas`. Después, Mapa 3.
- `tools/prueba_arcade_subida.gd`.

## Al integrar

- Los textos conviene que los revise alguien que lea hebreo antes de darlos por definitivos.
- Sólo para una persona: en cooperativo no aparece.
- La dificultad la ha recorrido un piloto automático, no una persona. Sin invulnerabilidad cae en el jefe de la tercera oleada; con ella llega al final.
- Falta medir el rendimiento en una tarjeta gráfica real.

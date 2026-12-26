# Carretas kamikaze y barriles rodando

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Sebastián probó La Subida a pie: «puede ser el mejor mapa que hemos hecho». La lava y el ataque por los dos lados se quedan como están. Las carretas se esquivaban con facilidad: las quiere imprevisibles, kamikazes y reventando en la cara. Y quiere demonios puteando con más cosas, como barriles que ruedan, sin que nada mate a la primera.

- **Carretas kamikaze:** llevan una pila de barriles de pólvora con la mecha encendida. Cada una elige cómo ataca: recta, en zigzag o con frenazo a media carrera. A unos 17 metros se deciden y pintan el círculo donde van a explotar; desde ahí ya no corrigen. La mecha se oye más deprisa cuanto más cerca. Si te arrimas a una parada, la enciende.
- La explosión quita de 30 a 42 según la oleada, menos cuanto más lejos del centro. Si la revientas a tiros, el daño se lo llevan los demonios.
- Salen 2, 3, 4 y 5 por oleada, con una o dos a la vez.
- **Barriles rodando:** a por ti, en fila con un hueco, en escalera o cruzados desde el monte, que avisa en el suelo antes. Se saltan, se esquivan o se revientan a tiros. Quitan de 11 a 17. Nunca salen encima de una carreta ya decidida.

## Dónde está

- `noche/arcade/carretas_rivales.gd` y su sombreador: conducta, círculo, carga y mecha.
- `noche/arcade/rodantes.gd` (nuevo): barriles. Lo llama `cuesta.gd`.
- `noche/arcade/brutal_acciones.gd`: los disparos y las explosiones también tocan los barriles que ruedan.
- `noche/idioma/ingles.gd`: avisos nuevos.

## Cómo comprobarlo

- `tools/prueba_arcade_subida.gd`: los tres ataques dan de lleno a quien se queda quieto y dejan 77 de 100; con dos décimas de reacción, corriendo fuera del círculo no alcanza ninguno. La fila se pasa saltando y un barril deja 89.
- `python3 tools/taller/taller.py captura cuesta`: `2avisa`, `3carga`, `9fila` y `10monte`, en horizontal y en vertical.
- Falta que Sebastián diga si la dificultad está en su sitio. No se ha medido rendimiento con tarjeta gráfica.

## Al integrar

- El conductor de la carreta ya no dispara.
- `avisar()` de las carretas pinta también el aviso de los barriles del monte.

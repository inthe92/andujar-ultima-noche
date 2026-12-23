# Metal más presente desde el primer disparo

## Qué cambia y por qué
El usuario no oía claramente la música de Arcade. Se midieron los primeros segundos de las tres pistas originales: la primera tenía mezcla RMS aproximadamente -18 dBFS y se atenuaba otros 14 dB en el juego. La pista Eating offal entra ahora a los 3,2 s, directamente en la parte de acción; siguen God of darkness e I Can See You. Volumen de música -4,5 dB (9,5 dB superior al anterior) y transición de potencia aproximadamente constante entre canciones. La captura real detectó un pico de mezcla de 2,99 (saturación), por lo que se separan los efectos de disparos y motores en un bus ArcadeFX a -8 dB, con limitador general del juego a -1 dB. Las voces espaciales conservan sus posiciones y niveles. Se conservan los bucles y la pausa.

## Dónde está
`noche/arcade/banda_sonora.gd`, `tools/prueba_arcade_audio.gd`. Rama arcade/ultima-resaca; no altera el survival horror.

## Cómo comprobarlo
Abrir Jugar.command de Arcade y confirmar el aviso. La pista arranca en el riff de acción al iniciar la oleada. La prueba de audio verifica inicio, volumen, transición, pausa y reanudación. Los créditos de David KBD y CC BY 4.0 se mantienen.

## Al integrar
Conservar los tres originales OGG y su atribución. No cambiar el volumen general del usuario ni publicar el juego.

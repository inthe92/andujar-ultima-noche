# La ciudad se ve mejor de noche

## Qué cambia y por qué
Las fachadas del Arcade ya estaban bien dibujadas, pero la calle era tan oscura y azul que no se apreciaban. Antes de rehacer texturas se corrige la luz:

- Noche más clara en fachadas, suelos y mobiliario.
- El fuego ilumina más alrededor y conserva su tono naranja.
- Se recupera parte del color que quitaba la paleta del Arcade.

Los enemigos, las armas y los objetos no cambian de brillo, para que sigan destacando. Es el mismo cálculo con otros valores: no añade luces, texturas ni peso.

## Dónde está
`noche/luz.gdshaderinc` y `noche/fachada.gdshader`, siempre multiplicado por `paleta_arcade`.

## Cómo comprobarlo
Comparar capturas de la Plaza de España, Ollerías, Valenciana y la Constitución. Falta verlo en un móvil al sol.

## Al integrar
La Historia usa los mismos archivos con `paleta_arcade` a cero: allí no cambia nada.

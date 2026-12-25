# Ciudad nueva: tejados, piedra, suelos, piras y la estatua de San Miguel

- **Fecha:** 25 de diciembre de 2026
- **Ámbito:** ciudad compartida; tejados, piras y ajusticiados solo en Arcade

## Qué cambia

- **Tejados** con aguas, cumbreras, aleros y chimeneas en lugar de losas llanas. Solo quedan azoteas en los bloques modernos y en el Ayuntamiento. Se anda por las pendientes.
- **Pasarelas entre tejados** con tablones de madera clavados; cada tabla usa una hilada distinta de la lámina.
- **Monumentos** (`noche/monumentos.gd`): Ayuntamiento, San Miguel, Correos y capilla con lámina nueva y el volumen que asoma por encima de la cornisa.
- **Suelos**: seis láminas nuevas. `noche/suelos.gdshaderinc` reparte piezas distintas para que el dibujo no se repita.
- **Trasera de San Miguel**: sillares rojizos, contrafuertes, zócalo, cornisa y ventanas con reja. Cada hilada se corre un número entero de piezas.
- **Valla del parque**, según foto real: murete de ladrillo viejo, zócalo, pilares y albardilla de arenisca roja, y barandilla gris.
- **Estatua del parque**: el arcángel inventado se sustituye por el fraile de piedra real, con ocho vistas, pedestal de piedra roja y granito, y placa.
- **Fuegos** (`noche/arcade/decorado_infernal.gd`): las hogueras sueltas son ahora piras de cadáveres, carretas, barricadas y calaveras. Se añaden empalados, crucificados, ahorcados y jaulas. Todo va en un solo lote de dibujo.

## Colisiones

- Una pira nunca cierra una calle: `deja_paso` exige 3,8 m libres por algún lado. Sin esa regla, la zona sur quedaba aislada.
- La fachada de Correos sobresalía unos 60 cm por la derecha y ese tramo se atravesaba. Ahora termina en su esquina.
- La pared trasera de los soportales llegaba hasta el cielo y cortaba un tejado. Ahora acaba en el techo de la galería.

## Comprobaciones

- `prueba_paredes_solidas.gd`: recorre cada pared de fachada dibujada y falla si se puede cruzar.
- `prueba_arcade_decorado.gd`: ciudad alcanzable con y sin piras, objetos accesibles y un único lote.
- `prueba_arcade_tejados.gd`: cumbreras andadas de alero a alero, cornisas y Arco de Correos por debajo y por encima.
- Capturas del motor con Vulkan por software. No se han medido FPS en una Steam Deck real.

## Pendiente

- Historia conserva las llamas anteriores en sus hogueras.

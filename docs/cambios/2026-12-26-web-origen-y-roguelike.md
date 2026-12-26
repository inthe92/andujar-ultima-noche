# La web cuenta de dónde sale el juego y que es un roguelike

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

- Apartado nuevo, **«De dónde sale todo esto»**: la ciudad, la romería de la Virgen de la Cabeza, las leyendas y Doom. Quien no conoce Andújar entiende ahora qué está viendo. Termina aclarando que es ficción y que ningún demonio representa a la Virgen ni a quienes van a verla.
- «Roguelike de disparos» sale en la portada, encima del subtítulo, en «El juego», en el apartado nuevo y en la descripción que leen los buscadores. Lo es: las mejoras salen al azar y se combinan, y al morir se borra la partida. Lo comprado en la taberna se conserva.

Datos de la romería: último fin de semana de abril, según [spain.info](https://www.spain.info/es/agenda/romeria-nuestra-senora-cabeza/) y [festivalesdeespana.com](https://www.festivalesdeespana.com/festival/romeria-virgen-cabeza-andujar). El origen en 1227 es [tradición](https://www.aciprensa.com/noticias/82947/este-es-el-origen-de-una-de-las-romerias-mas-antiguas-de-espana), no un hecho documentado, y así se dice. No se afirma que sea la más antigua de España porque no se ha podido comprobar. Consultado a través de resúmenes de buscador.

## Dónde está

`tools/arcade_web/index.html`, `portada.css`, `idiomas.js` y `medios/origen.webp`, que es la lámina de carga del Santuario reducida.

## Cómo comprobarlo

Abrir la portada en español y en inglés. Mirado en Chromium a tamaño de ordenador y de móvil.

## Al integrar

Cada texto de la página necesita su inglés en `idiomas.js`.

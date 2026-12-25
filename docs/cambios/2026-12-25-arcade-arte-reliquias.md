# Dibujos propios para las reliquias y La Taberna

## Qué cambia y por qué

- Las ocho armas rotas y las cuatro evoluciones tienen **icono propio**. Antes compartían los del botín y algunos se repetían.
- La bala perseguidora es ahora una **bala con calavera en llamas**. Se gira hacia donde vuela y nunca queda boca abajo.
- La Taberna tiene **fondo**. En vertical se encuadra el lado de la lumbre.
- Las reliquias del suelo se ven más grandes y la columna de luz nace por encima, sin taparlas.

Las imágenes las ha generado Sebastián con Gemini para el juego.

## Dónde está

- `noche/arcade/recursos_propios/reliquias.png`: atlas de 4x3 celdas de 144 px.
- `noche/arcade/recursos_propios/taberna.webp`: 1280x720, en memoria sólo mientras se ve.
- `atlas_sprite.gd`: iconos desde el 100. `balas_rotas.gd`: `poner_anima`. `hud.gd`: fondo.
- `tools/preparar_reliquias.py` recorta las láminas, que no se versionan.

## Cómo comprobarlo

- `tools/prueba_arcade_reliquias.gd` comprueba que cada mejora carga un icono y que los nuevos no se repiten.
- `tools/arcade_web/verificar.py` exige los dos recursos y su tamaño.

## Al integrar

Sólo cambia el dibujo; daño, tamaño de impacto y precios son los mismos. Faltan por dibujar las bendiciones y los pactos, que siguen con los iconos anteriores.

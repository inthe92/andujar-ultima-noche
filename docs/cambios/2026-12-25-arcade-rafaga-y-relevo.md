# Ráfaga sin cortes y relevo al quedarse sin balas

## Qué cambia y por qué

- **El fusil dispara en ráfaga mientras mantienes el botón**, también después de un remate. Antes, durante el remate se descartaban los toques: al volver había que soltar y pulsar otra vez. Si soltabas el ratón justo entonces, el arma seguía disparando sola.
- **Al gastar la última bala, el arma se cambia sola** por la primera que tenga munición: fusil, escopeta, escopeta doble, ballesta, lanzacohetes y, si no queda nada, la pistola. Un aviso dice cuál entra.
- El botón de cambiar, las teclas y la rueda se saltan las armas vacías.
- En la web se evita que una pulsación larga abra el menú de selección del navegador.

## Dónde está

- `noche/armas.gd`: `seca`, `RELEVO`, `relevo` y su uso en `step`.
- `noche/arena.gd`: `seguir_pulsaciones` durante el remate, `swap`, `request_weapon` y `reflect`.
- `noche/arcade/rueda_deck.gd` y `tools/arcade_web/index.html`.

## Cómo comprobarlo

- `tools/prueba_arcade_rafaga.gd`, incluida en `tools/equipo.py`, con ratón y con dedo.
- Mantener fuego con el fusil, rematar a alguien sin soltar y gastar toda la munición.

## Al integrar

Sólo afecta al Arcade. Historia conserva sus reglas de munición.

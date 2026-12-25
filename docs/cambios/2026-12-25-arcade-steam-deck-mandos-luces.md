# Steam Deck: mandos tipo DOOM, rueda nueva, luces y vibración por capas

**Fecha** · 2026-12-25
**Rama de origen** · `arcade/ultima-resaca`

## Qué cambia y por qué
Amplía la primera edición de Steam Deck. Seba la quiere como referencia de la futura versión de PC, así que lo gráfico se activa por motor (Vulkan) y no por consola.

- **Mandos:** esquema inspirado en DOOM, con los de la beta anterior disponibles en Ajustes. Las acciones de saltar, esquivar, rematar y motosierra se asignan a los botones traseros. La esquiva va hacia donde apunta la palanca. Lámina de mandos y avisos con el botón que toca.
- **Rueda de armas:** hierro y bronce, icono y munición de cada arma, brasas en la elegida, para qué enemigos va bien y una muesca en la mejor contra el más cercano. Palanca, dedo o TAB con ratón.
- **Luces y acabado:** fuegos, farolas, disparos y explosiones iluminan calles y enemigos; oclusión, halos, resplandor y acabado final. Si la gráfica no llega, baja antes un poco la nitidez y luego los efectos. En Ajustes se puede limitar.
- **Vibración:** mezcla por capas (motosierra, lanzallamas, bomba, explosiones según distancia, aterrizajes, latido con poca vida…), en cuatro niveles.
- **Pantalla táctil:** menús, mejoras, Taberna, rueda, bomba y pausa.
- **Sin conexión:** no hace falta red para nada. `Instalar-en-Steam.sh` añade el juego a la biblioteca y se puede repetir sin duplicarlo.

## Dónde está
- `noche/arcade/mandos_deck.gd`, `haptica_deck.gd`, `rueda_deck.gd`, `rueda_armas.gdshader`, `rueda_deck.gdshader`, `perfil_deck.gd`.
- `noche/arcade/luces_nativas.gd`, `luces_nativas.gdshader` y `acabado_nativo.gdshader`: sólo funcionan con Forward+.
- Ganchos en `noche/arena.gd`, `hud.gd`, `haptica.gd`, `brutal_acciones.gd` y `menu_principal.gd`.
- `tools/arcade_deck/`: instalador, lanzador, `LEEME.txt` y `empaquetar.sh`, que exporta con el preset «Steam Deck Arcade» y monta la carpeta y el zip.

## Cómo comprobarlo
`godot --headless --script tools/prueba_arcade_deck.gd -- --arcade --centro --deck` (85 comprobaciones). El paquete exportado se arrancó en un Linux sin red, con y sin parámetros, y se revisaron capturas a 1280×800 con Vulkan por software.

Pendiente en la consola: FPS reales, tacto de la vibración, giroscopio y botones traseros a través de Steam Input.

## Al integrar
Fuera de la Deck no cambian mandos, luces ni vibración. El marcador con iconos nuevos sí llega a todas las ediciones.

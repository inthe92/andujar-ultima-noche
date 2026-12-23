# Ambos guantes ocultos correctamente y más definición en la motosierra

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
El giro de la motosierra ocultaba el corte del antebrazo izquierdo en pantalla pero elevaba el borde inferior del otro guante. Se reduce la inclinación a 25° y se compensa el ancla hacia abajo, conservando el aumento uniforme del 45 %. Ambos bordes de la ilustración quedan físicamente fuera de la zona dibujada, incluso con ADS y balanceo. No se elimina el guante: entra desde debajo del HUD. El arma sigue apuntando en diagonal y la retícula permanece legible.

La ilustración original era de 2048×1152; los ocho sprites estaban reducidos a 101–107 ×127–144 px. Se han vuelto a extraer directamente de esa hoja (factor 0,84 en lugar de 0,42), no a ampliar sus PNG anteriores. Ahora miden 202–214 ×254–288 px, cuatro veces los píxeles, con idénticos rectángulos y posiciones lógicas gracias al atributo `density:2` del manifiesto. Mantiene el filtrado nearest y el arte retro, pero conserva las líneas de la carcasa, guantes, dientes, humo y chispas originales. Los ocho PNG ocupan aproximadamente 792 KiB en disco; no se añade ninguna textura duplicada. El icono de HUD se ajusta por relación de aspecto y conserva el encuadre original.

## Dónde está
`noche/arcade/vista_brutal.gd`, `tools/importar_armas_propias.py`, `recursos_propios/armas/sierra/` y entrada exclusiva de la motosierra en `armas_propias.json`. La hoja original queda local e ignorada como `recursos_propios/fuentes/arma-sierra.jpg`. Ningún PNG, posición ni conjunto de las otras armas cambia.

## Cómo comprobarlo
`python3 tools/importar_armas_propias.py --only sierra` reproduce la extracción a partir de la fuente privada. `godot --headless --path . --script tools/prueba_arcade_sierra_encuadre.gd -- --arcade --tactil --solo` verifica el recorte de ambos bordes de guante, UV, densidad y seis estados de ataque en los ocho frames, tras equipar y activar la motosierra mediante controles táctiles. Godot 4.7.2: 0 fallos headless y Metal Forward Mobile en Mac M3.

Capturas reales nuevas: `/tmp/arcade-sierra-guantes-{horizontal,vertical}-{reposo,ataque}.png`. Comparar con las anteriores `/tmp/arcade-sierra-despues-*.png`: ambas manos nacen ahora bajo el HUD, con detalle notablemente superior. No es una medición de FPS ni prueba física de móvil/Steam Deck.

## Al integrar
Mantener el manifiesto con `density:2` junto a los PNG originales regenerados. No copiar los UID/metadatos incidentales del worktree. El resto de presentación, controles, armas, simulación e Historia no cambia.

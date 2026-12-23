# Créditos y cinco zonas de Arcade
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El jugador nace en Ollerías con 0 créditos, separados de la puntuación y de los combos. Cada baja entrega 100 créditos y cada oleada completada suma 250. Los siguientes accesos cuestan 1.000, 2.000, 3.200 y 5.000 créditos. Orden: Ollerías, Juego Pelotas/Ollerías, Constitución/Caldereros, Correos/Hoyo y Ayuntamiento. La última zona abre la ciudad completa y conserva la supervivencia infinita. Cada nueva partida reinicia las compras.

Las barreras se colocan en las intersecciones de cuatro cortes transversales con el perímetro real; se compran de cerca con E/Y. No permiten cruzar mediante saltos o impulsos. La navegación y los candidatos de aparición se amplían al pagar; las calles de detrás siguen siendo transitables. El HUD indica créditos, acceso siguiente y coste. Sin nuevos efectos de postprocesado ni cambios de resolución; todos los detalles urbanos se construyen antes de cerrar las zonas.

Referencias de diseño: [Call of Duty Zombies](https://www.callofduty.com/guides/blackops6/zombies/call-of-duty-guides-black-ops-6-round-based-zombies-liberty-falls), [ULTRAKILL](https://store.steampowered.com/app/1229490/), [Killing Floor 2 Endless](https://store.steampowered.com/news/posts/?appids=232090&enddate=1522343099) y [Devil Daggers](https://store.steampowered.com/app/422970/Devil_Daggers/). Posibles siguientes decisiones: tiendas con mejoras, incentivo a combinar armas y acciones, y oleadas especiales. No se incorporan aún dichas compras.

## Dónde está
- `noche/arcade/zonas.gd`, `director.gd`, `hud.gd`, `impulsos.gd`.
- `noche/partida.gd`, `noche/centro.gd`, `noche/arena.gd`.
- `tools/prueba_arcade_zonas.gd`, verificador de equipo.

## Cómo comprobarlo
`Jugar.command` abre Arcade. Matar, ganar créditos, caminar hacia el cierre amarillo, pulsar E o Y. Prueba de Godot 4.7.2: 82, 198, 741, 1.297 y 1.872 puntos navegables; entradas alcanzables, compras insuficientes rechazadas, compras correctas mediante entrada E, límites a cualquier altura, acceso final e inicio limpio tras reinicio, 0 fallos. Se conservan 36 alcorques y 17 señales. Prueba real Metal y headless correctas; las siete pruebas de Arcade pasan. Los impulsos no se activan si su trayectoria prevista rebasa el límite bloqueado.

## Al integrar
Solo rama Arcade. No se publica ni se distribuyen recursos locales del mod. La economía es ajustable y requiere partida humana completa para equilibrar precios. El Ayuntamiento corresponde al sector de la plaza frontal, no a un interior nuevo.

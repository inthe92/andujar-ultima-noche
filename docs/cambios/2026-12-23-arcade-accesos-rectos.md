# Portones transversales alineados con las calles

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Las barricadas de créditos eran rectas en el eje X mundial, pero en calles diagonales quedaban sesgadas respecto a las fachadas. Se definen cuatro fronteras de avance mediante perfiles transversales, alineados a los ejes reales de Ollerías, Constitución, Valenciana y Plaza de España. El perfil se recorta según los polígonos del mapa: seis paños rectos, nunca un quiebro dentro de un portón. Se desplazaron los cortes para no atravesar vehículos existentes; los paños en plazas amplias pueden solaparse con vallas decorativas y copas de árboles.

Cada paño queda como una sola sección horizontal de 4,2 m de alto con nervios, bandas amarillas y rótulo orientado hacia el jugador. El límite físico sigue exactamente el nuevo perfil, independientemente de la altura; la delimitación de navegación, alcance de compra, visibilidad y habilitación de impulsores emplean la misma frontera. Se conservan los cuatro precios, las oleadas mínimas y el orden de las cinco zonas. No se añaden luces, sombras ni efectos nuevos.

## Dónde está

- `noche/arcade/zonas.gd`: perfiles, recorte, compra por proximidad y geometría.
- `noche/centro.gd`: límite de zona, comprobación perpendicular y visibilidad.
- `noche/arcade/impulsos.gd`: control del trayecto sobre las fronteras.
- `tools/prueba_arcade_zonas.gd`: validación de los cuatro accesos.

## Cómo comprobarlo

Arrancar desde `Jugar.command` y acercarse al primer acceso. El portón cruza Ollerías perpendicularmente a la dirección de la calle. Probar las cuatro compras con sus requisitos de oleada y créditos. La prueba headless en Godot 4.7.2 verificó paños alineados, rayos y saltos bloqueados incluso a 9 m de altura, precios y progresión de puntos navegables (88 → 198 → 703 → 1192 → 1872), y reinicio. Cero fallos. La comprobación de geometría frente a las cajas de colisión registradas no detectó ningún vehículo atravesado.

## Al integrar

Solo para Arcade. El mapa editable y los vehículos permanecen en sus posiciones; fuera de este modo el límite está vacío y no cambia la colisión del recorrido original. No se debe sustituir el perfil por una restricción global en Z, porque la parte visible del cierre y su lógica dejarían de coincidir.

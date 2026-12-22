# Noche cinematográfica: contraste entre penumbra y luces

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se reduce la luz ambiental y la luz artificial que seguía al jugador. La ciudad queda azul grisácea en penumbra, mientras que las farolas, faros, ventanas y hogueras mantienen las zonas cálidas. Se ajusta la curva de color para tener negros más profundos, sin anular el relieve. La saturación recupera un poco de separación cromática entre los tonos fríos y cálidos. El glow empieza en un umbral más alto para no convertir toda la pantalla en un velo luminoso.

La niebla es menos luminosa, con comienzo a 5 m, fin a 48 m y densidad 0,93: el fondo se desvanece en penumbra sin reducir el alcance de visión anterior. El cielo conserva el eclipse y las estrellas. Los focos dinámicos y reflejos húmedos existentes se conservan.

Se reduce el radio y la potencia de los falsos rebotes urbanos que daban luz homogénea a grandes áreas. Las carrocerías que antes conservaban la textura diurna reciben la iluminación nocturna de la ciudad y los personajes de Historia conservan una emisión mínima algo menor. Los materiales de Travesía que usan el shader compartido conservan su perfil anterior por defecto.

## Dónde está

- `noche/ambiente/atmosfera.tres`: ambiente, cielo, niebla, glow y gradación.
- `noche/luz.gdshaderinc`, `noche/fachada.gdshader`, `noche/objeto.gdshader`: perfil nocturno del Centro.
- `noche/objetos.gd`, `noche/atrezzo/modelos/chapa.gdshader`, `andujar/ciudad.gd`: asignación de materiales y carrocerías al mapa de luz.
- `noche/arquitectura.gd`, `noche/ambiente/dispersion.gd`: áreas de luz ambiental urbana y actualización durante el apagón.
- `noche/infectados/agente_3d.gd`: moderación de emisión de modelos de Historia.

## Cómo comprobarlo

Ejecutar Centro en visita libre o Historia. En Ollerías y la plaza se aprecia más contraste entre el fondo oscuro, el pavimento húmedo y los emisores. Desde Atmosfera se pueden ajustar las opciones Fog, Ambient Light, Glow y Adjustments.

Verificación real: Godot 4.7.2, Mac M3, Forward+ Metal. Se compararon capturas desde el mismo encuadre anterior. Cero fallos en prueba_luz_humedad, prueba_puestos_historia y prueba_vehiculos_historia (18 vehículos). El mapa centro.tscn no se modificó, e Inés permanece en el puesto original. Se conserva copia de seguridad local. Rendimiento de Steam Deck pendiente.

## Al integrar

Sin cambios en escenas, posiciones, colisiones, forma de vehículos, controles o guardados. Se conservan las ediciones previas de atmosfera.tres salvo los valores explícitamente afinados para esta nueva dirección visual. No se ha comprobado el estado remoto por falta de red. No se ha hecho commit o push.

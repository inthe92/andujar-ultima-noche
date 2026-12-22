# Vehículos sin transformación en Historia

Rama: codex/mountains-escritorio (local). No publicado.

## Qué cambia y por qué
Las ambulancias aparecían como furgonetas civiles durante la fiesta y recuperaban el modelo real al quedar detrás de la cámara o a más de 42 m. El usuario solicita eliminar esa transformación.

## Dónde está
En `noche/relato.gd` se retira la creación de modelos civiles sustitutos para ambulancias y patrullas. Se conserva el modelo que el diseñador colocó, su posición, colisión y lógica de maleteros durante todos los actos, también al reintentar o usar el selector de capítulos. La transición de las vallas se mantiene sin modificaciones; su lista interna pasa a llamarse `vallas`. No se modifica la escena centro.tscn.

## Cómo comprobarlo
`tools/prueba_vehiculos_historia.gd`: Godot 4.7.2, 18 ambulancias/patrullas probadas en los actos 1–6 y retorno, cero fallos; sin modelos duplicados ni sustituciones pendientes. Se actualizan las dos aserciones de vallas en la prueba general de Historia. Los cambios se aplican al reiniciar la partida. No se pudo sincronizar el informe de equipo por falta de red.

## Al integrar

Se conservan los vehículos de la escena diseñada, sus colisiones y los estados de la partida. La transición de las vallas se mantiene.

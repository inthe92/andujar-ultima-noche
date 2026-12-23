# Combate de Historia: presión, consecuencias y recursos físicos

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

- **Pistola semiautomática en Historia.** Una pulsación realiza un disparo ficticio; mantener el gatillo no genera disparos continuos. Se conserva el buffer breve, y el arcade/coop mantiene su comportamiento anterior.
- El apuntado de Historia aplica una recuperación angular que comparten simulación y cámara según la cadencia del juego. La recuperación no cambia la sensibilidad base ni el control de cámara; los toques y mando siguen usando el mismo estado.
- Los corredores reciben cuatro impactos nominales de torso o dos de cabeza, frente al exceso anterior; el tamborilero conserva mayor resistencia. La escopeta no tiene el antiguo límite de daño de pistola. Las reacciones leves son más breves que las contundentes y tienen intervalo de recuperación; otro impacto no reinicia continuamente la animación.
- Los impactos de proyectil agregados conservan altura y desplazamiento del punto de contacto. Las partículas de la escena reaccionan ahí, no siempre al pecho del modelo. El contador visual evita duplicados al renderizar varias veces.
- Inés ya no entrega instantáneamente 45 balas y la escopeta con 16 cartuchos. Tras hablar, se recogen tres objetos físicos cercanos a su puesto editable: escopeta visual con cuatro cartuchos, 15 balas y caja de seis cartuchos. Los suministros consumen su marca de recogida existente; los otros vehículos y botiquines mantienen su funcionamiento. La reposición al reintentar no regala 45 balas; conserva reservas y un mínimo de cargador para no bloquear el juego.
- Sprint de Historia de unos cuatro segundos continuados con recuperación al descansar; para rearmarlo tras agotarse se necesita soltar y recuperar algo de energía. No se aplica sprint hacia atrás. Los disparos sonoros activan la memoria de los infectados cercanos, con alcance ficticio limitado y atenuación por obstáculos; la valla narrativa y los enemigos fuera de alcance quedan intactos.

## Dónde está

- `noche/armas.gd`: pulsación semiautomática e información de contacto de impacto.
- `noche/partida.gd`: control recuperable, sprint, ruido ficticio, daño/impacto de Historia.
- `noche/noche.gd`: cámara usa el estado angular en Historia, sin cambiar el dibujo de armas.
- `noche/infectados/mordisco.gd`: salud y reacción de los infectados de Historia.
- `noche/impactos.gd`: origen localizado de partículas.
- `noche/historia.gd`, `noche/diario.gd`, `noche/suministros/recogida.gd`: recogida física de equipo, presentación y reintento; reutiliza la malla puramente visual de escopeta de `noche/viewmodel/modelos.gd`.
- `noche/desarrollador.gd`: vista de capítulo tardío equipa el conjunto para poder revisar el escenario sin volver al prólogo.
- Pruebas: `tools/prueba_combate_historia.gd`, `tools/prueba_historia.gd`, `tools/prueba_recogidas_historia.gd`.

## Cómo comprobarlo

Desde Historia, seguir el prólogo sin armas, recoger la pistola, combatir y soltar el gatillo entre disparos. Comprobar que correr no es ilimitado, que en una zona con infectados próximos un disparo puede atraerlos y que no se puede mantener a uno indefinidamente en animación de dolor. Hablar con Inés y después recoger explícitamente los tres objetos visibles de la calle. Probar retirada, ahorro de munición, escalera, cierre de Truco y evacuación.

Pruebas efectuadas en Godot 4.7.2 macOS:

```sh
godot --headless --path . --script res://tools/prueba_combate_historia.gd -- --centro --solo --historia
godot --headless --path . --script res://tools/prueba_historia.gd -- --centro --solo --historia
godot --headless --path . --script res://tools/prueba_armas.gd
godot --headless --path . --script res://tools/prueba_recogidas_historia.gd -- --centro --solo --historia
```

La primera prueba, sobre el Centro real, **0 fallos**: pulsación individual frente a arcade sostenido, sprint y recuperación, conversación sin regalo, tres recogidas reales, munición, daño/altura de contacto, memoria de ruido limitada, recuperación de cámara, reacción leve/fuerte sin cadena interminable y efecto generado una vez. La regresión de armas anterior, 0 fallos. Guardado y carga temporal de la escena real justo tras testimonio, tras recoger sólo escopeta y tras las dos cajas: **0 fallos**, marcas y reservas exactas, sin duplicación ni reaparición de recogidas; archivos temporales eliminados.

El recorrido de Historia llegó hasta el embarque con 27 bajas y vida 100 a la entrada de la azotea; el guion de prueba suelta el gatillo y evita combatir al quedarse sin munición. Conserva dos aserciones no relacionadas y ya documentadas en la revisión anterior (aparición ambiental de Ollerías y número de sanitarios); no se presentan como regresiones nuevas. Pendiente jugar manualmente con ratón, mando y Steam Deck para afinar sensaciones, dificultad y lectura visual de impactos.

## Al integrar

Los nuevos estados de control no cambian paquetes ni claves obligatorias de archivos de partida. Las tres recogidas se añaden al final del catálogo para conservar los índices de suministros previos; la escopeta queda oculta en guardados donde ya está adquirida. No se modifica la portada, el dibujo de armas, la geometría del mapa ni el cadáver/guion narrativo de reanimación. No hay recursos externos. No se sincronizó con GitHub por fallo DNS.

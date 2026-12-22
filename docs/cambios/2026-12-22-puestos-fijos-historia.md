# Puestos fijos de los personajes de Historia

Rama: codex/mountains-escritorio. Integración local, sin commit ni subida.

## Qué cambia y por qué
Historia resolvía los testimonios mediante `nearby(level,point)`, que selecciona el punto más cercano de la red transitable. Con el atrezzo actual de Ollerías, `CocheRojo5` cortaba el acceso al extremo de la calle: Inés aparecía en (20, 0, -58), a unos 40 m de su posición habitual (-6, 0, -88). Ocultando únicamente ese coche en memoria y recalculando el grafo se recuperó la ubicación. Los cambios de desplazamiento menores de 2 m no bastaban.

## Dónde está
- `noche/centro.tscn`: cuatro Marker3D independientes en Centro/PersonajesHistoria (Ines, Lucia, Rafael, AgenteRuiz). Posiciones iniciales correspondientes a los puestos transitables originales. Se ajusta únicamente la Z de CocheRojo5 a -62.86074, sin alterar los demás objetos ni posiciones del diseñador.
- `noche/historia.gd`: los cuatro puestos son exactos, con posiciones alternativas fijas para mapas anteriores sin marcadores. Se avisa en salida si hay obstáculos o no existe un punto de interacción alcanzable en 2.65 m. No se recolocan por la navegación; los demás objetivos continúan con el sistema anterior.
- `tools/prueba_puestos_historia.gd`: verifica los cuatro puntos, la ruta desde el inicio, interacción de Inés y que un vehículo modificado en memoria no altere su ubicación. No cambia la escena de prueba en disco.

## Cómo comprobarlo
Godot 4.7.2: PUESTOS HISTORIA · fallos 0 · Inés (-6, 0, -88) · ruta 38 puntos. La prueba general de Historia recorrió todos los testimonios y llegó a la evacuación; registró dos fallos en aserciones de encuentro/puestos de enemigos (no relativos a la posición de los civiles). No se afirma que toda la campaña esté sin fallos. El rendimiento y la vista de edición en Steam Deck no se probaron. El informe de equipo se ejecutó sobre las referencias locales; no se pudo sincronizar por ausencia de red.

## Al integrar
Guardar y recargar centro.tscn o reabrir el proyecto si el editor estaba abierto. Mover cada marcador de forma independiente desde Centro → PersonajesHistoria. Si se cierra deliberadamente el paso, la posición permanecerá fija pero el jugador podría no poder interactuar; revisar avisos y recorrido cuando se modifique el atrezzo.

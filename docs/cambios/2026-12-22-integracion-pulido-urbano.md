# Integración del pulido urbano y verificación de entrega

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio` (`f591493`).

## Qué cambia y por qué

Se integra la revisión de las calles del Centro con aceras, vados, alcorques, iluminación del atrezzo 3D, verja de San Miguel, señales, charcos, entradas de viviendas y brisa ambiental. Se conservan las ediciones del usuario y no se modifica main. Las notas específicas de cada mejora documentan el alcance, el diseño y las capturas comprobadas.

## Dónde está

Las ocho notas de esta fecha sobre aceras, alcorques, brisa urbana, charcos localizados, atrezzo de árboles y contenedores, portales, señales de tráfico y verja de San Miguel contienen las rutas de archivos y pruebas. Se versionan también los identificadores UID de los nuevos recursos generados por Godot 4.7.2.

## Cómo comprobarlo

Las pruebas específicas y capturas reales en Metal Forward+ están registradas en las notas de cada mejora. El examen de integración `tools/equipo.py comprobar` confirma la estructura de las notas y el diff preparado. En el recorrido general de Historia con `--otro-orden` y `--tactil` se completan los cuatro testimonios y se alcanza la evacuación con las dos aserciones ya observadas (encuentro/aparición de Ollerías y número de puestos de guardia). La prueba de cuerpos informa de cero fallos; el comprobador también señala el aviso de certificados de macOS. El motor construye cuatro tramos de acera, seis rampas, 36 alcorques, 17 señales, 23 charcos y 14 papeles en la escena. El recorrido a Inés mantiene 39 puntos. No se afirma que todas las pruebas de campaña estén sin fallos. Falta medir rendimiento en Steam Deck.

## Al integrar

La configuración explícita de Forward+ permanece intacta. Se excluyen del commit las regeneraciones de importación de texturas antiguas, el guardado automático del proyecto y los cambios de serialización incidentales de recursos. Se mantiene la edición local sin revertirla.

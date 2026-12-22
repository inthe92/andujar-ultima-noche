# Conservación de la edición manual del Centro

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio` (`91b4606`)

## Qué cambia y por qué

Se conserva la versión del mapa que Sebastián estaba editando: nuevos vehículos, ajustes de atrezzo y una hoguera adicional, junto con los nuevos puestos editables de enemigos y de los personajes de Historia. Los cambios manuales no se sustituyeron por una regeneración del mapa.

## Dónde está

- `noche/centro.tscn`: en la raíz, `AmbulanciaSiniestrada3`, `CocheRojo5`, `Furgoneta5` y `Furgoneta6`; en `Centro/Arbolado`, `AmbulanciaSiniestrada` y `CocheRojo2`; en `Centro/Hogueras`, `Hoguera_34`.
- Se mantienen los ajustes de posición o rotación de `CochePolicia3`, `Hoguera9`, `Centro/Arbolado/Ambulancia112`, `Centro/Arbolado/Furgoneta` y `Centro/Hogueras/Hoguera_04`.
- Véanse las notas separadas de puestos editables, personajes fijos, vehículos, hogueras, árboles, sombras y dirección de iluminación de esta fecha.

## Cómo comprobarlo

Abrir Centro en el editor, recorrer Ollerías en Historia y confirmar el acceso a los personajes. En las comprobaciones realizadas tras integrar esta edición y los cambios de hoy, Godot 4.7.2 verificó los cuatro puestos fijos de personajes, el recorrido de 39 puntos hasta Inés y los 18 vehículos de Historia.

## Al integrar

El mapa se guarda tal como existe en esta rama, incluidas las ediciones manuales. Se mantiene la configuración explícita de Forward+ de la rama y se excluyen las regeneraciones de importación de texturas antiguas y los cambios puramente de serialización de recursos que no intervienen en estas mejoras. No se toca main.

Comprobación de entrega: `tools/equipo.py comprobar` valida la estructura de las notas y el diff preparado. Los recorridos generales de Historia (`--otro-orden` y `--tactil`) completan los cuatro testimonios y alcanzan la evacuación, con las dos aserciones ya observadas en la edición actual del mapa: encuentro/aparición de Ollerías y número de puestos de guardia (cinco). La prueba de cuerpos informa de cero fallos; el comprobador también señala el aviso de certificados del entorno macOS. El registro queda explícitamente pendiente de verificar esas aserciones, sin afirmar que todas las pruebas pasan.

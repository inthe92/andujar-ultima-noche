# Integración de las mejoras de la ciudad y San Miguel

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio` · base `f8743b8`

## Qué cambia y por qué

Se reúne el trabajo de la tarde en una revisión de escritorio: faros alineados, niebla rasante, fuego volumétrico revisado, cristales con reflejo y profundidad, toldos, soportales, rótulos, terraza en 3D de Misa de Sie7e, bancos, iluminación de fachada, interior visitable de San Miguel con velas, canalones oxidados, balcones y detalles de servicio y suelo. Se conserva la separación entre Visita e Historia y la rama principal no se modifica.

## Dónde está

Las notas individuales del 22 de diciembre describen los cambios y sus rutas. Se preparan exclusivamente los archivos de código, escenas, materiales, recursos y documentación de estas mejoras; se excluyen las reimportaciones automáticas de otros recursos y las reserializaciones sin cambio funcional. No se incluyen los vídeos de trabajo ni las copias de seguridad.

## Cómo comprobarlo

Godot 4.7.2, Mac M3: 13 pruebas dirigidas de faros, niebla, cristales, interiores, toldos, soportales, terraza, bancos/bebidas, apliques, San Miguel, drenajes, relieve y profundidad, todas con código de salida 0 y cero fallos. La prueba de puestos de Historia conserva la posición de Inés y los 39 puntos de ruta.

Se ejecutó también `tools/equipo.py comprobar`: ambos recorridos completos de Historia alcanzan el embarque con las mismas dos aserciones ya observadas antes de estas mejoras (encuentro/aparición de Ollerías y cinco puestos de guardia). El ensayo de cuerpos informa 0 fallos; el wrapper lo marca como fallo por el aviso de certificados de macOS. No se ocultan ni se cambian dichas pruebas. El rendimiento en Steam Deck queda por evaluar.

## Al integrar

Publicar sólo la rama de escritorio, sin forzar ni mezclar main. Revisar las rutas comunes antes de una futura integración con Alberto, especialmente arquitectura, iluminación, el mapa y la memoria compartida. Los vídeos cinematográficos se entregaron por separado.

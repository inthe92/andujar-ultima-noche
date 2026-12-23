# Rama arcade independiente — La última resaca (nombre provisional)

## Qué cambia y por qué
Separación del prototipo arcade de la campaña Mountains of the Damned. La base conserva todos los recursos y cambios de trabajo del 23 de diciembre, incluidos iluminación, modelos urbanos, caballos, personajes y combate. Se mantienen los archivos originales de Historia en su otra carpeta, sin cambios. No se implementan todavía las oleadas ni se elimina la narrativa del código: será la siguiente fase de diseño, exclusivamente en la rama arcade.

## Dónde está
Rama local `arcade/ultima-resaca` en la copia de trabajo Andujar-Arcade. El origen de la base es `7f2bce8` más los cambios locales documentados del equipo. `project.godot`: nombre provisional y directorio de datos de usuario independiente para evitar mezclar partidas y ajustes con Historia.

## Cómo comprobarlo
Abrir el nuevo proyecto Godot y verificar que carga el mapa actual. Comparar rama, recursos y directorio de partidas. Las pruebas específicas de Historia de la base tienen las incidencias ya documentadas; esta separación no las corrige.

## Al integrar
No mezclar esta rama con main ni con codex/mountains-escritorio. Diseño previsto: sesiones sin duración fija, oleadas, armamento y mejoras, puntuación, humor negro y eventos. No publicar la antigua versión web.

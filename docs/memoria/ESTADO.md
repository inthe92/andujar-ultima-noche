# Estado de partida del equipo

Revisión de referencia del 21 de diciembre de 2026. Comprueba el informe de inicio para conocer los commits posteriores.

| Rama | Qué contiene |
|---|---|
| [codex/mountains-escritorio](https://github.com/inthe92/andujar-ultima-noche/tree/codex/mountains-escritorio) | Mountains of the Damned · The Last Pilgrimage. Campaña individual en Godot 4.7.2, Forward+, portada nativa y guardados en disco. |
| [main](https://github.com/inthe92/andujar-ultima-noche/tree/main) | Base anterior de Andújar con Compatibility. Comparte las instrucciones y la memoria. Antes de integrar el juego completo, revisar los cambios de ambos. |
| gh-pages | Publicación histórica, fuera del desarrollo activo. |

## Último trabajo integrado en escritorio

- Alberto corrigió el brillo de los suministros y la migración de partidas al retirar diez recambios del Centro en [8195e45](https://github.com/inthe92/andujar-ultima-noche/commit/8195e45).
- Sebastián cambió el prólogo de Juego Pelotas y la recogida de la pistola en [63a8835](https://github.com/inthe92/andujar-ultima-noche/commit/63a8835).
- Las farolas de Ollerías de Alberto y el prólogo conviven en [5f48fb8](https://github.com/inthe92/andujar-ultima-noche/commit/5f48fb8). Se conservan las posiciones editadas a mano.
- En [c104738](https://github.com/inthe92/andujar-ultima-noche/commit/c104738) el agente está tendido en 3D y los cuerpos de los humanoides reaccionan al paso. La postura se restablece al cargar.

## Verificación

En Mac M3 se ejecutaron los dos recorridos de Historia hasta el embarque y se comprobó la carga antes y después de recoger la pistola. Las pruebas de Alberto en Windows corresponden a los suministros de la versión previa. Quedan la prueba de la última integración en Windows, Linux y Steam Deck y las mediciones con combate. [Guía técnica de escritorio](https://github.com/inthe92/andujar-ultima-noche/blob/codex/mountains-escritorio/docs/escritorio.md).

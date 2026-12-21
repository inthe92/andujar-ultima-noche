# Enfoque sobre el objeto al recogerlo

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La recogida muestra solo la tecla antes de interactuar. Al confirmar, el objeto queda nítido sobre la vista desenfocada de la calle. La escopeta se presenta al cerrar la conversación de Inés.

## Dónde está

`noche/suministros/recogida.gd`, `noche/medalla/desenfoque.gdshader`, `noche/diario.gd` y `tools/prueba_historia.gd`.

## Cómo comprobarlo

Se revisó la recogida de la pistola en Forward+ y la prueba de Historia verifica la aparición y cierre de la escopeta.

## Al integrar

El shader de pantalla solo está visible durante la presentación. Los avisos de falta de espacio y de llave se conservan.

# Historia sin cruceta en pantalla

**Fecha** · 2026-12-23  
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se oculta la cruz de apuntado y el marcador gráfico de impacto de Historia por petición de Sebastián. Se mantiene la inestabilidad de apuntado y la pose 3D del arma acompaña la deriva de forma más evidente. Se conserva el resto de indicadores e interacciones; Arcade y cooperativo mantienen la cruz de apuntado.

## Dónde está

`noche/noche.gd`, `noche/viewmodel/vista.gd`, `tools/prueba_apuntado_historia.gd`.

## Cómo comprobarlo

Abrir Historia, recoger la pistola y comprobar que el centro de pantalla queda libre durante el combate. En Godot 4.7.2, Forward+ Metal, prueba `prueba_apuntado_historia.gd`: 0 fallos, validación de visibilidad en Historia y Arcade, proyección en horizontal y vertical, inspección de captura real.

## Al integrar

No se modifica la lógica de disparo, los guardados, el catálogo ni los recursos. Se conserva la nota anterior de inestabilidad como histórico; este cambio sustituye su parte de retícula visible. No exportado ni publicado; informe de equipo realizado con DNS no disponible.

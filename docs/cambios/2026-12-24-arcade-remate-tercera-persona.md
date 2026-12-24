# Remate nativo en tercera persona con protagonista propio

## Qué cambia y por qué
Remate de 0,72 segundos en cámara lateral segura, sólo si la patada ya ha resuelto una baja real de un demonio humanoide propio. Usa el modelo fiel al retrato del HUD y las seis poses aisladas sin sustituir el aspecto de la víctima. No añade inmunidad ni altera daño, cadencia, posición, recompensa de la baja o la lógica de fases de los jefes. No se crea un segundo monstruo.

## Dónde está
`noche/arcade/remate_tercera.gd`, atlas `recursos_propios/remate_protagonista/`, integración visual en `arena.gd` y `noche.gd`, evento en `brutal_acciones.gd`, extractor y prueba en `tools/`.

## Cómo comprobarlo
`tools/prueba_remate_tercera.gd` en el mapa Arcade real de Godot 4.7.2: 18 comprobaciones sin fallos. Incluye baja/recompensa real, identidad de víctima, retorno al FPP, pausa, muerte, reinicio, fallback táctil y protección de fases del jefe.

## Al integrar
Sólo Mac/Deck/PC sin táctil (web y móvil conservan FPP); si no hay espacio, el enemigo no es compatible o se acciona otro control, mantiene/restaura primera persona. Sin cambios en Historia ni postprocesado permanente.

# Combate de Historia con peso y recursos físicos
Estado: En revisión
Responsable: Asistente de Sebastián
Rama: codex/mountains-escritorio (local)
Archivos: noche/armas.gd, noche/partida.gd, noche/noche.gd (cámara), noche/infectados/mordisco.gd, noche/impactos.gd, noche/historia.gd, noche/diario.gd, noche/suministros/recogida.gd, noche/desarrollador.gd, tools/prueba_combate_historia.gd, tools/prueba_historia.gd, tools/prueba_recogidas_historia.gd

Seis mejoras de Historia implementadas: semiauto y recuperación, resistencia y reacción, impacto localizado, recogida física de escopeta/balas/cartuchos, sprint dosificado y alerta por disparos. Regresión focal, guardado/carga de recogidas sin duplicación y armas anteriores, 0 fallos. Recorrido Historia llega al embarque; dos aserciones heredadas conocidas persisten. Pendiente validación manual de sensación y Steam Deck. [Nota](../../cambios/2026-12-23-combate-historia-con-peso.md).

23 dic: retícula y apuntado de Historia con deriva, cansancio, daño y recuperación progresiva, sin cambios en Arcade/coop. Prueba focal y gráfica 0 fallos; Historia llega al embarque. [Nota](../../cambios/2026-12-23-apuntado-inestable-historia.md).

23 dic: reacción física estilizada por partes del cuerpo, empujes sin atravesar obstáculos y derribo vivo temporal. Pruebas focales y prólogo correctos. [Nota](../../cambios/2026-12-23-reacciones-localizadas-infectados.md).

23 dic: caída procedural asimétrica y rápida tras feedback de Sebastián; pausa en el suelo y recuperación independiente (3,15 s). Prueba focal Metal 0 fallos; falta valoración manual. [Nota](../../cambios/2026-12-23-caida-infectados-descontrolada.md).

23 dic: muerte por simulación gravitatoria del esqueleto, sin animación prefijada. Prueba focal Metal y captura de caída, 0 fallos; falta validar manualmente en Steam Deck. [Nota](../../cambios/2026-12-23-ragdoll-muerte-infectados.md).

23 dic: cápsulas dinámicas, rodeo y bloqueo de contacto entre infectados. Prueba focal 0 fallos; ruta automática se atascó sin munición frente al último tramo, falta evasión manual. [Nota](../../cambios/2026-12-23-separacion-infectados.md).

23 dic: cofrades peregrinos de 3 m, 170 HP, alcance compensado y radio mayor. Prueba visual y reparto 0 fallos. [Nota](../../cambios/2026-12-23-peregrino-gigante.md).

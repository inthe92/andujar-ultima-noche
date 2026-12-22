# Verja de San Miguel basada en referencias fotográficas
Rama: `codex/mountains-escritorio`.

## Qué cambia y por qué
Se sustituyen los 40 sprites del jardín de San Miguel por módulos de murete tridimensional, cinco hiladas irregulares de ladrillo, zócalo y albardilla rojizos, 27 pilares de piedra con remate y barrotes cuadrados de hierro. Las tres fotografías aportadas sirven de referencia de forma, proporción y material; las medidas son aproximadas. El trazado y los accesos del mapa se conservan, incluso la curva.

## Dónde está
- `Centro/VerjaSanMiguel` en `noche/centro.tscn`: mismos nombres, identificadores y transforms.
- `noche/atrezzo/Calle/VerjaSanMiguel*.tscn/.res`, material compartido y `verja_san_miguel.gdshader`. Cuatro variantes reutilizables; 29.724 triángulos en total. Colisión de caja más acorde al ancho del muro; no se cierra ninguna entrada.
- `tools/modelar_verja_san_miguel.gd` genera las mallas. `noche/objetos.gd` aplica el mapa de calor y `noche/ambiente/luces_cercanas.gd` incluye la verja en las sombras próximas.

## Cómo comprobarlo
Abrir el Centro en Godot o modo Visita. `godot --headless --path . --script res://tools/prueba_verja_san_miguel.gd -- --centro --visita`: 40 tramos, 27 pilares, seis huecos de acceso verificados, 0 fallos. Prueba gráfica Metal Forward+ en Mac: 0 fallos, materiales y curva visibles; captura de detalle auxiliar sin niebla rasante. `prueba_puestos_historia.gd -- --centro --solo --historia`: 0 fallos, Inés en su posición, ruta de 39 puntos. Rendimiento Steam Deck no medido.

## Al integrar
Última referencia remota conocida f591493; no se pudo sincronizar por DNS. Integrar las cuatro variantes y los recursos compartidos sin sustituir el resto de vallas del mapa. Preservar las ubicaciones de ambos colaboradores. No modifica la iglesia interior.

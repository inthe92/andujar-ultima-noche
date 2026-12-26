# Memoria compartida de Sebastián y Alberto

Esta carpeta reúne lo que ambos desarrolladores necesitan al retomar el proyecto. El contexto viaja con Git. Los cambios locales de otro equipo solo se conocerán cuando se publiquen. La [rama de escritorio](https://github.com/inthe92/andujar-ultima-noche/tree/codex/mountains-escritorio) contiene la campaña actual.

| Para saber… | Consultar |
|---|---|
| Cómo está Andoomjar (Arcade) y qué falta | [Relevo](RELEVO-ARCADE.md) · [Prompts pendientes](PROMPTS-PENDIENTES.md) |
| Qué versión arrancar y qué se ha probado | [Estado](ESTADO.md) |
| Quién trabaja en cada zona y qué queda pendiente | [Tareas](TAREAS.md) · [Próximos pasos](ROADMAP.md) · [Incidencias](BUGS.md) |
| Qué script controla cada sistema | [Arquitectura](ARQUITECTURA.md) |
| Qué aspecto y sonido conservar | [Arte](ARTE.md) |
| Qué sabe el jugador en cada misión | [Historia](LORE.md) |
| Por qué se tomó una decisión | [Decisiones](DECISIONES.md) |
| Qué modificó una entrega concreta | [Notas por cambio](../cambios/) |

## Antes de tocar un archivo

Desde la raíz, ejecuta `python3 tools/equipo.py inicio noche/centro.tscn noche/relato.gd` con las rutas previstas. En Windows puedes usar `py -3` en lugar de `python3`. Consulta las notas, tareas y diferencias que muestre. Este comando actualiza referencias de Git sin cambiar de rama ni mezclar archivos. Si falla la red, identifica la última revisión conocida y declara que estás trabajando sin sincronizar.

1. Comprueba en qué rama existe la función que vas a cambiar. Elige la base de trabajo con el otro desarrollador si hay dudas. Para aislar un cambio puedes crear una rama corta a partir de la versión actualizada.
2. Para trabajos simultáneos, crea o actualiza una [ficha de tarea](TAREAS.md) y publícala en tu rama cuando estés autorizado. La otra persona podrá verla antes de que el código esté listo. Si coincide un archivo, revisa los nodos y funciones afectados. Dos cambios en el mismo archivo pueden ser compatibles.
3. Edita, prueba y añade una nota por cambio en el mismo commit. Actualiza únicamente las páginas afectadas. Conserva la nota histórica aunque la decisión cambie.
4. Tras preparar los archivos con Git, ejecuta `python3 tools/equipo.py comprobar`. Para probar la campaña directamente usa `python3 tools/equipo.py pruebas`. Define la variable de entorno `GODOT` si el ejecutable no está en PATH.
5. Antes de publicar, repite el informe de inicio. Si hay avances en la misma rama, compáralos y conserva las ediciones de ambos. Al terminar enlaza el commit, la nota, la rama y cualquier prueba pendiente.

Las fichas y los avisos no bloquean archivos. Un cambio de otra persona en su disco o en un remoto distinto queda fuera del informe.

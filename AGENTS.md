# Mountains of the Damned · The Last Pilgrimage

El usuario trabaja en español. Este repositorio contiene el FPS independiente en Godot 4.7.2 con el renderizador Forward+. El contexto del encargo, sus cambios de dirección y los criterios visuales están en [docs/encargo.md](docs/encargo.md). Consulta también [README.md](README.md) para ejecutar las pruebas y exportar el juego.

- Abre `project.godot`. La escena principal es `noche/portada/inicio.tscn`. El mapa se puede inspeccionar en el editor 3D con `noche/centro.tscn`, y el modo Travesía arranca en `noche/noche.tscn`.
- El cooperativo usa la simulación autoritativa de `noche/partida.gd`. Mantén coherentes el anfitrión, el cliente y Travesía cuando cambies ataques, controles o armas. Conserva los presupuestos de proyectiles, sprites y paquetes de los modos anteriores.
- Consulta el estado del repositorio antes de editar. Conserva las modificaciones del usuario y verifica la versión en Godot. Usa capturas reales en el motor para juzgar cambios visuales. Prueba los controles en vertical y horizontal cuando la modificación los afecte.
- El objetivo actual es escritorio nativo para Windows y Linux x86_64 y macOS con Apple Silicon. Consulta docs/escritorio.md. La publicación web ha quedado archivada por decisión del equipo.
- El repositorio público es [inthe92/andujar-ultima-noche](https://github.com/inthe92/andujar-ultima-noche). Usa `Jugar.bat` en Windows y `Jugar.command` en macOS. La Historia es individual.

## Andoomjar (Arcade)

En la rama `arcade/ultima-resaca`, empieza por [el relevo](docs/memoria/RELEVO-ARCADE.md): estado, pendientes, decisiones y herramientas. Arcade sí se publica en la web.

## Registro de cambios para ambos equipos

- Antes de editar, comprueba la rama, el estado de Git y las notas recientes de [docs/cambios](docs/cambios/). Lee las que afectan a tu tarea. Confirma en el código qué cambios están presentes en tu rama.
- Cada cambio debe llevar su propio archivo Markdown en español dentro de `docs/cambios/`, en el mismo commit que la implementación. Esto incluye arreglos, mapas, recursos, ajustes, documentación e integraciones con resolución de conflictos. Separa los cambios independientes en notas distintas.
- Usa [la plantilla](docs/cambios/PLANTILLA.md) y un nombre único como `AAAA-MM-DD-tema-breve.md`. Si el nombre ya existe, concreta el tema o añade un sufijo. Conserva las notas anteriores.
- Explica qué cambió y por qué, la rama de origen, los archivos y nodos afectados, cómo probarlo, los resultados reales, las implicaciones para otras ramas y lo pendiente. Si no hiciste pruebas, indícalo. Evita datos privados y rutas locales de usuario.
- Antes de subir, comprueba con `git diff --cached --name-status` que cada cambio tenga su nota. Al entregar, enlaza las notas nuevas. Una integración que solo incorpora commits ya documentados conserva sus notas.

## Memoria compartida de Sebastián y Alberto

- Al empezar ejecuta `python3 tools/equipo.py inicio` desde la raíz con las rutas previstas como argumentos. En Windows puedes usar `py -3`. Consulta [Estado](docs/memoria/ESTADO.md), [Tareas](docs/memoria/TAREAS.md) y las páginas relacionadas de la [memoria](docs/memoria/). Si falla la red, indica la última revisión conocida y vuelve a comprobarla antes de publicar.
- Revisa los avisos de coincidencia. Para trabajo simultáneo usa una ficha por tarea con el responsable, la rama, los archivos y los nodos afectados. Conserva los cambios de ambos. Actualiza solo las páginas y fichas que cambien, con su nota.
- Tras preparar el commit ejecuta `python3 tools/equipo.py comprobar`. Si es necesario define GODOT con la ruta al ejecutable. Revisa las notas manualmente y los resultados de las pruebas. Antes de publicar repite el informe de inicio, integra los avances compatibles de la misma rama sin forzar la subida y mantén la separación de las ramas.

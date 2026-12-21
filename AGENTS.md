# Mountains of the Damned · The Last Pilgrimage

El usuario trabaja en español. Este repositorio contiene el FPS independiente en Godot 4.7.2 con el renderizador Forward+. El contexto del encargo, sus cambios de dirección y los criterios visuales están en [docs/encargo.md](docs/encargo.md). Consulta también [README.md](README.md) para ejecutar las pruebas y exportar el juego.

- Abre `project.godot`. La escena principal es `noche/portada/inicio.tscn`. El mapa se puede inspeccionar en el editor 3D con `noche/centro.tscn`, y el modo Travesía arranca en `noche/noche.tscn`.
- El cooperativo usa la simulación autoritativa de `noche/partida.gd`. Mantén coherentes el anfitrión, el cliente y Travesía cuando cambies ataques, controles o armas. Conserva los presupuestos de proyectiles, sprites y paquetes de los modos anteriores.
- Consulta el estado del repositorio antes de editar. Conserva las modificaciones del usuario y verifica la versión en Godot. Usa capturas reales en el motor para juzgar cambios visuales. Prueba los controles en vertical y horizontal cuando la modificación los afecte.
- El objetivo actual es escritorio nativo para Windows y Linux x86_64 y macOS con Apple Silicon. Consulta docs/escritorio.md. La publicación web ha quedado archivada por decisión del equipo.
- El repositorio público es [inthe92/andujar-ultima-noche](https://github.com/inthe92/andujar-ultima-noche). Usa `Jugar.bat` en Windows y `Jugar.command` en macOS. La Historia es individual.

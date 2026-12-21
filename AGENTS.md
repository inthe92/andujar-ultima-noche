# Andújar · Última noche

El usuario trabaja en español. Este repositorio contiene el FPS independiente en Godot 4.7.2 con el renderizador Compatibility. El contexto del encargo, sus cambios de dirección y los criterios visuales están en [docs/encargo.md](docs/encargo.md). Consulta también [README.md](README.md) para iniciar el juego y ejecutar las pruebas.

- Abre `project.godot`. La escena principal es `noche/arena.tscn`. El mapa se puede inspeccionar en el editor 3D con `noche/mapa_editable.tscn`, y el modo Travesía arranca en `noche/noche.tscn`.
- El cooperativo usa la simulación autoritativa de `noche/partida.gd`. Mantén coherentes el anfitrión, el cliente y Travesía cuando cambies ataques, controles o armas. Conserva los presupuestos de proyectiles, sprites y paquetes para escritorio y móvil.
- Consulta el estado del repositorio antes de editar. Conserva las modificaciones del usuario y verifica la versión en Godot. Usa capturas reales en el motor para juzgar cambios visuales. Prueba los controles en vertical y horizontal cuando la modificación los afecte.
- El repositorio público del proyecto es [inthe92/andujar-ultima-noche](https://github.com/inthe92/andujar-ultima-noche). El desarrollo continúa en Godot de escritorio. Usa `Jugar.bat` en Windows y `Jugar.command` en macOS. La Historia es individual. Se ha retirado la publicación web automática.

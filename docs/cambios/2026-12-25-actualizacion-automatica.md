# Actualización automática en PC, Steam Deck, Mac y Android

- Fecha: 2026-12-25
- Rama: `arcade/ultima-resaca`

## Qué cambia y por qué

Seba pide que las aplicaciones se actualicen solas. Además, el cooperativo necesita que todos lleven la misma versión.

- En la portada el juego mira si hay una versión nueva en la web del juego. En PC, Mac y Steam Deck la baja sola; en Android avisa y espera a que se pulse, para no gastar datos.
- Baja por trozos, sigue por donde iba si se corta y se para durante el combate y el cooperativo.
- Cuando está lista sale REINICIAR CON… arriba a la derecha. Si no se pulsa, entra al abrir el juego la próxima vez.
- AJUSTES > ACTUALIZAR: SOLA, AVISAR o NUNCA. La versión se lee al pie de la portada.
- No toca la carpeta de instalación, así que no hace falta permiso de administrador ni volver a firmar. Los guardados no se tocan. Sólo se piden archivos: no se envía nada.
- Seguridad: sólo acepta archivos de la web del juego y comprueba su SHA-256. Quien controle la cuenta de GitHub o la de Cloudflare puede publicar actualizaciones: conviene tener la verificación en dos pasos en ambas.
- Si una actualización no llega a la portada tres veces seguidas, se vuelve a la versión instalada y esa no se ofrece más.

La beta 7 de Android y los paquetes anteriores a la Beta 8 no lo llevan: hay que instalar la Beta 8 a mano una vez.

## Dónde está

- `noche/actualizar/carga.gd`: autoload que carga la actualización encima. Es lo único que una actualización no puede cambiar.
- `noche/actualizar/actualizador.gd`: búsqueda, descarga y botón.
- `tools/arcade_web/descargas.py`: parte los archivos y escribe `version.json`.

## Publicar una versión nueva

Este apartado cambió el mismo día: ahora sale de la web y no de GitHub. Los pasos están en `2026-12-25-descargas-en-la-web.md`.

Si cambia la versión de Godot, o algo de `project.godot`, no basta el paquete: hay que bajar la versión entera. Al cambiar de Godot el juego lleva a la página de descarga.

## Cómo comprobarlo

1. `tools/prueba_arcade_actualizar.gd`: ficha falsa, corte a medias, archivo alterado y versión fallida.
2. De punta a punta con exportaciones de Linux: descarga, botón de reinicio, versión nueva en marcha, paquete roto y vuelta atrás.
3. Capturas del juego exportado en apaisado y vertical.
4. Pendiente: Windows, macOS, Android y Steam Deck reales.

## Al integrar

`project.godot` estrena autoload (`Carga`), `config/version` y `andoomjar/numero`. Al desarrollar y en la web no hace nada.

# Relevo de Andoomjar (Arcade)

Para retomar el juego en una conversación nueva. Es la foto del **26 de diciembre de 2026** en la rama `arcade/ultima-resaca`. Lo que ya está hecho se cuenta en [las notas de cambios](../cambios/); aquí va lo que no se ve en el código. Actualiza este documento al cerrar cada tema.

**Andoomjar: Una romería infernal** se juega en <https://andujar-ultima-noche.pages.dev/> y se descarga para Windows, Linux y Steam Deck, Mac y Android. `AGENTS.md`, `ESTADO.md` y `DECISIONES.md` hablan sobre todo de la campaña de escritorio: donde digan que la web está archivada, eso no vale para Arcade.

## Cómo está cada cosa

Publicada la **Beta 11** el 26 de diciembre de 2026 y anunciada en Reddit. La siguiente es la 12. Hay trabajo en marcha que no se cuenta aquí porque el repositorio es público: Sebastián tiene el documento; pídeselo.

| Tema | Estado |
|---|---|
| Plaza de España y Puente Romano | Terminados. Veinte oleadas cada uno |
| La Subida (mapa 3) | Tramo de prueba de cuatro oleadas, abierto a todos como «En pruebas». [A pie](../cambios/2026-12-26-la-subida-a-pie.md), con barricadas, lava que sube, [carretas kamikaze y barriles rodando](../cambios/2026-12-26-carretas-kamikaze.md). Sin publicar todavía |
| El Santuario (mapa 4) | Se juega. Se abre al completar Plaza y Puente. Faltan el monumento y los muretes blancos |
| Windows, Linux, Steam Deck y Mac | Se generan solos al publicar y las copias instaladas se actualizan al abrirse. Linux y Steam Deck son [la misma edición](../cambios/2026-12-26-una-edicion-linux-y-deck.md); las copias viejas de Deck se actualizarán con la Beta 12 |
| Idiomas | Español e inglés en el juego y la web ([nota](../cambios/2026-12-26-ingles.md)). Todo texto nuevo necesita su inglés en `noche/idioma/ingles.gd` o en `tools/arcade_web/idiomas.js`. Historia, sólo en español |
| Android | [Beta 9 preparada](../cambios/2026-12-26-android-beta-9.md). Sólo puede firmarla Sebastián en su Mac. Hasta que la suba, la web ofrece la beta 7 y lo dice; después hay que publicar la web para que salga. La beta 9 no lleva el inglés: hará falta otra |

## Lo que falta, por orden

1. **La Subida gusta:** «puede ser el mejor mapa que hemos hecho». La lava y el ataque por los dos lados no se tocan. El [Trepador](../cambios/2026-12-26-trepador.md) ya está, también en el Puente. También el [Tonelero, el Carretero y el Jabalí](../cambios/2026-12-26-cuadrilla.md). Y su jefe final, el [Fogonero](../cambios/2026-12-26-fogonero.md) (nombre provisional). Falta que Sebastián pruebe todo esto y las carretas kamikaze.
2. **La Subida completa:** veinte oleadas, cada una un tramo de carretera: salida de Andújar con las carretas, ermita de San Ginés, puente viejo del Jándula en Lugar Nuevo, las curvas con el Santuario cada vez más grande, y la última cuesta. Un jefe en cada parada, antes de que reviente la barricada. Al terminarla, darle `id` en `noche/arcade/mapas.gd`: el Santuario volverá a pedir los tres mapas y hay que decidir si se respeta a quien ya lo abrió.
3. **Santuario:** monumento de unos 25 m en (-1,5, 23), mirando a -x: base de 2,4 m con escalinata entre dos alas inclinadas, pedestal de 2,1 m con relieve blanco y sillares de granito rojizo, y unos 20 m de piedra blanca que se afina, con velo, cara, manos, rueda de hierro con cruz, figura alada de bronce oscuro y corona de puntas. El arma que hay delante pasa a (-6, 23). Muretes blancos de 3,2 × 0,9 × 0,55 m con huecos de 0,9 m por el lado exterior de la carretera, con colisión. La geometría se puede hacer ya en `santuario.gd` y `santuario_obra.gd` (`virgen`); las texturas esperan sus láminas.
4. **Protagonista:** antebrazos tatuados que se encienden con la racha o a punto de morir (primero, el prompt con sus propias manos), armas reliquia con los mismos signos y frases secas al limpiar oleada.
5. **MalaSangre Estudios:** cuando llegue el logo, quitar el verde y ponerlo en el arranque, los créditos, la web y el icono.
6. **DLSS en Windows:** Sebastián aceptó la licencia el 26/12/2026. Hay que montar el complemento (sólo escalado: generar fotogramas pide una RTX 40 y ellos tienen una 3070 y una 3090), mostrar la marca oficial de NVIDIA en arranque y créditos y avisarles antes de vender el juego. Los tres sistemas comparten el mismo `.pck`, así que va en archivos aparte. No subir el SDK al repositorio.
7. **Sin probar en aparatos reales:** instalador e imágenes en una Steam Deck, trazado de rayos (calidad SUPREMA; pedir la línea que sale al pie de Ajustes) y Android en un móvil.
8. **Más adelante:** estudio de dificultad, seta de la bomba, eclipse, resto de láminas del Santuario, tráiler nuevo, que una persona nativa repase el inglés y quitar los 2 px que la web en inglés se sale en pantallas de 320 px. Para poder quitar la licencia de Freedoom hay que sustituir los sonidos de armas y el gesto de provocar.

Los encargos de imágenes pendientes están en [Prompts pendientes](PROMPTS-PENDIENTES.md).

## Dos conversaciones a la vez

Desde el 26 de diciembre trabajan dos en esta rama y Sebastián ha pedido que se pongan de acuerdo. Si tocas lo de la otra, que sea poco y dilo en tu nota.

- **Mejoras y dificultad:** `bendiciones.gd`, `balas_rotas.gd`, `desbloqueos.gd`, `taberna.gd`, `mejora.gd`, `actos.gd` y `tools/simular_arcade.gd`.
- **Mapas y versiones:** `subida*.gd`, `cuesta.gd`, `barricada.gd`, `carretas_rivales.gd`, `rodantes.gd`, `trepador.gd`, `cuadrilla.gd`, `fogonero.gd`, `caldera.gd`, `puente*.gd`, `santuario*.gd`, `terreno.gd`, `mapas.gd`, web, descargas y paquetes de PC y Mac.
- **De las dos:** `director.gd`, `arena.gd`, `partida.gd`, `ingles.gd`, `tools/equipo.py` y este relevo. Cambios pequeños, subidos pronto; antes de cada subida, `git fetch` y `git rebase`. Nunca forzar.
- **Publicar:** con el permiso de Sebastián y después de traerse lo de la otra. Decidido el 26 de diciembre: la Beta 12 sale de una vez, cuando la otra conversación termine lo que tiene entre manos, con los mapas nuevos, los demonios, la dificultad ya nivelada y todo el diseño. Hasta entonces, subir sin publicar. Quien acabe el último avisa a Sebastián; La Subida tiene que estar entera y medida antes.
- La carreta del jugador ya no existe: `director.carreta` es `director.cuesta`. La dureza de las carretas enemigas sale de `director.dureza()`; La Subida lleva su propio número de demonios y su ritmo (`GENTIO` y `VENTANA`, en `subida.gd`).
- **Para medir la dificultad:** Santuario y Puente no van a cambiar de oleadas ni de reglas, pero el Puente tiene desde el 26 de diciembre un enemigo nuevo, el Trepador. La Subida, sí: mejor no medirla hasta que tenga las veinte oleadas.

## Lo que ha decidido Sebastián

- **Es un Doom:** no se pausa la acción. Las armas, «más rotas cada vez». Se dice «mejora», no «premio».
- **Mapas:** cada uno tiene sus veinte oleadas y se elige al empezar. No 1:1: reconocible y divertido. Google Maps y Street View, sólo para mirar; nunca en el repositorio. Cuando un mapa esté en 3D, enseñárselo antes de seguir.
- **Arte:** las texturas las genera él con Gemini (Nano Banana) a partir de nuestros prompts. No rediseñar su arte ni inventar fotogramas. Las láminas completas se quedan en local; al repositorio van los recortes.
- **Protagonista:** un salvador demoníaco, «no el más santurrón», entre Constantine y el Doom Slayer. Hombre con capucha verde oliva, ojos encendidos y antebrazos tatuados.
- **La Subida:** a pie y en primera persona, sin carreta propia. Las carretas son enemigas y vienen siempre de frente, cuesta abajo. La lava va subiendo. Los demonios putean con lo que tengan a mano, pero nada mata a la primera. Con calma, sin caos visual.
- **Presentación:** se anuncia como roguelike de disparos.
- **Contenido:** sólo de Andújar. Sin basura por el suelo ni niños como objetivo. Textos sagrados, con respeto.
- **Técnica:** 90 FPS fijos en Steam Deck, los efectos en todos los sistemas y sin HDR.
- **No:** música comercial de Doom, partidas simuladas con IA en el tráiler ni subir nada a YouTube. El himno se hizo con el plan gratuito de Suno, que no permite uso comercial.

## Cómo trabajar con él

- En español, claro y corto. Suele seguirlo desde el móvil: enseñarle capturas.
- **Publicar la web pide su permiso cada vez.** El 26/12/2026 pidió esperar: no publicar nada hasta que él lo diga. Se publica con un commit cuyo mensaje lleve `[publicar arcade]`; tarda unos diez minutos.
- **Al publicar, subir `config/version` y `andoomjar/numero` en `project.godot`.** Sin eso las copias instaladas no se enteran.
- **Antes de publicar, pasar también** `node --test tools/arcade_web/prueba_carga.mjs tools/arcade_web/prueba_gyro.mjs tools/arcade_web/prueba_descargas.mjs`. La publicación las exige y `taller.py` no las incluye.
- No tocar `main`. No pedir ni mostrar claves o contraseñas: la firma de Android la hace él.
- Pidió el repositorio privado. Tiene que cambiarlo él en GitHub, y **antes hay que publicar una vez** con [lo que ya está preparado](../cambios/2026-12-26-listo-para-privado.md) y comprobar la descarga de Android. En privado hay unos 2.000 minutos de Actions al mes; cada publicación gasta diez.

## Herramientas

`tools/taller/taller.py` monta todo en un Linux sin pantalla y trabaja sobre una copia:

```sh
python3 tools/taller/taller.py preparar            # una vez
python3 tools/taller/taller.py pruebas             # las 109 suites, unos 6 minutos
python3 tools/taller/taller.py pruebas arcade_subida
python3 tools/taller/taller.py captura cuesta      # La Subida, momento a momento
FOTOS=1 python3 tools/taller/taller.py captura a_pie
PARTE=menus python3 tools/taller/taller.py captura ingles   # o PARTE=pelea
python3 tools/taller/taller.py web                 # exporta la web y entra en La Subida
```

`cuesta.gd` y `a_pie.gd` sirven de modelo para otras capturas: el dibujo se apaga con `RenderingServer.render_loop_enabled` y sólo se enciende para la foto; sin gráfica, si no, no acaban. Ninguna prueba de aquí mide FPS reales.

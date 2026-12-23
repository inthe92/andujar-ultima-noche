# Pistola de Arcade a partir de la animación propia en vídeo

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
La grabación de pantalla aportada por Sebastián presenta una animación de videojuego sobre fondo blanco. Sus 6,066 segundos contienen un ciclo repetido de reposo, destello, retroceso y recarga. Se seleccionan 18 fotogramas auténticos a partir de muestras de 25 por segundo, en su orden visual. Se sustituye únicamente la presentación 2D de la pistola: reposo, tres poses de tiro, trece de recarga y una de vuelta a preparación. En el disparo la fuente enlaza inmediatamente con la recarga; el juego vuelve al reposo al terminar el tiro y muestra las otras poses sólo durante la recarga.

El área de animación original mide 512×288 dentro de una captura de 512×1112. La interfaz del móvil queda excluida, fondo casi blanco a alfa, núcleo luminoso preservado y humo parcialmente transparente. Proyección constante 320×168 por nearest-neighbor, con ancla de los antebrazos; sin interpolar ni dibujar detalles nuevos. El resto de conjuntos de armas conserva sus entradas y PNG. Sin cambios de simulación, cadencia, munición, control, sonido ni daño.

## Dónde está
`noche/arcade/recursos_propios/armas/pistola/` y entrada `pistola` en `armas_propias.json`. La grabación original permanece en `recursos_propios/fuentes/arma-pistola-video.mp4`, carpeta privada ignorada y excluida del export. Se añaden `tools/extraer_pistola_video.swift` (AVFoundation) y `tools/importar_pistola_video.py`.

## Cómo comprobarlo
Regenerar esta pistola con `python3 tools/importar_pistola_video.py --install` y la grabación original privada. El script genérico de las hojas antiguas conserva su función histórica; no usarlo para regenerar esta pistola. La extracción también acepta `--frames` con los PNG numerados ya decodificados.

QA de todos los fotogramas: `/tmp/andujar-pistola-video-qa.png`. CRC, dimensiones, offsets, referencias de estado y manifiesto de los demás conjuntos comprobados. `godot --headless --path . --script tools/prueba_arcade_pistola_video.gd -- --arcade --solo` verifica disponibilidad de los 18 frames por ResourceLoader, entrada normal con ratón, disparo, recarga por R y reposo final; registrada en `tools/equipo.py`. Godot 4.7.2: 0 fallos headless y 0 fallos con Metal Forward Mobile en Mac Apple M3. Capturas: `/tmp/arcade-pistola-video-reposo.png`, `/tmp/arcade-pistola-video-destello.png`, `/tmp/arcade-pistola-video-recarga.png`. El contorno de la estrella del fogonazo se refinó tras la captura para conservar mejor su resplandor interior. Móvil web y Steam Deck pendientes de prueba física; no es una medición de FPS.

## Al integrar
Son únicamente sprites PNG y sus importaciones; no requiere reproductor de vídeo dentro del juego ni transferencia del vídeo fuente al export. Copiar la grabación a la carpeta ignorada del checkout principal si se quiere regenerar desde allí. Se conserva el resto del arte. No se toca Historia.

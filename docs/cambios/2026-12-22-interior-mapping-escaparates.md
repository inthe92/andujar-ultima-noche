# Interiores aparentes detrás de los cristales
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Se incorpora una primera prueba de interior mapping inspirada en la técnica publicada por Joost van Dongen (https://joostdevblog.blogspot.com/2018/09/interior-mapping-real-rooms-without.html). El shader calcula la intersección del rayo de cámara con paredes, techo, suelo y muebles virtuales; al desplazarse, los mostradores, mesas, estanterías y lámparas aparentan estar detrás del cristal. Hay una variante de cafetería y otra de comercio. Se mantiene la textura exterior, marcos, persianas cerradas y ventana superior, además del reflejo de vidrio previo. Se amplía la máscara de los escaparates de café hasta el final de los paños reales para evitar superponer una parte de la antigua imagen plana.

Afecta a los escaparates de comercio y café del atlas Centro (paneles 1, 3 y 7). No es un interior transitable, no añade geometría ni luces de escena. Se atenúa con la distancia entre 19 y 27 m. Control Atmosfera → Cristales → Interiores cristales (0–1, predeterminado 0.88).

## Dónde está

Archivos: noche/interiores.gdshaderinc, noche/fachada.gdshader, noche/ambiente/{dispersion,luces_cercanas}.gd, tools/mascaras_cristales.py y andujar/materiales/centro_cristales.png, tools/prueba_interiores.gd.

## Cómo comprobarlo

Pruebas: Godot 4.7.2, headless y Metal Forward+, 0 fallos. Capturas con/sin efecto en dos ángulos y grabación nativa de 6 s, 960 × 540, 24 FPS. Medición corta a cámara fija cerca de los cristales (120 muestras por estado, alternados): medianas sin efecto 16.678/16.704 ms, con efecto 16.678/16.652 ms. No hubo caída observable, pero la medición puede estar limitada por la frecuencia de presentación y no demuestra coste GPU ni rendimiento Steam Deck. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

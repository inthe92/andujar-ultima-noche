# Ilustraciones FPP con mayor detalle original

## Qué cambia y por qué

Recupera píxeles existentes en las fuentes privadas de Sebastián, sin agrandar los PNG anteriores ni modificar fases, anclas o tamaños lógicos de las armas. Escopeta y fusil pasan del 42 % al 84 % de muestreo de las hojas 2048×1152; sus ocho recortes tienen aproximadamente el doble de resolución lineal (cuatro veces los píxeles). Los 18 recortes de pistola vuelven al 100 % del fotograma grabado, que tiene una ventana de 512×288 dentro de un vídeo 512×1112, desde el anterior muestreo del 62,5 %. No se inventan píxeles de detalle.

| Arma | Anchuras PNG anteriores | Anchuras finales | Fuente |
|---|---:|---:|---|
| Pistola | 86–243 | 138–389 | Vídeo original, muestra nativa |
| Escopeta | 87–112 | 174–224 | Hoja 2048×1152 |
| Fusil | 79–105 | 158–210 | Hoja 2048×1152 |
| Motosierra | 202–214 | sin cambios | Hoja 2048×1152 |
| Desbrozadora | 231 | sin cambios | Hoja 2048×1152 |
| Lanzacohetes | 212 | sin cambios | Hoja 2048×1152 |
| Doble | 78–110 | sin cambios | Miniatura 640×360 |

No es posible recuperar más detalle real de la doble a partir de esa miniatura: hace falta su hoja original en resolución superior. Los recursos de motosierra, desbrozadora y lanzacohetes ya utilizaban densidad 2–3 y una proporción alta de sus fuentes. La suma teórica de RGBA de las 66 texturas de las siete armas es 15,26 MiB (antes 10,18 MiB, +5,08 MiB si todas se cargan). No aumenta el número de dibujos, llamadas ni texturas activas por fotograma. Mantiene el filtro artístico existente y la retícula, el feedback, la escala del HUD y las secuencias.

## Dónde está

- `noche/arcade/recursos_propios/armas/{pistola,escopeta,fusil}/`: 34 PNG recuperados de las fuentes.
- `noche/arcade/recursos_propios/armas_propias.json`: densidades y rectángulos lógicos.
- `tools/importar_armas_propias.py`, `tools/importar_pistola_video.py`: extracción reproducible de fuentes propias.
- `noche/arcade/vista_brutal.gd`: dibujo genérico sensible a densidad y recorte UV exacto sin desplazar el arma.

## Cómo comprobarlo

Godot 4.7.2, `--headless --path . --script tools/prueba_arcade_fpp_hd.gd -- --centro --arcade --solo --freedoom` y `--script tools/prueba_arcade_pistola_video.gd`: cero fallos. La segunda verifica la animación real desde entradas del juego. En Compatibility OpenGL sobre Metal, la prueba FPP abre Centro, equipa las tres armas y captura reposo y destello a 1280×720, cero fallos. Capturas `/tmp/arcade-hd-{pistola,escopeta,fusil}-{reposo,destello}.png`. Plancha original abstraída `/tmp/arma-escopeta-fusil-qa.png` y `/tmp/andujar-pistola-video-qa.png`. No se ha medido el rendimiento sostenido de un dispositivo móvil físico.

## Al integrar

Mantener las fuentes privadas fuera del repositorio y las exportaciones. Las texturas densas conservan los tamaños lógicos previos y son compatibles con iconos proporcionales. No modificar ni reemplazar el atlas de armas de suelo, los enemigos ni la simulación.

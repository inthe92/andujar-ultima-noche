# Hogueras con llama, humo y brasas en movimiento

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio` (copia local de Andujar-Escritorio)

## Qué cambia y por qué

Las hogueras existentes usan un shader exclusivo que dibuja un núcleo incandescente, lenguas irregulares ascendentes, hollín en movimiento y chispas. El fuego se orienta hacia la cámara, permanece anclado al pie de cada objeto y conserva su tamaño, posición y condición de aparición. Emite valores HDR para aprovechar el halo y el glow ya presentes. La luz cálida que parpadea en fachadas sigue el sistema de iluminación existente; no se añade una luz completa ni un sistema de partículas por hoguera. La cuadrícula y la cadencia visual mantienen el estilo retro.

## Dónde está

- `noche/objetos/Hoguera.tscn` conserva el mismo nodo Sprite3D y sus propiedades de escala y visibilidad.
- `noche/objetos/hoguera_viva.gdshader` incluye parámetros editables de intensidad, humo y velocidad.
- `noche/fuego.gdshader` queda intacto para los demás usos (bengalas y Travesía). No cambia el mapa, la niebla, ni la lógica de aparición de Historia.

## Cómo comprobarlo

Abrir `noche/objetos/Hoguera.tscn` en el editor 3D o `noche/centro.tscn` y jugar hasta que aparezcan las hogueras. Mirar desde dos ángulos y confirmar que las llamas quedan ancladas al suelo y no atraviesan paredes. Revisar la lectura de la calle en Steam Deck antes de aumentar la intensidad.

## Al integrar

Cambios locales, sin commit ni push. La escena reutilizable se reemplaza una sola vez; no duplica las hogueras colocadas manualmente.

Prueba realizada en Godot 4.7.2 del Mac: `--headless --path . --script res://tools/prueba_hoguera_viva.gd -- --centro --visita` muestra `HOGUERA VIVA · OK · 35 objetos`. El intento de abrir una segunda instancia gráfica desde el proceso de prueba terminó antes de renderizar; queda pendiente la comprobación visual en el editor, la compilación gráfica efectiva y el rendimiento en Deck.

## Revisión: volumen 3D real

Tras la aclaración del usuario, el efecto deja de ser un billboard visible. La raíz Sprite3D queda como anclaje invisible por compatibilidad con los tamaños y halos existentes; un BoxMesh hijo contiene un medio 3D ray-marched con ruido tridimensional, llamas y humo que se pueden ver desde ángulos distintos. El shader recorta el recorrido contra la profundidad opaca de la escena. El coste se limita a 16 pasos por píxel (ajustables entre 8 y 24) y a 45 metros de visibilidad. Sin luces dinámicas adicionales ni modificación de los nodos del mapa. El script de anclaje actualiza el volumen al editar pixel_size. Pendiente comprobar rendimiento Deck.

Prueba de la revisión volumétrica: Godot 4.7.2 en Mac carga los 35 objetos y verifica que todos tengan BoxMesh tridimensional con altura correcta, y que el material del anclaje descarte todos sus píxeles. La prueba termina con `HOGUERA VIVA · OK`. Falta comprobar el render gráfico y el rendimiento en la Deck.

## Comprobación visual y alternativa

Se verificó en el Mac, Godot 4.7.2 con Metal/Forward+, el render real de la escena de Ollerías en visita libre desde dos ángulos. El modo volumétrico se veía en la prueba aislada; se deja activado por defecto con intensidad 0.85 y humo 0.75 para evitar que el núcleo quede blanco por el glow de la escena. El `Sprite3D` continúa siendo invisible. Si en un equipo no se reproduce correctamente el shader, desactivar `fuego_volumetrico` en el Inspector activa `Fuego3D`, tres emisores de micropartículas con mallas 3D reales (no sprites); este modo también se probó en Metal, pero no es ray marching. Capturas locales `/tmp/hoguera-volumen-final-a.png` y `/tmp/hoguera-volumen-final-b.png`. Sigue pendiente medir FPS en Steam Deck. No se ha editado `centro.tscn` ni publicado el cambio.

## Visor del editor
Se adapta el recorrido volumétrico a la cámara ortográfica (rayos paralelos) y se permite visualizar el volumen desde más de 45 m únicamente en edición. La partida conserva el límite anterior. Si la escena centro estaba abierta durante la sustitución del PackedScene, guardar las modificaciones propias y cerrar/reabrir la escena carga sus nuevos hijos. No se modifican las posiciones.

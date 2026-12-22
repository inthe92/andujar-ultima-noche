# Toldos tridimensionales de las fachadas
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Se reemplazan los toldos verdes de balcones y los de rayas azules y rojas de comercios y cafeterías por lona tridimensional real. Las franjas proceden de su textura original en el atlas; la lona tiene pendiente, comba, faldón ondulado, laterales triangulares en los comercios y brazos/travesaños de sección cuadrada. Saliente de 0.80 m en balcones y 1.82 m en comercios. Se elimina por shader únicamente la lona pintada en las fachadas de Centro, reemplazándola por una zona de pared bajo el toldo. El rótulo de El Dulce Aroma se adelanta al travesaño frontal para seguir visible.

## Dónde está

Archivos: noche/toldos.gd y noche/toldos.gdshader, noche/arquitectura.gd, noche/fachada.gdshader, tools/prueba_toldos_3d.gd. La generación depende de los marcadores de fachada existentes y funciona también en la vista previa del editor. No se toca centro.tscn, no se modifica la navegación ni los objetos de la acera. Lona y bastidor agrupados espacialmente para limitar lotes; no se añaden luces.

## Cómo comprobarlo

Prueba en Godot 4.7.2: 21 lotes de lona, 7.790 triángulos, altura libre de lona 2.074 m; cero fallos headless y gráfico Metal/Forward+. Se inspeccionó desde delante, de perfil y bajo la lona en la cafetería, y en Valenciana y Ollerías. Rótulo comprobado, conservado el diseño proporcionado. Pendiente comprobar rendimiento en Steam Deck. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

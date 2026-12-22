# Rótulo de la cafetería sobre el friso de pared
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Se corrige el cartel que quedaba delante de las cristaleras. El rótulo se ajusta a 4 m de ancho, manteniendo su proporción, y se fija al friso de la fachada con una separación vertical de 12 cm respecto al inicio del cristal. Se modifica únicamente la inclinación del toldo de esta cafetería, elevando su frente para dejar visible todo el cartel debajo. Se recorta el área muestreada de lona para no arrastrar esquinas de piedra del atlas. Los paños siguen unidos y los soportes quedan fuera del cartel.

## Dónde está

Archivos: noche/arquitectura.gd, noche/toldos.gd y tools/prueba_rotulo_cafe.gd. El test incorpora una comprobación geométrica de que el borde inferior del rótulo queda por encima del cristal.

## Cómo comprobarlo

Pruebas: Godot 4.7.2, headless y tres vistas gráficas Metal/Forward+. Cristal termina a 3.171875 m; rótulo empieza a 3.291875 m. Captura visual comprobada, cristal sin tapar y rótulo legible bajo la lona. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

# Aceras elevadas, bordillos de piedra y vados del Centro

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`, base f591493

## Qué cambia y por qué

Hoyo, Valenciana y Truco ahora tienen asfalto físicamente 13 cm por debajo de las aceras. Las aceras se generan junto al eje de calzada, con losetas, bordillo de piedra seccionada y pequeño encuentro de altura hacia el resto del pavimento. El recorte de polígonos evita que la acera tape una calle en los cruces. Se eligen tres pasos de peatones con espacio libre y sus seis rebajes reales, pendientes hacia la calzada y pintura de siete franjas ajustada al ancho. Ollerías, Arco de Correos y plazas peatonales conservan el enlosado continuo.

La cota de suelo de los personajes procede de los mismos triángulos que forman el pavimento; no exige salto. Se conserva Y no negativa por las reglas del refugio. El atrezzo apoyado en el suelo se eleva sólo en ejecución, sin cambiar los marcadores o coordenadas guardadas en el editor. Se actualizan las cajas de colisión, la altura de los detalles del suelo y la detección de altura del andamio. La base del shader húmedo utiliza la normal del plano o rampa para iluminar la superficie correctamente.

## Dónde está

- `noche/aceras.gd`, `noche/bordillo_real.gdshader`: perfiles, cruces, geometría recortada y cota triangulada; 4 tramos, 6 vados, 1.670 triángulos y 195 paños de bordillo.
- `noche/arquitectura.gd`, `noche/centro.gd`, `andujar/ciudad.gd`, `noche/detalles_pavimento.gd`, `noche/pavimento_humedo.gdshader`, `noche/arena.gd`.
- `tools/prueba_aceras.gd`: verifica geometría y cruza los tres pasos mediante la simulación real a 60 Hz.

## Cómo comprobarlo

Godot 4.7.2 headless y Metal Forward+ en Mac M3: tres cruces superados sin salto ni atasco, variación vertical máxima por paso de 0,85 cm durante los vados, cero fallos. Capturas reales del bordillo, rampa y pintura en las tres calles. La prueba de relieve conserva todos los elementos de pavimento, y los puestos de Historia y la ruta hasta Inés (39 nodos) siguen intactos. El recorrido completo de Historia alcanza el embarque con las dos aserciones anteriores de Ollerías y puestos de guardia, sin incidencias nuevas.

## Al integrar

Sin cambiar `centro.tscn` ni los marcadores existentes; actualizar vista previa 3D del editor. Conservar la cota no negativa y comprobar otros mapas al integrar. Pendiente verificación de rendimiento en Steam Deck. Trabajo local, aún no publicado.

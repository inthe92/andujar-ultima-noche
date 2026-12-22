# Iluminación integrada del nuevo atrezzo 3D

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio` · base f591493

## Qué cambia y por qué

Los GLB de los naranjos, plátanos y contenedores estaban casi negros al recibir sólo luz nativa en las zonas sin focos próximos. Se aplica a cada superficie una variante de material que conserva la textura original, su rugosidad y los recortes alfa de las hojas. Añade luz ambiental nocturna direccional, rebote cálido del mapa existente de hogueras y farolas y un pequeño realce de tonos medios. Los focos nativos próximos siguen iluminando y proyectando sombras cuando corresponda. Se comparten 12 materiales entre las 51 instancias; no se añade ninguna luz real ni geometría.

## Dónde está

`noche/objetos/luz_atrezzo_3d.gdshaderinc`, `luz_atrezzo_solido.gdshader`, `luz_atrezzo_follaje.gdshader`, `sustituto_atrezzo_3d.gd` (aplicar_luz), `noche/objetos.gd`. Verificación `tools/prueba_luz_atrezzo_3d.gd`.

## Cómo comprobarlo

Godot 4.7.2, Mac M3, headless y gráfico Metal Forward+: 47 árboles, 4 contenedores, 47 copas con corte alfa original y 12 materiales compartidos. Cero fallos. Capturas comparativas en la misma cámara en Ollerías y Constitución, sin luces de inspección ni cambios de ambiente global. Falta medir rendimiento Steam Deck.

## Al integrar

Se conservan geometría, escenas, materiales originales importados, posiciones, colisiones y sprites anclaje; los materiales se asignan sólo durante la partida. No se toca la iluminación de fachadas ni del resto de recursos del mapa. Cambio local, sin publicar.

# Pavimento húmedo y sombras dinámicas de proximidad

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

El pavimento del Centro era unshaded y los destellos cálidos no dependían del ángulo de visión. El material nuevo conserva la luz pintada original y aplica humedad variable según una textura de irregularidades. Calcula la imagen virtual de hasta seis farolas visibles para que el reflejo se desplace coherentemente al caminar. Es un reflejo especular localizado, no SSR ni un espejo de toda la escena.

Un pequeño pool reutilizable de focos SpotLight3D directamente bajo las farolas próximas añade iluminación difusa y especular sobre el suelo. Calidad Baja: un foco sin mapa de sombras; Medias: uno con sombras; Altas: hasta dos con sombras. Las farolas apagadas por Historia dejan de aportar luz y reflejo. Los postes conservan la emisión y los halos originales; se evita que la propia linterna o fuste ocluyan la fuente.

Las fachadas por lotes, vehículos, árboles y contenedores 3D próximos, y las mallas de personajes skinned registradas, pueden proyectar sombras reales sobre el pavimento. Lejos de la luz se restaura el valor original de cast_shadow. Las sombras de contacto y articuladas anteriores siguen disponibles como apoyo. No se convierte toda la ciudad a PBR ni se activa SSR.

## Dónde está

- `andujar/ciudad.gd`: material y normales del asfalto, mármol, baldosa y adoquín del Centro. Travesía mantiene el shader anterior.
- `noche/pavimento_humedo.gdshader`: humedad, reflejos de las luminarias y recepción de luz/sombras.
- `noche/ambiente/luces_cercanas.gd`: pool bounded de dos focos, selección cada 0,15 s con histéresis, sombras según calidad y oclusión de reflejos.
- `noche/ambiente/dispersion.gd`: grupo del Inspector «Pavimento y sombras próximas» en Atmosfera: humedad (0,78 por defecto), luces reales y sombras cercanas.
- `noche/infectados/agente_3d.gd`: registro de mallas de personajes susceptibles de proyectar sombras de proximidad.
- `tools/prueba_luz_humedad.gd`: comprobación directa del juego, apagón, perfiles, material y capturas comparativas.

## Cómo comprobarlo

1. Abrir la escena Centro y ejecutar F6 o iniciar Historia / Visita libre. Observar los reflejos en el suelo de Ollerías y la plaza al girar y moverse. El editor estático no ejecuta el pool de luces.
2. En Atmosfera ajustar humedad o desactivar focos/sombras. Los ajustes gráficos de sombras afectan al número de focos dinámicos.
3. Prueba: Godot --headless --path . --script res://tools/prueba_luz_humedad.gd -- --centro --visita.
4. Prueba gráfica: mismo comando sin --headless y con --verificar-sombra. En Godot 4.7.2, Forward+ Metal, Mac M3, cero fallos; cuatro materiales y dos focos reutilizables, un foco activo en calidad media. Capturas reales de Ollerías y plaza revisadas; una caja temporal en ejecución permitió comprobar el oscurecimiento direccional de la sombra al activar el mapa de sombras sin guardar absolutamente ningún objeto nuevo.
5. Se ejecutó prueba_puestos_historia.gd: 0 fallos, Inés en (-6, 0, -88) y ruta de 39 puntos. centro.tscn conservado byte por byte.
6. Pendiente medir el coste real en Steam Deck y otras GPU, especialmente con varios infectados. No se promete una tasa de FPS.

## Al integrar

Sin cambios en guardados, controles, rutas, ni posiciones editadas a mano. Conservar los cambios de Sebastián y Alberto en centro.tscn, atmosfera.tres y dispersion.tres. La comprobación de sincronización remota no estuvo disponible (red); no se ha hecho commit o push.

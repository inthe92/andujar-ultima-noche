# Red eléctrica inestable y luz fluctuante del Centro

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio` (local)

## Qué cambia y por qué

La iluminación eléctrica urbana sube y baja lentamente, con fases distintas según posición y caídas ocasionales más profundas, sin apagados bruscos ni estrobo. La potencia nominal del poste, el estado del apagón de Historia y las variaciones de la red se multiplican entre sí. Se ondulan los emisores HDR de farolas de calle, faroles de soportal y apliques, las luces de los vehículos y adornos de tendidos, los escaparates y ventanas virtuales, los cinco apliques de Misa y sus reflejos. El rebote caliente en fachadas, niebla, objetos y pavimento usa la misma potencia. El fuego real, luna y demás efectos narrativos independientes no se convierten en luces eléctricas.

El controlador precalcula huellas gaussianas; recompone el mapa RG8 compartido a 10 Hz, restringiendo las huellas alejadas con margen respecto a la niebla y conservando la base de hogueras. Los dos focos próximos, las sombras y los reflejos existentes siguen reutilizándose: no se añaden focos ni geometría. Se distingue luz de red de llama para no aplicar fluctuación rápida de fuego al grueso del rebote eléctrico.

## Dónde está

- `noche/ambiente/red_electrica.gd`, `dispersion.gd`, `tendido.gd` y `tendido.gdshader`.
- `noche/objetos/ollerias/farola.gd`, `noche/arquitectura.gd`, `noche/fachada.gdshader`, `noche/soportales.gdshader`, `noche/luz.gdshaderinc` y `noche/objetos/luz_atrezzo_3d.gdshaderinc`.
- Editor: seleccionar Atmosfera → Red eléctrica inestable → Oscilación red. Valor inicial 0,72; 0 restaura potencia nominal.
- `tools/prueba_red_electrica.gd`, actualización de recuento en `tools/prueba_luz_humedad.gd`.

## Cómo comprobarlo

Godot 4.7.2, Mac M3: 38 faroles y apliques de calle/soportal, 29 adornos, cinco apliques Misa, 135 huellas eléctricas y diez materiales de fachada registrados. En la sonda de 60 s un poste varió de 0,670 a 0,991, salto máximo de 0,0068 en 50 ms; comprobado apagón y control de oscilación. Rebote mediana 1,20 ms y p95 1,62 ms headless, render Metal mediana 1,51 ms/p95 1,64 ms en esta prueba (no es el tiempo completo del frame). Dos capturas a cámara fija de Ollerías en intensidad alta y baja. Pruebas luz/humedad, apliques, catálogo de profundidad y puestos de Historia: 0 fallos. No se ha medido rendimiento en Steam Deck.

## Al integrar

Sin cambios de mapa, combate, navegación, estado de Historia ni nuevas luces reales. Las modificaciones de los cristales de cerca se conservan. Inicio de equipo consultado; DNS remoto no disponible. Pendiente publicación.

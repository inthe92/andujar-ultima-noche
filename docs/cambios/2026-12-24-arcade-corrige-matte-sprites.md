# Corrige restos de fondo blanco en sprites propios

**Fecha** · 2026-12-24  
**Rama de origen** · `arcade/ultima-resaca` (0cdc688)

## Qué cambia y por qué

Tras revisar los 626 PNG propios de Arcade, se identificaron doce texturas activas con restos de matte inequívocos: pickup y recuperación de ballesta; dos fogonazos y dos humos de Romero; dos fogonazos de Romera, dos de Cofrade, uno de Corcel y un fotograma de daño de Paloma. Se trabaja sólo en regiones rectangulares locales medidas sobre las PNG y comparadas con las hojas originales: el blanco de humo y el borde exterior contaminado de fuego pasan a alfa gradual. Se conservan el color y opacidad interior legítimos, ojos, metal, silueta, chispas y núcleos luminosos. Los dos centros perforados del fogonazo del Romero se recuperan exclusivamente de los mismos píxeles existentes en la hoja JPEG original, mediante la caja y escala exactas del extractor; no se generan arte ni fotogramas adicionales.

No se reescala una sola imagen, ni se cambian posiciones, pivotes, UV, dimensiones, manifiestos, estados, lógica o filtros globales. Se dejan intactos las texturas restantes, las superficies luminosas deliberadas (ritual, HUD, fuego), los árboles HD y los sprites de arma sin restos inequívocos. Los dos fotogramas antiguos de ballesta fuera del manifiesto se revisaron sin modificarlos.

## Dónde está

- Doce PNG bajo `noche/arcade/recursos_propios/` de las especies y ballesta indicadas.
- `tools/limpiar_bordes_propios.py`: postproceso reproducible exclusivamente de los recortes anteriores (Pillow, NumPy, SciPy). Ejecutar sobre las imágenes originales sin corrección: `python3 tools/limpiar_bordes_propios.py noche/arcade/recursos_propios --qa <carpeta-temporal>`. Produce comparativas sobre fondo oscuro y estadísticas. Para recuperar el núcleo original del Romero se necesita su hoja `fuentes/romero-acciones.jpg`, no distribuida como recurso del juego.

## Cómo comprobarlo

Auditoría alfa de 626 PNG: se localizaron candidatos por luminancia/saturación y borde conectado a transparencia. Sólo las manchas confirmadas visualmente se corrigieron. Comparativas antes/después revisadas ampliadas sobre fondo oscuro: el pickup de ballesta deja de mostrar parches blancos, el humo del cañón es translúcido y los fogonazos mantienen su centro brillante con un borde más difuso. Todas las dimensiones y anclajes se mantienen idénticos; las modificaciones están limitadas a las regiones auditadas. Pruebas Godot 4.7.2 en ejecución en copia temporal; pendiente juego manual completo que permita descubrir otros casos puntuales.

## Al integrar

Sólo Arcade. No se toca Historia, mapa, reglas, armas, cámaras, sonido, interfaz ni shaders. Si aparece otro sprite con resto concreto, identificar pose/estado y tratarlo con su propia revisión conservadora.

# Farolas 2D y reducción de llamadas de render (Arcade)

## Cambios
- Reemplaza la presentación de las 38 luminarias de Ollerías (postes, apliques y techo) por tres sprites ortográficos rasterizados a partir del modelo original. Mantiene posiciones, luz, colisión y apoyos; el modo Historia conserva el 3D.
- 2.584.648 triángulos máximos agregados frente a 76 por las luminarias (no es una medición de FPS). El GLB sigue en el paquete compartido por sus referencias a Historia.
- Agrupa las sombras de enemigos en un MultiMesh; elimina las dos luces del modelo de arma mientras se muestran exclusivamente sprites 2D.

## Verificación
Godot 4.7.2, auditoría con el mapa real: 38 luminarias y 0 fallos de rendimiento. Las sombras de 30 enemigos pasan de 30 superficies potenciales a una. Se conserva la calidad de las texturas.

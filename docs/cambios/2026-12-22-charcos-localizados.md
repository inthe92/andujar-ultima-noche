# Charcos localizados del Centro

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`, base f591493

## Qué cambia y por qué

La ciudad conserva su pavimento húmedo, pero ahora se distinguen pequeños charcos de contorno irregular en Ollerías, Hoyo, Valenciana, Truco y las plazas de Constitución/España, próximos a las farolas cuando es posible. El centro del agua es oscuro y liso, con un borde húmedo de transición gradual. El reflejo de las luminarias utiliza la intersección virtual ojo-farola que ya calculaba el material de pavimento: se refuerza dentro del charco y cambia con la cámara, sin requerir reflejos de espacio de pantalla ni convertir la calle entera en un espejo.

El agua es una máscara compartida por los materiales de suelo, no una malla adicional: conserva el relieve existente y evita el parpadeo entre superficies. La malla, la altura de movimiento y las colisiones no cambian.

## Dónde está

- `noche/charcos.gd`: distribuye charcos deterministas según ejes de calle y distancia a las farolas, descarta obstáculos/props, detalles y zonas de acera/vado, y genera una máscara R8 de 1.344 × 1.800 texels (8 texels/m) con recorte final por cota/carril. API `preparar(ciudad,nivel)` + `construir()`.
- `noche/pavimento_humedo.gdshader`: utiliza la máscara únicamente si está habilitada; el núcleo alcanza rugosidad .075, se reduce el microrelieve, se oscurece la base manteniendo su textura y aumenta el reflejo analítico de luces. Fuera de la máscara permanece el aspecto húmedo anterior.

## Cómo comprobarlo

1. Abrir la escena Centro y recorrer la calzada y las plazas. Mirar un charco bajo distintas perspectivas, sobre todo cerca de una farola activa. Debería aparecer la franja brillante solo donde coincida la geometría de reflexión con el charco. Los vados y las aceras elevadas no deben quedar cubiertos.
2. Prueba real macOS, Godot 4.7.2: análisis del script mediante `--check-only`; ejecución headless con la escena Centro completa, invocando la API después del resto de detalles. Resultado: 23 charcos (10 en calzada y 13 en áreas peatonales), aproximadamente 59,7 m² de superficie nominal, cero triángulos y cero lotes adicionales. El único mensaje del motor fue el aviso habitual del almacén de certificados de macOS. El contraste y el reflejo visual en Forward+ y el coste real en Steam Deck quedan para la revisión gráfica integrada.

## Al integrar

Invocar una vez después de construir las aceras, alcorques y señales de tráfico, con `nivel.posiciones_pavimento`, `nivel.posiciones_alcorques` y `nivel.posiciones_senales` inicializados. La textura se comparte entre los materiales y ocupa unos 2,4 MB sin mipmaps. Otros mapas no reciben esta máscara y no cambian.

Integración final: `arquitectura.gd` invoca el módulo después de los demás detalles; `centro.gd` registra sus posiciones. Se ajustó contraste del núcleo, orilla y reflejo frío rasante del cielo únicamente en el agua. 23 charcos, 10 en calzada y 13 peatonales, 59,7 m² aproximados. `prueba_pulido_atmosfera.gd`: 0 fallos tanto headless como gráfico Metal; capturas antes/después confirmadas. El reflejo de farolas sigue siendo analítico (no SSR). Sin cambio de cotas, vados ni navegación.

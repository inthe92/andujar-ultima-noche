# Señales de tráfico y accesos peatonales del Centro

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`, base f591493

## Qué cambia y por qué

Añade 17 señales de señalización urbana inspirada en las españolas: un STOP en Hoyo; dos ceda el paso en Valenciana y Truco; seis señales de paso de peatones cerca de los tres cruces elevados; y ocho señales de zona peatonal/restricción de circulación en los accesos de Ollerías, Arco de Correos y plazas de Constitución/España. Son una propuesta de ambientación para el juego, no un inventario oficial de la señalización real de Andújar.

Cada señal tiene un poste cilíndrico galvanizado, base, placa geométrica con grosor y parte trasera metálica, pictogramas legibles y pintura envejecida por humedad y suciedad. Se usa el mapa de luz nocturna existente. No se añaden focos, colisiones ni objetos de escena individuales.

## Dónde está

- `noche/senales_trafico.gd`: genera cinco clases de placa con sus gráficos SVG propios incrustados. Sitúa las señales de acuerdo con los ejes, aceras y pasos existentes, evitando árboles, farolas, props, hogares, fuentes, alcorques y detalles del suelo. Las de tráfico rodado quedan sobre la acera, fuera del carril y el vado. API `preparar(ciudad,nivel)` + `construir()` y propiedad `posiciones`.
- `noche/senales_trafico.gdshader`: combina los pictogramas originales, tonos desgastados y el shader de iluminación existente.

## Cómo comprobarlo

1. Abrir la escena Centro y recorrer las zonas antes mencionadas; al aproximarse a las señales se leen los pictogramas y las formas auténticas de octógono, círculo, triángulo y cuadrado. Rodearlas para ver el dorso y espesor de las placas.
2. Prueba real macOS, Godot 4.7.2: análisis del script mediante `--check-only`; ejecución headless con la escena Centro completa, invocando la API después del resto de detalles y cerrando los lotes. Resultado: 17 señales, 1.140 triángulos, 22 lotes por sector/material. Las 9 señales en calles asfaltadas quedan a cota 0,173 m, en acera y fuera de rampas. Sin errores del nuevo módulo; se mostró el aviso habitual del almacén de certificados de macOS. Pendiente la comprobación visual integrada en Forward+ y respuesta de rendimiento en Steam Deck.

## Al integrar

Invocar después de construir aceras, detalles de suelo y alcorques (`nivel.posiciones_pavimento` y `nivel.posiciones_alcorques` inicializados). No introduce colisiones nuevas, no cambia posiciones del atrezzo y no requiere recursos externos.

Integración final: `noche/arquitectura.gd` invoca el módulo después de los alcorques y `noche/centro.gd` conserva su inventario. `noche/toldos.gd` registra las huellas de las lonas para evitar atravesarlas. Las placas quedan separadas del eje del poste; se reforzó ligeramente su legibilidad nocturna. Los 17 postes se conservan, 24 lotes nuevos, 1.140 triángulos. `tools/prueba_senales_trafico.gd` verifica clasificación, calzada, vados, altura y materiales; 0 fallos headless y Metal Forward+ en Mac. Capturas reales verificadas. Ruta de Historia de 39 puntos, 0 fallos. El rendimiento en Steam Deck sigue pendiente.

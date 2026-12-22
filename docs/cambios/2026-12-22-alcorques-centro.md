# Alcorques y hojarasca del Centro

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`, base f591493

## Qué cambia y por qué

Añade pequeños alcorques cuadrados de piedra envejecida con tierra oscura húmeda y hojas secas dispersas. Se orientan con los ejes urbanos y se sitúan alrededor de los troncos existentes; al pasar a pie de calle se aprecia que el árbol sale de la tierra y no de las baldosas. Los alcorques son transitables y conservan la estética low poly: borde estrecho de unos 5,5 cm (2,8 cm en alcorques compactos), tierra 1,4 cm más alta que el pavimento previo con grano procedural y unas pocas hojas de geometría plana. No se altera ni se perfora la malla de suelo preexistente: la cavidad se sugiere con la diferencia de altura y tonalidad.

## Dónde está

- `noche/alcorques.gd`: consulta los anclajes del arbolado, cota real del pavimento y espacio libre, respeta las jardineras de Constitución/San Miguel, evita calzadas asfaltadas, rampas, fuentes, hogueras, detalles de suelo y obstáculos presentes. API `preparar(ciudad,nivel)`, `construir()` y `posiciones`.
- `noche/alcorques.gdshader`: tierra, piedra patinada y hojas marrones; incorpora la iluminación nocturna del Centro y utiliza las texturas existentes.

## Cómo comprobarlo

1. Abrir la escena Centro y recorrer Ollerías y las plazas; observar los troncos desde la altura del personaje y comprobar que las rejillas y las zonas de tierra no se superponen.
2. Prueba real macOS, Godot 4.7.2: análisis del script mediante `--check-only` y ejecución headless con la escena Centro completa y el módulo invocado después de generar los detalles de pavimento. Resultado: 38 alcorques, 218 hojas pequeñas, 17 árboles en parterres conservados y 8 omitidos por falta de espacio. Total de 1.424 triángulos y 48 lotes de material/sector. La revisión de los 11 omitidos recuperó tres puntos en Ollerías: uno junto a una rejilla, comprobando la separación de sus rectángulos reales, y dos alcorques rasantes en la zona peatonal, sin calzada asfaltada ni rampa. Los otros ocho coinciden con hogueras u obstáculos ya existentes. Se observaron avisos de compilación de shaders preexistentes en el material de sustitutos de atrezzo; el nuevo módulo terminó la construcción. Revisión gráfica integrada pendiente.

## Al integrar

Llamar a la API después de la construcción de aceras y detalles de pavimento (cuando `nivel.posiciones_pavimento` ya está inicializado), antes de cerrar los lotes. La altura del personaje y la navegación no cambian: no hay nuevas colisiones, no se modifican las posiciones de los árboles ni la escena existente. No requiere dependencias externas.

## Resultado integrado

El módulo se llama desde `noche/arquitectura.gd`; `noche/centro.gd` expone recuentos y localización. Se revisan también los dos almeces editados directamente bajo la raíz del mapa y el equipamiento próximo (bolardos, papeleras e hidrantes) para no situar una piedra/hojarasca debajo de esos objetos. Recuento final: 36 alcorques y 204 hojas; 18 árboles dentro de parterres ya existentes y 11 omitidos por interferencias o espacio insuficiente, 65 árboles inspeccionados. Material de tierra con contraste cálido localizado, borde de piedra y hojas. `tools/prueba_alcorques.gd`: Godot 4.7.2 headless y gráfico Metal, cero fallos. Se comprobó que no hay invasión del asfalto ni pasos y se revisaron las capturas con la niebla normal y una vista de inspección sin niebla rasante. Puestos de Historia: ruta 39 puntos, 0 fallos. Sin desplazar árboles ni cambiar colisiones. Cambio local, sin publicar.

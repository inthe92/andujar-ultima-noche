# Portales de vivienda con relieve, cerrajería y telefonillos

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Se conserva la madera y talla del atlas en cada hoja, adelantada 4,5 cm con cantos y junta reales. Encima, tiradores de forja en relieve, cerradura, umbral y, según el portal, ranura de correo antigua de latón. Los telefonillos tienen rejilla, pulsadores y casillas sin texto; junto a algunos, un número ficticio dibujado en una baldosa de cerámica. No reproduce direcciones ni nombres reales ni sirve como plano catastral. El teléfono se sitúa entre 1,24 y 1,58 m y sobre muro ciego, al lado exterior de la jamba. Metal y madera toman la luz nocturna y la pátina compartidas de fachadas y servicios urbanos.

Únicamente paneles `casas` sin rótulos ni comercio, usando la región de puerta verificada en el atlas; se excluyen iglesias, colegio, asilo, locales y portales monumentales. No se toca el paso de jugadores.

## Dónde está

- `noche/detalles_portales.gd` genera geometría agrupada de Ciudad, con API `preparar(ciudad, nivel)` y `fachada(a,b,h,skin,title)`. Expone `recuento` y `detalles` para inspección.
- Usa el material de fachada existente para las dos hojas y `noche/detalles_servicios.gdshader` para sus herrajes, con material compartido por lote; no requiere recursos externos.
- Integración desde arquitectura: preparar después de iluminación y ejecutar por cada borde de `centro.tscn`.

## Cómo comprobarlo

1. Abrir la escena Centro en Godot o recorrer un tramo de viviendas desde Historia.
2. En un portal con puerta de madera observar juntas, laterales, tiradores y placa de telefonillo. Los escaparates y monumentos quedan intactos; el jugador no gana obstáculos/colisión.
3. Prueba aislada con Godot 4.7.2 macOS cargando los marcadores de la escena actual y convergiendo las mallas a un colector de cuadriláteros: 20 portales, 16 telefonillos, 16 buzones, 16 números; 3765 cuadriláteros (7530 triángulos), sin posiciones no finitas ni errores de análisis. El cierre sin padre de la escena en headless informa de recursos pendientes de liberar; no se usa el renderizador de juego en esta prueba. La verificación visual con el módulo integrado queda para el recorrido conjunto del equipo.

## Al integrar

Sin nuevas colisiones, control, navegación, datos de partida ni recursos descargados. Mantener el shader de servicios y el atlas de fachadas. La geometría está ligada a los bordes editables y se reconstruye con ellos; no modifica ni ocupa nodos compartidos. Estado remoto no comprobado por fallo DNS de GitHub.

Integración final: módulo invocado por fachada en `arquitectura.gd`, recuento en `centro.gd`. Prueba `tools/prueba_pulido_atmosfera.gd -- --centro --visita`: 20 portales, 16 telefonillos, 16 buzones y 16 números ficticios; 0 fallos en headless y Metal Forward+. Capturas reales de los portales con cerrajería y telefonillos en la jamba. Sin cambiar colisiones ni edificios de comercio.

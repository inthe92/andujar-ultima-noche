# Caballo Infernal propio: cuarta especie animada

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se añade una cuarta especie propia con las dos hojas de arte entregadas por Sebastián (marcha 1152×1536, acciones 1536×2048). El cuadrúpedo conserva armadura, cuernos, crin, cola y pezuñas encendidas. Sus 51 PNG únicos contienen 32 poses de marcha (4 fases × 8 vistas), 10 poses de ataque, 3 impactos, 1 reposo y 5 fotogramas de muerte. El quinto dibujo de la fila de muerte representa un humano y se excluye expresamente; la secuencia conserva cuatro poses originales de caballo y termina en las cenizas del sexto dibujo. La altura de referencia es 116 px, y al encabritarse las patas traseras conservan el suelo mientras se eleva el cuerpo.

Las dos filas de ataque están dibujadas a tres cuartos. La fase primaria usa la aproximación delantera real, con espejo para el lado contrario; atrás se mantiene la marcha orientada. El fogonazo real se usa para la fase de liberación en las vistas delanteras. Las otras cinco poses quedan en `attack_alt`, evitando inventar dibujos. Los pequeños solapes entre celdas se recortan por regiones y componentes desconectados, sin quitar la crin, la cola o el fuego propios; la transparencia retira el fondo blanco del JPEG.

## Dónde está
`noche/arcade/recursos_propios/caballo/`, `caballo.json` y `tools/importar_caballo_infernal.py`, que utiliza funciones de recorte/PNG del extractor de Romera. Ejecutar `python3 tools/importar_caballo_infernal.py` para regenerar desde `recursos_propios/fuentes/caballo-marcha.jpg` y `caballo-acciones.jpg` (fuentes JPEG privadas, ignoradas en Git/importación/exportación).

## Cómo comprobarlo
Validar dimensiones, CRC de PNG, referencias de la ficha y los 51 fotogramas. El extractor genera `/tmp/caballo-infernal-qa.png` y `/tmp/caballo-infernal-acciones-qa.png`; inspección visual real sobre fondo oscuro, con marcha, fuego y derribo limpios y sin la figura humana. Integración desde oleada 6 como Corcel del Infierno, rápido y corpulento; usa las fases primarias de llamarada. Las cinco alternativas se quedan disponibles para futuras variantes. Pruebas Godot headless y Metal sin fallos, junto con las otras cuatro criaturas propias.

## Al integrar
Se reutiliza el formato de ficha propio, sin texturas externas de monstruos ni recursos del mod. La historia de Mountains permanece intacta.

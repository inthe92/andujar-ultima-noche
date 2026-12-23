# Cofrade Infernal propio: tercera especie animada

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se añade una tercera especie propia del Arcade utilizando exclusivamente las dos hojas de arte entregadas por Sebastián (1536×2048). El cofrade tiene capirote rojo, capa desgarrada, vara encendida y arma ficticia. Sus 52 PNG únicos contienen 32 poses de marcha (4 fases × 8 vistas), 10 dibujos de ataque (5 fases × frontal/lateral), 3 impactos, 1 reposo y 6 fotogramas de muerte hasta convertirse en cenizas. Las cinco fases de ataque son subir arma, apuntar, fogonazo, retroceso y recuperar. La vista lateral se refleja para el lado contrario; para la espalda se mantiene la orientación disponible de marcha. Los impactos de perfil y espalda conservan también la vista disponible al no existir dibujos específicos.

Los recortes medidos separan capa, punta de arma, vara y fogonazos que se solapan ligeramente entre celdas. La transparencia elimina los blancos del JPEG; el fogonazo conserva su núcleo luminoso. Se ajusta el anclaje horizontal al cuerpo y el vertical al suelo, y la escala se iguala entre las dos hojas (altura de referencia 117 px).

## Dónde está
`noche/arcade/recursos_propios/cofrade/`, `cofrade.json` y `tools/importar_cofrade_infernal.py`, que utiliza funciones de recorte/PNG del extractor de Romera. Ejecutar `python3 tools/importar_cofrade_infernal.py` para regenerar desde `recursos_propios/fuentes/cofrade-marcha.jpg` y `cofrade-acciones.jpg` (fuentes JPEG privadas, ignoradas en Git/importación/exportación).

## Cómo comprobarlo
Validar in situ dimensiones, CRC de PNG, referencias de la ficha y los 52 fotogramas. El extractor genera `/tmp/cofrade-infernal-qa.png` y `/tmp/cofrade-infernal-acciones-qa.png`; inspección visual real sobre fondo oscuro, sin halos blancos ni fragmentos relevantes de celdas adyacentes. Integración en el director desde la oleada 4 como enemigo propio resistente y más lento. Pruebas Godot headless y Metal sin fallos: 156 fotogramas de las tres criaturas, fases, giro, daño, aparición, proyectiles y presupuestos de actores.

## Al integrar
Se reutiliza el formato de ficha propio, sin texturas externas ni recursos del mod. La historia de Mountains permanece intacta.

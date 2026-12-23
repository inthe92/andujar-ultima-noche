# Desbrozadora infernal de disco: sprites propios en alta definición

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se integra la hoja de dibujo de Sebastián como un grupo artístico adicional, no reemplaza la motosierra. Sus ocho poses ilustradas son reposo, giro, chispas, barrido izquierdo, contacto, barrido derecho, recobro y lista. Las seis posiciones de ataque corresponden a sus dibujos originales. El área inferior gris y el fondo blanco se excluyen.

Se extraen ocho PNG RGBA de 231×504 px mediante muestreo al 90 % de la hoja JPEG de 2048×1152; tienen densidad 3 en lona lógica de 320×168. No se amplía un recorte pequeño. El movimiento visual conserva el eje físico de la hoja, con inclinación de 30°, aumento uniforme del 55 % y posición baja para esconder los dos bordes cortados de brazos tras el HUD. El recorte geométrico utiliza las UV originales y deja visible el disco en las ocho poses, sin modificar imágenes ajenas.

## Dónde está
`noche/arcade/recursos_propios/armas/desbrozadora/`, alias ID 10 `desbrozadora` en `armas_propias.json` y `vista_brutal.gd`; extractor `tools/importar_armas_propias.py --only desbrozadora`. Fuente original local ignorada: `recursos_propios/fuentes/arma-desbrozadora.jpg`. No se exporta la hoja.

## Cómo comprobarlo
`python3 tools/importar_armas_propias.py --only desbrozadora` reproduce la extracción. CRC, dimensiones y offsets y resto de conjuntos del manifiesto comprobados. QA de alta resolución del encuadre: `/tmp/desbrozadora-encuadre-hd-qa.png`. `godot --headless --path . --script tools/prueba_arcade_desbrozadora_arte.gd` (Godot 4.7.2, cero fallos) comprueba ocho texturas importadas, seis fases de ataque seleccionadas, recorte HUD y UV, y ausencia de bordes de antebrazos en ambos formatos. Esta prueba es sólo de arte: equipar, usar el nuevo slot y capturar la escena real quedan para la integración con la simulación.

## Al integrar
ID de slot 10 reservado para esta desbrozadora. La presentación lee la fase visual de la acción de Arcade, sin modificar armas, inventario, sonido, controles ni daño. En el HUD se mantiene el icono con orientación de la ilustración original. No copiar los UID/metadatos incidentales de otros assets del worktree. El juego original de terror permanece intacto.

# Dibujos propios de pistola, escopeta y sierra para Arcade

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se sustituye la presentación de primera persona por las tres hojas de arte propias aportadas por Sebastián, sin modificar las mecánicas. Se recortan exclusivamente las poses dibujadas: 10 de pistola, 8 de escopeta y 8 de sierra, para un total de 26 PNG. Se mantienen los detalles de las manos/guantes, fogonazos y humo con transparencia real, incluyendo los destellos y el contacto ya representados en el arte suministrado. Las poses quedan ancladas por el eje de celda y una línea de antebrazos común a la lona lógica 320×168, con escala uniforme. No se fabrican manos duplicadas ni variantes de arma dual. Los estados de reposo, disparo, recarga, apertura, inserción y cierre solamente utilizan las poses visuales disponibles.

## Dónde está
`noche/arcade/recursos_propios/armas_propias.json`, `armas/pistola/`, `armas/escopeta/`, `armas/sierra/`; extractor `tools/importar_armas_propias.py`, que utiliza funciones de lectura y PNG del extractor de Romera. Ejecutar `python3 tools/importar_armas_propias.py` desde el proyecto. Las fuentes `recursos_propios/fuentes/arma-{pistola,escopeta,sierra}.jpg` se conservan localmente, excluidas de Git, importación y exportación.

## Cómo comprobarlo
El extractor produce `/tmp/armas-propias-qa.png` sobre fondo oscuro, con todas las poses en lona 320×168. Verificados visualmente el borde inferior, el alfa del humo, fogonazos y ausencia de fragmentos contiguos. El manifiesto conserva los nombres de alias y el contrato de frames del visor existente; validación del PNG y offsets dentro de la lona. Integración y ejecución del nuevo visor de juego a cargo del cambio de runtime.

## Al integrar
Cambios exclusivamente visuales de los dibujos suministrados; sin cambios de simulación, disparo ni audio. El visor puede conservar sus otros recursos de audio según licencia, pero estos dibujos no dependen de sprites externos.

# Carga del juego reutilizando los archivos guardados
**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
El motor y el PCK de ciudad ya se servían en bloques comprimidos. Ahora, al jugar en HTTPS, se guarda cada bloque verificado en Cache Storage con su hash. Las partidas posteriores reutilizan los bloques presentes, sin tráfico de red para ellos. Los bloques modificados, dañados o expulsados de la caché se descargan y comprueban de nuevo. Se eliminan versiones antiguas de esta caché dedicada para limitar el espacio usado.

No se guarda nada en RAM de forma permanente, no se registra telemetría y no se cambia el motor ni la simulación. Sigue siendo necesario conectar para obtener el manifiesto actualizado y arrancar la página. El navegador puede denegar o vaciar su caché; el arranque en ese caso sigue funcionando por red.

## Dónde está
`tools/arcade_web/arranque.js`, `index.html`, `prueba_carga.mjs`.

## Cómo comprobarlo
Tras exportar, ejecutar `node --test tools/arcade_web/prueba_carga.mjs tools/arcade_web/prueba_gyro.mjs`. Las pruebas ejecutan el cargador real con bloques completos, simulan una segunda apertura con red bloqueada, entrada corrupta y cuota agotada, y verifican los hashes del motor y PCK descomprimidos. En el móvil, abrir el juego dos veces: debe indicar «desde caché» en la segunda, salvo que Safari haya liberado el almacenamiento.

## Al integrar
Publicar el HTML y el JavaScript junto al manifiesto de la misma versión. No añadir service worker ni prometer juego sin conexión; la caché se usa para evitar descargas repetidas, no para saltarse actualizaciones.

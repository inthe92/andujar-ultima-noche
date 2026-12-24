# Andújar Arcade · macOS nativo con diagnóstico local

**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
Edición nativa Mac universal con Apple Silicon QA, sin navegador ni emulación, con identificador independiente. Durante una partida pulsar F8 (Fn + F8 si las teclas multimedia del teclado están activas) captura la imagen del último frame de juego antes de pausar y guarda un informe local. También puede pulsarse el botón de pausa REPORTAR INCIDENCIA; recuerda en RAM el último frame jugable, sin guardar nada hasta que el jugador elige reportar. Tras guardar, la partida queda pausada, se copia al portapapeles una frase breve con identificador y se abre ChatGPT por esa acción explícita. El usuario puede explicar el problema por chat/voz en ese momento; no se inicia llamada automáticamente ni hay telemetría o envío de información.

El JSON contiene fecha UTC, revisión/build, estado, coordenadas del mundo ficticio, cámara, oleada, enemigos, tiempo, salud, armadura, arma, munición, arsenal, FPS, resolución de captura y viewport, escala/renderer y medidas de motor. El Logger 4.7.2 cuenta errores/avisos por categoría, nunca guarda texto de error, trazas, rutas del sistema, identidad o credenciales. Imagen exclusivamente del viewport del juego, no de escritorio. Carpeta `user://qa_incidentes/ID/` con `captura.png` e `informe.json`; `user://qa_incidentes/ultimo.json` apunta al último. Si la captura no está disponible se indica en el JSON sin inventar una imagen. Configuración de conversación privada opcional sólo local en `user://arcade_qa_config.json` con `{"chat_url":"https://chatgpt.com/"}`; acepta únicamente HTTPS ChatGPT, no se escribe un identificador de chat en Git. Por defecto abre ChatGPT para elegir la conversación habitual.

## Dónde está
`noche/arcade/qa_local.gd`, `noche/arena.gd`, `export_presets.cfg` (macOS Arcade QA universal arm64/x86_64), `tools/prueba_arcade_qa.gd`.

## Cómo comprobarlo
`godot --headless --script tools/prueba_arcade_qa.gd -- --centro --arcade --qa-local --solo` y la misma prueba en ventana a 1280×800 sin headless para comprobar PNG. La prueba deshabilita navegador/portapapeles y escribe sólo en un temporal, no en los informes del jugador. Verificar el paquete exportado con `file`, `codesign` y arranque nativo. En una partida real tocar F8, explicar en el chat y reanudar con Intro. La apertura de chat nunca transmite archivos.

## Al integrar
Sólo Arcade nativo macOS con custom feature `arcade_qa` (o prueba explícita). No se activa en web, Deck, Android ni Historia. Se mantienen los recursos propios, sonidos libres, licencias y tres pistas Arcade CC BY; el preset excluye paquetes privados, hojas fuente y música ajena de Historia. No hay servidor ni API pública.

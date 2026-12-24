# Andújar Arcade · Steam Deck nativo, rueda y tiempo bala

**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
Perfil Deck con resolución de salida nativa del monitor (1280×800 en portátil, formato 16:10), objetivo 90 FPS OLED y opción 120 en pantalla externa. El render 3D empieza al 85% portátil / 75% externo y adapta 60–100% cada 2 s según rendimiento; el HUD conserva su escala lógica y nitidez. Simulación a 60 Hz, interpolación exclusivamente visual de posición de cámara y controles analógicos con zona muerta radial/curva progresiva. Steam Deck tiene una [pantalla OLED de hasta 90 Hz](https://www.steamdeck.com/es/tech/oled/), por lo que 120 FPS no equivalen a 120 Hz portátiles.

Se prioriza el mando aunque el Deck detecte su pantalla táctil. Steam Input permite [gyro y trackpad como ratón](https://partner.steamgames.com/doc/steamhardware/steamdeck/faq). Si un controlador expone sensores físicos, el gyro nativo se activa al apuntar (LT), con filtro de deriva y calibración del motor; no se duplica el gyro de Steam Input. La API de sensores fue comprobada en 4.7.2. RB toque cambia de arma; RB mantenido 180 ms abre rueda circular de ocho sectores con fondo desenfocado (mipmap sólo mientras se ve), el mundo sigue al 20% y no se permiten disparos accidentales. Un sector sin arma no equipa; al soltar se restaura tiempo y, si era válida, equipa. Pausa, muerte, pérdida de foco y desconexión del mando cancelan. El gatillo debe soltarse después para evitar un disparo accidental. Se conserva cambio directo y HUD táctil de web/Android.

El audio mantiene siete emisores 3D de voz y tres pistas estéreo de Arcade, y la mezcla con limitador. Respuesta diferenciada de [vibración de dos motores Godot](https://docs.godotengine.org/en/latest/classes/class_input.html#class-input-method-start-joy-vibration), con pulso al seleccionar; el Deck mediante Steam Input puede traducir a su hardware. Esto no es una integración Steamworks Input nativa de HD haptics, la respuesta física requiere confirmar en consola. Las pistas de Historia pasan de precarga a carga opcional para que el paquete Arcade excluya materiales ajenos a la distribución sin romper otras ramas.

## Dónde está
`noche/arcade/perfil_deck.gd`, `rueda_deck.gd`, `rueda_deck.gdshader`, `hud.gd`, `haptica.gd`, `noche/arena.gd`, `noche/noche.gd`, `noche/relato.gd`, `export_presets.cfg`, `tools/arcade_deck/`.

## Cómo comprobarlo
`godot --headless --script tools/prueba_arcade_deck.gd -- --centro --arcade --deck --solo`. 39 comprobaciones sin fallos en Godot 4.7.2 macOS headless: ocho sectores, selección de arsenal real, bloqueo del fuego, restauración de escala temporal y fuentes estéreo. La auditoría del PCK confirmó que el mapa, rueda y las tres pistas Arcade están presentes sin recursos privados ni música de Historia. Se obtuvo también una captura en render real macOS, con la rueda abierta. Prueba física Linux/Deck, GPU y audio pendientes. La prueba `arcade_audio` conserva la mezcla musical y las voces espaciales. La exportación Android/web no se modifica. Probar en Steam Deck OLED real a 90 Hz y pantalla externa a 120 Hz, con mandos, gyro, vibración física, suspender/reanudar, latencias P95 y duración de una partida de veinte olas.

## Al integrar
El preset nativo Steam Deck x86_64 usa plantillas oficiales Godot 4.7.2. Se excluyen recursos locales WAD/PK3, hojas fuente privadas, monstruos de Freedoom y pistas ajenas de Historia. Los recortes propios, sonidos libres y banda sonora Arcade CC BY 4.0 se mantienen con créditos. No se toca la campaña de Historia; el modo Deck sólo se activa en Arcade.

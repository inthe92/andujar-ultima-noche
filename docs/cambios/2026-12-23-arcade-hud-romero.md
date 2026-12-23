# Interfaz Romero de La Última Resaca
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
A petición del usuario, reinterpretación de su imagen de referencia: madera oliva envejecida, hierro, remaches y cartelas de latón; retrato central del romero. Marco inferior estilo Doom clásico, con munición/cargador-reserva, vida y barra, cuadrícula de diez armas con sus iconos reales, indicador de blindaje y recuento de bajas. Armas bloqueadas aparecen atenuadas. En la parte superior se mantienen créditos, nivel, experiencia por bajas, siguiente arma, tiempo, oleadas, puntuación, poderes y FPS. No cambia el escenario ni el arsenal. Cartas de mejora con la misma paleta.

## Dónde está
- `noche/arcade/hud_romero.gd`, `hud.gd`, `vista_brutal.gd`.
- `noche/arcade/referencia_hud.jpg`: referencia facilitada por el usuario; se utiliza como atlas para su retrato y una sección de madera. Los demás campos son dinámicos.
- `tools/prueba_arcade_municion.gd`.

## Cómo comprobarlo
Godot Metal a 1280×720, captura real de la escena y el HUD, estados de vida/armadura/arma/XP y botones bloqueados comprobados visualmente. El HUD se dibuja con geometría 2D simple, sin postprocesado. La captura de muestra oculta únicamente el contador FPS de la prueba estática; en la partida real permanece visible. Las diez pruebas de Arcade pasan.

## Al integrar
Solo Arcade; diseño adaptable a resolución de la pantalla. No publicar la referencia ni los sprites del mod sin autorización.

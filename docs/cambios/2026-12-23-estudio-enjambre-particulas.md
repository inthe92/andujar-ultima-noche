# Estudio de enjambre de partículas

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Prototipo independiente inspirado en la explicación del autor neener: https://youtube.com/shorts/HJas6mdFDqI. Cada organismo es una cadena de trece partículas, unidas por restricciones de distancia resueltas iterativamente (PBD), sin rigid bodies ni articulaciones físicas individuales. Las partículas se separan mediante una cuadrícula espacial y buscan un objetivo; una fuerza especial hace que las cabezas busquen altura al topar con obstáculos. La colisión con los bloques y columna de la sala se resuelve analíticamente mediante distancia a la geometría, no es aún el campo de distancias horneado de la ciudad del vídeo original. Cada gusano usa una piel tubular continua, interpolada entre las partículas, con transporte paralelo para mantener la sección coherente, material orgánico y una malla conjunta. El objetivo puede moverse en tiempo real y se puede dispersar la masa. No modifica Historia, la serpiente, ni los mapas existentes.

## Dónde está

- noche/infectados/enjambre/estudio.tscn
- noche/infectados/enjambre/estudio.gd
- noche/infectados/enjambre/piel.gdshader

## Cómo comprobarlo

Abrir estudio.tscn en Godot y ejecutar F6. WASD mueve el objetivo luminiscente; E lo eleva; espacio dispersa los organismos; R los reinicia. Con `--demo-enjambre` se ejecuta una secuencia automática de 12 segundos. Con `--prueba-enjambre` se ejecuta la prueba sin render, a 30 pasos de simulación por segundo; añadir `--96` para el doble de organismos.

Mac M3 Godot 4.7.2: 48 cadenas / 624 puntos, 11,33 ms por tick de simulación, cero puntos no finitos o bajo el suelo, 48 cabezas próximas al objetivo al final. 96 cadenas / 1248 puntos, 27,46 ms/tick, cero puntos no finitos o bajo el suelo, 92 cabezas próximas. Estos son tiempos de simulación aislada, no FPS del juego ni rendimiento Steam Deck. El vídeo muestra avance por obstáculos, ascenso parcial a la columna y reconvergencia. La versión de 500 organismos del vídeo necesitaría una optimización adicional (por ejemplo C++/GDExtension o cómputo GPU, más un campo de distancias de los escenarios reales). No se afirma que 500 funcionen en Steam Deck.

## Al integrar

Estudio reversible separado, sin registro en campaña ni cambios a controles existentes. Pendiente aprobación visual, diseño de misión, perfilar con mapa real y Steam Deck antes de integración.

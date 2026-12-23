# Corrección de enemigos que desaparecen y se acumulan en Arcade

## Qué cambia y por qué
Detectado un fallo real desde 7044c3a: al incorporar la caída de los enemigos aéreos, la cuenta atrás de un cadáver quedó dentro de esa rama. Un enemigo terrestre muerto nunca se retiraba de `sim.enemies`, y un aéreo podía dejar de descontar al llegar al suelo. El array de simulación, sus duplicados y las comprobaciones de vecinos crecían con las bajas de cada oleada. Se restaura la cuenta atrás común; el pool visual de 36 animaciones/8 cenizas conserva su propio reloj y representación.

Un jugador que corre entre barrios puede dejar enemigos vivos detrás. Se comprueba una vez por segundo si queda un rezagado durante ocho segundos a más de 46 m, o inmóvil durante diez segundos sin línea de visión. Sólo se recoloca uno cada dos segundos, fuera de contacto inmediato y sin hacerlo aparecer delante a la vista. Se conserva identidad, vida, puntuación, bajas, oleada y reservas. Se repara un flag de escudo huérfano sin destruir el escudo activo del jugador. Si el director queda sin enemigos y pierde la reserva del jefe, se crea de nuevo la reserva sin conceder una victoria falsa.

Búsqueda de aparición por distancia horizontal para no bloquear el generador cuando el jugador salta, fallback de emergencia conectado tras intentos fallidos y pausa de 0,9 s si no existe plaza. Los jefes buscan espacio adecuado a su radio. No se saltan oleadas ni se regalan puntos.

## Dónde está
`noche/partida.gd` (temporizador de cadáveres), `noche/arcade/director.gd` (vigilancia y recuperación), prueba nueva `tools/prueba_arcade_atascos.gd` registrada en `tools/equipo.py`. No cambia sprites, recursos, web, economía ni límites del pool.

## Cómo comprobarlo
`godot --headless --path . --script res://tools/prueba_arcade_atascos.gd -- --centro --arcade --solo` — 60 pruebas sin fallos: 360 bajas en tandas, cero registros de cadáveres tras cuenta atrás, 30 cambios de barrio con tres semillas, recuperación de rezagado con vida/ID y score intactos, jefe real posterior, escudo válido y huérfano, reserva de jefe perdida. La búsqueda de recuperación usa como máximo 32 rayos de visibilidad y una reubicación cada dos segundos.

## Al integrar
El crecimiento de cadáveres es un fallo confirmado en gameplay; puede contribuir al cierre en iPhone, pero no identifica por sí solo si Safari cerró por memoria, GPU u otra causa. Falta prueba física prolongada y diagnóstico del navegador. La prueba simula desplazamientos entre barrios usando posiciones navegables y no equivale a una partida humana.

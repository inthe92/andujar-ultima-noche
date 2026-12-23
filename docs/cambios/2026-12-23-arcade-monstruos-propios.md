# Arcade · sólo criaturas propias

**Rama:** `arcade/ultima-resaca`.

## Qué cambia y por qué
Se conserva la población original de infectados de Andújar y sus ataques de flores y medallas. Se retiran los monstruos prestados y sus rutas de carga, tanto de Brutal Doom local como de Freedoom público. Las armas BSD de Freedoom siguen disponibles para el paquete distribuible.

Se incorporan Romero Infernal y Romera Infernal, a partir de las ilustraciones aportadas por Sebastián: 52 fotogramas PNG por criatura, 8 direcciones de marcha, cinco fases del ataque (el fogonazo coincide con el evento visual del ataque), daño y seis fases de desintegración; reposo frontal específico en Romera. El selector mantiene apariciones de los infectados locales. Los jefes especiales de las oleadas 15 y 20 pasan a ser Capataz del Infierno y Señora de las Brasas; las oleadas 5 y 10 conservan al Rey de la Romería.

## Dónde está
Manifiestos y texturas en `noche/arcade/recursos_propios/`; las hojas fuente completas no se versionan ni exportan. Carga inicial de los 104 fotogramas y piscina de 16 restos, sin buscar texturas durante el combate. Los manifiestos, ángulos, ciclos y escalas se prueban mediante `tools/prueba_arcade_demonios.gd`. El selector no abre rutas de monstruos de paquetes externos.

## Cómo comprobarlo
Prueba de demonios headless y Metal sin errores; captura real en plaza del Ayuntamiento. La simulación determinista de la campaña arcade completa 20 oleadas y todos los desbloqueos en 1206,5 segundos de juego ideal; no es una medición de partida humana. La exportación pública rechaza las hojas fuente y los manifiestos o directorios de monstruos externos.

## Al integrar
Mantener el reparto local, las armas libres y la publicación únicamente desde la rama Arcade. No se toca el proyecto original de terror.

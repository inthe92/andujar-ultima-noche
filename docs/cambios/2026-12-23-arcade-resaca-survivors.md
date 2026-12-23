# Arcade Resaca: progresión estilo Survivors
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El jugador conserva el movimiento FPS, créditos, zonas, oleadas y rachas de caos. Cada zombi deja experiencia física (2 normal, 3 especial). Recogida cercana, atracción de los cristales, recuperación de experiencia pendiente al limpiar la oleada y umbral creciente (8 + 3 por nivel previo). En cada subida se congela la simulación y se ofrecen tres cartas aleatorias no repetidas; teclado 1/2/3, clic o mando (cruceta y A). Las mejoras se acumulan hasta nivel 5: Café Doble (movilidad/ritmo), Mala Leche (daño), Imán de Feria (recogida), Tercios Orbitales, Tambor del Infierno, Aceitunas a Propulsión, Farola Averiada, Resaca Explosiva, Bocadillo de Emergencia (curación/regeneración) y Paga Extra (créditos). No hay inventario.

Cinco evoluciones automáticas al alcanzar poder nivel 5 y su pasiva nivel 3: Barra Libre (tercios + imán), Tambor Apocalíptico (tambor + café), Olivar Orbital (aceitunas + mala leche), Apagón General (farola + imán), Resaca Nuclear (resaca + paga). Las bajas de habilidades contabilizan como bajas normales para créditos, XP y combo. Cada quinta oleada aparece el Rey de la Romería, élite de color distinto, 4× vida, recompensa adicional de 500 CR y 18 XP. Una vez agotado el catálogo, las cartas adicionales son créditos, caos y curación.

## Dónde está
- `noche/arcade/resaca.gd`, `director.gd`, `hud.gd`.
- `noche/arena.gd`, `partida.gd`, `armas.gd`, `noche.gd`.
- `tools/prueba_arcade_resaca.gd` y verificación de equipo.

## Cómo comprobarlo
Abrir Jugar.command, recoger cristales y elegir una carta tras subir de nivel. Prueba real de Godot 4.7.2 (headless/Metal): gemas, tres ofertas, pausa, entrada de teclado, evolución, bajas automáticas y recompensas, reinicio y conservación de XP en 200 bajas. Captura visual de las cartas verificada. Las habilidades usan actualización a 10 Hz; 64 cristales y ocho órbitas en MultiMesh, 18 efectos reutilizables con geometría barata y sin luces/partículas volumétricas. No se aumenta el límite de infectados simultáneos de 36 ni se activa ningún efecto caro de render. Se prueban las cinco evoluciones en una partida y el élite de la quinta oleada. Forzando los poderes simultáneamente contra 36 enemigos, 120 muestras de CPU de la habilidad + actualización de instancias: mediana 1,242 ms, p95 1,683 ms (headless; no incluye GPU, IA ni presentación).

## Al integrar
Solo Arcade. No se modifican Historia ni la otra copia. Balance de las builds y rendimiento sostenido de una partida real de Steam Deck pendientes; pruebas aisladas no garantizan los 120 FPS.

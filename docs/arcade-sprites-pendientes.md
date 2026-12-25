# Sprites que faltan para animar con fluidez

Revisión del 25-12-2026 de los 16 demonios, las 9 armas propias y las acciones en primera persona. **No falta ningún archivo**: todo lo que el juego pide existe. Lo que falta son poses intermedias, que hay que dibujar; el código ya compensa parte con movimiento (`arcade-gestos`, `arcade-armas-fluidas`, `arcade-fluidez`).

## 1. Marcha: diez demonios con un solo dibujo

El juego articula ahora ese único dibujo (`docs/cambios/2026-12-25-arcade-fluidez.md`), así que ya no patinan. El ciclo dibujado seguirá siendo mejor. Faltan **3 poses nuevas en 8 vistas** (paso izquierdo, cruce, paso derecho) para igualar el ciclo de cuatro de Romera y Cofrade: 24 dibujos por demonio.

| Prioridad | Demonio | Faltan |
| --- | --- | --- |
| 1 | borracha_infernal, nazareno_fuego, tamborilero_animas | 24 cada uno |
| 2 | cofrade_maza, portador_trono, mayordomo_caos | 24 cada uno |
| 3 | herrero_yunque, puntero_cruz, virgen_noche | 24 cada uno |
| 4 | cantora_saetas (vuela: 3 poses de aleteo) | 24 |

Dibujando cinco vistas y reflejando tres bajan a 15, pero el arma cambia de mano en las reflejadas.

## 2. Dolor

- nazareno_fuego y tamborilero_animas no tienen ninguna pose de dolor: falta **1 pose en 8 vistas** de cada uno.
- Los demás con una sola pose funcionan; una segunda de recuperación sería una mejora, no una carencia.

## 3. Escala y estilo

- **mayordomo_caos**: `ACCION1` a `ACCION6` están dibujadas al 76 % de la escala de marcha. El juego lo corrige ampliando, con algo menos de detalle. Convendría repetirlas a tamaño completo.
- **romero**: la marcha frontal ya usa el estilo bueno. Faltan los laterales y la espalda (vistas 3 a 7) en ese estilo: 4 poses × 5 vistas, 20 dibujos.

## 4. Armas en primera persona

La recarga completa dura 1,02 s. La pistola tiene 15 poses y es la referencia; las demás disimulan los saltos moviendo el arma entera (`docs/cambios/2026-12-25-arcade-recarga.md`).

| Arma | Poses de recarga | Faltan |
| --- | ---: | --- |
| fusil | 4 | 4: mano al cargador, cargador fuera, cargador entrando, cerrojo atrás |
| ballesta | 3 | 4: dos vueltas de manivela, calavera en mano, calavera encajada |
| lanzacohetes | 4 | 3: cohete en mano, cohete a medio entrar, cierre |
| doble | 4 | 3: vainas saliendo, cartuchos a medio entrar, cierre a medias |
| escopeta | 1 por cartucho | 2: mano baja con cartucho, mano subiendo |

- **Sacar y guardar**: todas usan una o dos poses. Una pose baja de entrada por arma lo resolvería.
- **Remate con machete**: no existe. El juego usa la patada.

## Formato de entrega

- PNG con transparencia real, sin halo claro ni sombra pintada en el suelo.
- Todas las poses de un demonio a la **misma escala** y con los pies a la misma altura. La marcha existente es la referencia.
- Las ocho vistas en el orden actual: 1 de frente, 3 de perfil, 5 de espaldas, 7 el otro perfil.
- Armas: el mismo lienzo que su hoja actual, con el antebrazo saliendo por abajo.

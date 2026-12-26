# Las sesenta mejoras: ánimas, campanas, acero, sangre, racha y el Espejo

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `mejoras-1`, encima de [Fuego y Pólvora](2026-12-26-fuego-y-polvora.md)

Con estas 21 el catálogo queda completo: 20 de arma, 20 de apoyo, 8 pactos y 12 evoluciones.

## Qué hay

| Mejora | Qué hace | Cómo se consigue |
|---|---|---|
| Vela de vuelta | El ánima que acierta vuelve y carga tu siguiente disparo; caben diez | Vencer a la Santa Compaña |
| Procesión | El ánima que mata se parte en dos, luego en tres | Santuario, oleada 15 |
| Luto | Cada ánima en el aire sube tu daño; cuentan veinte | Santuario, oleada 10 |
| Badajo | Cada salto pega más que el anterior | Plaza, oleada 5 |
| Toque a rebato | Cada doce impactos, el golpe se repite en todos los de alrededor | Taberna |
| Campanero | Tras un remate, tus disparos siguientes saltan a todos | Plaza, oleada 20 |
| Taladro | Las balas atraviesan | Taberna |
| Plomo pesado | La última quinta parte del cargador pega mucho más | Taberna |
| Bala de sangre | Disparar cuesta vida y pega más; nunca mata | Vencer al Decapitado |
| Sangría | Las balas dejan herida y el remate la revienta | Vencer a la Serpiente |
| Cuenta larga | Cada baja seguida sube el daño; un golpe la parte por la mitad | Taberna |
| Espejo de feria | Repite la mejora de apoyo que cogiste justo antes | Santuario, oleada 20 |
| Pactos del avaro, del silencio y del sordo | Créditos sin gastar, ánimas o saltos, con su castigo | Taberna |
| Noche de ánimas | Procesión + Luto: las ánimas esperan contigo hasta tener presa | Evolución |
| Volteo general | Badajo + Campanero: los saltos dan otra vuelta | Evolución |
| Sangre hirviendo | Sangría + Balas de brasa: la herida de quien arde revienta sola | Evolución |
| Bala única | Plomo pesado + Ojo clínico: la última bala lo atraviesa todo | Evolución |
| La mala hora | Bala de sangre + Último aliento: con poca vida disparar es gratis y matar cura | Evolución |
| Fiesta mayor | Cuenta larga + Caos santo: el Caos dura lo que dure la racha | Evolución |

- Las cartas de ánimas esperan a que lleves ánimas; las que mejoran saltos, a que algo salte; el Espejo, a que tengas otra de apoyo. El Espejo dice en la carta cuál va a repetir.
- Seis mejoras antiguas estrenan icono propio: antes lo compartían.

## Arreglos

- Bala rebotada: si el demonio está solo, el golpe le da dos veces. Antes las campanas no servían contra un jefe a solas.
- Con cuatro de Acero, el triple daño tras recargar se aplicaba a la segunda bala. Ahora va en la primera.
- Si se abrían dos mejoras a la vez, sólo se anunciaba una.
- El tanto por ciento ya no se separa de su número al partir líneas.
- En La Taberna, en vertical, el precio se encogía junto a los artículos de muchos niveles.

## Topes

48 ánimas en el aire, 24 esperando, 24 saltos por bala y 14 blancos por toque a rebato. Lo que repite un golpe no vuelve a contar para repetirse.

## Dónde está

- `bendiciones.gd` (`tiro()` prepara cada disparo, `atravesar()`, `ef()` para el Espejo), `balas_rotas.gd`, `partida.gd`, `desbloqueos.gd`, `taberna.gd`.
- `recursos_propios/reliquias_3.png` y `reliquias_4.png`: iconos 124 a 147.
- Prueba: `tools/prueba_arcade_sesenta.gd`.

## Pendiente

- Plomo con sangre es la build más floja: ver [el ajuste final](2026-12-26-ajuste-final.md).
- `arcade_puente` falla a veces: la Borracha roza el centro del tablero al caer (297,5; 8,1; 0,5). Pasaba igual antes de estas mejoras. La prueba ahora dice quién y dónde.

# Fuego y Pólvora: nueve mejoras nuevas

- **Fecha:** 26 de diciembre de 2026
- **Rama:** `mejoras-1`, encima de [builds y equilibrio](2026-12-26-builds-y-equilibrio.md)

## Qué hay

| Mejora | Qué hace | Cómo se consigue |
|---|---|---|
| Charco de aceite | Dar a uno que arde deja un charco ardiendo | Puente, oleada 10 |
| Aire de fuelle | Cada demonio que arde cerca acelera tu disparo; cuentan diez y un jefe vale por diez | Puente, oleada 15 |
| Lumbre en los pies | Correr deja un rastro ardiendo | Puente, oleada 20 |
| Mecha corta | Cada explosión seguida pega más; se corta a los 1,5 s y cuentan veinte | Plaza, oleada 15 |
| Metralla | Cada explosión clava esquirlas que encienden y rebotan | Vencer al Comediante |
| Pacto de la lumbre | El fuego quema el doble y a ti también | Taberna |
| Pacto de la mecha | Explosiones el doble de fuertes; de cerca te hieren | Taberna |
| Mar de aceite | Los charcos crecen, queman el doble y no se apagan mientras mates | Charco + Lumbre en los pies |
| La gran traca | A las diez explosiones seguidas, una que barre la calle | Mecha corta + Traca final |

- Ninguna carta sale si no iba a servir: las de fuego esperan a que lleves algo que prenda, y las de explosión, algo que explote.
- Juntar dos de Fuego, además de alargarlo, hace que quien arde pegue un 30 % menos.
- Lo que te haces con un pacto duele, pero nunca es lo que te mata.
- Un demonio que pisa varios charcos sólo sufre el más fuerte.
- El aceite se dibuja dorado y a manchas para no confundirlo con la lava, que sí quema al jugador.

## Topes

Cuarenta charcos, veinticuatro explosiones en cola y cuatro por paso. La metralla rebota una vez y no vuelve a explotar. Con cuarenta demonios y todo junto, el paso más lento es de 1,8 ms en un Mac M; en un móvil no se ha medido.

## Dónde está

- `bendiciones.gd` (cartas, mecha, pactos), `balas_rotas.gd` (charcos, rastro, fuelle, metralla), `charcos.gdshader`, `desbloqueos.gd`, `taberna.gd`.
- `recursos_propios/reliquias_2.png`: iconos 112 a 123. Los tres últimos son de la tanda de Sangre y aún no se usan. Se recorta con `tools/preparar_reliquias.py --mas`.
- Prueba: `tools/prueba_arcade_fuego_polvora.gd`.

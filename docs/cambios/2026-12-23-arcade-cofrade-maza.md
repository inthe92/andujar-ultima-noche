# Sexta especie: cofrade de la maza

## Qué cambia y por qué
Introducir un enemigo pesado propio distinto del cofrade infernal anterior, sin elevar el número máximo de enemigos ni alterar los jefes de oleada.

## Dónde está
Aparece desde la ola 7, con hasta dos apariciones por ola y dos vivos simultáneos. Más resistente y lento (235 de vida base, 1,85 de velocidad), sin proyectiles; persigue al jugador. Comienza alternativamente un golpe al suelo y un barrido de fuego: aviso inmóvil de 0,78 s con rumbo fijado, zona cercana, daño de juego 24/20, recuperación de 2,85 s. Alejarse, salir por detrás del arco, estar a otra altura o detrás de un obstáculo evita el impacto. El barrido y golpe reutilizan el pool de 18 ondas visuales, sin luces o partículas nuevas. No entra en la selección de jefes, conserva cap de 36 enemigos y cenizas de 2,2 s.

El alias `cofrade_maza` enlaza las secuencias propias de combate, incluido `attack_sweep` si está presente. El atlas de la criatura se integra por separado y se exige en el verificador de exportación web.

## Cómo comprobarlo
`Godot --headless --path . --script res://tools/prueba_arcade_cofrade_maza.gd -- --centro --arcade --solo` valida desde escena real aparición, cap, telegráfico, daño y esquiva, límites, jefes y (al integrar la hoja) fotogramas de golpe/barrido, registro de cenizas. El test específico de la mecánica pasó 15/15 antes del arte. Suite `tools/equipo.py` incluye la prueba; diecinueve olas y jefes no cambian de regla.

## Al integrar
Equilibrio propuesto de juego, pendiente de evaluación humana. No incluye ni publica las hojas fuente. La integración de sprites y render en un dispositivo real corresponden a comprobación posterior.

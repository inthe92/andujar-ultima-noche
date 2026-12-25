# Ocho jefes sacados de leyendas de Andújar

## Qué cambia y por qué

- Entran **ocho jefes**: Nodriza de la Casa Cuna, Serpiente de la Judería, Comediante Apestado, Atlantes de Don Gome, Decapitado y Egilona, Bruja de Andújar, Bandolero del Olivo y Santa Compaña.
- Salen en las olas **3, 7, 12 y 17** y se turnan: ninguno repite hasta que han salido los ocho, también entre partidas. Los grandes finales de las olas 5, 10, 15 y 20 siguen igual.
- Todos avisan antes de golpear, con la postura o con un círculo en el suelo que no te sigue.
- Atlantes y Decapitado con Egilona van **en pareja**, con dos barras. Si cae uno, el otro se enfurece.
- El **Ánima** es también enemiga normal desde la ola 8.
- La jefa final se llama ahora **La Falsa Virgen**: es un demonio disfrazado, no la Virgen.
- La Nodriza trae huellas de niño y una caja de música. No hay niños a los que disparar.

Las láminas de un jefe pesan hasta 8 MiB. Se cargan una ola antes y se sueltan cuando ya no salen, así que nunca están los ocho en memoria.

El arte lo ha generado Sebastián con Gemini. Qué hay de cierto en cada historia está en [docs/leyendas.md](../leyendas.md).

## Dónde está

- `noche/arcade/leyendas.gd`: ataques, parejas, turnos y dibujo de avisos.
- `noche/arcade/demonios.gd` y `director.gd`: especies y momento de salida.
- `noche/arcade/recursos_propios/`: una carpeta y un manifiesto por personaje.
- `tools/preparar_leyendas.py` recorta las láminas, que no se versionan.
- `user://arcade-leyendas.json` recuerda a quién le toca. No toca los guardados.

## Cómo comprobarlo

- `tools/prueba_arcade_leyendas.gd`: cada ataque avisa, alcanza a quien se queda quieto y se esquiva corriendo; turnos, parejas, guardado y límites de enemigos.
- `tools/arcade_web/verificar.py` exige los recursos y su tamaño.

## Al integrar

Falta probarlos en un móvil y ajustar vida y daño con partidas de verdad. Las pruebas `arcade_arsenal`, `arcade_ritmo`, `arcade_demonios` y `arcade_elenco_ritual` admiten ahora las parejas y miden aparte la memoria de las leyendas. El límite del elenco normal no sube.

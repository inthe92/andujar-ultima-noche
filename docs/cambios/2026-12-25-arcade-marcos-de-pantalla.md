# Marcos de pantalla ilustrados

## Qué cambia y por qué
Lo que le pasa al jugador se nota en los bordes de la pantalla, sin tapar la acción:

- **Sangre** al recibir daño: más cuanto más fuerte el golpe, casi nada si lo para el chaleco. Se limpia en un segundo. Con 25 de vida o menos queda un latido.
- **Fuego** con el lanzallamas; crece mientras se dispara.
- **Venas y cuernos** con Berserk.
- **Oro de orfebrería** con la invulnerabilidad.

Los tres poderes parpadean en sus últimos tres segundos. El velo rojo que cubría toda la pantalla baja al 30 % en Arcade; las gotas que señalan de dónde viene el golpe siguen igual.

## Dónde está
`noche/arcade/marcos.gd`, llamado desde `hud.gd`; láminas en `recursos_propios/marcos`. `noche/dano_pantalla.gd` admite ahora un velo más suave.

Las esquinas se dibujan siempre a la misma escala. En vertical el marco va entre la cabecera y el pie, y se funde a media altura en vez de estirarse.

## Cómo comprobarlo
`tools/prueba_arcade_marcos.gd`, que comprueba también que el centro de las cuatro láminas está vacío.

## Al integrar
Historia conserva su velo: el parámetro nuevo vale 1 si no se indica. Cuatro texturas de 1024×576, que sólo se cargan cuando hacen falta. `verificar.py` las exige en la versión web.

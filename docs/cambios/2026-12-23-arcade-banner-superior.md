# Banner de información superior
**Rama:** arcade/ultima-resaca

## Qué cambia y por qué
El usuario solicita reunir la información de arriba en un banner rectangular al mismo estilo del HUD inferior. Un marco continuo compacto (53–66 unidades de alto en horizontal) de cinco paneles de madera, hierro, remaches y cartelas de latón presenta créditos, nivel/XP y arma siguiente, oleada/restantes, puntos/racha y tiempo/FPS. El estado CAOS aparece en créditos y la racha en puntuación, con sus medidores. Las habilidades activas se agrupan en una segunda franja compacta que solo aparece si hay poderes. Los rótulos van en la propia madera para que el banner sea más fino. Avisos transitorios quedan debajo, sin solapar estadísticas.

## Dónde está
`noche/arcade/hud_romero.gd` y `noche/arcade/hud.gd`.

## Cómo comprobarlo
Arrancar Arcade con Jugar.command. Captura visual Metal 1280×720 y perfil de prueba con créditos, XP, oleada, tiempo y arma desbloqueada. No modifica jugabilidad ni introduce efectos 3D.

## Al integrar
Solo Arcade. Estética y materiales compartidos entre ambos marcos.

# Efectos gráficos originales
## Qué cambia y por qué
La hoja aportada de 1536×864 se convierte en 28 recortes RGBA nativos de 224×224; se elimina el fondo blanco y conserva humo/chispas/fuego y núcleos luminosos. Los impactos reales muestran destello y chispas; los pulsos existentes reproducen explosión y cola de humo. No se altera daño, cadencia, puntería, armas ni trayectoria.
## Dónde está
`noche/arcade/efectos_graficos.gd`, `efectos_graficos.gdshader`, `resaca.gd`, `noche/partida.gd` y `arena.gd`. Un solo MultiMesh acotado a 18 instancias y cuatro filas de siete fotogramas, sin luces ni sombras.
## Cómo comprobarlo
`tools/prueba_arcade_efectos.gd` usa disparo real y onda existente, atlas, cap, caducidad, transición y reinicio; captura real en Compatibility.
## Al integrar
Sólo Arcade. El original privado permanece en fuentes y el PCK contiene únicamente el recorte transparente.

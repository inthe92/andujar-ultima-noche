# Recursos de artistas en la vista 3D de primera persona

**Fecha** · 2026-12-23
**Rama de origen** · `codex/mountains-escritorio`

La primera propuesta de geometría procedural no obtuvo aprobación artística. Se sustituyen las manos por la malla original riggeada WRAD Arms de Wriks (CC0), la pistola de servicio por el modelo de Syntaxes of Play (CC0), y la escopeta por la malla de 3Dexter (CC0). La variante ornamental Handgun de Berni se conserva como referencia no activa, pues se corresponde peor con un arma de dotación. Cada recurso conserva su licencia o referencia a las condiciones publicadas en su subcarpeta de `noche/viewmodel/externos/`. Se exporta una variación del atlas de brazos original con mangas oscuras gastadas; no se sustituye la geometría del artista.

## Dónde está
- `noche/viewmodel/externos/wrad/`: GLB, documentación y licencia original CC0, atlas de mangas derivado.
- `noche/viewmodel/externos/syntaxes/`, `dexter/`, `berni/`: FBX y texturas originales, licencias y referencias.
- `noche/viewmodel/brazos_wrad.gd`: pose esquelética diferenciada según equipo, con manos y dedos curvados y movimiento de apoyo en recarga.
- `noche/viewmodel/modelos.gd`: instancia artística de pistola y escopeta; la escopeta de recogida que reutiliza `arma(1)` usa la misma malla. Las herramientas de campo y el fusil especial conservan su representación anterior hasta disponer de recursos adecuados.
- `noche/viewmodel/vista.gd`: encuadre y animación de primera persona. No altera simulación, daño, munición, HUD, persistencia ni paquetes.
- `tools/prueba_vista_armas_3d.gd`: comprobación adaptada al nuevo esqueleto.

## Pruebas
Godot 4.7.2 macOS Apple M3, Forward+ Metal. Prueba real en Historia y fotogramas de pistola, destello, recarga, escopeta y formato vertical. Fueron necesarias varias iteraciones de alineación y color. Ejecutar `Godot --path . --script res://tools/prueba_vista_armas_3d.gd -- --centro --solo --historia`; sin interfaz usar `--headless`. Verificar especialmente poses durante el cambio y en recarga. Pendiente aprobación artística humana, rendimiento Steam Deck y cooperativo en red. No son mecanismos funcionales; exclusivamente mallas de representación visual. No se exportó ni publicó el proyecto.

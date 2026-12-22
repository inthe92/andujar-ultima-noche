# Reconstrucción transitable de San Miguel
**Fecha** · 2026-12-22
**Rama** · `codex/mountains-escritorio`

## Qué cambia y por qué
Primera versión 3D del interior tomando la fotografía y el plano histórico aportados. Conversión aproximada de la escala del plano (25 metros / ~354 píxeles). Tres naves, eje central de ~9,9 m, ancho total de ~21,7 m; tramos longitudinales según las separaciones de pilares del plano. Bóvedas de crucería y terceletes estrellados, pilares compuestos y capiteles de piedra, 28 bancos, vanos altos, presbiterio poligonal, retablo de tres cuerpos con relieves y paneles extraídos de la referencia, altar y candelabros. Se incluyen capillas laterales, pila bautismal, base del campanario y distribuidor/sala de sacristía. Las alturas y elementos no visibles son aproximaciones artísticas, no un levantamiento arquitectónico exacto.

## Dónde está
`noche/iglesia/SanMiguel.tscn`: escena nativa editable, con grupos semánticos, mallas, luces y colisiones. Generador de geometría `tools/modelar_san_miguel.gd` (importar recursos antes de regenerarla); materiales `material_iglesia.gdshader`. La foto original para el retablo está en `noche/iglesia/ReferenciaRetablo.jpg`; plano en `docs/referencias/san-miguel-planta.jpg`. Controlador `visita_san_miguel.gd`. Se abre desde la plaza mediante E/Y cerca de la portada, exclusivamente en modo Visita. El interior usa un mundo separado para evitar superponerse al perímetro urbano, y conserva la posición y simulación exterior al volver.

## Cómo comprobarlo
Abrir SanMiguel.tscn y pulsar F6; WASD/mando y ratón/stick derecho. En Centro ejecutado con --centro --visita, acercarse a la puerta de San Miguel, E/Y para entrar; Esc/B o E/Y al regresar a la puerta para volver a la calle. `tools/prueba_san_miguel.gd` verifica el recorrido central y lateral, capillas, sacristía, colisiones y retorno a la posición exterior. Prueba real Godot 4.7.2 headless y Metal/Forward+: cero fallos. Puestos de Historia: Inés intacta y ruta 39 puntos, cero fallos. Capturas reales revisadas.

## Al integrar
Historia y cooperativo no activan esta entrada de prueba; su contenido narrativo y las interacciones se añadirán cuando se decidan. El exterior de San Miguel no se modifica. Mallas y materiales nativos, no planos de sprites para arquitectura. No se ha medido rendimiento en Steam Deck. Cambios locales al redactar esta nota.

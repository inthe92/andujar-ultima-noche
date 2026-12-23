# Naranjos 2D incendiables: seis fases animadas en un lote

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué

Se adapta la hoja de seis estados aportada por Sebastián a los 42 naranjos existentes. Por decisión posterior del usuario se reemplaza sólo su representación Arcade por sprites 2D, con una única malla múltiple; los GLB sanos se conservan ocultos y son restaurables. Los otros tipos de árbol siguen en 3D hasta tener su arte específico. Un pulso de daño ficticio de al menos 35 unidades, próximo y visible, puede encender un naranjo. No se altera la lógica de daño, bajas, puntos, experiencia, créditos, oleadas, geometría de tránsito ni alcorques.

1. Sano: sprite verde original, ligera oscilación de copa con base fija y sin parpadeos.
2. Prendiendo (2,2 s): árbol completo con los primeros focos de llama.
3. Incendio medio (2,7 s): copa con más llama.
4. Llama total (2,9 s): tarjeta de incendio de la hoja.
5. Calcinado (3,8 s): ramas negras y brasas originales.
6. Tocón: tarjeta estática de los restos originales y fin del procesamiento de ese incendio.

Los seis cuadros se guardan en un único atlas 384×448 RGBA, máscara limpia del blanco, con ancla de base común y tamaño proporcional a cada árbol. Las proporciones se conservan según altura y ancho del modelo anterior, con variantes reflejadas deterministas. Un MultiMesh para los 42 naranjos; máximo seis incendios activos. Se actualiza el lote solo al cambiar estados, no por fotograma. No se crean luces dinámicas, humo volumétrico, objetos de colisión, partículas ni propagación. El reinicio recupera todos los sprites sanos y salir del gestor recupera las mallas originales. Los árboles de otras especies no se modifican.

## Dónde está

- `tools/extraer_naranjo_incendio.gd` y `noche/arcade/recursos_propios/NaranjoIncendio.png`; la fuente de referencia queda ignorada.
- `noche/arcade/naranjos.gd`, `noche/arcade/naranjo_incendio.gdshader`: gestor y lote.
- `noche/arcade/director.gd`, `noche/arena.gd`, `noche/arcade/resaca.gd`: inicio, avance, reinicio y pulso.
- `tools/prueba_arcade_naranjos.gd`.

## Cómo comprobarlo

Godot 4.7.2 con el mapa real de Andújar: 42 naranjos encontrados. Un pulso real débil no enciende y uno fuerte activa el árbol; se comprueban todas las transiciones, límite de seis simultáneos, tocón sin proceso, ausencia de cambios en colisiones, progreso y alcorques, y restauración en reinicio. El objetivo es ahorrar recursos, no se afirma un valor sostenido de FPS.

## Al integrar

Sólo Arcade. No se altera la escena editable ni las colisiones físicas de los naranjos, ni el survival horror anterior. El atlas debe estar importado para exportación nativa o web.

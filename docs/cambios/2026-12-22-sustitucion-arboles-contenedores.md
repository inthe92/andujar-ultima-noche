# Sustitución de naranjos, plátanos y contenedores por modelos 3D

Rama: codex/mountains-escritorio, cambios locales. Se integran los recursos nuevos en noche/atrezzo/Arboles3D_Hojas y noche/atrezzo/Contenedores.

## Qué cambia y por qué
- Las cuatro escenas reutilizables NaranjoAlto, NaranjoAncho, NaranjoViejo y Platano muestran las mallas GLB revisadas con hojas en planos cruzados, alfa recortada y ramas/troncos reales. Se oculta el sprite anterior mediante un shader que descarta todos sus píxeles. La raíz Sprite3D queda únicamente como anclaje de compatibilidad para conservar la escala, pixel_size, visibilidad, posición, índice de colisiones de troncos y sombras de contacto preexistentes.
- Se sustituye el Contenedor de Calle por modelos reales de restos, envases, papel o quemado, con una caja de colisión registrada como obstaculo_centro. Los recursos restantes del pack se mantienen disponibles para uso manual. No se mueve ningún nodo del mapa ni se retiran los almezes/jacarandas, porque no se han creado todavía sus modelos específicos.
- El script @tool sustituto_atrezzo_3d.gd ajusta automáticamente la altura y anchura al sprite previo y permite fijar variante en el Inspector. Los modelos no siguen a la cámara. No se añaden nuevas sombras dinámicas costosas. objetos.gd conserva el sombreado de otros sprites y evita sobrescribir el material invisible del anclaje.
- centro.tscn no cambia (comparación byte a byte con la copia de seguridad local).

## Dónde está

- `noche/objetos/`: escenas reutilizables NaranjoAlto, NaranjoAncho, NaranjoViejo y Platano, script y shader de anclaje.
- `noche/atrezzo/Arboles3D_Hojas/` y `noche/atrezzo/Contenedores/`: modelos, texturas y escenas de catálogo.
- `noche/atrezzo/Calle/Contenedor.tscn`, `noche/objetos.gd` y `tools/prueba_arbolado_y_contenedores_3d.gd`.

## Cómo comprobarlo
Godot 4.7.2 en Mac: 47 árboles, 4 contenedores, cero fallos; comprobadas mallas, material de anclaje que descarta los píxeles, altura conservada y colisiones de contenedores. Puestos de Historia: cero fallos, ruta hasta Inés de 39 puntos, idéntica a la prueba previa de esta edición. Prueba general llega a la evacuación con los cuatro diálogos y dos fallos previos de aserciones relativas al encuentro y puestos de enemigos. No se afirma que toda la campaña esté sin fallos.
Verificación gráfica pendiente: ejecución gráfica local y acceso al editor no disponibles por timeout de revisión de permisos, sin permiso rechazado. La prueba headless sí se completó. Pendiente medir rendimiento real en Steam Deck.

## Al integrar
Guardar y recargar centro.tscn o reabrir el proyecto si Godot estaba abierto. Seleccionar el nodo de árbol/contenedor y cambiar su variante, escala o pixel_size. Para añadir otros modelos se pueden arrastrar sus .tscn del catálogo. No hay commit ni subida.

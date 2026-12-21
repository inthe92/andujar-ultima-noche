# Inventario, pausa y guardado manual

**Origen** · `codex/mountains-escritorio` · [62b268a](https://github.com/inthe92/andujar-ultima-noche/commit/62b268a)

## Qué cambia y por qué

El inventario separa armas y munición, objetos clave, consumibles y archivos. Los testimonios se pueden releer. El jugador puede llevar tres botiquines y decidir cuándo recuperar hasta 35 puntos de salud. La pausa permite continuar, guardar, cargar y salir. El guardado manual queda separado de los dos autoguardados.

## Dónde está

`noche/inventario.gd` muestra las secciones. `noche/historia.gd` conserva el progreso. `noche/portada/menu.gd` y `noche/portada/archivo.gd` gestionan la pausa y las partidas. `noche/arena.gd` dirige los controles.

## Cómo comprobarlo

Pulsa I, cambia de sección con las flechas y usa Intro. Abre la pausa con Esc o P. Guarda, cambia la salud y carga. En Godot sobre Mac M3 se recuperaron los 75 puntos guardados, una bengala y una luna rota. Se comprobó la interfaz en horizontal y vertical. Al sobrescribir quedaban una partida manual y dos automáticas.

## Al integrar

Las partidas de escritorio anteriores reciben valores iniciales para `botiquines`, `rotos` y `abiertos`. Conserva estos campos al modificar el guardado. Las animaciones y los proyectiles en curso no se restauran.

# Puestos de enemigos de Historia editables en el mapa

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio` (`91b4606`)

## Qué cambia y por qué

Los 28 puestos originales de Historia se guardan como `Marker3D` en `centro.tscn`, incluidos los que dependen de coches, ambulancias y la ofrenda. No son 28 enemigos simultáneos: las condiciones y la búsqueda de un sitio seguro siguen activas. La simulación, los modelos reales de combate, las bajas, checkpoints, armamento y eventos no se duplican ni se cambian. Las otras modalidades conservan su propio sistema. El jefe de la azotea no forma parte de estos puestos.

## Dónde está

- `Centro/Enemigos/Prologo` y `Centro/Enemigos/PrimerTestimonio` en `noche/centro.tscn`.
- `noche/punto_enemigo.gd`: propiedades en el Inspector y vista previa del modelo existente (solo en el editor, sin colisión, sin ejecutarse como NPC). El giro del marcador se aplica a la orientación inicial si se activa esa opción.
- `noche/historia.gd`: lee los marcadores al recoger la pistola o terminar el primer testimonio. Los puestos existentes conservan la búsqueda antigua de posición transitable; para colocar uno exactamente donde está el marcador, elige `Posición exacta` y colócalo sobre suelo transitable. `Punto transitable más próximo` sirve para el primer encuentro. Los puestos vinculados conservan su referencia y permiten editar su desplazamiento; si se quiere uno independiente, vaciar `referencia` y elegir `Ninguno` en `condicion`.
- `tools/prueba_marcadores.gd`: prueba de la escena, generación, habilitación, nueva posición y orientación.

## Cómo comprobarlo

1. Abre `noche/centro.tscn`, despliega `Centro → Enemigos`, selecciona un puesto y pulsa F para localizarlo. Verifica la vista previa y mueve el nodo con las herramientas del editor. En el Inspector puedes cambiar el tipo, condición de aparición entre los dos eventos existentes, la orientación inicial, o desactivar el puesto. Para crear otro duplica un marcador, revisa su evento y elimina la referencia si es independiente.
2. En modo Historia, el prólogo debe iniciar vacío. Recoge la pistola y luego habla con Inés; los puestos se activan en sus respectivos momentos. F8 permite entrar en los puntos de prueba sin repetir toda la campaña.
3. Pruebas ejecutadas en Linux con Godot 4.8 (el repositorio apunta a 4.7.2): `godot --headless --path . --script res://tools/prueba_historia.gd -- --centro --solo --historia` completa la historia con **0 fallos**; `godot --headless --path . --script res://tools/prueba_marcadores.gd -- --centro --solo --historia` da **0 fallos**. Se validó que los 28 marcadores existen y no tienen malla durante el juego, que la primera posición coincide con la original, que al mover un marcador cambia su posición y que todos los recursos de vista previa existen. También se abrió `centro.tscn` con el editor headless y sin errores de script. Pendiente comprobar personalmente la selección y la apariencia en el editor visual de macOS con Godot 4.7.2.

## Al integrar

El cambio parte de la rama más avanzada que estaba pública al preparar el parche. No mezclar con `main` sin revisar diferencias, ni sobrescribir `centro.tscn` entero. Aplicar el parche sobre una copia o rama de trabajo y comprobar las modificaciones previas mediante `git apply --check`. No se ha actualizado el remoto. No se incluyen los `.import` generados por Godot 4.8.

## Integración local en Mac

El mapa guardado en Andujar-Escritorio tiene dos ambulancias siniestradas adicionales. Se añadieron sus dos marcadores (30 en total) y se conservó íntegramente el contenido preexistente del mapa. La integración usa el mapa guardado local, no una copia del mapa remoto.

Prueba local con Godot 4.7.2: `--headless --path . --script res://tools/prueba_marcadores.gd -- --centro --solo --historia` termina con código 0 y `MARCADORES · fallos 0`. Godot emitió un aviso del sistema de certificados de macOS, ajeno a la prueba. No se modificaron las otras escenas ni se publicó el cambio. Pendiente la comprobación visual en el editor.

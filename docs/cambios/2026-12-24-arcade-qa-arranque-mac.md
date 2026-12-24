# Inicio visible de macOS Arcade QA

## Qué cambia y por qué
La primera carga del mapa y preparación de shaders Metal podía mostrar únicamente un fondo negro (el texto de carga general estaba vacío). En el preset QA macOS, el inicio sin argumentos muestra un mensaje en pantalla, espera a presentar un cuadro y carga el mapa de forma síncrona. La carga gráfica Compatibility llegó al aviso real en menos de 32 segundos; Forward+ tardaba más de un minuto en la prueba de arranque. La feature exportada `arcade_qa` selecciona renderer Compatibility de forma exclusiva y activa el vaciado del log tras cada print para facilitar el diagnóstico. En esta combinación usamos la misma compensación nocturna que en la edición web (brillo .95, contraste 1.06 y luz ambiental .31), sin reescribir los materiales.

## Dónde está
`noche/portada/inicio.gd`, `noche/arena.gd` y `project.godot`: override de renderer y salida de diagnóstico por feature.

## Cómo comprobarlo
Abrir el binario nativo exportado sin argumentos y comprobar primero el mensaje de carga y después el aviso; validar el renderer efectivo en consola. Ejecutar `tools/prueba_arcade_qa.gd` con `--rendering-method gl_compatibility -- --centro --arcade --qa-local --solo` y verificar captura jugable y los informes. Se registran dos hitos de arranque: preparando inicio y aviso de entrada listo. Si falla la carga, muestra un error en lugar de dejar una pantalla negra.

## Al integrar
No se toca el arranque web ni Deck ni el renderer Forward+ por defecto del proyecto: el override requiere la feature propia del export QA macOS y un ajuste estrictamente local a ese modo. Conservar el resto de perfiles y condiciones.

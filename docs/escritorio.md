# Mountains of the Damned · The Last Pilgrimage

## Arranque y restauración

Usa Godot 4.7.2 y abre project.godot. F5 o los lanzadores Jugar.command y Jugar.bat abren la portada. El mapa de Historia se edita en noche/centro.tscn. El respaldo local respaldo/pre-escritorio-9a19160 identifica la revisión anterior. Para revisarla sin tocar el trabajo actual se puede usar `git worktree add ../anterior respaldo/pre-escritorio-9a19160`.

La escena inicio.tscn pide Centro en segundo plano. La instancia, la navegación y la creación de mallas siguen en el hilo principal. La cámara de portada encuadra el Ayuntamiento, la ofrenda y el eclipse del propio nivel. La niebla de portada usa una copia del entorno y se retira al jugar. El viento, la campana y el clic de navegación se sintetizaron para el proyecto.

## Controles y progreso

Usa las flechas, Intro y Esc, el ratón o la cruceta y A/B. Ajustes permite cambiar la presentación, la escala interna 3D, perfil gráfico, sombras, resplandor, niebla volumétrica, sincronización, volumen y sensibilidad. La escala 3D mantiene la interfaz independiente. En pantalla completa se usa el tamaño del monitor. El perfil equilibrado parte del 80 % con niebla de profundidad. El alto activa la volumétrica en Forward+.

| Acción | Teclado y ratón | Mando |
|---|---|---|
| Movimiento y cámara | WASD y ratón | Palancas izquierda y derecha |
| Disparo, recarga | Botón izquierdo, R | Gatillo derecho, X |
| Interacción, confirmar | E o Intro | A |
| Saltar, cambiar arma | Espacio, Q | LB, RB |
| Inventario, teléfono | I, M | Y, View |
| Puzles | Número o clic | Cruceta y A |
| Volver o pausar | Esc | B o Start |

El archivo de Historia conserva dos autoguardados y una partida manual independiente en user:// con escritura temporal. Registra avances, escalera, bengalas, suministros, ventanillas rotas y maleteros abiertos. Recupera al jugador y reconstruye los enemigos aún vivos. La fase exacta de las animaciones, los proyectiles y el estado transitorio de la IA no se guardan. La marca refugio.save corresponde al anterior modo de evacuación. El directorio histórico se mantiene para los ajustes y archivos nativos del Mac. La partida del navegador no se importa automáticamente.

Esc o P abre la pausa durante el juego. Guardar pide confirmación si ya hay una partida manual. Cargar muestra fecha y objetivo de cada archivo. Salir pide confirmación antes de cerrar el juego. Con I se abre el inventario. Izquierda y derecha o LB y RB cambian de sección. Intro o A permite usar un botiquín, consultar el teléfono o equipar armas. Archivos conserva los testimonios recibidos y la nota de Telefónica.

Un disparo rompe la luna alcanzada de los coches rojos y de policía. Para recuperar munición del habitáculo acércate por el lado abierto y usa E o A. Las llaves del agente Ruiz permiten abrir el maletero desde atrás. Cada una de las dos patrullas señaladas contiene una bengala. Se abre con una pulsación y se recoge con otra.

El atlas de suministros usa mapas de [Metal Plate 02](https://polyhaven.com/a/metal_plate_02), [Rusty Painted Metal](https://polyhaven.com/a/rusty_painted_metal) y [Brown Leather](https://polyhaven.com/a/brown_leather) de Poly Haven bajo [CC0](https://polyhaven.com/license). Para regenerarlo en Mac se usa tools/materiales_suministros.py con Pillow, NumPy e Impact, se importa el PNG y se ejecuta tools/suministros.gd. El juego incluye el atlas ya horneado.

Historia comienza sin armas. La salida de Juego Pelotas activa el texto de la música. Sigue el rastro por Ollerías y recoge con E la pistola de servicio del agente caído. Tiene siete balas y ninguna de reserva. Al hablar con Inés se recuperan las demás armas de la campaña, 45 balas de reserva y 16 cartuchos. Las cajas de las patrullas entregan hasta 15 balas o 9 cartuchos. Puedes guardar hasta tres botiquines de las ambulancias. Al usarlos recuperas hasta 35 de salud. La presentación usa una única vista 3D secundaria de 512 × 320 que deja de renderizar al cerrar. Las cajas no se consumen si no hay espacio. El contenido de cada punto se conserva hasta que se recoge. La máscara guardada sigue el orden de los vehículos válidos del mapa actual. Si se reordenan en otra versión habrá que migrar los identificadores.

## Auditoría y migración

| Ámbito | Decisión |
|---|---|
| WebGL y shaders | Se cambió el renderizador de escritorio a Forward+. Se conservan las texturas de baja resolución, la luz precalculada y la niebla por profundidad. Se importan variantes ETC2/ASTC para Apple Silicon. Los materiales sin iluminación siguen usando su propia luz. |
| Distribución | El preset web y el flujo de Pages se archivaron en docs/legado. El exportador web, el HTML, la carga por fragmentos, MEMFS, los reintentos y las verificaciones SHA de Pages quedan como historial y no intervienen en el arranque nativo. |
| Red | Los modos antiguos siguen en arena.gd y partida.gd. El código de salas web y las dependencias PeerJS y QR quedan fuera del menú y de la exportación de herramientas. Se conserva ENet. |
| Entrada y almacenamiento | Las ramas de JavaScriptBridge para pointer lock, invitaciones y localStorage quedan inactivas en escritorio. Los lanzadores arrancan sin parámetros. Los argumentos históricos se conservan para pruebas. |
| Audio | El juego mantiene fuentes espaciales AudioStreamPlayer3D y música en streaming. Las rutas que requieren muestras web de voz y sirena están condicionadas por plataforma. Los sonidos de portada se reproducen en primer plano y no requieren una fuente física en el mapa. |
| CPU y memoria | Se conserva la simulación a 60 Hz. Persisten los lotes de ciudad, faroles y residuos, el índice espacial para oclusión, los límites de distancia y la reutilización de materiales. Los nuevos halos de vehículos y adornos comparten el MultiMesh de farolas. Los cristales usan el atlas de fachadas. La luz indirecta se calcula al construir el escenario. No hay un foco dinámico por bombilla. |
| Riesgos | Siguen pendientes perfiles de memoria en sesiones largas y en Steam Deck, optimización de la primera compilación de shaders y revisión de avisos de referencias al forzar el cierre. Los límites de la red se mantienen por compatibilidad. |

## Medidas

MacBook Air M3 de 16 GB. El script tools/medir_escritorio.gd recorre tres cámaras en Plaza de España, Ollerías y el entorno de Truco. Descarta 45 fotogramas por punto y mide 120, sin combate. Se pidió desactivar sincronización y quitar el límite de FPS. Las dos ejecuciones Metal quedaron cerca de la frecuencia de la pantalla. Los promedios no demuestran una ventaja equivalente de GPU.

| Prueba a 1280 × 720 | FPS medios | P95 de tiempo por fotograma |
|---|---:|---:|
| Compatibility inicial | 150,34 | 11,69 ms |
| Mobile inicial | 60,02 | 17,90 ms |
| Forward+ inicial | 60,01 | 17,92 ms |
| Forward+ con cambios | 59,99 | 17,83 ms |

La variación es pequeña y la resolución 3D ahora se desacopla de la interfaz. La decisión prioriza Metal, niebla volumétrica opcional y efectos futuros. Estos datos no acreditan 60 FPS sostenidos durante toda la campaña. Repetir con cada perfil, combate, un equipo Windows con RTX 3070 y una Steam Deck a 1280 × 800 antes de fijar requisitos.

```sh
godot --disable-vsync --max-fps 0 --resolution 1280x720 --rendering-method forward_plus --script tools/medir_escritorio.gd -- --centro --solo --historia
godot --headless --script tools/prueba_historia.gd -- --centro --solo --historia --otro-orden
godot --headless --script tools/prueba_historia.gd -- --centro --solo --historia --tactil
godot --headless --script tools/suministros.gd
```

## Empaquetado

Instala las plantillas oficiales 4.7.2 de lanzamiento. Crea antes las carpetas hermanas Mountains-Windows, Mountains-Linux y Mountains-macOS. Usa `godot --headless --export-release Windows`, `Linux` o `macOS`. En Windows y Linux distribuye el ejecutable junto con Mountains.pck. La plantilla macOS universal contiene arm64 y x86_64. Se verificó localmente la firma ad hoc de la aplicación extraída del ZIP. Para distribución externa quedan pendientes firma comercial, notarización, revisión de derechos de los recursos heredados y validación de los controles físicos y de Steam. No se integra Steamworks en esta revisión.

### Créditos en la distribución

Incluir `docs/creditos.md` como `CREDITOS.md` en la raíz de cada ZIP de escritorio junto al ejecutable o la aplicación. Mantener los enlaces a autores, licencias y modificaciones de los efectos de sonido.

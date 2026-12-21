# Andújar · Última noche

Juego de acción original en primera persona para Godot 4.7.2. La arena **Las tres campanas** recompone los escenarios de Fórmula Mulo como un barrio imaginario de 80 × 76 metros. Se conservan las texturas y fachadas. Las alturas, la galería y las conexiones son específicas de esta ficción de terror. La variante **Travesía** conserva el recorrido urbano anterior, de 1.277 metros. El proyecto es independiente de la carpeta de la carrera.

## Créditos

La idea original de Andújar · Última noche es de Sebastián Peinado y Alberto Peinado. Ambos diseñan las mecánicas, deciden los cambios de jugabilidad y editan a mano los mapas en Godot. [GitHub de Sebastián](https://github.com/inthe92)

Usamos IA generativa como herramienta de apoyo en la programación, las pruebas y la creación de arte. Con Codex escribimos y revisamos código de Godot. También usamos IA para generar algunos recursos gráficos, como los sprites de los civiles agachados y las bengalas.

## Centro histórico

[Jugar solo o en cooperativo](https://andujar-ultima-noche.pages.dev/) · [Visita libre sin enemigos](https://andujar-ultima-noche.pages.dev/?centro&visita) · [Plano](https://andujar-ultima-noche.inthee123.chatgpt.site/plano-centro.png)

**Personajes en la ciudad.** [Fusilero en Ollerías](https://andujar-ultima-noche.pages.dev/?centro&visita=fusilero) · [Peregrino en la plaza de España](https://andujar-ultima-noche.pages.dev/?centro&visita=peregrino). Ambos enlaces abren la visita con las dos figuras estáticas. En Historia aparecen en las misiones 2 a 5, sin ataques ni colisión. Para moverlas edita los dos nodos de `noche/infectados/visitantes/Encuentros.tscn`. Cada acceso sitúa al jugador frente al eje local +Z de la figura. Para revisar el encuadre ejecuta `./Jugar.command --resolution 1152x648 --script tools/prueba_visitantes.gd -- --centro --solo --visita --visita-fusilero` o sustituye el último argumento por `--visita-peregrino`.


### Historia individual · La última noche

Elige **Historia · La última noche** y pulsa **Jugar solo**. En el escritorio, abre `Jugar.command` o `Jugar.bat`. Con Godot usa `-- --centro --solo --historia`. La exploración libre, las salas y Las tres campanas siguen separados de esta campaña.

Pulsa **M** para consultar la ruta dorada del móvil y **I** para ver el inventario y las pistas. Usa **E** junto a personas, interruptores, coches o la H. En pantalla táctil pulsa el botón de acción cuando aparezca. Las conversaciones y los puzles detienen la simulación. El punto de control se conserva al morir dentro de la misma partida. Al recargar la página se empieza de nuevo.

| Misión | Qué hacer |
| --- | --- |
| ¿Dónde está todo el mundo? | Sigue la música hasta Ollerías. La ciudad empieza sin enemigos ni apariciones. |
| No estás solo | Sigue el surco y busca a la primera superviviente. Puedes evitar al primer monstruo. |
| Los que quedan | Contrasta los testimonios. Recoge la escalera de Telefónica, apóyala bajo el cuadro y conecta la corriente para abrir el cierre de Truco. El último testigo es un policía. |
| Protocolo de evacuación | Abre dos patrullas en el orden que prefieras. Las marcas del móvil desaparecen al recoger cada bengala. |
| Algo bajo nuestros pies | Llega al Ayuntamiento y avanza de frente contra la escalera del andamio. En la cubierta, acércate a la H. |
| La última noche | Señaliza, esquiva las salpicaduras y usa los parapetos. Cuando llegue el helicóptero, vuelve a la H y embarca. |

La historia tiene 27 enemigos sin reposición y un jefe. El primer romero aparece en Ollerías en la segunda misión. Tras hablar con Inés se activan otros once romeros, un tamborilero a la entrada del Arco de Correos desde la plaza de la Constitución, cinco policías junto a patrullas, tres sanitarios junto a las ambulancias naranjas, tres cofrades en la ofrenda del Ayuntamiento y tres palomas entre Constitución y la plaza de España. Las posiciones se calculan sobre la red transitable. La evacuación tarda 75 segundos desde el final de la presentación. Abatir a la serpiente reduce la espera restante a un máximo de ocho segundos.

Inés es la romera con mantón rojo y vara de olivo. En Ollerías, acércate y pulsa **Hablar** o **E**. La conversación activa las patrullas. Los sanitarios cargan las palas y se abalanzan en línea recta. La descarga solo se produce al tocar al jugador y resta 15 puntos de vida. Un paso lateral o un disparo a tiempo evitan el contacto. Los cofrades bajan la vara de la hermandad y dan una estocada frontal. Se puede esquivar de lado. Las palomas sobrevuelan la calle, atacan en picado y se alejan tras el golpe de 5 puntos.

Los cinco modelos articulados están en `noche/infectados/reparto`. Las animaciones se calculan sobre sus esqueletos en Godot. Para regenerarlos con NumPy usa `python3 tools/articular_historia.py ~/Desktop/Andujar-Cinco-Modelos` con los GLB originales del estudio. Para verificar encuentros y diálogos ejecuta `./Jugar.command --resolution 1152x648 --script tools/prueba_reparto.gd -- --centro --solo --historia` y `./Jugar.command --resolution 1152x648 --script tools/prueba_mordisco.gd -- --centro --solo --historia`.

Los doce romeros y romeras usan [seis trajes 3D](noche/infectados/README.md). Al verte a menos de 15 metros corren a 5,2 m/s, se abalanzan y muerden. Si doblas una esquina buscan tu última posición durante 4,5 segundos. Cada uno tiene 200 puntos de vida. La pistola necesita cinco aciertos en la cabeza u ocho en el torso. Un disparo causa como máximo 46,25 puntos a estos enemigos, contando juntos los perdigones que alcanzan al mismo blanco.

El tamborilero avisa con un redoble al detectar al jugador, corre y levanta la baqueta. Puedes esquivar el golpe retrocediendo o saliendo de su trayectoria. Un impacto resta 16 puntos de vida. Tiene 240 puntos de vida y no reaparece.

En Historia, los cinco policías infectados usan el modelo de uniforme azul y esposas. Levantan los brazos y se lanzan en línea recta. Puedes esquivarlos o disparar durante el agarre para soltarte antes del mordisco. Cada mordisco hace 12 puntos de daño. Ruiz sigue siendo tu contacto en San Miguel. Los demás modos mantienen los disparos y la recarga.

La partida individual empieza en Juego Pelotas mirando al cruce con Ollerías. Puedes mover y girar el marcador `InicioJuegoPelotas` en `noche/centro.tscn`.

La progresión está en [historia.gd](noche/historia.gd), la ambientación en [relato.gd](noche/relato.gd) y la interacción en [diario.gd](noche/diario.gd). Los elementos de cada fase se crean en partida. Las escenas manuales conservan sus posiciones. El cuadro está a tres metros en `Telefonica/Cuadro` y la escalera en `Telefonica/Apoyo`. Usa E o el botón de acción para recogerla, apoyarla y subir. Gira cada conexión con un toque, clic o las teclas 1–9. Bajar conserva los giros. Las bengalas siguen a `CochePolicia6` y `CochePolicia3`. La H y el andamio dependen de la cubierta editable.

Ejecuta `./Jugar.command --script res://tools/prueba_historia.gd -- --centro --solo --historia --tactil` para recorrer la campaña por la malla de navegación, probar los dos cierres y verificar muerte, reintento y embarque. Las capturas se guardan en `revision/historia-*.png`. Añade `--headless` antes de `--script` para probar sin capturas.

**Exploración del centro.** En solitario y cooperativo hay seis monstruos compartidos desde el comienzo, sin oleadas ni reposición de bajas. Cada jugador puede percibir seis apariciones locales de esos monstruos, una vez por lugar, sin colisión, sonido ni daño. Tras una aparición transcurren al menos 65 segundos antes de otra. Se mantienen los ocho caballos caídos, las armas y el acceso libre a la azotea. Con **Sin NPC** activado se omite la campaña histórica. Desactiva también **Encuentros aislados** para dejar la ciudad vacía. La visita sin armas sigue vacía. Para revisar los doce puntos ejecuta `./Jugar.command --resolution 960x540 --script res://tools/prueba_terror.gd -- --centro --solo` y consulta `revision/terror-*.png`.

En `noche/centro.tscn`, abre **Centro → Tendidos**. Cada vano se mueve por separado con el gizmo. El eje X une las fachadas. **Ancho** ajusta la distancia entre anclajes y **Flecha** la caída del cable. **Adorno** añade el sombrero cordobés y las volutas. **Encendido** regula sus bombillas. La colocación se ha adaptado a la geometría del juego a partir de una referencia de la romería.

### Campaña archivada

La campaña inicia **Último vuelo** tanto en solitario como en cooperativo. Se mantienen los objetivos, los secretos y los tres minutos de defensa. Cada compañero adicional aumenta el daño enemigo un 10 % y añade dos plazas de refuerzo por oleada, hasta el límite de 45 enemigos simultáneos. El jefe gana 700 puntos de vida por compañero presente al aparecer. Las tres campanas se selecciona como Deathmatch en el menú original.

En **Último vuelo** empiezas con pistola. Para conseguir la escopeta, permanece 4 segundos junto al coche de policía marcado en la plaza de la Constitución. Si te alejas, se reinicia el progreso. La alarma atrae zombis al recogerla. En cooperativo los demás pueden recoger la suya del mismo coche ya abierto. Las cajas contienen la desbrozadora y el vareador. Mantente junto a cada uno de los cinco civiles durante 1,6 segundos. Tras el quinto rescate aparecen cuatro bengalas escondidas. Usa la brújula para buscarlas y pisa los cuatro lanzadores rojos en la plaza de España. Defiende el círculo durante tres minutos. El reloj se pausa si todos salís. Al completar la defensa se abre la escalera lateral del andamio del Ayuntamiento.

La partida guarda un punto de control al empezar los rescates, las bengalas, la defensa, la subida a la azotea y el combate con la serpiente. Al morir, toca la pantalla o pulsa Intro para repetir la fase con la salud llena y el equipo que tenías al empezarla. En cooperativo, cada jugador reaparece por separado mientras quede alguien vivo. Si cae todo el equipo, se recupera el último control compartido. Estos controles duran hasta que se cierra la partida.

La sala web permite elegir un nombre de hasta 16 caracteres por dispositivo y compartir la invitación con WhatsApp o un QR generado localmente. El anfitrión debe mantener la partida abierta. La invitación caduca cuando cierra la sala. El progreso de la misión es compartido. Las armas se conservan al reaparecer y se reinician al comenzar otra partida.

En Godot inicia con `./Jugar.command -- --centro --vuelo --solo`. Para jugar por ENet todos deben usar `--centro --vuelo` y añadir `--host` o `--join=IP` según corresponda. La prueba `./Jugar.command --headless --script res://tools/prueba_vuelo.gd -- --vuelo` comprueba los rescates simultáneos, la pausa de la defensa, la entrada tardía y el reinicio.

En **Las tres campanas** sales de Constitución mirando hacia Correos. Las tres campanas están en Ollerías junto a la ermita, junto a Caldereros y en Valenciana. Termina frente al Ayuntamiento. Para editar el mapa abre [centro.tscn](noche/centro.tscn) y consulta [cartografía, edición y pruebas](docs/centro.md).

### Editar el Ayuntamiento en Godot

En macOS abre **Editar Ayuntamiento.command**. También puedes abrir [centro.tscn](noche/centro.tscn) en Godot. Selecciona **Centro**, usa los botones del Inspector y pulsa **F** con el puntero sobre la vista 3D para encuadrar la selección.

En **Centro → Ayuntamiento → Cubierta** encontrarás las piezas. Activa los ejes locales con **T** si estás usando los globales.

- **Andamio** se desplaza por X local, paralelo a la fachada. Cambia la escala X para el ancho y Z para el fondo. Al terminar el movimiento, el editor recalcula la abertura de la fachada. Mantén juntos los pilares, la escalera y el desembarco al trasladar la estructura.
- **Azotea** es el suelo. Su posición Y fija la altura de subida y ajusta la escala vertical del andamio. La escala Z cambia el fondo. Mantén la cubierta alineada con la fachada. Los pretiles, la señalización y las plataformas intermedias se pueden seleccionar individualmente. El límite de movimiento lo marca el suelo, no cada adorno.
- **Helipuerto**, **Policia01** y **Policia02** se mueven en X y Z locales sobre la azotea. Mantén su Y local en cero. El objetivo, la cámara y los puntos de aparición se leen del mapa guardado.
- Conserva los nombres y la jerarquía de las piezas de juego. Guarda con **⌘S** en macOS o **Ctrl+S** en Windows. Para probar el helipuerto, abre **Exploración libre → Desarrollador → Azotea**.

La prueba `./Jugar.command --headless --script res://tools/prueba_ayuntamiento.gd -- --vuelo` guarda una copia temporal, la vuelve a cargar y verifica la escalera y los objetivos desplazados. Las mallas de `noche/ayuntamiento/` ya están preparadas. El generador `tools/generar_ayuntamiento.gd` solo se necesita para reconstruir las mallas originales y sobrescribe esos recursos.

### Mobiliario del centro

En el centro, cada árbol, farola, fuente, surtidor, banco, hoguera, suministro y campana se edita por separado. Abre [el mapa](noche/centro.tscn), despliega **Centro → Farolas**, selecciona una farola y pulsa F para centrarla. [Guía de edición](docs/centro.md#mover-un-objeto-sin-desplazar-el-resto).

El protagonista puede decir una de las seis frases aportadas durante la partida. La primera llega al empezar la partida. Después hay al menos 48 segundos entre intervenciones, con probabilidad en combate y en la ofrenda. Las voces se pausan con el juego y respetan el silencio general.

## Jugar

### Probar un punto de control

En [la web del juego](https://andujar-ultima-noche.pages.dev/) pulsa **Desarrollador**. En solitario también puedes entrar desde **Pausa → Desarrollador** o con **F8**. Usa las flechas y Entrar o pulsa directamente un destino. Elegir un punto reinicia la partida de prueba sin guardar progreso. El modo de prueba queda fuera del cooperativo y de Deathmatch.

Elige **Historia** antes de pulsar **Desarrollador** para probar las seis misiones y sus doce puntos de control. Cambia de misión con Tab. En **Exploración libre** hay otros seis puntos de entrada. Puedes empezar en Constitución, Ollerías, Valenciana, Plaza de España, Truco o la azotea del Ayuntamiento.

El selector toma los títulos, fases y nombres de los puntos de `TITLES`, `ACTS` y `NOTES` en [historia.gd](noche/historia.gd). Al ampliar la historia añade la preparación del punto en `story_start` de [desarrollador.gd](noche/desarrollador.gd) y compruébalo con `--script res://tools/prueba_desarrollador.gd -- --centro --solo --historia --desarrollador`.

### Iniciar el juego

Haz doble clic en el lanzador de tu sistema. La primera vez se importan los recursos del juego y puede tardar unos minutos. Al actualizar el proyecto, el lanzador también importa los recursos nuevos o modificados.

- **Windows** — Abre `Jugar.bat`. Deja el ejecutable descomprimido de Godot 4.7.2 junto al archivo BAT con su nombre original `Godot_v4*.exe` o como `Godot.exe`.
- **macOS** — Abre `Jugar.command`. Coloca `Godot.app` en Aplicaciones o junto al lanzador. Si ha perdido el permiso de ejecución, abre Terminal en la carpeta del juego y ejecuta `chmod +x Jugar.command`.

Ambos lanzadores también buscan `godot` y `godot4` en el PATH.
Al abrir cualquiera de los lanzadores con doble clic, empieza Historia en solitario. En la web puedes elegir entre solitario y cooperativo.

En la arena, recoge las tres campanas en el orden que prefieras. Hay una en Las Vistillas, otra encima de la galería y otra en Fleming. Sube por el noroeste o por el sureste. Mira el plano para distinguir el nivel superior del pasadizo. Al sonar las tres, atraviesa Correos y toca la campana de extracción frente al Palacio Municipal.

- WASD y ratón para moverte y apuntar. También puedes girar con las flechas y ajustar la elevación con Re Pág y Av Pág. Control o clic para disparar.
- Espacio para saltar. Caminas a 3,4 m/s de frente, 3 m/s de lado y 2,1 m/s hacia atrás. Mantén **Mayús** para correr hasta 5,6 m/s. En móvil lleva el joystick al borde para correr. El aro se ilumina en dorado.
- Pulsa 1 para la pistola, 2 para la escopeta, 3 para la desbrozadora y 4 para el vareador eléctrico. Q o la rueda recorren las armas. La pistola se empuña con una mano y admite 15 balas con reserva ilimitada. La escopeta admite 8 cartuchos y dispara 14 perdigones.
- Mantén Fuego con la desbrozadora para cortar a corta distancia (2,2 m). Cada cabezal dura diez bajas. El HUD muestra las bajas que quedan y los recambios que llevas (máximo dos). Al romperse, el corte se detiene. Pulsa R o toca Cambiar para instalar un repuesto y recuperar las diez bajas. Sus bajas provocan una ráfaga de sangre, fragmentación y un charco de mayor tamaño. El cabezal queda manchado hasta sustituirlo, reiniciar o reaparecer.
- En Último vuelo quedan tres botiquines y una caja de cartuchos fijos. En Último vuelo y Travesía cada zombi tiene una probabilidad de 1 entre 3 de dejar un botiquín o cartuchos a partes iguales. Los objetos que sueltan se recogen una sola vez. En cooperativo los comparte todo el equipo.
- Los rombos verdes del mapa señalan recambios de cabezal. En los mapas de arena reaparecen cada 60 segundos, mientras que los cartuchos de las cajas fijas reaparecen cada 12.
- El vareador eléctrico golpea a uno o dos enemigos contiguos hasta 3,35 m. Las dos peinetas oscilan, ralentizan brevemente a los enemigos e interrumpen sus ataques preparados. Su batería permite 25 pulsos de uso seguido y se recupera después de 1,35 segundos sin usarlo, también al cambiar de arma. Las varillas quedan manchadas tras las bajas.
- R o el botón Recarga permiten recargar antes de agotar las armas de fuego. Con el cargador o depósito vacío su recarga comienza sola. Pulsa fuego para interrumpir la recarga de la escopeta. El indicador muestra munición cargada y reserva.
- Al recibir un golpe, el arco marca su dirección. Las gotas pixeladas se deslizan y desaparecen en unos dos segundos. Con 25 puntos de vida o menos, el borde rojo indica que la vida está baja.
- **M** o Tab abre y cierra el mapa. P pausa en solitario. **N** silencia o restaura el sonido. En red, la simulación sigue mientras consultas los menús.
- En móvil usa la zona izquierda para caminar y desliza a la derecha para mirar. Para jugar con dos pulgares arrastra desde Fuego para apuntar mientras disparas. Si ya estás mirando con otro dedo, Fuego solo dispara. Salto queda encima de Fuego en vertical y a su izquierda en horizontal.
- Toca la brújula para nivelar la vista sin cambiar de rumbo. Toca el indicador de arma de la barra inferior para cambiarla. El botón de pausa permite regular el giro horizontal y vertical por separado (60, 80, 100, 125 o 155 %) e invertir el eje vertical. Godot guarda estas preferencias en el dispositivo. Para cerrar el mapa basta tocar la pantalla.
- La prueba de gestos se ejecuta con ./Jugar.command --headless --script res://tools/tactil.gd.

## Inventario y móvil en exploración

Pulsa **I** para ver el estado y equipar un arma con un clic o con las teclas 1 a 5. Con **M** consultas el móvil. Arrastra o usa las flechas para recorrer el mapa y usa la rueda o los botones de zoom. La flecha azul o la tecla Inicio centran tu posición. **Esc** vuelve a la calle. En pantalla táctil usa el maletín o el teléfono de la esquina superior izquierda. El juego se pausa en solitario. En la exploración no hay armadura y los golpes descuentan salud directamente.

El inventario usa Cormorant Garamond e IBM Plex Mono. Sus licencias OFL se incluyen en `noche/tipos`.

## Cooperativo web de 2 a 4 jugadores

[Abrir el menú y elegir Cooperativo](https://andujar-ultima-noche.pages.dev/)

1. El anfitrión abre una sala y pulsa **Copiar enlace**. Envía esa invitación a hasta tres personas de confianza.
2. Los invitados abren el enlace completo en un navegador con WebGL 2. Esperad a que el contador indique el número de participantes previsto.
3. El anfitrión pulsa **Iniciar misión** y mantiene la pestaña abierta y activa. El equipo comparte los objetivos y la extracción. Se puede volver a entrar si hay plazas.

El juego usa PeerJS 1.5.5 (licencia MIT en tools/peerjs-LICENSE.txt), PeerServer Cloud para encontrar la sala y STUN de Google para negociar la conexión. Los datos de la partida circulan por WebRTC entre el anfitrión y cada invitado. El anfitrión decide los movimientos, disparos y resultados. Sin retransmisor TURN, algunas redes pueden impedir la conexión directa. El identificador de la sala va tras el signo #. Cualquiera que reciba el enlace puede entrar mientras haya plazas. Si el anfitrión sale, termina la sesión. Las salas web y las partidas ENet de escritorio son independientes.

La rama gh-pages contiene la exportación estática de sitio/dist y un archivo .nojekyll. Para actualizar, exporta con python3 tools/exportar.py, revisa los archivos generados y publica los cambios sobre la rama remota actual.

## Cooperativo de escritorio

Una persona abre Anfitrion.command. Hasta tres personas más abren Unirse.command y escriben la dirección del anfitrión. Se necesita conectividad directa por UDP 24589. Para ejecutar desde una terminal se admiten `./Jugar.command -- --host` y `./Jugar.command -- --join=127.0.0.1`. Sustituye la dirección local por la del equipo que aloja la partida cuando corresponda. Todos deben usar la misma versión. El objetivo es común y no hay fuego amigo. Las bajas se cuentan individualmente. Tras morir reapareces a los tres segundos. El anfitrión controla el reinicio.

La simulación de noche/partida.gd corre a 60 pasos por segundo. El anfitrión valida las órdenes y resuelve movimientos, vida, impactos, monstruos, campanas y suministros. En noche/paquete.gd se cuantifican posiciones y se envían estados completos 20 veces por segundo. Los paquetes antiguos se descartan. El cliente presenta el último estado recibido. Faltan interpolación y predicción para latencias elevadas. No hay servidor público, lista de salas, cuentas, autenticación ni retransmisor para NAT. El modo ENet se ha probado con cuatro procesos en el mismo Mac, no entre redes diferentes. Úsalo con participantes de confianza.

## Mapa y dirección artística

- [Reglas de diseño de John Romero para Doom, recopiladas por Helldorado](https://www.helldoradoteam.com/2018/12/19/john-romeros-level-design-tips/). La plaza sirve de referencia recurrente. Desde la salida se ve el destino elevado y el acceso al siguiente patio a través del puente.
- [Pat Howard sobre mapas de Quake](https://www.quake3world.com/forum/viewtopic.php?p=979959). El nivel alto ocupa una fracción de la planta, se ataca desde dos extremos y permite dejarse caer. Las tapias cortan líneas de visión.
- [Guía de mapas de combate de Unreal Tournament](https://unrealarchive.org/wikis/unreal-wiki/Legacy%3AMapping_For_DM.html) y [colocación del inventario](https://unrealarchive.org/wikis/unreal-wiki/Legacy%3AInventory_Item_Placement.html). Ocho posiciones de entrada separadas, vías laterales y suministros repartidos. Salud, cartuchos y armadura vuelven a los 22, 12 y 31 segundos.
- [Documentación de red de Epic](https://dev.epicgames.com/documentation/en-us/unreal-engine/networking-overview-for-unreal-engine). Separación entre la simulación y las vistas de los clientes.
- [Andújar Peregrina](https://www.andujarperegrina.es/romeria-de-la-virgen-de-la-cabeza) y [Cofradía Matriz](https://cofradiamatrizandujar.org/la-romeria/elementos-tipicos). Inspiración visual de banderas, medallas y vestuario. Los personajes son ficticios. Los doce tipos de enemigos tienen arte propio. Las variantes comparten animación de pasos, balanceo y cambios de pose según el atlas. Las grabaciones y su licencia figuran más abajo.
- Cartografía de referencia de Travesía © [colaboradores de OpenStreetMap](https://www.openstreetmap.org/copyright), ODbL. [PNOA del IGN](https://pnoa.ign.es/) y [Catastro](https://www.catastro.hacienda.gob.es/webinspire/). Fuentes y pendientes por tramo en andujar/data. El juego no reproduce mapas, personajes ni sonidos de las referencias de los años noventa.

## Niebla y farolas del centro

Abre `noche/centro.tscn` y selecciona **Atmosfera**. En **Environment → Fog** se ajustan el color, la densidad y la curva de profundidad entre 1,25 y 40 m. En **Adjustments** están la saturación y el gradiente de corrección. En **Sky → Sky Material → Shader Parameters** se ajustan el azimut, la altura, el radio, el eclipse y la corona de la luna, además del color, las estrellas, el viento y la cobertura de nubes. La luna mantiene su posición al girar la cámara. Para regenerar el atlas de nubes, relieve y estrellas usa `./Jugar.command --headless --script res://tools/atlas_cielo.gd`. El brillo difuso de **Glow** se puede desactivar independientemente.

En el mismo nodo, **Dispersión**, **Faroles** y **Hogueras** permiten cambiar el tamaño, el tono, la intensidad y el alcance de los halos. Se desvanecen al alcanzar el límite de la niebla y comparten una textura radial de 128 píxeles. El mapa comprueba la línea de visión y la GPU recorta los halos contra el escenario. Para comprobarlos durante una partida, usa el inspector remoto.

Para añadir un poste, arrastra `noche/objetos/Farola.tscn` a **Centro/Farolas**. Mueve o gira la raíz, que contiene los dos planos fijos cruzados del diseño manual. El punto de apoyo está en el suelo. En partida los postes comparten una malla y los halos utilizan un segundo lote. Con el alfa de **Modulate** a cero se apagan los cristales y sus halos. La iluminación del pavimento se calcula al cargar el mapa. Los apliques de pared se conservan aparte.

Para revisar diez vistas y medir el renderizado en Ollerías con la simulación detenida, ejecuta `./Jugar.command --resolution 960x540 --script res://tools/prueba_atmosfera.gd -- --centro --visita --medir`. Las capturas se guardan en `revision/niebla-*.png`. El modo 0 omite los halos y Glow, el 1 activa los halos y el 2 añade Glow. Los tres mantienen la niebla.

## Materiales de las fachadas

El shader `noche/fachada.gdshader` combina el color arquitectónico original con mapas de relieve y oclusión, y muestras repetibles de revoco, ladrillo, caliza y hierro pintado. La iluminación del fuego se suaviza al iluminar las superficies y el vidrio. Este material se usa tanto en la arena como en la Travesía y en la escena del mapa editable.

Para calcular de nuevo el relieve a partir de los atlas ejecuta `python3 tools/preparar_fachadas.py` con Pillow, NumPy y SciPy. Las muestras de superficie ya están listas en `andujar/materiales/superficies.png`. Para volver a empaquetarlas añade `--muestras tools/muestras/fachadas.png`. La lámina original generada con ImageGen contiene revoco marfil, ladrillo de barro, sillares envejecidos y hierro pintado con óxido, en vista frontal.

## Edición y pruebas

El traspaso para otro Codex está en [AGENTS.md](AGENTS.md) y [docs/encargo.md](docs/encargo.md).

Abre `noche/mapa_editable.tscn` desde el panel Sistema de archivos para inspeccionar y editar la geometría en el editor 3D sin ejecutar el juego. La escena de arranque es `noche/arena.tscn` y la arena jugable se construye a partir de `noche/barrio.gd`.

noche/barrio.gd contiene edificios y alturas, suministros, rampas, campanas, límites, iluminación y navegación A*. El nivel usa cajas de colisión, con peldaños invisibles en las rampas y algunas plantas y banderolas solo decorativas. Las estatuas se apoyan en coberturas. Las llamas son visuales. Los caminos del parque, los interiores y las calles de fondo de Travesía están fuera del área de combate. La arena usa los mismos atlas y materiales de andujar/ciudad.gd.

Desde la carpeta del proyecto se pueden repetir las pruebas.

```sh
./Jugar.command --headless --script res://tools/prueba.gd
./Jugar.command --headless --script res://tools/combate.gd
./Jugar.command --headless --fixed-fps 60 --quit-after 320 -- --travesia --bot
sh tools/red.sh
sh tools/cuatro.sh
./Jugar.command --audio-driver Dummy -- --review
./Jugar.command --headless --script res://tools/prueba_centro.gd
./Jugar.command --audio-driver Dummy --script res://tools/plano_centro.gd
python3 tools/exportar.py
```

Las pruebas guardan sus informes y capturas en `revision/`. El último comando necesita la plantilla Web de un solo hilo. Los generadores opcionales de sonido y del título requieren NumPy y Pillow respectivamente. El título se ha generado en macOS con Impact. Se incluyen los recursos ya compilados en PNG, WAV y OGG. El proyecto incluye los recursos necesarios para abrirlo en Godot.

## Objetos independientes

[Catálogo y ZIP para Godot](https://andujar-ultima-noche.pages.dev/objetos/index.html?v=37) · [Guía de colocación](noche/atrezzo/README.md). Las 40 escenas de `noche/atrezzo/` se arrastran individualmente. Para comprobar los sprites usa `./Jugar.command --script res://tools/prueba_atrezzo.gd`. El generador `python3 tools/atrezzo.py` reconstruye el catálogo y las escenas a partir de los atlas y sobrescribe las plantillas individuales. No modifica mapas.

## Sonido y combate

- [Partida normal](https://andujar-ultima-noche.pages.dev/) · [Empezar en la plaza](https://andujar-ultima-noche.pages.dev/?plaza) · [Travesía](https://andujar-ultima-noche.pages.dev/?travesia). El acceso es público y la partida web sigue siendo individual. La red ENet requiere el juego nativo y que todos tengan esta versión. Los paquetes anteriores no contienen los tipos de proyectil y de muerte.
- Los 31 enemigos iniciales de la arena se distribuyen en doce tipos. Tres romeros, tres romeras, un caballo, un policía, un voluntario de Protección Civil y tres abanderados de hermandades ficticias. Los estandartes y la indumentaria se inspiran en la foto aportada. El [altar de la ofrenda](https://www.andujarperegrina.es/ofrenda-de-flores) es una interpretación en pixel art de la tradición local. El panel se alinea con la fachada del Palacio Municipal en ambos modos.
- Los enemigos patrullan recorridos cortos y, al verte, buscan su distancia de ataque. Las romeras lanzan ramos y los romeros y las hermandades lanzan medallas. La policía te encañona desde más lejos y Protección Civil prepara una descarga azul de corto alcance. Los caballos patrullan y golpean cuando te acercas. Las paredes cortan los proyectiles y puedes esquivar si te mueves durante el aviso. Los estandartes quedan fuera de la zona de impacto del cuerpo. La escopeta fragmenta a corta distancia y las muertes por corte de la desbrozadora generan una ráfaga de sangre y más fragmentos. Los impactos en la cabeza tienen una animación distinta. Los cuerpos, los restos y los charcos quedan en el suelo hasta reiniciar el escenario. No bloquean el paso. Al asentarse dejan de simularse y se ocultan a distancia. Las gotas temporales reutilizan 144 sprites. En cooperativo cada cliente conserva los restos de las muertes que ha recibido desde su entrada. Las trayectorias cosméticas de caída se simulan localmente.
- Durante la partida suena [Rusty Piano Drones](https://suno.com/song/7b2ae93c-80dc-48b4-879f-b6cb9d3a7559) de funkphenom663 en bucle. El volumen baja durante las frases del protagonista y al consultar el móvil o el inventario. En Historia el piano entra después del apagón.
- En Historia, la versión metal de romería aportada por el equipo (`YuE2_cover_00003.flac`, convertida a `noche/romeria.ogg`) suena en la plaza del Ayuntamiento. En la misión 2 se entrecorta después de «La música sigue sonando… ¿Y la gente?» y se apaga 3 s después de desaparecer la frase. El piano toma el relevo en cualquier calle. La anterior pieza instrumental original «Hierro de abril» dura 72 segundos en bucle y combina cuatro secciones en 3/4, cuerdas sintetizadas, batería y [palmas de Santiago Sánchez Cifuentes](https://commons.wikimedia.org/wiki/File:Palmas_sevillanas_(flamenco_clapping),_220_BPM.ogg) (CC0) recortadas y ajustadas al tempo.
- [Gunshot Sounds, Tabasco](https://opengameart.org/content/gunshot-sounds), © 2009 Vincent Sevedge. Se conservan las condiciones del archivo original en tools/muestras/creativecommons.txt, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). Se han recortado y ecualizado las tomas de CZ-52 y de escopeta, con capas sintéticas de ataque, cola y mecanismo. Los créditos también se publican en [la página de audio](https://andujar-ultima-noche.pages.dev/creditos.html).
- Para reconstruir el audio con Python, instala numpy, scipy y soundfile y ejecuta python tools/sevillanas.py. Si regeneras los sonidos antiguos con tools/sintesis.py, ejecuta sevillanas.py al final. Para comprobar los ataques y la codificación de red ejecuta ./Jugar.command --headless --script res://tools/romeria.gd. El modo --review del juego nativo permite repetir las capturas, incluidas las vistas de los proyectiles y los fragmentos. La vista de proyectiles es una colocación de prueba para comparar las dos texturas.

## Policía

[Encuentro directo con el policía](https://andujar-ultima-noche.pages.dev/?policia) o `./Jugar.command -- --policia`. [Vídeo del encuentro](https://andujar-ultima-noche.inthee123.chatgpt.site/policia.mp4). Este inicio opcional en solitario acerca a un policía con una bala en el cargador y retrasa tres segundos los ataques de los demás. Deja que dispare para ver la recarga.

En las partidas normales los policías llevan tres balas por cargador. Levantan la pistola con la mano derecha, apuntan y disparan una vez por ataque. Al agotar la munición se quedan quietos 1,65 segundos para cambiar el cargador. La pose viaja en el mismo paquete de red que el resto del enemigo. Las seis poses se pueden consultar en [el atlas del policía](noche/policia.png). Hay detalles de la animación y de las pruebas en [docs/policia.md](docs/policia.md).

## Protección Civil

[Encuentro directo con el desfibrilador](https://andujar-ultima-noche.pages.dev/?descarga) o `./Jugar.command -- --descarga`. Al comenzar en solitario se intercambian dos posiciones para que el primer enemigo sea un voluntario. El arranque normal y el cooperativo conservan las posiciones originales.

El voluntario sujeta una pala en cada mano. Durante 0,73 segundos se forman arcos entre ellas. El proyectil eléctrico sale a la altura de las placas, con 15 puntos de daño antes de descontar la armadura. Apunta a la posición que ocupabas al empezar la carga. Puedes esquivarlo, buscar cobertura o interrumpir la carga con un disparo. Un destello y un indicador azules identifican el impacto.

El [sprite y su referencia](docs/desfibrilador.md) son independientes del atlas de efectos. Para regenerar los arcos ejecuta `./Jugar.command --headless --script res://tools/dibujar_ataques.gd` y luego `./Jugar.command --headless --import`. Para probar el ataque usa `./Jugar.command --headless --script res://tools/romeria.gd`.

## Animación de armas

El atlas noche/arsenal.png contiene 84 celdas de 320 × 176 píxeles. La fuente es la copia aportada de Brutal Doom v22test6, de Sergeant Mark IV y colaboradores. El generador interpreta los anclajes grAb de cada pose y redibuja por código la paleta, los bordes, las miras, el guante, el cargador y el cartucho. Las poses de mano derecha PI3GA y PI3FA–D conservan el guante entero durante el disparo. Las secuencias PISR y 2ISR solo muestran la izquierda al manipular el cargador. El PK3 original se necesita solo para regenerar el atlas. Las secuencias y los tiempos se editan en noche/armas.gd. Los ruidos mecánicos se generan con tools/mecanismo.py.

- Para reconstruir el atlas usa `./Jugar.command --headless --script res://tools/dibujar_armas.gd -- /ruta/al/archivo.pk3` y luego `./Jugar.command --headless --import`.
- Para comprobar los 84 fotogramas, las recargas, los impactos y la réplica en red usa `./Jugar.command --headless --script res://tools/prueba_armas.gd`.
- Para repetir la prueba visual a 60 Hz usa `./Jugar.command --fixed-fps 60 --script res://tools/revision_armas.gd -- /tmp/tomas`. Se guardan 345 fotogramas de una prueba de tiro con enemigos fijos. Al final se simulan otros 100 segundos y se comprueba que los restos sigan en el suelo.

La desbrozadora cuenta con un atlas original independiente, `noche/desbrozadora.png`, con cinco poses transparentes de 320 × 176 píxeles. Incluye reposo y giro, limpios y ensangrentados, y un cabezal roto. El repuesto tiene su propio sprite de 96 × 96 píxeles, `noche/cabezal_repuesto.png`. Las seis imágenes fuente están en `tools/muestras/desbrozadora/` y se preparan con `./Jugar.command --headless --script res://tools/preparar_desbrozadora.gd`. Los sonidos de motor y rotura se sintetizan mediante `python3 tools/sintetizar_desbrozadora.py`. La prueba de armas comprueba el alcance, el ciclo de selección, el desgaste, el cambio de cabezal y su réplica por red.

- Para verificar el corte, las manchas, los restos y la vista táctil, ejecuta `./Jugar.command --fixed-fps 60 --script res://tools/revision_desbrozadora.gd`.

El vareador usa seis poses originales de 320 × 176 píxeles en `noche/vareador.png`, con las dos posiciones de los peines en funcionamiento y sus variantes ensangrentadas. Las fuentes están en `tools/muestras/vareador/`. Para preparar el atlas ejecuta `./Jugar.command --headless --script res://tools/preparar_vareador.gd` y para sintetizar el motor eléctrico `python3 tools/sintetizar_vareador.py`. La prueba visual se ejecuta con `./Jugar.command --fixed-fps 60 --script res://tools/revision_vareador.gd`.

### Jardines de San Miguel

Edita los objetos en `noche/centro.tscn`. Los bancos de forja, la fuente y el arcángel son escenas individuales con colisión. Para regenerar sus mallas ejecuta `./Jugar.command --headless --script res://tools/jardin.gd`. Las dimensiones son aproximadas y la identificación de la estatua queda pendiente de una foto. La torre se genera desde los marcadores del perímetro. Las columnas de humo siguen las hogueras y los destellos azules siguen las ubicaciones guardadas de las patrullas.

El cooperativo web incluye qrcode-generator 1.4.4 de Kazuhiko Arase bajo licencia MIT.

### La Serpiente del Aljibe

Tras la defensa, acércate al lateral del andamio, mira hacia los peldaños y avanza para trepar. Puedes detenerte o retroceder a mitad de la escalera. Desde la plataforma superior entra en la azotea, elimina a los dos policías y espera dos segundos sobre la H del helipuerto. La serpiente 3D de 22 metros en reposo emerge del aljibe y derriba el helicóptero. Durante los 6,8 segundos de la presentación se suspende el combate.

La cola permanece en el cráter mientras la cabeza se aproxima al borde de la azotea, alineada con la H editable del helipuerto. El jefe tiene 2100 puntos de vida en solitario y suma 1050 por cada jugador adicional. Echa la cabeza atrás y se lanza. A los 0,76 segundos escupe veneno hacia la posición marcada. El daño se calcula al aterrizar. Sal del círculo rojo antes del impacto. Cuando al jefe le queda menos de la mitad de la vida, el vuelo del veneno dura 0,72 segundos en lugar de 1,06. Tras vencer, vuelve a la plataforma del andamio y avanza hacia la escalera lateral para bajar a la plaza.

La historia de Rebeca, Leví y Juan Robledo procede de las [leyendas de Andújar](https://www.andujar.es/andujar/leyendas-de-andujar). El diseño zombi y el aljibe de la plaza son adaptaciones para el juego. Consulta los [créditos de las texturas](docs/serpiente.md).

### Refugio y fin de nivel

La brecha de la plaza conserva los escombros durante la partida. Al abatir a la serpiente, baja por el borde de la escalera que mira al círculo de defensa. El refugio restaura la salud y el blindaje, protege de los ataques y enciende automáticamente el Zippo. La galería bajo la plaza es ficticia, inspirada en los [refugios de Andújar](https://www.juntadeandalucia.es/organismos/culturapatrimoniohistoricoydeporte/areas/cultura/memoria-democratica/lugares-memoria-democratica/paginas/fosas-comunes-andujar.html). La indumentaria del miliciano es una interpretación artística.

Acércate al banco del Máuser para recoger el fusil o reponer munición. Afuera puedes seleccionarlo con **5**, la rueda o el cambio de arma táctil. La pistola se conserva en **1**. Cada jugador recoge su propio fusil. Al alcanzar la salida al fondo de la galería, cualquier superviviente termina la partida del equipo. Tras el fundido aparecen las bajas sobre los enemigos generados (incluido el jefe), los civiles, los secretos y el tiempo de simulación. El anfitrión puede repetir desde el inicio.

Los tres secretos opcionales son los dos alijos de armas especiales y acercarse al miliciano. Se cuentan una sola vez por equipo. El acceso **Continuar · Refugio** guarda solo el desbloqueo en ese navegador. Al entrar desde ahí se resumen únicamente el secreto del refugio, el fusil personal y el tiempo en la galería. En Godot usa `./Jugar.command -- --centro --solo --vuelo --refugio` para ensayar el final.

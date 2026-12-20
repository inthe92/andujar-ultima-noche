# Encargo del juego y decisiones de la conversación

Este documento pasa a otro Codex las instrucciones que ha dado el usuario y el orden en que cambiaron. Las decisiones más recientes del FPS guían el trabajo actual. El encargo de carreras explica la procedencia del escenario.

## Proyecto actual

**Andújar · Última noche** es un FPS de terror ambientado en una versión ficticia y nocturna de Andújar durante la romería de la Virgen de la Cabeza. La ciudad debe conservar edificios, comercios, monumentos y calles reconocibles, con incendios, contraste nocturno y atmósfera de un FPS de finales de los noventa. El usuario pidió una jugabilidad tipo Doom y dio más peso a Quake para la presentación y los materiales. Doom, Quake y Unreal sirven de referencia de diseño, recorridos, ritmo y espacios de combate. El juego y sus escenarios son propios.

- Reaprovechar el escenario urbano y recomponerlo como un mapa interesante para un FPS. Diseñar rutas alternativas, desniveles, coberturas, suministros y espacios de enfrentamiento. Tener en cuenta desde el diseño el cooperativo. El cooperativo actual se ejecuta en Godot de escritorio. La web es individual.
- Las fachadas tienen que distinguir revoco, piedra, ladrillo, hierro y vidrio, con sombras, juntas y desgaste. Mantener legibles los rótulos y reconocibles los edificios. El usuario rechazó los gráficos planos o con apariencia de Paint.
- El mapa debe poder verse y editarse directamente en Godot sin ejecutar la partida. El proyecto sigue estando disponible en la copia del Escritorio. La escena `noche/mapa_editable.tscn` contiene la vista editable de la arena. La Travesía sigue el recorrido urbano más largo.
- La cámara y el apuntado deben funcionar bien en móvil. Mantener controles táctiles y comprobar el juego en horizontal y vertical. Ajustar el coste gráfico para escritorio web, móviles y Android. Priorizar una experiencia de 60 FPS en dispositivos compatibles y medir antes de afirmar una tasa de rendimiento.
- Los personajes y varios elementos urbanos usan sprites 2D orientados hacia la cámara, inspirados en la técnica de Doom. Cuidar el anclaje, la escala y la oclusión. Los sprites en las fachadas, aceras o bordes no deben invadir la superficie de conducción ni crear obstáculos invisibles.

## Ciudad y romería

- El protagonista utiliza seis grabaciones de voz facilitadas por el usuario. Deben sonar con moderación, sin solaparse y con pausas largas. Cada jugador escucha sus propias frases.


- En el centro histórico, conservar el trazado aprobado. El usuario quiere mobiliario, árboles, farolas, fuentes y objetos como sprites de FPS clásico, orientados a cámara y editables por separado dentro de Godot. Las instancias de `noche/centro.tscn` determinan sus posiciones. No volver a agrupar los elementos en una malla ni trasladar sus coordenadas a listas de código.

- El usuario marcó en un plano del casco histórico las calles jugables y sus cortes. Pidió contrastar la distribución de edificios, jardines e iglesias con Street View. La escena `noche/centro.tscn` incorpora este sector sin sustituir la arena ni Travesía. Revisar [referencias, cortes e incertidumbres](centro.md) antes de editar el trazado.

- En Doctor Fleming deben reconocerse la cafetería Millenium, PC Componentes, el bar Memphis, la Seguridad Social, el ambulatorio y el pasaje al Bar Mesón. El usuario pidió también bloques de pisos más altos y corregir la geometría rota de esa calle.
- La Jamuga y la estatua del Hortelano del Paseo de las Vistillas se representan en pixel art 2D.
- La ofrenda floral del Ayuntamiento se basa en las fotos aportadas. Debe ser monumental frente al Palacio Municipal, con arco y corona de flores a una escala comparable a la altura de las galerías. El usuario pidió agrandarla tras ver una versión anterior.
- Incluir caballos zombis, policías, Protección Civil, romeros, romeras y miembros de hermandades ficticias. Para los abanderados, la referencia aportada muestra trajes oscuros y estandartes altos bordados. No identificar a las personas de las fotos como personajes del juego.
- Último encargo de IA. Los enemigos recorren su zona y se detienen para preparar un ataque a distancia. Los romeros y las hermandades son los únicos que lanzan medallas. Las romeras conservan los ramos. El usuario pidió que los policías empuñen una pistola claramente visible y tengan animaciones de apuntar, disparar y recargar. Mantener el arma en la mano derecha y usar la izquierda para el cargador. Protección Civil usa un desfibrilador ficticio de corto alcance. El usuario precisó que debe sujetar una pala en cada mano y lanzar ataques eléctricos. Mantener el equipo integrado en el personaje y los arcos alineados con las placas. Los caballos patrullan y atacan cuerpo a cuerpo dentro de su alcance.
- Conservar el carácter local del sonido. El usuario pidió una sevillana metal utilizable y sonidos de disparos aptos para el proyecto. Las pistas musicales quedan archivadas. Se mantienen los efectos, el ambiente y las voces sin música de fondo. Se conservan el tema instrumental original «Hierro de abril», palmas CC0 y grabaciones de disparo CC BY 3.0 con atribución en el README y los créditos.

## Armas, animaciones y daño

- Usar Brutal Doom como referencia de animación, disparo, recarga y efectos de daño a partir del archivo que aportó el usuario. Las armas se dibujan como sprites de pixel art fotograma a fotograma. La pistola se empuña con una sola mano. Mantener continuidad entre dedos, muñeca y antebrazo en reposo, retroceso y recarga.
- Conserva las animaciones de extracción e inserción del cargador, cartucho a cartucho en la escopeta, casquillos, fogonazos y sonidos del mecanismo. La versión actual usa un atlas de 84 celdas. La escopeta dispara 14 perdigones y su recarga admite interrupción.
- La desbrozadora de gasolina es la tercera arma, con manillar de dos empuñaduras y cabezal de hilo. El usuario pidió manchas de sangre persistentes después de matar y efectos de corte especialmente exagerados, conservando el estilo pixel art y los límites de sprites.
- Cada cabezal de la desbrozadora se rompe tras diez bajas confirmadas. Hay recambios menos frecuentes que los cartuchos normales, con un máximo de dos en reserva. R o el botón Cambiar montan uno nuevo; el HUD y el mapa muestran el estado y los puntos de recogida.
- El vareador eléctrico de aceituna es la cuarta arma. Conserva el tubo de carbono, empuñadura, cable y dos peines de varillas oscilantes de la referencia. Tiene mayor alcance, golpea hasta dos blancos contiguos y usa una batería que se recupera en reposo. Las varillas se manchan con las bajas.
- El usuario pidió muertes elaboradas, sangre, fragmentación y cadáveres que se mantengan en el suelo. Los restos de la versión actual permanecen hasta reiniciar el escenario. La fragmentación depende del impacto. Los efectos se optimizan mediante reservas de sprites y ocultación en distancia.
- Daño en pantalla inspirado en la referencia. Destello rojo, salpicaduras pixeladas que escurren y se desvanecen, marca de la dirección del golpe y un pulso en el borde con poca vida. El retroceso visual del arma mantiene estable la mira.

## Encargo original de Fórmula Mulo

- La referencia de partida fue [Javivilches/formulamulo-web](https://github.com/Javivilches/formulamulo-web). Antes de cambiar la carrera, localizar las fuentes de Godot. Si la web solo contiene una exportación, usar la copia fuente del entorno. Revisar física, escala de los mulos, cámara, colisiones, checkpoints, navegación de IA y renderizado. Reutilizar esos sistemas siempre que sea posible y evitar cambios innecesarios de mecánicas.
- Reconstruir calles reales con las fotos válidas, OpenStreetMap, cartografía pública y ortofotos PNOA como referencia de geometría. Mantener anchuras relativas, aceras, pasos de peatones, cruces, curvas, aparcamientos, edificios, parques y mobiliario. Identificar con claridad los lugares pendientes de fotos y evitar cierres artificiales del circuito. La foto de Calle Dr. Torres Laguna que el usuario retiró queda descartada.
- Primer tramo en Paseo de Colón y Paseo Real de la Feria. Recta larga con el parque a su lado, skatepark de hormigón y barandillas blancas, verja ornamental, pilares blancos y azules, palmeras, cipreses, grandes árboles, parterres, caminos, bancos, papeleras, farolas verdes, contenedores, coches aparcados, pasos de peatones y viviendas de ladrillo rojizo y fachadas blancas con toldos y balcones. Respetar su orden y lado de la calzada. Usar la calidad de la ilustración urbana aportada como mínimo visual.
- El planteamiento gráfico inicial era pixel art cenital ortográfico de 16 bits, con inspiración en Super Cars II, Micro Machines, Super Sprint, GTA de 1997 y Neo Turf Masters. Después el usuario pidió gráficos más detallados de Super Nintendo o PS1 2D y cambió la cámara a una vista más inclinada y cercana, estilo arcade con referencia de Need for Speed. También pidió sprites que siguieran la cámara, mejorar el cielo y añadir un efecto de velocidad al usar el impulso.
- Crear tilesets y sprites propios a resolución nativa con filtrado nearest. Mantener capas separadas para terreno, calzada, bordillos, señalización, vegetación baja, mobiliario, edificios, coches, copas y elementos altos, sombras, colisiones, checkpoints y navegación. Las copas deben poder tapar parcialmente a los corredores. Las calles se conectan sin saltos.
- Mantener coordenadas globales y segmentos editables que guarden orientación, tamaño, carretera, decoración, colisiones, conexiones y fotos de referencia. Dejar secciones abiertas mientras falten referencias del recorrido. La carrera necesita vueltas, checkpoints, reaparición, minimapa, cámara dinámica, varios participantes, derrapes y conducción a alta velocidad.
- Buscar los nombres de las calles del recorrido en el proyecto original. Completar la cartografía y las referencias representativas. Reutilizar las voces, audios, música y power-ups de la carrera cuando se continúe Fórmula Mulo. El usuario aprobó los mulos existentes y pidió cohesión visual con los lugares reales.

## Entregas y verificación

- Entregar implementación jugable, fuentes editables, recursos y documentación. En la fase de carreras, el usuario pidió además mapa cenital PNG, datos del recorrido, colisiones, herramientas de ampliación y listado de lugares pendientes de referencia.
- Ejecutar, capturar desde Godot, revisar y corregir. Mostrar avances periódicos. En este FPS se ha comprobado el editor, la web con emulación táctil y el cooperativo local. Una prueba emulada no equivale a una prueba en un teléfono físico.
- Proporcionar el enlace público siempre que se entregue una versión para probar. El usuario autorizó publicar el código en GitHub y eligió que el repositorio fuera público.
- Mantener fuera del repositorio los archivos de caché, los ejecutables y las compilaciones web. No incluir el ZIP original de Brutal Doom ni material de acceso. Los recursos del juego y sus atribuciones sí se conservan.

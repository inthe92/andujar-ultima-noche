# Cuerpos de los infectados

Abre [el visor web](https://andujar-ultima-noche.pages.dev/?modelos) o ejecuta `Estudio.tscn` con F6 en Godot. Arrastra para girar los cuerpos. Las pestañas superiores permiten comparar las variantes sana y zombi de los romeros y los agentes o ver los dos cuerpos originales. El primer botón inferior cambia entre la pareja y los modelos individuales. El segundo cambia entre reposo, paso y postura base. Usa **Gris** para juzgar la silueta y **Textura** para recuperar los colores. En Historia, las patrullas usan ambos modelos infectados y Ruiz usa el agente sano. Los otros modos conservan sus sprites.

| Modelo | Altura en reposo | Triángulos | Textura de partida |
| --- | ---: | ---: | --- |
| Hombre.glb | 1,85 m | 590 | Hombre_AtlasHombre.png |
| Mujer.glb | 1,72 m | 674 | Mujer_AtlasMujer.png |

Cada GLB lleva una sola superficie, su propio atlas de 128 × 128, 17 huesos y dos ciclos de animación en el sitio. El origen está en el suelo y el frente apunta a +Z. Ambos comparten jerarquía y nombres, con posiciones de reposo adaptadas a sus proporciones. Para sujetar objetos usa BoneAttachment3D bajo Skeleton3D con ManoD, ManoI, Pecho o Cabeza según la pieza. Las manos son rígidas, con pulgar separado y el resto de dedos pintados.

## Romería

El visor se abre en **Romero**. En **Romero** y **Romera**, el último botón inferior cambia el traje de las dos figuras a la vez. Cada modelo de `romeria/` usa un único atlas de 256 × 256 con filtrado Nearest. Las versiones sanas y zombis tienen la misma silueta y distintos ciclos de reposo. Historia usa las seis variantes zombis y el visor permite compararlas con sus versiones sanas. En Historia, el ataque y la carrera se animan sobre el esqueleto en `agente_3d.gd`.

| Figura | Traje del GLB | Otras texturas | Triángulos |
| --- | --- | --- | ---: |
| Romero | Camisa y fajín rojo | Verde, Bordado | 734 |
| Romera | Vestido grana | Turquesa, Manton | 1016 |

Para cambiar de traje en Godot, duplica el material en Material Override y usa en Albedo el PNG con el nombre del modelo y el sufijo del traje, por ejemplo `RomeraZombiTurquesa.png`. El sombrero y el clavel siguen la cabeza, la medalla sigue el pecho y los volantes se deforman con las piernas. El espacio de las perneras en el atlas femenino se dedica a la falda.

Ejecuta `python3 tools/romeros.py` con NumPy y Pillow desde la raíz para regenerar los cuatro GLB y sus ocho variantes de textura. Se reutilizan las muestras de tejido descritas al final de este documento. Guarda aparte los retoques manuales antes de regenerar.

## El tamborilero

El equipo aportó el GLB de Meshy `The Silent Drummer` sin texturas, UV ni esqueleto. La adaptación de Historia está en `romeria/Tamborilero.glb`. La malla pasa de 138.728 a 3.600 triángulos con un solo material, atlas de 512 × 512 y 17 huesos. El redoble posicional se sintetiza al generar el modelo. El juego reproduce el WAV ya generado.

Para regenerarlo, conserva el GLB original fuera del proyecto. Ejecuta `python3 tools/tamborilero.py /ruta/al/original.glb` con NumPy, Pillow, SciPy, fast-simplification 0.1.12 y xatlas 0.0.11. El script comprueba la huella de la escultura porque las zonas de tejido y el esqueleto dependen de esa pose. Los archivos importados en Godot permiten jugar sin esas herramientas.

Ve a la plaza de la Constitución después de hablar con Inés. El anclaje se define en `historia.gd` y se ajusta al grafo transitable. Para probarlo en Godot ejecuta `godot --script tools/prueba_tamborilero.gd -- --centro --solo --historia`.

## Policía Nacional

En `policia/` se pueden arrastrar directamente los cuatro GLB a una escena de Godot. Los archivos HombreAgente y MujerAgente incluyen Guardia y Paso. HombreZombi y MujerZombi incluyen Acecho y Paso. Cada uniforme usa un solo atlas de 256 × 256 para que se lean la placa y las letras. Usa el doble de las coordenadas de la tabla de abajo al editar estos PNG. Conservan los mismos huesos y triángulos de los cuerpos originales. Para regenerarlos ejecuta `python3 tools/agentes.py` con las dependencias de la herramienta base.

## Preparar un uniforme

Duplica el PNG de partida fuera de esta carpeta y pinta encima a resolución nativa. Los dos cuerpos usan la misma distribución. Las coordenadas siguientes parten de la esquina superior izquierda y son aproximadas por el margen de cada isla.

| Zona | X | Y |
| --- | --- | --- |
| Camisa | 0–68 | 0–33 |
| Cara y cráneo | 70–127 | 0–27 |
| Perneras | 0–36 y 38–74 | 35–83 |
| Mangas | 77–101 y 103–126 | 35–75 |
| Manos | 77–101 y 103–126 | 78–95 |
| Botas | 0–36 y 38–74 | 85–104 |
| Cuello | 77–101 | 97–105 |
| Pelo | 0–46 | 107–127 |
| Cinturón | 48–127 | 107–114 |

El frente está en el centro de cada franja, la espalda en los extremos. La primera columna de las extremidades corresponde al lado izquierdo del personaje. Las tapas y los detalles pequeños comparten muestras en la franja inferior derecha.

Para usar la variante, instancia el GLB en una escena heredada, duplica el material en Material Override de la malla y asigna el nuevo PNG a Albedo. Conserva el filtro Nearest. Guarda una escena por uniforme. Los PNG extraídos al importar se pueden regenerar. Conserva las variantes en archivos independientes.

La herramienta `python3 tools/infectados.py` regenera los dos GLB con NumPy y Pillow. Solo hace falta para editar el modelo base. Guarda los cambios manuales de Blender en archivos aparte antes de regenerar.

## Materiales de las variantes policiales

El corte y los colores toman como referencia la [uniformidad de trabajo del CNP](https://www.boe.es/buscar/pdf/2014/BOE-A-2014-2997-consolidado.pdf#page=13), una [funda exterior MOLLE](https://www.ekipol.com/vestuario-oficial-cnp/15915-29911-promocion-funda-exterior-chaleco-dotacion-policia-nacional-molle-nylon-cordura.html) y [fotografías de patrulla](https://www.diariodepontevedra.es/articulo/vigo/localizan-cuerpo-vida-signos-violencia-joven-cerca-ayuntamiento-vigo/202501111825561371200.html). Los distintivos se han dibujado para la resolución del modelo. Las fotografías de prensa y del catálogo solo sirven de referencia.

Las muestras de tejido proceden de [Poly Haven, CC0](https://polyhaven.com/license). [Denim Fabric](https://polyhaven.com/a/denim_fabric) y [Brown Leather](https://polyhaven.com/a/brown_leather) son de Rob Tuytel. [Cotton Jersey](https://polyhaven.com/a/cotton_jersey) tiene fotografía de colormass y procesado de Rico Cilliers. Se han aprovechado la trama, las arrugas y la costura, con el tinte azul y las sombras pintados en el atlas final.

Para cambiar el tejido, descarga del catálogo de Poly Haven los mapas JPG de 1K de cada material. Guarda los nueve archivos como `{material}_{canal}.jpg` en la misma carpeta, usando los identificadores `denim_fabric`, `cotton_jersey` y `brown_leather` y los canales `Diffuse`, `nor_gl` y `AO`. Ejecuta `godot --headless --script tools/tejidos.gd -- /ruta/a/los/mapas` y a continuación `python3 tools/agentes.py`. El repositorio incluye las muestras resultantes en `tools/tejidos.bin`, así que solo necesitas el último comando para regenerar los modelos. El juego usa una sola textura de color por agente.

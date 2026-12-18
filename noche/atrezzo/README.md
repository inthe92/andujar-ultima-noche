# Objetos de Andújar

Abre `res://noche/atrezzo/Catalogo.tscn` en la vista 2D de Godot. Las miniaturas sirven para localizar cada archivo y tienen escalas distintas. Para decorar, abre `res://noche/centro.tscn`, selecciona el nodo Centro y crea un Node3D llamado Decoracion. Arrastra las escenas individuales desde las carpetas de atrezzo a la vista 3D bajo ese nodo. Duplica con ⌘D en Mac o Ctrl+D en Windows. Deja las carpetas de campanas, suministros, farolas y árboles para sus objetos originales.

**11 objetos bloquean el paso**. Los dos coches, la furgoneta, las dos ambulancias, las tres vallas y las tres barracas incluyen un StaticBody3D con su propia caja. Mueve la raíz de la escena, gírala en Y y usa escala uniforme. Guarda el mapa y arranca con F6. El Centro lee las cajas al iniciar la partida para el movimiento, los disparos y la navegación. Los proyectiles pueden pasar por encima. Evita tapar apariciones y objetivos. Las cajas de las vallas cubren el panel completo, incluidos los huecos.

- **Calle** contiene el farol, mobiliario, vallas y señalización. En FarolMural el origen es el centro de la placa. Ponlo a unos 3,5 m de altura, justo fuera de la fachada. Gira sobre Y hasta que el eje X rojo apunte hacia la calle. El farol brilla sin proyectar una luz adicional.
- **Feria** contiene tres barracas y una bala de paja. Las barracas, vallas, contenedor, coches y ambulancias son planos verticales fijos. Oriéntalos sobre Y y apóyalos en paredes o en el límite del escenario. Se ven de canto al pasar por el lateral y el texto se invierte por detrás.
- **Vehiculos** incluye seis vehículos. La moto caída gira hacia la cámara, igual que los objetos pequeños y los cuerpos de **Restos**. La moto, los cuerpos y los objetos pequeños son decorativos.
- **Suelo** contiene el periódico, paja y sangre. Deja la raíz en Y = 0 en el Centro. El hijo tiene una pequeña separación para que el dibujo quede encima del adoquín. Para colocarlos en otra superficie ajusta la altura de la raíz.
- **Residuos** y **Terraza** incluyen los vasos, tercios y restos pequeños. Para poner un tercio encima de la mesa sitúa su base a unos 0,68 m. Las dimensiones son aproximadas y admiten escala uniforme.

Conserva la carpeta atlas completa con los shaders de recorte. Para usar el ZIP en otro proyecto Godot 4 copia la carpeta noche en la raíz, junto a project.godot. El ZIP incluye las escenas independientes. Para que el FPS use las colisiones y el recorte, actualiza también el código del proyecto desde GitHub. El ZIP solo incluye la biblioteca.

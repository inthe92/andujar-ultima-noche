# Objetos de Andújar

Abre `res://noche/atrezzo/Catalogo.tscn` en la vista 2D de Godot. Las miniaturas sirven para localizar cada archivo y tienen escalas distintas. Para decorar, abre `res://noche/centro.tscn`, selecciona el nodo Centro y crea un Node3D llamado Decoracion. Arrastra las escenas individuales desde las carpetas de atrezzo a la vista 3D bajo ese nodo. Duplica con ⌘D en Mac o Ctrl+D en Windows. Deja las carpetas de campanas, suministros, farolas y árboles para sus objetos originales.

- **Calle** contiene el farol, mobiliario, vallas y señalización. En FarolMural el origen es el centro de la placa. Ponlo a unos 3,5 m de altura, justo fuera de la fachada. Gira sobre Y hasta que el eje X rojo apunte hacia la calle. El farol brilla sin proyectar una luz adicional.
- **Feria** contiene tres barracas y una bala de paja. Las barracas, vallas, contenedor, coches y ambulancias son planos verticales fijos. Oriéntalos sobre Y y apóyalos en paredes o en el límite del escenario. Se ven de canto al pasar por el lateral y el texto se invierte por detrás.
- **Vehiculos** incluye seis vehículos. La moto caída gira hacia la cámara, igual que los objetos pequeños y los cuerpos de **Restos**. Todos son decorativos, sin IA ni colisiones. No cierran el paso ni detienen disparos.
- **Suelo** contiene el periódico, paja y sangre. Deja la raíz en Y = 0 en el Centro. El hijo tiene una pequeña separación para que el dibujo quede encima del adoquín. Para colocarlos en otra superficie ajusta la altura de la raíz.
- **Residuos** y **Terraza** incluyen los vasos, tercios y restos pequeños. Para poner un tercio encima de la mesa sitúa su base a unos 0,68 m. Las dimensiones son aproximadas y admiten escala uniforme.

Conserva las rutas de los tres atlas. Para usar el ZIP en otro proyecto Godot 4 copia la carpeta noche en la raíz, junto a project.godot. El ZIP incluye las escenas independientes. El Centro del proyecto original aplica además su sombreado ambiental durante el juego.

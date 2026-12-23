@tool
extends Marker3D
## Punto de sobresalto sonoro. No instancia enemigos y no bloquea la calle.
@export_range(1.0,6.0,.25,"suffix:m") var radio:float=3.0
@export_range(-8.0,3.0,.5,"suffix:dB") var ajuste_volumen:float=0.
@export var habilitado:bool=true

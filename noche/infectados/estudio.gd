extends Node3D
# Visor independiente. Las instancias conservan sus mallas y materiales originales.
const MODOS=["Acecho","Paso","Base"]
const VISTAS=["Pareja","Hombre","Mujer"]
const ORO=Color("dfb880")
const MARFIL=Color("e9dfce")
var modo=0
var vista=0
var angulo=0.
var cerca=false
var arrastre=false
var actores
var botones=[]
var neutro=false
var arcilla=StandardMaterial3D.new()

func _ready():
 actores=[$Hombre,$Mujer]
 arcilla.albedo_color=Color("929091")
 arcilla.roughness=1.
 $Panel.draw.connect(dibujar)
 $Panel.resized.connect(encuadrar)
 animar()
 encuadrar()

func animar():
 for actor in actores:
  var player=actor.get_node("AnimationPlayer")
  if modo==2:
   player.stop()
   actor.get_node("Skeleton3D").reset_bone_poses()
  else:
   player.play(MODOS[modo])
   if actor==$Mujer:player.seek(player.current_animation_length*.46,true)
 $Panel.queue_redraw()

func encuadrar():
 var size=$Panel.size
 if size.y<1.:return
 for i in 2:
  actores[i].visible=vista==0 or vista==i+1
  actores[i].position.x=(i*2-1)*(.56 if not cerca else .32) if vista==0 else 0.
  actores[i].rotation.y=angulo+((1-2*i)*.28 if vista==0 else 0.)
 var width=(2.28 if vista==0 else 1.2) if not cerca else (1.28 if vista==0 else .7)
 var height=maxf(2.46 if not cerca else 1.01,width*size.y/size.x)
 var y=(1.505 if cerca else .91)-(.105 if vista==2 and cerca else .052 if cerca else 0.)
 var d=height*.5/tan(deg_to_rad($Camara.fov*.5))
 $Camara.position=Vector3(0,y+d*.07,d)
 $Camara.look_at(Vector3(0,y,0))
 $Panel.queue_redraw()

func texto(t,x,y,tamano,color):
 $Panel.draw_string(ThemeDB.fallback_font,Vector2(x-200,y),t,HORIZONTAL_ALIGNMENT_CENTER,400,tamano,color)

func dibujar():
 var size=$Panel.size
 var cx=size.x*.5
 var unit=minf(112.,(size.x-20)/5.)
 texto("A N D Ú J A R    /    I N F E C T A D O S",cx,28,14,ORO)
 var etiquetas=[VISTAS[vista],MODOS[modo],"Cuerpo" if cerca else "Detalle","Girar 90°","Textura" if neutro else "Gris"]
 botones.clear()
 for i in 5:
  var r=Rect2(cx+(i-2.5)*unit+3,size.y-52,unit-6,40)
  botones.append(r)
  $Panel.draw_rect(r,Color("141c22ef"))
  $Panel.draw_rect(r,Color("796850"),false,1.)
  texto(etiquetas[i],r.get_center().x,r.position.y+26,16,MARFIL)

func _input(e):
 if e is InputEventMouse and e.device==InputEvent.DEVICE_ID_EMULATION:return
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
  arrastre=e.pressed
  if e.pressed:
   for i in botones.size():
    if not botones[i].has_point(e.position):continue
    arrastre=false
    match i:
     0:vista=(vista+1)%3
     1:
      modo=(modo+1)%3
      animar()
     2:cerca=not cerca
     3:angulo+=PI*.5
     4:
      neutro=not neutro
      for actor in actores:
       var mesh=actor.get_node("Skeleton3D").get_child(0)
       mesh.material_override=arcilla if neutro else null
    encuadrar()
    return
 elif arrastre and (e is InputEventScreenDrag or e is InputEventMouseMotion):
  angulo+=e.relative.x*.012
  encuadrar()

extends Node3D
# Visor independiente. Las instancias conservan sus mallas y materiales originales.
const MODOS=["Reposo","Paso","Base"]
const TAMBOR=5
const GRUPOS=["Policía · Hombre","Policía · Mujer","Originales","Romero","Romera","Tamborilero"]
const ORDEN=[3,4,TAMBOR,0,1,2]
const TRAJES=[["Fajín","Verde","Bordado"],["Grana","Turquesa","Mantón"]]
const ATLAS=[["","Verde","Bordado"],["","Turquesa","Manton"]]
var traje=0
const UNIFORMES=[
 [preload("res://noche/infectados/policia/HombreAgente.glb"),preload("res://noche/infectados/policia/HombreZombi.glb")],
 [preload("res://noche/infectados/policia/MujerAgente.glb"),preload("res://noche/infectados/policia/MujerZombi.glb")],
 [],
 [preload("res://noche/infectados/romeria/Romero.glb"),preload("res://noche/infectados/romeria/RomeroZombi.glb")],
 [preload("res://noche/infectados/romeria/Romera.glb"),preload("res://noche/infectados/romeria/RomeraZombi.glb")]
]
var grupo=0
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
var relleno=DirectionalLight3D.new()

func _ready():
 arcilla.albedo_color=Color("929091")
 arcilla.roughness=1.
 $Panel.draw.connect(dibujar)
 $Panel.resized.connect(encuadrar)
 relleno.rotation_degrees=Vector3(17,12,0)
 relleno.light_color=Color("dfdedb")
 relleno.light_energy=.78
 add_child(relleno)
 seleccionar(TAMBOR if "--tamborilero" in OS.get_cmdline_user_args() else ORDEN[0])

# La prueba usa las mismas poses y los mismos 17 huesos del músico de Historia.
func tamborilero(variante):
 var actor=load("res://noche/infectados/romeria/Tamborilero.glb").instantiate()
 if variante:
  var traje_nuevo=load("res://noche/infectados/romeria/Redoble.glb").instantiate()
  actor.get_node("Skeleton3D").get_child(0).mesh=traje_nuevo.get_node("Skeleton3D").get_child(0).mesh
  traje_nuevo.free()
 return actor

func seleccionar(indice):
 if actores:
  for actor in actores:
   actor.hide()
   if actor!=$Hombre and actor!=$Mujer:actor.queue_free()
 $Hombre.hide()
 $Mujer.hide()
 grupo=indice
 relleno.visible=grupo==TAMBOR
 $Principal.light_energy=1.05 if grupo==TAMBOR else 1.65
 $Contorno.light_energy=1.35 if grupo==TAMBOR else 2.45
 traje=0
 vista=0
 actores=[$Hombre,$Mujer]
 if grupo!=2:
  for i in 2:
   actores[i]=tamborilero(i==1) if grupo==TAMBOR else UNIFORMES[grupo][i].instantiate()
   add_child(actores[i])
 material()
 animar()
 encuadrar()

func material():
 for actor in actores:
  var mesh=actor.get_node("Skeleton3D").get_child(0)
  if neutro:
   mesh.material_override=arcilla
  elif grupo in [3,4] and traje>0:
   var mat=mesh.mesh.surface_get_material(0).duplicate()
   mat.albedo_texture=load(actor.scene_file_path.get_basename()+ATLAS[grupo-3][traje]+".png")
   mesh.material_override=mat
  else:
   mesh.material_override=null

func animar():
 for actor in actores:
  var player=actor.get_node("AnimationPlayer")
  if modo==2:
   player.stop()
   actor.get_node("Skeleton3D").reset_bone_poses()
  else:
   var idle="Guardia" if player.has_animation("Guardia") else "Acecho"
   player.play(idle if modo==0 else "Paso")
   if grupo==TAMBOR:player.seek(0.,true)
   elif actor==actores[1]:player.seek(player.current_animation_length*.46,true)
 $Panel.queue_redraw()

func encuadrar():
 var size=$Panel.size
 if size.y<1.:return
 for i in 2:
  actores[i].visible=vista==0 or vista==i+1
  actores[i].position.x=(i*2-1)*(.56 if not cerca else .32) if vista==0 else 0.
  actores[i].rotation.y=angulo+((1-2*i)*.28 if vista==0 else 0.)
  if grupo==TAMBOR:
   actores[i].rotation.y=angulo
   if vista==0:actores[i].position.x=(i*2-1)*(.46 if cerca else .56)
 var width=(2.28 if vista==0 else 1.2) if not cerca else (1.28 if vista==0 else .7)
 var height=maxf(2.46 if not cerca else 1.01,width*size.y/size.x)
 var y=(1.502 if cerca else .91)
 if grupo==TAMBOR:
  height=maxf(2.66,height)
  if cerca:height=maxf(1.48,(2.0 if vista==0 else 1.05)*size.y/size.x)
  y=1.40 if cerca else .94
 if grupo==3:
  height=maxf(height,1.16 if cerca else 2.58)
  y=1.54 if cerca else .948
 if cerca and grupo in [1,4]:y-=.09
 if cerca and grupo==2:y-=.052
 var d=height*.5/tan(deg_to_rad($Camara.fov*.5))
 $Camara.position=Vector3(0,y+d*(.012 if grupo==TAMBOR else .07),d)
 $Camara.look_at(Vector3(0,y,0))
 $Panel.queue_redraw()

func texto(t,x,y,tamano,color):
 $Panel.draw_string(ThemeDB.fallback_font,Vector2(x-200,y),t,HORIZONTAL_ALIGNMENT_CENTER,400,tamano,color)

func dibujar():
 var size=$Panel.size
 var cx=size.x*.5
 var nombres=VISTAS if grupo==2 else ["Pareja","Normal","Zombi"]
 if grupo==TAMBOR:
  nombres=["Comparar","Original","Blender"]
  if vista==0:
   for i in 2:
    var x=$Camara.unproject_position(actores[i].position+Vector3.UP).x
    texto(nombres[i+1],x,62,14,ORO if i else MARFIL)
 var etiquetas=[nombres[vista],MODOS[modo],"Cuerpo" if cerca else "Detalle","Girar 90°","Textura" if neutro else "Gris"]
 if grupo in [3,4]:etiquetas.append("%s %d/3"%[TRAJES[grupo-3][traje],traje+1])
 var unit=minf(122.,(size.x-20)/etiquetas.size())
 botones.clear()
 for i in etiquetas.size():
  var r=Rect2(cx+(i-etiquetas.size()*.5)*unit+3,size.y-52,unit-6,40)
  botones.append(r)
  $Panel.draw_rect(r,Color("141c22ef"))
  $Panel.draw_rect(r,Color("796850"),false,1.)
  texto(etiquetas[i],r.get_center().x,r.position.y+26,16,MARFIL)
 var tab=minf(163.,(size.x-18)/ORDEN.size())
 for i in ORDEN.size():
  var indice=ORDEN[i]
  var r=Rect2(cx+(i-ORDEN.size()*.5)*tab+2,5,tab-4,38)
  botones.append(r)
  $Panel.draw_rect(r,Color("282629") if grupo==indice else Color("141c22ef"))
  if indice==grupo:$Panel.draw_rect(Rect2(r.position.x,r.end.y-2,r.size.x,2),ORO)
  texto(GRUPOS[indice],r.get_center().x,30,clampi(int(tab/9.),10,16),ORO if indice==grupo else MARFIL)

func _input(e):
 if e is InputEventMouse and e.device==InputEvent.DEVICE_ID_EMULATION:return
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):
  arrastre=e.pressed
  if e.pressed:
   for i in botones.size():
    if not botones[i].has_point(e.position):continue
    arrastre=false
    var inicio=botones.size()-ORDEN.size()
    if i>=inicio:
     seleccionar(ORDEN[i-inicio])
     return
    match i:
     0:vista=(vista+1)%3
     1:
      modo=(modo+1)%3
      animar()
     2:cerca=not cerca
     3:angulo+=PI*.5
     4:
      neutro=not neutro
      material()
     5:
      traje=(traje+1)%3
      neutro=false
      material()
    encuadrar()
    return
 elif arrastre and (e is InputEventScreenDrag or e is InputEventMouseMotion):
  angulo+=e.relative.x*.012
  encuadrar()

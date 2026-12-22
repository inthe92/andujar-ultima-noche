extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func mirar(g,p:Vector3,eye:Vector3,altura=1.6,fov=62.):
 g.pos=eye;g.pos.y=g.district.surface(eye.x,eye.z,0.)
 var d=p-g.pos-Vector3.UP*altura
 g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
 g.update_view();g.camera.position.y=g.pos.y+altura;g.camera.fov=fov
func foto(nombre:String):
 for i in 12:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/mountains-pulido-"+nombre+".png")
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 var level=g.district
 var datos=level.charcos_localizados
 check(datos.charcos>=20 and datos.calzada>0 and datos.peatonales>0,"Charcos de calles y plazas")
 var mask=g.city.material["asfalto"].get_shader_parameter("mascara_charcos")
 check(mask!=null,"Máscara de charcos compartida")
 for tex in ["asfalto","marmol","adoquin","baldosa"]:
  var material=g.city.material[tex]
  check(material.get_shader_parameter("mascara_charcos")==mask and material.get_shader_parameter("charcos_activos"),"Charcos "+tex)
 var m=g.city.material["toldos"];var pesos=[0,0,0]
 for mesh in g.city.find_children("*","MeshInstance3D",true,false):
  if not mesh.mesh or mesh.mesh.surface_get_material(0)!=m:continue
  for c in mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]:
   pesos[0 if c.a<.01 else 2 if c.a>.99 else 1]+=1
 check(pesos[0]>0 and pesos[1]>0 and pesos[2]>0 and m.get_shader_parameter("viento")>.9,"Toldos: aristas fijas y tela móvil")
 check(level.papeles_viento==14 and level.posiciones_papeles.size()==14,"Papeles en zona peatonal")
 var hojas=0
 var materiales_hojas={}
 for n in get_nodes_in_group("modelo_3d_sustituto"):
  if not g.is_ancestor_of(n):continue
  for mesh in n.modelo.find_children("*","MeshInstance3D",true,false):
   for j in mesh.mesh.get_surface_count():
    var material=mesh.get_surface_override_material(j)
    if material is ShaderMaterial and material.get_shader_parameter("follaje")>.5:
     hojas+=1;materiales_hojas[material]=true
     check(material.get_shader_parameter("viento")>.9,"Viento de hojas")
 check(hojas==47,"47 copas móviles")
 check(level.detalles_portales.portales>0 and level.detalles_portales.telefonillos>0 and level.detalles_portales.numeros>0,"Detalles residenciales")
 print("PULIDO · ",datos," · ",level.detalles_portales," · ",level.papeles_viento," papeles · ",hojas," copas · ",pesos," pesos · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var vistas=0
 for row in level.posiciones_charcos:
  if row.calle!="OLLERÍAS" and row.calle!="HOYO":continue
  var p:Vector3=row.p
  var opciones=[]
  for i in 12:
   var a=TAU*i/12.
   var eye=p+Vector3(cos(a),0,sin(a))*2.7
   if not level.blocked(eye,.25) and level.visible(eye+UP*1.5,p+UP*.04):opciones.append(eye)
  if opciones.is_empty():continue
  mirar(g,p+UP*.07,opciones[0],1.45,62.)
  await foto("charco-"+str(vistas))
  for tex in ["asfalto","marmol","adoquin","baldosa"]:g.city.material[tex].set_shader_parameter("charcos_activos",false)
  await foto("charco-"+str(vistas)+"-sin")
  for tex in ["asfalto","marmol","adoquin","baldosa"]:g.city.material[tex].set_shader_parameter("charcos_activos",true)
  vistas+=1
  if vistas>=3:break
 vistas=0
 for row in level.posiciones_portales:
  if row.tipo!="telefonillos":continue
  var p:Vector3=row.p;var opciones=[]
  for i in 12:
   var a=TAU*i/12.
   var eye=p+Vector3(cos(a),0,sin(a))*2.75;eye.y=0.
   if not level.blocked(eye,.25) and level.visible(eye+UP*1.6,p):opciones.append(eye)
  if opciones.is_empty():continue
  mirar(g,p,opciones[0],1.6,60.)
  await foto("portal-"+str(vistas))
  vistas+=1
  if vistas>=3:break
 var sign=g.city.find_child("RotuloDulceAroma",true,false)
 if sign:
  var n:Vector3=sign.global_basis.z.normalized();var u:Vector3=sign.global_basis.x.normalized();var p:Vector3=sign.global_position
  var eye=p+n*3.1-u*2.7;eye.y=0.
  mirar(g,p+UP*.15,eye,1.65,60.)
  await foto("viento-toldo-a")
  await create_timer(.8).timeout
  await foto("viento-toldo-b")
  m.set_shader_parameter("viento",0.)
  await foto("viento-toldo-off")
  m.set_shader_parameter("viento",1.)
 var papa=level.posiciones_papeles[0]
 for v in level.posiciones_papeles:
  print("PAPEL ",v)
  if v.z<0.:papa=v;break
 mirar(g,papa,papa+Vector3(.80,0,1.0),.57,49.)
 await foto("papel-a")
 await create_timer(.8).timeout
 await foto("papel-b")
 g.city.material["papeles_viento"].set_shader_parameter("viento",0.)
 await foto("papel-off")
 quit(errores)
const UP=Vector3.UP

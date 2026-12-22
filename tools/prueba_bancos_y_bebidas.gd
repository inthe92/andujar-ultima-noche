extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.state="play"
 g.hud.hide()
 var bancos=g.get_node("Centro/Bancos")
 var n_bancos=0
 for banco in bancos.get_children():
  check(banco is MeshInstance3D and banco.is_in_group("banco_3d"),"Banco 3D "+banco.name)
  if banco is MeshInstance3D:
   check(banco.mesh.get_aabb().size.z>.60,"Profundidad real del banco")
   check(banco.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3==1936,"Malla de forja detallada")
   check(banco.has_node("Base/Limite") and g.district.blocked(banco.global_position,.34),"Colisión conservada")
  n_bancos+=1
 var legado=load("res://noche/objetos/Banco.tscn").instantiate()
 check(legado is MeshInstance3D and legado.is_in_group("banco_3d"),"Escena Banco antigua ya no es sprite")
 legado.free()
 var terraza=g.get_node("Centro/PlazaEspana/TerrazaMisaDeSiete")
 var mesas=terraza.get_children().filter(func(node):return String(node.name).begins_with("Mesa"))
 var botellas=0
 var vasos=0
 var mesas_con_bebidas=[]
 for item in terraza.get_children():
  var name_=String(item.name)
  if not name_.begins_with("Vaso") and not name_.begins_with("Tercio"):continue
  if name_.begins_with("Vaso"):vasos+=1
  else:botellas+=1
  var found=0
  for mesa in mesas:
   var p:Vector3=mesa.to_local(item.global_position)
   if abs(p.x)<.34 and abs(p.z)<.34 and abs(p.y-.756)<.002:
    found+=1
    if not mesas_con_bebidas.has(mesa):mesas_con_bebidas.append(mesa)
  check(found==1,"Bebida sobre un único tablero "+item.name)
 check(botellas==14 and vasos==17 and mesas_con_bebidas.size()==14,"Reparto de bebidas variado")
 print("BANCOS ",n_bancos," · tercios ",botellas," · vasos ",vasos," · mesas ocupadas ",mesas_con_bebidas.size()," · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var bench=bancos.get_node("Banco_07")
 var s=g.district.soportales[0]
 var a:Vector3=s.a
 var u:Vector3=s.u
 var n:Vector3=s.n
 var views=[["bebidas",a+u*3.1+n*6.4,a+u*3.6+n*3.4+Vector3.UP*.70],["banco",bench.global_position+Vector3(1.7,0,-2.5),bench.global_position+Vector3.UP*.52],["banco-lateral",bench.global_position+Vector3(-2.5,0,1.8),bench.global_position+Vector3.UP*.52]]
 for row in views:
  var eye:Vector3=row[1];eye.y=0.
  var d:Vector3=row[2]-eye-Vector3.UP*1.65
  g.pos=eye
  g.yaw=atan2(d.x,-d.z)
  g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view()
  g.camera.position.y=1.65
  for j in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/misa-"+row[0]+"-nuevos.png")
 quit(errores)

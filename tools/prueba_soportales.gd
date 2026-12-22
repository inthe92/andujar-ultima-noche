extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  errores+=1
  push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.state="play"
 g.hud.hide()
 var level=g.district
 check(level.soportales.size()==1,"Un soportal largo")
 if level.soportales.is_empty():quit(1);return
 var s=level.soportales[0]
 var n:Vector3=s.n
 var u:Vector3=s.u
 for p in s.pilares:
  check(level.blocked(p,.34),"Pilar con colisión")
 var centros=[]
 for i in range(s.pilares.size()-1):
  var p:Vector3=(s.pilares[i]+s.pilares[i+1])*.5
  p.y=0.
  var adentro=p-n*1.08
  centros.append(adentro)
  check(level.inside(Vector2(adentro.x,adentro.z)) and not level.blocked(adentro,.34),"Galería transitable "+str(i))
  check(not level.blocked(p+n*.50,.34),"Hueco de entrada "+str(i))
  check(level.visible(p+n*.60+Vector3.UP*1.5,adentro+Vector3.UP*1.5),"Visibilidad debajo del dintel")
  check(not level.visible(p+n*.60+Vector3.UP*4.,adentro+Vector3.UP*4.),"Fachada opaca por encima del dintel")
  check(level.blocked(p-n*2.15,.34),"Muro del fondo")
  if i>0:
   for j in range(8):
    var at=centros[i-1].lerp(adentro,j/7.)
    check(not level.blocked(at,.34),"Paso longitudinal libre")
 for i in 8:await process_frame
 var fx=g.get_node("Atmosfera")
 for lamp in s.lamparas:
  var near=fx.sources.filter(func(node):return node.is_in_group("farol_soportal") and node.global_position.distance_to(lamp)<.02)
  check(near.size()==1,"Farol de techo registrado")
  if near.size()==1:
   var cabeza:MeshInstance3D=near[0].get_node("Modelo/Mesh")
   check(cabeza.mesh.get_aabb().position.y>=.535,"Malla recortada sin fuste")
   check((cabeza.global_transform*cabeza.mesh.get_aabb()).position.y>=2.60,"Altura libre de farol")
   check(is_equal_approx(near[0].position.y,level.SOPORTAL_ALTURA),"Farol fijado al techo")
 var count=0
 for p in level.bot_points:
  if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),s.poligono):count+=1
 var ruta=level.nodes.get_point_path(level.nodes.get_closest_point(centros[0]),level.nodes.get_closest_point(centros[-1]))
 check(not ruta.is_empty(),"Ruta de navegación por los soportales")
 print("Ruta extremo a extremo · ",ruta.size()," puntos")
 print("SOPORTALES · ",s.pilares.size()," pilares · ",centros.size()," vanos · ",s.w," m · ",s.lamparas.size()," faroles de techo · nodos de nav ",count," · ",errores," fallos")
 if DisplayServer.get_name()=="headless":quit(errores);return
 var p:Vector3=centros[5]
 var views=[["general",p+n*8.-u*5.,p+u*5.+Vector3.UP*2.2],["perfil",p+n*2.6-u*3.1,p+u*7.+Vector3.UP*1.8],["interior",p-n*.2, p+u*10.+Vector3.UP*1.45],["farol",s.lamparas[0]-u*1.8,s.lamparas[0]-Vector3.UP*.43]]
 for row in views:
  var eye:Vector3=row[1];eye.y=0.
  var d:Vector3=row[2]-eye-Vector3.UP*1.65
  g.pos=eye
  g.yaw=atan2(d.x,-d.z)
  g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view()
  g.camera.position.y=1.65
  for i in 8:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/soportal-"+row[0]+".png")
 quit(errores)

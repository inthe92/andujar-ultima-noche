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
 var focos=get_nodes_in_group("aplique_misa")
 var bombillas=get_nodes_in_group("bombilla_misa")
 check(focos.size()==5 and bombillas.size()==5,"Cinco apliques encendidos con cinco emisores")
 var sign:MeshInstance3D=g.city.find_child("RotuloMisaDeSie7e",true,false)
 var mat:ShaderMaterial=sign.mesh.material
 var mats:Array=[mat]
 for k in ["soportal","soportal_piedra","soportal_persiana","soportal_reja","soportal_puerta","soportal_zocalo","centro"]:
  mats.append(g.city.material[k])
 for m in mats:check(is_equal_approx(m.get_shader_parameter("intensidad_misa"),1.),"Material receptor activado")
 var posiciones=mat.get_shader_parameter("focos_misa")
 check(posiciones.size()==5,"Cinco posiciones iguales a las luces físicas")
 for i in focos.size():
  var f:SpotLight3D=focos[i]
  var p=posiciones[i]
  check(f.position.distance_to(Vector3(p.x,p.y,p.z))<.001,"Emisor y luz coincidentes")
  check(not f.shadow_enabled and f.spot_range<=1.5 and f.distance_fade_enabled,"Alcance local sin sombras extra")
  var target=Vector3(f.position.x,sign.position.y,f.position.z)-sign.basis.z*.27
  check((-f.basis.z).dot(f.position.direction_to(target))>.88,"Iluminación dirigida a rótulo")
  check(bombillas[i].mesh.material.emission_enabled,"Bombilla visible")
 print("APLIQUES MISA · ",focos.size()," focos · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var s=g.district.soportales[0]
 var n:Vector3=s.n
 var u:Vector3=s.u
 var eye=sign.global_position+n*3.1-u*.18
 eye.y=0.
 var d=sign.global_position-Vector3.UP*.43-eye-Vector3.UP*1.65
 g.pos=eye
 g.yaw=atan2(d.x,-d.z)
 g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
 g.update_view()
 g.camera.position.y=1.65
 for enabled in [false,true]:
  for m in mats:m.set_shader_parameter("intensidad_misa",1. if enabled else 0.)
  for f in focos:f.visible=enabled
  for f in bombillas:f.visible=enabled
  for i in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/misa-apliques-"+("on" if enabled else "off")+".png")
 quit(errores)

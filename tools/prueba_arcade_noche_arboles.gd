extends SceneTree
# Evidencia gráfica reproducible en el mapa real de Arcade, mismo punto/cámara,
# y auditoría de las ubicaciones originales de los ocho caballos decorativos.
var errores:=0
const CABALLOS=[
 Vector3(-24.60315,0.,51.37517),Vector3(-31.74262,0.,43.83789),Vector3(-19.92795,0.,49.29752),
 Vector3(12.34647,0.,-69.28246),Vector3(16.96923,0.,-62.333),Vector3(20.95731,0.,-53.47612),
 Vector3(.410733,0.,-75.74779),Vector3(6.791489,0.,-81.07384)]
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func foto(g,archivo:String):
 if DisplayServer.get_name()=="headless":return
 g.reflect();g.update_view();g.hud.queue_redraw()
 for i in 12:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/"+archivo+".png")
func run():
 root.size=Vector2i(1280,720)
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.fit_window();g.begin()
 var d=g.sim.arcade;var a=d.naranjos;var p=g.sim.players[1]
 g.arcade_hud.mostrar_fps=false;g.yaw=2.46;g.pitch=0.
 var renderer=RenderingServer.get_current_rendering_method()
 var cuenta=get_nodes_in_group("caballo_3d").size()
 var bloqueados=[]
 for q in CABALLOS:bloqueados.append(g.district.blocked(q,.12))
 print("AUDITORIA CABALLOS ",cuenta," huellas bloqueadas ",bloqueados," posición cámara ",p.p)
 var f="arcade-noche-"+renderer
 check(cuenta==0 and not bloqueados.has(true),"Los ocho caballos decorativos no son nodos del mundo ni dejan huellas bloqueadas")
 check(a.arboles.size()==67 and a.lote.visible_instance_count==67,"67 árboles HD y lote intactos")
 var mat=a.lote.mesh.material
 check(absf(float(mat.get_shader_parameter("tono_sano"))-.72)<.001,"Tono sano nocturno 0.72 equivalente sRGB")
 var posiciones=[]
 for r in a.arboles:posiciones.append([r.p,g.district.blocked(r.p)])
 await foto(g,f+"-despues")
 # Control visual: sólo cambiar el tono, sin tocar cámara ni caballos.
 mat.set_shader_parameter("tono_sano",1.)
 await foto(g,f+"-control-brillo")
 mat.set_shader_parameter("tono_sano",.72)
 var i=0
 var mejor=-INF
 var frente=-g.city.cam.global_transform.basis.z
 frente.y=0.;frente=frente.normalized()
 for j in a.arboles.size():
  var delta:Vector3=a.arboles[j].p-p.p;delta.y=0.
  var dist=delta.length()
  if dist<3. or dist>18.:continue
  var score=delta.normalized().dot(frente)-dist*.009
  if score>mejor:mejor=score;i=j
 check(a.encender(i) and a.arboles[i].estado==1,"Incendio visual sigue disponible")
 await foto(g,f+"-llamas")
 a.avanzar(30.)
 check(a.arboles[i].estado==5 and a.activos.is_empty(),"El árbol sigue consumiéndose hasta tocón")
 check(posiciones.all(func(r):return g.district.blocked(r[0])==r[1]),"Colisiones de árboles intactas")
 g.queue_free();await process_frame
 print("ARCADE NOCHE ARBOLADO · ",errores," fallos");quit(errores)

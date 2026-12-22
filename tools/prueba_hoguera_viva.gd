extends SceneTree

func _initialize():run.call_deferred()

func run():
 var juego=load("res://noche/centro.tscn").instantiate()
 root.add_child(juego)
 juego.set_process(false)
 juego.set_physics_process(false)
 juego.automatic=true
 juego.muted=true
 juego.state="play"
 var carpeta=juego.get_node("Centro/Hogueras")
 var fogata=carpeta.get_node("Hoguera_01")
 var ok=fogata is Sprite3D and fogata.offset.y==64.
 for f in carpeta.get_children():
  if f.scene_file_path.ends_with("Hoguera.tscn"):
   var cubo=f.get_node("Volumen") as MeshInstance3D
   var fuego=f.get_node("Fuego3D") as Node3D
   var llamas=fuego.get_node("Llamas") as CPUParticles3D
   var medida=f.texture.get_size()*f.pixel_size
   ok=ok and cubo.visible and not fuego.visible and not llamas.emitting and llamas.mesh is SphereMesh and is_equal_approx(fuego.scale.y,medida.y)
   ok=ok and "discard" in f.material_override.shader.code
 print("HOGUERA VIVA · ","OK" if ok else "FALLO"," · ",carpeta.get_child_count()," objetos")
 if not ok:quit(1);return
 if DisplayServer.get_name()=="headless":quit(0);return
 # A real view in the game engine. Do not edit the map or any of its settings.
 for f in carpeta.get_children():
  f.visible=true
  if "--particulas-test" in OS.get_cmdline_user_args() and f.has_method("actualizar_modo"):f.fuego_volumetrico=false
 var p=fogata.global_position
 juego.pos=p+Vector3(0.,0.,5.6)
 juego.yaw=0.
 juego.pitch=.06
 juego.update_view()
 for i in range(10):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/hoguera-volumen-final-a.png")
 await create_timer(.48).timeout
 juego.pos=p+Vector3(3.7,0.,4.7)
 juego.yaw=atan2(-3.7,4.7)
 juego.update_view()
 for i in range(10):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/hoguera-volumen-final-b.png")
 quit(0)

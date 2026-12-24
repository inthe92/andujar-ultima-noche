extends SceneTree
# Sólo atlas, orientación y pool visual. La simulación se prueba por separado.
const Pro=preload("res://noche/arcade/proyectiles_rituales.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var escena=Node3D.new();root.add_child(escena)
 var cam=Camera3D.new();escena.add_child(cam);cam.current=true
 var sp=Sprite3D.new();escena.add_child(sp)
 var tex=Arte.textura(Pro.TEXTURA)
 check(tex!=null and tex.get_size()==Vector2(1152,1728),"Atlas único 8x12, celdas 144")
 for a in range(12):
  var frames={}
  for n in range(4):
   var b={"arte_proyectil":a,"p":Vector3(0,0,-3),"v":Vector3.RIGHT}
   check(Pro.vuelo(sp,b,cam,(float(n)+.1)/13.),"Vuelo %d/%d"%[a,n])
   frames[sp.region_rect]=true
   check(sp.region_rect==Pro.region(a*8+n) and sp.offset==(Vector2.ZERO if a==9 else Vector2(-29,0)),"Celda y ancla")
  check(frames.size()==4,"Cuatro cuadros de vuelo de arte "+str(a))
  for dir in [Vector3.LEFT,Vector3.UP,Vector3.DOWN]:
   Pro.vuelo(sp,{"arte_proyectil":a,"p":Vector3.ZERO,"v":dir},cam,0.)
   check(sp.basis.x.normalized().dot(dir)>.99,"Estela orientada "+str(dir))
  var impact={}
  for t in [.0,.11,.24,.39]:impact[Pro.cuadro_impacto(a,t)]=true
  check(impact.size()==4 and impact.has(a*8+4) and impact.has(a*8+7),"Cuatro cuadros de impacto/humo "+str(a))
 check(not Pro.vuelo(sp,{"p":Vector3.ZERO},cam,0.) and sp.offset==Vector2.ZERO and sp.alpha_cut==SpriteBase3D.ALPHA_CUT_DISCARD,"Restablece sprite compartido")
 var pool=Pro.new();pool.montar(escena)
 for i in 30:pool.impacto(Vector3(i,0,-5),i%12)
 pool.render()
 check(pool.impactos.size()==16 and pool.lote.multimesh.instance_count==16 and pool.lote.multimesh.visible_instance_count==16,"Pool acotado y una malla")
 pool.actualizar(.40);pool.render();check(pool.impactos.size()==16 and Pro.cuadro_impacto(11,.40)==95,"Humo final dentro de la duración")
 pool.actualizar(.20);pool.render();check(pool.impactos.is_empty() and pool.lote.multimesh.visible_instance_count==0,"Caduca sin nodos nuevos")
 pool.impacto(Vector3.ZERO,0);pool.limpiar()
 check(pool.impactos.is_empty(),"Reinicio vacía efectos pendientes")
 if DisplayServer.get_name()!="headless":
  # Muestra gráfica aislada del mismo shader/pool y los billboards.
  root.size=Vector2i(1280,720)
  var fondo=WorldEnvironment.new();var env=Environment.new()
  env.background_mode=Environment.BG_COLOR;env.background_color=Color("#222026")
  fondo.environment=env;escena.add_child(fondo)
  sp.hide();cam.fov=65.
  for a in range(12):
   var objeto=Sprite3D.new();escena.add_child(objeto)
   var sitio=Vector3((a%4-1.5)*1.8,1.9-float(a/4)*1.4,-6.5)
   Pro.vuelo(objeto,{"arte_proyectil":a,"p":sitio,"v":Vector3.RIGHT},cam,.22)
   pool.impacto(sitio+Vector3(.60,-.65,0.),a)
  pool.actualizar(.13);pool.render()
  for n in 8:await RenderingServer.frame_post_draw
  check(root.get_texture().get_image().save_png("/tmp/proyectiles-rituales-escena.png")==OK,"Captura gráfica real")
 escena.queue_free();await process_frame
 print("PROYECTILES RITUALES ARTE · ",errores," fallos");quit(errores)

extends SceneTree
const Cielo=preload("res://noche/arcade/cielo_infernal.gd")
var errores:=0
var captura=false
var renderer=""
func _initialize():
 if DisplayServer.get_name()!="headless":root.set_flag(Window.FLAG_NO_FOCUS,true)
 run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func foto(g,nombre:String):
 if not captura:return
 # Una ventana oculta puede tardar un fotograma en actualizar el viewport.
 for i in 5:
  await process_frame
  RenderingServer.force_draw()
 RenderingServer.force_sync()
 var im=g.get_viewport().get_texture().get_image()
 if im and not im.is_empty():im.save_png("/tmp/arcade-cielohd-"+renderer+"-"+nombre+".png")
func run():
 renderer=RenderingServer.get_current_rendering_method()
 captura=DisplayServer.get_name()!="headless" and "--captura-cielo" in OS.get_cmdline_user_args()
 var original=load("res://noche/ambiente/atmosfera.tres") as Environment
 var original_sky=original.sky;var ambiente=original.ambient_light_energy;var contribucion=original.ambient_light_sky_contribution
 var copia=Cielo.aplicar(original)
 check(copia!=original and copia.sky!=original_sky and original.sky==original_sky,"Cielo y atmósfera duplicados; la fuente de Historia queda intacta")
 check(copia.ambient_light_energy==ambiente and copia.ambient_light_sky_contribution==contribucion and copia.ambient_light_source==original.ambient_light_source,"Energía, fuente y contribución ambiental conservadas")
 var tex=copia.sky.sky_material.get_shader_parameter("panorama")
 var hd=Cielo.alta_resolucion()
 var esperado=Vector2(2816,1408) if hd else Vector2(2048,1024)
 check(tex!=null and tex.get_size()==esperado,"Panorama equirectangular según plataforma: "+str(esperado))
 var im=tex.get_image();var diferencia=0.
 check(im.has_mipmaps(),"Panorama con mipmaps para filtrar ángulos y distancia")
 print("PANORAMA · ",im.get_size()," · ",im.get_data_size()," bytes con mipmaps")
 for y in im.get_height():
  var a=im.get_pixel(0,y);var b=im.get_pixel(im.get_width()-1,y)
  diferencia+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
 # La compresión de textura puede introducir pequeñas diferencias en la junta.
 check(diferencia/(3.*im.get_height())<.025,"Junta angular continua entre ambos extremos de la panorámica")
 check(copia.sky.radiance_size==Sky.RADIANCE_SIZE_32 and copia.sky.process_mode==Sky.PROCESS_MODE_QUALITY,"Cubemap 32 estático sin recomputación por TIME")
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();await process_frame
 var cam=g.city.cam;var entorno=g.get_node("Atmosfera").environment
 check(entorno.sky.sky_material.shader==Cielo.SHADER and cam.environment.sky==entorno.sky,"Mapa real Arcade usa cielo propio también en la copia de cámara")
 check(cam.environment.ambient_light_sky_contribution==contribucion and cam.environment.ambient_light_energy==ambiente,"La cámara conserva ambiente y contraste existentes")
 var capa=cam.get_node_or_null("CapasCieloArcade")
 check(capa is MeshInstance3D and capa.mesh is QuadMesh and capa.material_override.render_priority==-120,"Una sola malla de fondo para dos capas, antes de otras transparencias")
 if capa:
  var n=capa.material_override.get_shader_parameter("nubes");var h=capa.material_override.get_shader_parameter("humo")
  var esperado_n=Vector2(2816,704) if hd else Vector2(1536,384)
  check(n.get_size()==esperado_n and h.get_size()==Vector2(256,256),"Nubes originales según plataforma, sin ampliar")
  check(n.get_image().has_mipmaps() and h.get_image().has_mipmaps(),"Capas de parallax con filtrado mipmap")
  print("CAPAS · ",n.get_size()," + ",h.get_size()," · ",n.get_image().get_data_size()+h.get_image().get_data_size()," bytes con mipmaps")
  var reloj=capa.reloj;capa._process(.5)
  check(capa.reloj>reloj,"Deriva de capas durante juego sin actualizar Sky")
  var player=g.sim.players[1];player.arcade_remate_fx=.5;reloj=capa.reloj;capa._process(.5)
  check(capa.reloj==reloj,"Deriva congelada durante remate")
  player.arcade_remate_fx=0.
  var anterior=cam.environment;cam.environment=Environment.new();capa._process(.1)
  check(not capa.visible,"No dibuja nubes si la cámara usa ambiente interior")
  cam.environment=anterior;capa._process(.1)
  check(capa.visible,"Recupera capas al volver al aire libre")
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var objetivo=Vector3(-30,0,100)
 var punto=d.puntos.reduce(func(a,v):return v if v.distance_squared_to(objetivo)<a.distance_squared_to(objetivo) else a,d.natal)
 p.p=punto;p.v=Vector3.ZERO;g.reflect()
 for i in 4:
  g.yaw=float(i)*PI*.5;g.pitch=.20;p.dir=Vector2(g.yaw,g.pitch);g.reflect();g.update_view()
  await foto(g,"giro-"+str(i))
 check(cam.environment.sky==entorno.sky,"Mismo cielo al recorrer 360° de cámara")
 if captura and capa:
  # Comparación real con/sin capa, idéntica cámara y geometría. Aísla la
  # presencia efectiva del quad en cada renderer; no basta con que exista.
  g.yaw=0.;g.pitch=.20;p.dir=Vector2(g.yaw,g.pitch);g.reflect();g.update_view()
  capa.set_process(false);capa.visible=true
  await foto(g,"capas-on")
  var con=g.get_viewport().get_texture().get_image()
  capa.visible=false
  await foto(g,"capas-off")
  var sin_=g.get_viewport().get_texture().get_image()
  capa.visible=true;capa.set_process(true)
  var cielo_dif=0.;var suelo_dif=0.;var muestras=0
  for yy in range(32,mini(220,con.get_height()),8):
   for xx in range(8,con.get_width()-8,8):
    var a=con.get_pixel(xx,yy);var b=sin_.get_pixel(xx,yy);cielo_dif+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b);muestras+=1
  # Baldosas del primer plano a la izquierda: no muestrear hogueras,
  # elementos animados ni viewmodel que cambian entre frames.
  var muestras_suelo=0
  for yy in range(roundi(con.get_height()*.75),roundi(con.get_height()*.85),8):
   for xx in range(8,roundi(con.get_width()*.25),8):
    var a=con.get_pixel(xx,yy);var b=sin_.get_pixel(xx,yy);suelo_dif+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b);muestras_suelo+=1
  var media_cielo=cielo_dif/float(maxi(1,muestras));var media_suelo=suelo_dif/float(maxi(1,muestras_suelo))
  print("DELTA CAPAS · cielo medio ",media_cielo," · calle estática media ",media_suelo)
  check(media_cielo>.002 and media_suelo<.012,"Capas visibles en cielo, no sobre calle ni edificios inferiores")
 var cercanos=d.puntos.filter(func(q):return q.distance_to(p.p)>4. and q.distance_to(p.p)<11. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 if not cercanos.is_empty():
  var q:Vector3=cercanos[0];sim.enemies.clear();sim.add_enemy(q,0);var e=sim.enemies.back();d.demonios.configurar(e,"romero",1)
  var frente=q-p.p;g.yaw=atan2(frente.x,-frente.z);g.pitch=.04;p.dir=Vector2(g.yaw,g.pitch);g.reflect();g.update_view()
  await foto(g,"enemigo")
  check(cam.environment.ambient_light_sky_contribution==0. and e.life>0.,"Demonio real conserva iluminación ambiental sin alterar salud")
 else:check(false,"Posición visible para demonio")
 g.queue_free();await process_frame
 print("ARCADE CIELO · ",renderer," · ",errores," fallos");quit(errores)

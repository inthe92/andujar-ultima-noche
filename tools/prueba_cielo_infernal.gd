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
 var tex=copia.sky.sky_material.get_shader_parameter("boveda")
 check(tex!=null and tex.get_size()==Vector2(2048,1280),"Bóveda pintada: dos repeticiones dan la vuelta")
 var im=tex.get_image();var diferencia=0.
 check(im.has_mipmaps(),"Bóveda con mipmaps para filtrar ángulos y distancia")
 for nombre in ["boveda","sierra"]:
  var ig:Image=load("res://noche/arcade/recursos_propios/cielo/"+nombre+".webp").get_image();diferencia=0.
  for y in ig.get_height():
   var a=ig.get_pixel(0,y);var b=ig.get_pixel(ig.get_width()-1,y)
   diferencia+=(absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b))*minf(a.a,b.a)
  check(diferencia/(3.*ig.get_height())<.03,"%s casa consigo misma (%.4f)"%[nombre,diferencia/(3.*ig.get_height())])
 check(copia.sky.radiance_size==Sky.RADIANCE_SIZE_32 and copia.sky.process_mode==Sky.PROCESS_MODE_QUALITY,"Cubemap 32 estático sin recomputación por TIME")
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();await process_frame
 var cam=g.city.cam;var entorno=g.get_node("Atmosfera").environment
 check(entorno.sky.sky_material.shader==Cielo.SHADER and cam.environment.sky==entorno.sky,"Mapa real Arcade usa cielo propio también en la copia de cámara")
 check(cam.environment.ambient_light_sky_contribution==contribucion and cam.environment.ambient_light_energy==ambiente,"La cámara conserva ambiente y contraste existentes")
 var capa=cam.get_node_or_null("CapasCieloArcade")
 check(capa is Node3D and capa.get_child_count()==3 and capa.nubes.multimesh.instance_count<=16,"Tres piezas: nubarrones en un lote, rayo y Sierra")
 if capa:
  check(capa.get_children().map(func(n):return n.material_override.render_priority)==[-122,-121,-120],"Por orden y antes que otras transparencias")
  check(["nubarrones","rayos","sierra"].all(func(n):var t:Texture2D=load("res://noche/arcade/recursos_propios/cielo/"+n+".webp");return t.get_image().has_mipmaps() and t.get_width()<=2048),"Láminas con mipmaps y dentro de presupuesto")
  g.state="play";var reloj=capa.reloj;capa._process(.5)
  check(capa.reloj>reloj,"Deriva durante el juego sin actualizar Sky")
  # Un rayo: dos latidos, alumbra y se apaga.
  capa.descargar(.4,2);capa.espera=99.;var picos=0;var antes=0.;var sube=false;var maximo=0.
  for i in 90:
   capa._process(1./60.);var r:float=capa.relampago;maximo=maxf(maximo,r)
   if sube and r<antes-.002:picos+=1;sube=false
   elif r>antes+.002:sube=true
   antes=r
  check(picos==2 and maximo>.8 and capa.relampago<.02 and not capa.rayo.visible,"El rayo late dos veces y se apaga (%d, %.2f)"%[picos,maximo])
  # El arma recoge la luz.
  var arma=g.vista_suave.material;var luz=g.luz_arma;g.update_view();for i in 30:luz.avanzar(g,1./30.)
  var quieta:Vector3=arma.get_shader_parameter("luz_base");capa.descargar(0.,0);capa._process(.07);luz.avanzar(g,1./60.);var conrayo:Vector3=arma.get_shader_parameter("luz_base")
  check(conrayo.x>quieta.x+.1 and quieta.x>.5,"El rayo alumbra el arma (de %.2f a %.2f)"%[quieta.x,conrayo.x])
  capa.edad=9.;capa._process(.01);luz.focos.fijas=[{"p":cam.global_position+cam.global_basis.x*2.,"c":Color(1.,.43,.13),"r":14.,"k":2.5,"aire":0.,"tiembla":1.,"v":0.,"s":0.}];luz.repaso=0.
  for i in 40:luz.avanzar(g,1./30.)
  var l:Vector3=arma.get_shader_parameter("luz_lado");var de:Vector2=arma.get_shader_parameter("luz_de")
  check(l.x>.3 and l.x>l.z*3. and l.x<1.6 and de.x>.8,"Una pira a la derecha la tiñe de naranja por la derecha (%s, %s)"%[l.snappedf(.01),de.snappedf(.01)])
  luz.mapa=null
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

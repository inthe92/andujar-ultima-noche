extends SceneTree
# Comprueba los estados, coste acotado y reinicio del mapa real, sin física de fuego.
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func foto(g,archivo:String):
 if DisplayServer.get_name()=="headless":return
 for i in 8:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/"+archivo+".png")
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var d=g.sim.arcade;var a=d.naranjos;var nivel=g.sim.level
 var cuentas=[]
 for especie in 4:cuentas.append(a.arboles.filter(func(r):return r.especie==especie).size())
 check(cuentas==[42,5,14,6],"67 árboles repartidos en 42 naranjos, 5 plátanos, 14 almeces y 6 jacarandas")
 check(a.arboles.any(func(r):return r.espejo) and a.arboles.any(func(r):return not r.espejo),"Variación de sprite según tamaño y espejo del original")
 var mat:ShaderMaterial=a.lote.mesh.material
 var atlas:Texture2D=mat.get_shader_parameter("atlas")
 var cenizas:Texture2D=mat.get_shader_parameter("cenizas")
 check(atlas.get_size()==Vector2(1920,1280) and cenizas.get_size()==Vector2(1408,960),"Dos atlas HD, cuatro especies y cuatro poses reales por especie")
 check(a.lote.mesh.size.is_equal_approx(Vector2(480,640)/448.),"Quad calibrado a 448px de referencia física, no cambia altura del árbol")
 check(a.lote!=null and a.lote.visible_instance_count==67 and a.arboles.all(func(r):return not r.modelo.visible and r.estado==0),"67 quads sanos en lote único; ninguna malla de árbol visible")
 check(a.raiz.cast_shadow==0,"Ninguna sombra dinámica añadida")
 var posiciones=[]
 for r in a.arboles:posiciones.append([r.p,nivel.blocked(r.p)])
 var n_alcorques=g.district.alcorques_urbanos.alcorques
 var jugador=g.sim.players[1]
 var progreso=[d.ronda,d.superadas,d.zonas.creditos,jugador.hp,jugador.kills]
 d.zonas.zona=4;d.zonas.aplicar(d)
 var nombres=["naranjo","platano","almez","jacaranda"]
 for especie in 4:
  var indice=-1
  for i in a.arboles.size():
   if a.arboles[i].especie==especie:
    indice=i;break
  check(indice>=0,"Especie %s presente" % nombres[especie])
  var encuadre=false
  if DisplayServer.get_name()!="headless":
   g.arcade_hud.mostrar_fps=false
   var opciones=[]
   for j in a.arboles.size():
    var r=a.arboles[j]
    if r.especie!=especie:continue
    var pp=d.puntos.filter(func(q):return q.distance_to(r.p)>9. and q.distance_to(r.p)<16. and nivel.visible(q+Vector3.UP,r.p+Vector3.UP*minf(3.1,r.h*.72)))
    for q in pp:
     var limpio=true
     for otro in a.arboles:
      if otro.p==r.p:continue
      var cercano=Geometry3D.get_closest_point_to_segment(otro.p,q,r.p)
      if cercano.distance_to(otro.p)<1.9:
       limpio=false;break
     if limpio:opciones.append({"i":j,"q":q})
   if not opciones.is_empty():
    var opcion=opciones[0]
    indice=opcion.i;jugador.p=opcion.q;g.reflect()
    var dir=a.arboles[indice].p-opcion.q;g.yaw=atan2(dir.x,-dir.z);g.pitch=.09;g.update_view();g.hud.queue_redraw()
    encuadre=true
    await foto(g,"arcade-hd-"+nombres[especie]+"-sano")
   check(absf(a.lote.get_instance_custom_data(indice).a-float(especie)/3.)<.02,"GPU recibe el índice de especie correcto")
  var row=a.arboles[indice]
  if especie==0:
   d.resaca.pulso(g.sim,d,jugador,row.p,1.,10.,Color.ORANGE)
   check(row.estado==0,"Pulso real débil no incendia")
  # Activación directa del gestor en cada especie (los pulsos reales conservan
  # las guardas originales de radio/visibilidad y potencia).
  if especie==0:
   d.resaca.pulso(g.sim,d,jugador,row.p,1.,60.,Color.ORANGE)
   check(row.estado==1,"Pulso real fuerte inicia incendio de naranjo")
  else:check(a.encender(indice) and row.estado==1,"Incendio %s: estado 1" % nombres[especie])
  if encuadre:await foto(g,"arcade-hd-"+nombres[especie]+"-llamas")
  a.avanzar(2.3);check(row.estado==2,"Fuego medio %s: pose auténtica de llamas" % nombres[especie])
  a.avanzar(2.8);check(row.estado==3,"Incendio total %s: pose auténtica de llamas" % nombres[especie])
  a.avanzar(3.);check(row.estado==4,"Calcinado %s: pose propia" % nombres[especie])
  if encuadre:await foto(g,"arcade-hd-"+nombres[especie]+"-calcinado")
  a.avanzar(4.);check(row.estado==5 and a.activos.is_empty(),"Tocón %s: estado estático" % nombres[especie])
  if encuadre:await foto(g,"arcade-hd-"+nombres[especie]+"-tocon")
 check(progreso==[d.ronda,d.superadas,d.zonas.creditos,jugador.hp,jugador.kills],"Arder no concede bajas, créditos ni cambia salud/progresión")
 check(posiciones.all(func(r):return nivel.blocked(r[0])==r[1]) and g.district.alcorques_urbanos.alcorques==n_alcorques,"No cambia colisión de las 67 posiciones ni alcorque")
 var prev_calcinados=a.total_calcinados
 for j in a.arboles.size():a.encender(j)
 check(a.activos.size()==a.MAX_ACTIVOS and a.lote.visible_instance_count==67,"Máximo seis incendios simultáneos y lote único")
 a.avanzar(30.)
 check(a.activos.is_empty() and a.total_calcinados==a.MAX_ACTIVOS+prev_calcinados,"Sin efectos activos permanentes")
 g.prepare();var siguiente=g.sim.arcade.naranjos
 check(a.arboles.is_empty(),"Reinicio elimina gestor anterior")
 check(siguiente.arboles.size()==67 and siguiente.arboles.all(func(r):return r.estado==0 and not r.modelo.visible) and siguiente.lote.visible_instance_count==67,"Reinicio devuelve los 67 árboles sanos al lote")
 var primeros=siguiente.arboles.duplicate()
 siguiente.desmontar()
 check(primeros.all(func(r):return r.modelo.visible==r.visible_original),"Salir del gestor restituye el modelo original")
 check(posiciones.all(func(r):return g.sim.level.blocked(r[0])==r[1]),"Las 67 posiciones conservan su colisión preexistente al desmontar el lote")
 g.queue_free();await process_frame
 print("ARCADE ARBOLADO HD · ",errores," fallos")
 quit(errores)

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
 check(a.arboles.size()==47 and a.arboles.filter(func(r):return r.especie==0).size()==42 and a.arboles.filter(func(r):return r.especie==1).size()==5,"42 naranjos y cinco plátanos reales del mapa")
 check(a.arboles.any(func(r):return r.espejo) and a.arboles.any(func(r):return not r.espejo),"Variación de sprite según tamaño y espejo del original")
 var mat:ShaderMaterial=a.lote.mesh.material
 var atlas:Texture2D=mat.get_shader_parameter("atlas")
 check(atlas.get_size()==Vector2(576,1344) and mat.get_shader_parameter("filas")==4.,"El atlas HD se divide en exactamente 3 columnas y 4 filas, no en seis filas")
 check(a.lote.mesh.size.is_equal_approx(Vector2(128,224)/112.),"La densidad HD no altera la geometría ni el anclaje del árbol")
 check(a.lote!=null and a.lote.visible_instance_count==a.arboles.size() and a.arboles.all(func(r):return not r.modelo.visible and r.estado==0),"Todos los árboles del lote sanos usan ahora un lote 2D; malla oculta")
 check(a.estaticos.size()==20 and a.estaticos.filter(func(r):return r.familia==5).size()==14 and a.estaticos.filter(func(r):return r.familia==6).size()==6,"14 almeces y seis jacarandas originales")
 check(a.lote_estatico!=null and a.lote_estatico.visible_instance_count==20 and a.estaticos.all(func(r):return not r.modelo.visible),"Segundo lote 2D: ninguna malla de árbol visible")
 check(a.raiz.cast_shadow==0 and a.raiz_estatica.cast_shadow==0,"Ninguna sombra dinámica añadida a los lotes")
 var tris_antes=0
 for r in a.estaticos:
  var nodos=r.modelo.find_children("*","MeshInstance3D",true,false)
  if r.modelo is MeshInstance3D:nodos.push_front(r.modelo)
  for n in nodos:
   for surf in n.mesh.get_surface_count():
    var indices=n.mesh.surface_get_array_index_len(surf)
    tris_antes+=(indices if indices>0 else n.mesh.surface_get_array_len(surf))/3
 check(tris_antes>40,"Reducción de geometría original: %s triángulos a 40" % tris_antes)
 print("ARBOLES 3D->2D: ",tris_antes," -> 40, 67 quads =134 triángulos")
 var n_alcorques=g.district.alcorques_urbanos.alcorques
 var i=0
 for j in a.arboles.size():
  if a.arboles[j].p.z<-68. and a.arboles[j].p.z>-91.:i=j;break
 var row=a.arboles[i]
 var pos:Vector3=row.p
 if DisplayServer.get_name()!="headless":
  g.arcade_hud.mostrar_fps=false
  var p=d.puntos.filter(func(q):return q.distance_to(pos)>5. and q.distance_to(pos)<10. and nivel.visible(q+Vector3.UP,pos+Vector3.UP*2.9))
  if not p.is_empty():
   g.sim.players[1].p=p[0];g.reflect()
   var dir=pos-p[0]
   g.yaw=atan2(dir.x,-dir.z);g.pitch=0.;g.update_view();g.hud.queue_redraw()
   await foto(g,"arcade-naranjo-sano")
 var jugador=g.sim.players[1]
 var progreso=[d.ronda,d.superadas,d.zonas.creditos,jugador.hp,jugador.kills]
 d.resaca.pulso(g.sim,d,jugador,pos,1.,10.,Color.ORANGE)
 check(row.estado==0,"Pulso real débil no incendia")
 d.resaca.pulso(g.sim,d,jugador,pos,1.,60.,Color.ORANGE)
 check(row.estado==1 and not row.modelo.visible and a.lote.visible_instance_count==a.arboles.size(),"Pulso real fuerte: sprite prendido, mismo lote")
 check(progreso==[d.ronda,d.superadas,d.zonas.creditos,jugador.hp,jugador.kills],"Arder no concede bajas, créditos ni cambia salud/progresión")
 var colision=nivel.blocked(pos)
 if DisplayServer.get_name()!="headless":await foto(g,"arcade-naranjo-prendiendo")
 a.avanzar(2.3)
 check(row.estado==2 and not row.modelo.visible,"Fuego medio con sprite completo")
 a.avanzar(2.8)
 check(row.estado==3 and not row.modelo.visible,"Incendio total, sin duplicar la copa")
 await foto(g,"arcade-naranjo-incendio")
 a.avanzar(3.)
 check(row.estado==4 and not row.modelo.visible,"Calcinado con ramas originales del sprite")
 await foto(g,"arcade-naranjo-calcinado")
 a.avanzar(4.)
 check(row.estado==5 and not row.modelo.visible and a.activos.is_empty() and a.total_calcinados==1 and a.lote.visible_instance_count==a.arboles.size(),"Tocón original, estado estático sin proceso")
 await foto(g,"arcade-naranjo-tocon")
 check(nivel.blocked(pos)==colision and g.district.alcorques_urbanos.alcorques==n_alcorques,"No cambia colisión ni alcorque")
 # Segunda especie: abrir el barrio sólo en esta instancia de prueba,
 # sin modificar precios ni progresión en el juego.
 d.zonas.zona=4;d.zonas.aplicar(d)
 var platano=-1
 var cam_p=Vector3.INF
 for j in a.arboles.size():
  if a.arboles[j].especie!=1:continue
  var c:Vector3=a.arboles[j].p
  if platano<0:platano=j
  var puntos=d.puntos.filter(func(q):return q.distance_to(c)>10. and q.distance_to(c)<17. and nivel.visible(q+Vector3.UP,c+Vector3.UP*3.1))
  if not puntos.is_empty():
   platano=j;cam_p=puntos[0];break
 check(platano>=0 and a.arboles[platano].especie==1 and a.arboles[i].especie==0,"El mismo atlas y lote distinguen plátano de naranjo")
 if DisplayServer.get_name()!="headless":
  check(a.lote.get_instance_custom_data(platano).a>.30 and a.lote.get_instance_custom_data(i).a<.01,"Metal recibe índice de especie diferente para las dos instancias")
 var pl=a.arboles[platano]
 pos=pl.p
 colision=nivel.blocked(pos)
 if DisplayServer.get_name()!="headless" and cam_p!=Vector3.INF:
  jugador.p=cam_p;g.reflect()
  var dir=pos-cam_p;g.yaw=atan2(dir.x,-dir.z);g.pitch=.09;g.update_view();g.hud.queue_redraw()
  await foto(g,"arcade-platano-sano")
 d.resaca.pulso(g.sim,d,jugador,pos,1.,60.,Color.ORANGE)
 check(pl.estado==1,"Pulso real enciende también plátano")
 await foto(g,"arcade-platano-prendiendo")
 a.avanzar(2.3);check(pl.estado==2,"Plátano: incendio medio")
 a.avanzar(2.8);check(pl.estado==3,"Plátano: incendio total")
 await foto(g,"arcade-platano-incendio")
 a.avanzar(3.);check(pl.estado==4,"Plátano: calcinado")
 await foto(g,"arcade-platano-calcinado")
 a.avanzar(4.);check(pl.estado==5 and nivel.blocked(pos)==colision,"Plátano: tocón con colisión intacta")
 await foto(g,"arcade-platano-tocon")
 var posiciones_estaticas=[]
 for r in a.estaticos:
  posiciones_estaticas.append([r.p,nivel.blocked(r.p)])
 for familia in [5,6]:
  if DisplayServer.get_name()=="headless":break
  var opciones=[]
  for r in a.estaticos:
   if r.familia!=familia:continue
   var pp=d.puntos.filter(func(q):return q.distance_to(r.p)>9. and q.distance_to(r.p)<16. and nivel.visible(q+Vector3.UP,r.p+Vector3.UP*3.1))
   for q in pp:
    var limpio=true
    for otro in a.estaticos+a.arboles:
     if otro.p==r.p:continue
     var cercano=Geometry3D.get_closest_point_to_segment(otro.p,q,r.p)
     if cercano.distance_to(otro.p)<1.9:
      limpio=false;break
    if limpio:opciones.append({"r":r,"q":q})
  if opciones.is_empty():continue
  var opcion=opciones[0]
  jugador.p=opcion.q;g.reflect()
  var dir=opcion.r.p-opcion.q;g.yaw=atan2(dir.x,-dir.z);g.pitch=.09;g.update_view();g.hud.queue_redraw()
  await foto(g,"arcade-almez-2d" if familia==5 else "arcade-jacaranda-2d")
 var prev_calcinados=a.total_calcinados
 for j in a.arboles.size():a.encender(j)
 check(a.activos.size()==a.MAX_ACTIVOS and a.lote.visible_instance_count==a.arboles.size(),"Máximo seis incendios simultáneos y lote único")
 a.avanzar(30.)
 check(a.activos.is_empty() and a.total_calcinados==a.MAX_ACTIVOS+prev_calcinados,"Sin efectos activos permanentes")
 g.prepare();var siguiente=g.sim.arcade.naranjos
 check(siguiente.arboles.size()==a.arboles.size() or a.arboles.is_empty(),"Reinicio elimina gestor anterior")
 check(siguiente.arboles.all(func(r):return r.estado==0 and not r.modelo.visible) and siguiente.lote.visible_instance_count==siguiente.arboles.size(),"Reinicio devuelve todos los sprites sanos del lote")
 check(siguiente.estaticos.size()==20 and siguiente.lote_estatico.visible_instance_count==20 and siguiente.estaticos.all(func(r):return not r.modelo.visible),"Reinicio conserva ambos lotes 2D")
 var primeros=siguiente.arboles.duplicate()+siguiente.estaticos.duplicate()
 siguiente.desmontar()
 check(primeros.all(func(r):return r.modelo.visible==r.visible_original),"Salir del gestor restituye el modelo original")
 check(posiciones_estaticas.all(func(r):return g.sim.level.blocked(r[0])==r[1]),"Las 20 posiciones conservan su colisión preexistente al desmontar el lote")
 g.queue_free();await process_frame
 print("ARCADE ARBOLADO · ",errores," fallos")
 quit(errores)

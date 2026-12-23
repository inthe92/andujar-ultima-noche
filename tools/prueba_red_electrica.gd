extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 for i in 8:await process_frame
 var fx=g.get_node("Atmosfera")
 fx.set_process(false)
 var r=fx.red
 check(r!=null,"Gestor de la red")
 if r==null:quit(1);return
 print("RED · faroles ",r.faroles.size()," · adornos ",r.adornos.size()," · apliques ",r.misas.size()," · huellas ",r.sellos.size()," · materiales ventana ",r.ventanas.size())
 check(r.faroles.size()>30 and r.adornos.size()>0 and r.misas.size()==5,"Fuentes registradas")
 var poste=r.faroles[0]
 var minimo:=2.;var maximo:=0.;var salto:=0.;var anterior:=0.
 for j in 1201:
  var v:float=r.onda(poste.global_position,j*.05,fx.oscilacion_red)
  minimo=minf(minimo,v);maximo=maxf(maximo,v)
  if j>0:salto=maxf(salto,absf(v-anterior))
  anterior=v
 check(minimo>.47 and maximo-minimo>.14 and salto<.025,"Variación lenta sin apagones ni saltos")
 check(r.onda(poste.global_position,2.,1.)!=r.onda(r.faroles[3].global_position,2.,1.),"Fases distintas")
 var pasos=[]
 for i in 50:
  r.siguiente=0.
  r.avanzar(.2)
  pasos.append(r.ultima_actualizacion_usec)
  if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
 pasos.sort()
 print("PULSO min ",minimo," max ",maximo," salto/50ms ",salto," · mapa mediana ",pasos[25],"us · p95 ",pasos[47],"us")
 check(r.actualizaciones>=50,"Rebote compartido en movimiento")
 var base:Color=poste.modulate
 poste.modulate=Color(.025,.025,.025)
 r.siguiente=0.;r.avanzar(.2)
 check(is_zero_approx(poste.intensidad()),"El apagón de Historia sigue mandando")
 poste.modulate=base
 var b=r.misas[0][1]
 check(is_instance_valid(b),"Bombilla propia del aplique")
 if is_instance_valid(b):
  check(is_equal_approx(b.mesh.material.emission_energy_multiplier,1.6*r.pulso(r.misas[0][0].global_position)),"Emisión del aplique sincronizada")
 fx.oscilacion_red=0.;r.avanzar(.2)
 check(is_equal_approx(poste.pulso_red,1.),"Desactivar oscilación restaura potencia nominal")
 fx.oscilacion_red=.72
 if DisplayServer.get_name()!="headless":
  # Comparación real: cámara fija a pie de calle. Tiempo de la red alto/bajo.
  var pos=g.district.place([538,606])
  g.pos=pos;g.yaw=2.38;g.pitch=.16;g.update_view()
  var cerca=r.faroles[0]
  for p in r.faroles:
   if p.global_position.distance_to(pos)<cerca.global_position.distance_to(pos):cerca=p
  var alto=0.;var bajo=0.;var maxv=-1.;var minv=2.
  for i in 1201:
   var t=i*.05
   var v=r.onda(cerca.global_position,t,fx.oscilacion_red)
   if v>maxv:maxv=v;alto=t
   if v<minv:minv=v;bajo=t
  for t in [alto,bajo]:
   r.tiempo=t;r.siguiente=0.;fx._process(0.)
   for i in 8:await RenderingServer.frame_post_draw
   check(root.get_texture().get_image().save_png("/tmp/mountains-red-electrica/ciudad-"+("alta" if t==alto else "baja")+".png")==OK,"Captura")
 print("RED ELÉCTRICA · ",errores," fallos")
 g.queue_free()
 await process_frame
 quit(errores)

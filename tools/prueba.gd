extends SceneTree
var failed=false
func check(ok,msg):
 print("OK " if ok else "FALLO ",msg)
 if not ok:failed=true

func _initialize():
 var engine=preload("res://noche/partida.gd")
 var g=engine.new()
 var b=g.level
 var graph=b.nodes
 var connected=true
 for from in b.STARTS:
  for target in b.GOALS+[b.EXIT]:
   if graph.get_point_path(graph.get_closest_point(from),graph.get_closest_point(target)).size()<2:
    connected=false
    print("SIN RUTA ",from," ",target)
 check(connected,"8 salidas conectadas a los cuatro destinos")
 check(not b.visible(Vector3(38,1.3,40),Vector3(38,5.2,40)) and b.visible(Vector3(41,1.3,36),Vector3(41,1.3,44)),"Pasos a dos alturas y oclusión de disparos")
 check(b.blocked(Vector3(30,0,49)) and not b.visible(Vector3(30,1,44),Vector3(30,1,55)),"Muros sólidos y rayos detenidos")
 var input={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"jump":false,"fire":false,"gun":1,"fast":false}
 g.spawn(1)
 g.enemies.clear()
 var p=g.players[1]
 # Trace both slopes, both outside loops, and the final pass under Correos.
 var pts=[Vector2(40,56),Vector2(8,56),Vector2(8,40),Vector2(11,38),Vector2(11,26),Vector2(22,26),Vector2(22,40),Vector2(40,40),Vector2(58,40),Vector2(58,56),Vector2(70,56),Vector2(70,40),Vector2(72,40),Vector2(75,38),Vector2(75,26.5),Vector2(40,26.5),Vector2(40,5)]
 for point in pts:
  for j in 590:
   g.enemies.clear()
   var difference=point-Vector2(p.p.x,p.p.z)
   if difference.length()<.22:break
   input.axes=(difference*1.5).limit_length(1.)
   g.step({1:input},1./60)
  if Vector2(p.p.x,p.p.z).distance_to(point)>2.5:
   print("atasco ",p.p," destino ",point)
   failed=true
   break
 check(g.bells==7 and g.finished,"Tres campanas y extracción "+str(p.p))
 var t=engine.new()
 t.online=true
 t.spawn(1)
 t.spawn(2)
 t.players[1].hp=0
 var second=t.players[2].p
 for i in 190:t.step({},1./60)
 check(t.players[1].hp>0 and t.players[1].p.distance_to(second)>8,"Reaparición separada")
 for x in [3,4]:t.spawn(x)
 var packet=preload("res://noche/paquete.gd")
 var data=packet.write(t)
 var instance=engine.new()
 check(packet.apply(instance,data) and instance.players.size()==4 and instance.enemies.size()==t.enemies.size() and data.size()<1200,"Cuatro participantes · %d bytes"%data.size())
 check(not packet.apply(instance,data),"Descartar estados antiguos")
 quit(1 if failed else 0)

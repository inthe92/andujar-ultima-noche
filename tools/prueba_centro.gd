extends SceneTree
# Validate the actual scene and play the mission with regular inputs.
var failures=0
func _initialize():
 run.call_deferred()

func check(ok,label):
 if not ok:
  failures+=1
  push_error(str(label))

func run():
 var game=preload("res://noche/centro.tscn").instantiate()
 game.sin_npc=false
 root.add_child(game)
 game.set_process(false)
 game.set_physics_process(false)
 var l=game.district
 var sim=game.Match.new(l)
 var graph=l.nodes
 var start=graph.get_closest_point(l.STARTS[0])
 print("Centro · ",graph.get_point_count()," nodos · ",l.cuts.size()," cortes · ",l.trees.size()," árboles")
 var points=l.STARTS+l.GOALS+[l.EXIT]
 var spare_count=sim.items.filter(func(item):return item.kind==game.Arms.HEAD_PICKUP).size()
 var cartridge_count=sim.items.filter(func(item):return item.kind==1).size()
 check(spare_count==2 and spare_count<cartridge_count,"Recambios escasos en el centro")
 for e in sim.enemies+sim.items:points.append(e.p)
 for p in points:
  check(not l.blocked(p,.75),"Posición ocupada "+str(p))
  check(not graph.get_id_path(start,graph.get_closest_point(p)).is_empty(),"Sin ruta a "+str(p))
 for group in ["Arbolado","Farolas","Bancos","Fuentes","Surtidores","Hogueras","Campanas","Suministros"]:
  for item in l.fixtures(game.get_node("Centro"),group):
   check(item is Sprite3D and item.texture!=null,"Sprite "+str(item.name))
   check(l.inside(l.xy(l.local_point(item))),"Fuera "+str(item.name))
 for tree in l.trees:check(l.inside(l.xy(tree[0])),"Árbol fuera "+str(tree))
 # Reposition a single instance as in the editor and rebuild from the scene.
 var layout=game.get_node("Centro")
 var lamp=layout.get_node("Farolas").get_child(0)
 var old=lamp.position
 var neighbor=layout.get_node("Farolas").get_child(1)
 var fixed=neighbor.position
 lamp.position=l.STARTS[0]
 var edited=preload("res://noche/centro.gd").new(layout,false)
 check(l.blocked(old) and not edited.blocked(old),"Queda un obstáculo en la posición anterior")
 check(edited.blocked(l.STARTS[0]) and edited.lamps[0]==l.STARTS[0],"Luz o colisión desalineada")
 check(neighbor.position==fixed and edited.blocked(fixed),"Se ha movido otra farola")
 lamp.position=old
 print("Farola · luz y colisión independientes")
 for cut in l.cuts:
  var mid=l.v((cut[0]+cut[1])*.5)
  var normal=l.v(cut[0].direction_to(cut[1])).cross(Vector3.UP)
  check(l.blocked(mid) and not l.visible(mid+normal,mid-normal),"Corte "+str(mid))
 var a=l.place([490,503])
 var b=l.place([484,493])
 check(l.visible(a,b),"Paso de Correos")
 for i in 41:check(not l.blocked(a.lerp(b,i/40.),.6),"Colisión en el arco")
 sim.spawn(1)
 var steps=[]
 var prev=start
 for goal in l.GOALS+[l.EXIT]:
  var id=graph.get_closest_point(goal)
  for node in graph.get_point_path(prev,id):steps.append(l.xy(node))
  prev=id
 var player=sim.players[1]
 var last=0
 for tick in range(9000):
  if player.hp<=0 or sim.finished:break
  var xy=Vector2(player.p.x,player.p.z)
  if steps.size()>1 and xy.distance_to(steps[0])<.38:steps.pop_front()
  var travel=steps[0]-xy
  var eye=player.p+Vector3.UP*1.48
  var aim=Vector3(travel.x,0,travel.y)
  var d=21.
  var shoot=false
  for e in sim.enemies:
   if e.life<=0:continue
   var target=e.p+Vector3.UP*sim.HEIGHT[e.k]*.84
   var r=eye.distance_to(target)
   if r<d and sim.level.visible(eye,target):
    d=r
    aim=target-eye
    shoot=true
  var dir=Vector2(atan2(aim.x,-aim.z),atan2(aim.y,Vector2(aim.x,aim.z).length()))
  var axes=(travel*1.9).limit_length(1.).rotated(-dir.x)
  var jump=false
  sim.step({1:{"axes":axes,"dir":dir,"jump":jump,"fire":shoot,"fast":true,"gun":int(player.ammo>0 and d<8)}},1./60)
  if sim.bells!=last:
   print("Campanas ",sim.bells," · ",player.p," · vida ",player.hp)
   last=sim.bells
 print("Extracción ",sim.finished," · vida ",player.hp," · bajas ",player.kills," · disparos ",player.shots," · posición ",player.p," · destino ",steps[0])
 check(sim.finished,"Extracción incompleta")
 var replica=game.Match.new(l)
 check(game.Packet.apply(replica,game.Packet.write(sim)),"Lectura de red")
 check(replica.players[1].p.distance_to(player.p)<.005 and replica.bells==sim.bells,"Estado de red")
 for i in sim.enemies.size():
  check(sim.enemies[i].p.distance_to(replica.enemies[i].p)<.005,"Enemigo fuera del paquete")
 print("Centro · ",failures," fallos")
 quit(int(failures>0))

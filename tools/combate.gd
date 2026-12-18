extends SceneTree
# Play from the starting spawn using only movement, aim, jump and attack.
func _initialize():
 var sim=preload("res://noche/partida.gd").new()
 sim.spawn(1)
 var player=sim.players[1]
 var steps=[Vector2(40,56),Vector2(9,56),Vector2(8.5,40),Vector2(11,38),Vector2(11,26),Vector2(22,26),Vector2(22,40),Vector2(40,40),Vector2(58,40),Vector2(58,56),Vector2(70,56),Vector2(70,40),Vector2(72,40),Vector2(75,38),Vector2(75,26.5),Vector2(40,26.5),Vector2(40,5)]
 var last=0
 for tick in range(6000):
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
  for b in sim.bolts:
   if b.p.distance_to(eye)<3.7 and (xy.x<15 or xy.x>65):jump=true
  sim.step({1:{"axes":axes,"dir":dir,"jump":jump,"fire":shoot,"fast":false,"gun":int(player.ammo>0 and d<8)}},1./60)
  if sim.bells!=last:
   print("Campanas ",sim.bells," · ",player.p," · vida ",player.hp)
   last=sim.bells
 print("Extracción ",sim.finished," · vida ",player.hp," · bajas ",player.kills," · disparos ",player.shots," · posición ",player.p," · destino ",steps[0])
 quit(0 if sim.finished else 1)

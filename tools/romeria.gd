extends SceneTree
const Clan=preload("res://noche/cofradia.gd")
const Sim=preload("res://noche/partida.gd")
const Packet=preload("res://noche/paquete.gd")
var errors=0
func test(ok,name_):
 if not ok:errors+=1
 print("OK " if ok else "FALLO ",name_)

func _initialize():
 var sim=Sim.new()
 sim.spawn(1)
 for k in 12:
  var group=sim.enemies.filter(func(e):return e.k==k)
  test(group.size()>0 and group.all(func(e):return not sim.level.blocked(e.p,.20)),"Aparición válida "+str(k))
 var eye=Vector3(40,0,66)
 var at=Vector3(40,0,54)
 for k in 12:
  sim.enemies.clear()
  sim.bolts.clear()
  sim.players[1].p=eye
  sim.summon(at,k)
  sim.enemies[0].delay=0.
  sim.monsters(1./60)
  if k==3:test(sim.bolts.is_empty(),"El caballo carga sin lanzar")
  else:
   var b=sim.bolts[0]
   test(b.kind==(0 if k in [1,7,8] else 1) and (b.g>0)==(b.kind==0),"Ataque "+str(k))
   sim.players[1].hp=100
   sim.players[1].safe=0.
   sim.players[1].hurt=0.
   sim.enemies.clear()
   for i in 145:sim.monsters(1./60)
   test(sim.players[1].hp<100,"Impacto "+str(k))
 sim=Sim.new()
 for id in range(1,5):sim.spawn(id)
 for i in 9:sim.summon(at,i)
 for i in 16:sim.bolts.append(Clan.launch(i%2,at,eye-at))
 sim.tick=1
 sim.enemies[-1].death=2
 var bytes=Packet.write(sim)
 var peer=Sim.new()
 test(Packet.apply(peer,bytes) and peer.enemies[-1].death==2 and peer.enemies[-1].k==8 and peer.bolts[1].kind==0 and peer.bolts[0].kind==1 and bytes.size()<1200,"Red a máxima carga · "+str(bytes.size())+" bytes")
 test(sim.level.surface(6.,55.,1.4)>1.,"Aterrizaje sobre murete")
 print("Fallos: ",errors)
 quit(int(errors>0))

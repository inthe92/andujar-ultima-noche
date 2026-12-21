extends SceneTree
# --script tools/prueba_mordisco.gd -- --centro --solo --historia
const A=preload("res://noche/infectados/mordisco.gd")
const DT=1./60.
var g
var s
var p
var e
var errors=0

func check(ok,label):
 if not ok:
  errors+=1
  push_error(label)

func _initialize():run.call_deferred()

func esperar(estado):
 for i in 300:
  s.monsters(DT)
  s.timer+=DT
  if e.mordisco.estado==estado:return
 check(false,"No llegó a la fase "+str(estado))

func foto(tag,dir):
 g.yaw=atan2(dir.x,-dir.z)
 g.pitch=-.09
 g.reflect()
 g._process(DT)
 if DisplayServer.get_name()=="headless":return
 for i in 3:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://revision/policia-"+tag+".png")

func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.begin()
 if DisplayServer.get_name()=="headless":g.muted=true
 g.touch=true
 s=g.sim
 p=s.players[1]
 var m=s.rescue
 p.p=m.targets[m.FIESTA]
 m.advance(s,DT)
 p.p=m.pistola
 m.use(s)
 p.p=m.targets[m.VOCES]
 m.use(s)
 m.use(s)
 g.story_view.reset_preview(g)
 m.banner=0.
 var agents=s.enemies.filter(func(k):return k.puesto==s.Clan.POLICE and k.has("mordisco"))
 check(agents.size()==5 and agents.all(func(k):return k.has("reparto")),"Cinco policías con el nuevo modelo")
 p.p=Vector3(54,0,-23)
 p.safe=0.
 e=agents.filter(func(k):return k.home.x>50 and k.home.z<0).front()
 for i in 56:s.monsters(DT)
 await foto("calle",e.p-p.p)
 check(g.story_view.agentes[e.id].actor.visible,"Malla visible al acercarse")
 esperar(A.AVISO)
 for i in 20:s.monsters(DT)
 await foto("aviso",e.p-p.p)
 esperar(A.AGARRE)
 for i in 18:s.monsters(DT)
 await foto("agarre",e.p-p.p)
 check(p.hp==100,"No se aplica daño antes del mordisco")
 esperar(A.MORDISCO)
 esperar(A.RECUPERAR)
 check(p.hp==88 and s.bolts.is_empty(),"Un solo mordisco y sin balas")
 p.hurt=0.
 esperar(A.AGARRE)
 var forward=p.p.direction_to(e.p)
 p.dir=Vector2(atan2(forward.x,-forward.z),-.15)
 s.shoot(p,forward,forward.cross(Vector3.UP))
 s.monsters(DT)
 check(e.life>0 and e.mordisco.estado==A.HERIDO,"Disparo interrumpe agarre")
 esperar(A.AVISO)
 p.p=Vector3(54,0,-23)-Vector3(.8,0,.6)*2.5
 esperar(A.RECUPERAR)
 check(p.hp==88 and s.bolts.is_empty(),"Retirada durante el aviso")
 forward=p.p.direction_to(e.p)
 p.dir=Vector2(atan2(forward.x,-forward.z),-.08)
 for i in 4:
  if e.life<=0:break
  for frame in 30:s.Arms.step(p,DT,p.gun,false,false)
  s.shoot(p,forward,forward.cross(Vector3.UP))
 await foto("impacto",forward)
 for i in 50:
  s.monsters(DT)
  s.Arms.step(p,DT,p.gun,false,false)
 await foto("suelo",forward)
 check(e.life<=0 and not s.enemies.has(e) and g.story_view.agentes[e.id].actor.caido,"Persiste el cuerpo 3D")
 m.change(m.AGENTE)
 p.p=m.targets[m.AGENTE]+Vector3(0,0,2.)
 await foto("ruiz",Vector3.FORWARD)
 check(g.story_view.civilians[m.AGENTE].has_node("Skeleton3D") and m.prompt(s)!="","Ruiz puede entregar las llaves")
 g.start_over()
 check(g.story_view.agentes.is_empty(),"Limpieza al reiniciar")
 g.queue_free()
 await process_frame
 print("Policías de Historia · fallos ",errors)
 quit(int(errors>0))

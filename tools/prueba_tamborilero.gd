extends SceneTree
# --script tools/prueba_tamborilero.gd -- --centro --solo --historia
const A=preload("res://noche/infectados/mordisco.gd")
const DT=1./60.
var g
var s
var p
var e
var errores=0

func _initialize():run.call_deferred()

func check(ok,label):
 if not ok:
  errores+=1
  push_error(label)

func foto(tag):
 var d=e.p-p.p
 g.yaw=atan2(d.x,-d.z)
 g.pitch=-.11
 g.reflect()
 g._process(DT)
 if DisplayServer.get_name()=="headless":return
 for i in 3:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://revision/tamborilero-"+tag+".png")

func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.begin()
 if DisplayServer.get_name()=="headless":g.muted=true
 s=g.sim
 p=s.players[1]
 var m=s.rescue
 p.p=m.targets[m.FIESTA]
 m.advance(s,DT)
 p.p=m.pistola
 m.use(s)
 check(s.enemies.size()==1 and s.enemies[0].puesto==m.PUESTO_CADAVER,"Solo el cadáver de la pistola")
 p.p=m.targets[m.VOCES]
 m.use(s)
 m.use(s)
 g.story_view.reset_preview(g)
 m.banner=0.
 var grupo=s.enemies.filter(func(k):return k.has("mordisco") and k.mordisco.tamborilero)
 check(grupo.size()==1,"Un solo tamborilero")
 if grupo.size()!=1:
  quit(1)
  return
 e=grupo[0]
 print("Puesto ",e.p," · ",s.level.district(e.p))
 check(not s.level.blocked(e.p,.6) and e.home.distance_to(Vector3(-25,0,50))<10.,"Puesto del Arco de Correos")
 # Aísla al músico y busca un acercamiento libre en la calle real.
 s.enemies=[e]
 var tramo=0.
 for at in s.level.reachable:
  var d=at.distance_to(e.p)
  if d<6. or d>9. or d<=tramo:continue
  var libre=true
  for i in 21:
   if s.level.blocked(at.lerp(e.p,i/20.),.62):
    libre=false
    break
  if libre:
   tramo=d
   p.p=at
 check(tramo>0.,"Aproximación al arco")
 print("Jugador ",p.p)
 p.safe=0.
 var fases=[]
 var visto=false
 for i in 300:
  s.monsters(DT)
  s.timer+=DT
  var a=e.mordisco
  if not a.estado in fases:
   fases.append(a.estado)
   if a.estado==A.GOLPE:check(p.hp==100,"La baqueta aún está arriba")
   print(i," · ",a.estado," · ",e.p.distance_to(p.p)," m · ",p.hp)
  if i==0:
   await foto("redoble")
   check(a.estado==A.REDOBLE and g.story_view.agentes[e.id].actor.tambor.stream!=null,"Señal sonora")
  if a.corriendo and not visto and e.p.distance_to(p.p)<3.9:
   visto=true
   await foto("carrera")
  if a.estado==A.AVISO and absf(a.fraccion()-.84)<.018:await foto("aviso")
  if a.estado==A.GOLPE and absf(a.fraccion()-.65)<.03:await foto("golpe")
  if a.estado==A.RECUPERAR:break
 check(visto and A.GOLPE in fases and not A.AGARRE in fases and p.hp==84,"Carrera y golpe único con baqueta")
 # Durante el segundo golpe retrocede para escapar antes del impacto.
 p.hurt=0.
 var retroceso=false
 for i in 200:
  s.monsters(DT)
  if e.mordisco.estado==A.GOLPE:
   retroceso=true
   p.p=s.level.slide(p.p,e.p.direction_to(p.p)*2.1*DT)
  if retroceso and e.mordisco.estado==A.RECUPERAR:break
 check(retroceso and p.hp==84 and not e.mordisco.acierto,"Esquiva antes del impacto")
 var dir=p.p.direction_to(e.p)
 p.dir=Vector2(atan2(dir.x,-dir.z),0.)
 for i in 6:
  s.shoot(p,dir,dir.cross(Vector3.UP))
  for j in 15:s.Arms.step(p,DT,0,false,false)
  if i<5:check(e.life>0,"Resistencia")
 check(e.life<=0 and p.kills==1,"Seis tiros a la cabeza")
 await foto("caida")
 for i in 46:s.monsters(DT)
 await foto("suelo")
 check(s.enemies.is_empty() and g.story_view.agentes[e.id].actor.caido,"Baja permanente")
 g.queue_free()
 await process_frame
 print("Tamborilero · fallos ",errores)
 quit(int(errores>0))

extends SceneTree
# --script tools/prueba_reparto.gd -- --centro --solo --historia
const A=preload("res://noche/infectados/mordisco.gd")
const DT=1./60.
const Clan=preload("res://noche/cofradia.gd")
var g
var s
var p
var fallos=0

func _initialize():run.call_deferred()

func comprobar(ok,titulo):
 if not ok:
  push_error(titulo)
  fallos+=1

func foto(tag,punto):
 var d=punto-p.p-Vector3.UP*1.48
 g.yaw=atan2(d.x,-d.z)
 g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
 g.reflect()
 g._process(DT)
 if DisplayServer.get_name()=="headless":return
 for i in 3:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://revision/reparto-"+tag+".png")

func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.begin()
 g.muted=true
 s=g.sim
 p=s.players[1]
 var m=s.rescue
 var vista=g.story_view
 comprobar(not vista.civilians[m.VOCES].visible,"Inés antes del apagón")
 p.p=m.targets[m.FIESTA]
 m.advance(s,DT)
 p.p=m.pistola
 m.use(s)
 var punto=m.targets[m.VOCES]
 p.p=punto+Vector3(1.44,0,1.92)
 m.banner=0.
 await foto("ines",punto+Vector3.UP*1.03)
 comprobar(vista.civilians[m.VOCES].visible and m.prompt(s)!="","La romera puede hablar")
 m.use(s)
 comprobar(m.reading and m.voice.begins_with("INÉS"),"Conversación de la romera")
 await foto("dialogo",punto+Vector3.UP*1.31)
 m.use(s)
 m.banner=0.
 var disponibles=s.enemies.duplicate()
 comprobar(disponibles.filter(func(e):return e.k==Clan.BIRD).size()==3,"Tres nidos")
 # Aislar una patrulla por prueba en el mismo tramo transitable de Ollerías.
 for tipo in [Clan.RESCUE,9,Clan.BIRD]:
  vista.limpiar_agentes()
  s.bolts.clear()
  var e=disponibles.filter(func(a):return a.k==tipo).front()
  s.enemies=[e]
  var ave=tipo==Clan.BIRD
  var nombre="paloma" if ave else ("cofrade" if tipo==9 else "sanitario")
  g.screen_damage.clear()
  p.p=Vector3(54,0,-23)
  p.hp=100
  p.hurt=0.
  p.safe=0.
  e.p=p.p+Vector3(.8,0,.6)*(5. if ave else 3.8)
  if ave:e.p.y=1.75
  e.home=e.p
  e.delay=.53
  var carga=false
  var golpe=false
  var sin_balas=true
  var inicio=e.p
  for frame in 260:
   s.timer+=DT
   s.monsters(DT)
   vista.patrullas(g)
   sin_balas=sin_balas and s.bolts.is_empty()
   if not carga and ((not ave and e.mordisco.estado==A.AVISO and e.mordisco.fraccion()>.85) or (ave and e.delay<=0. and e.p.distance_to(p.p)<2.7)):
    carga=true
    comprobar(p.hp==100,"Sin daño al preparar "+nombre)
    await foto(nombre,e.p+Vector3.UP*(.20 if ave else 1.05))
   if p.hp<100:
    golpe=true
    if not ave:
     comprobar(e.mordisco.estado==(A.DESCARGA if tipo==Clan.RESCUE else A.ESTOCADA),"Contacto "+nombre)
     await foto(nombre+"-ataque",e.p+Vector3.UP*1.24)
     if tipo==9:
      var actor=vista.agentes[e.id].actor
      var punta=actor.huesos.global_transform*actor.huesos.get_bone_global_pose(actor.indices.ManoI)*Vector3(0,.83,0)
      print("Punta ",punta," · objetivo ",p.p)
      comprobar(punta.distance_to(p.p+Vector3.UP*1.16)<.53,"Alcance visual de la estocada")
    break
  print(nombre," · vida ",p.hp," · desplazamiento ",e.p.distance_to(inicio))
  comprobar(e.p.distance_to(inicio)>.12 and carga and golpe and sin_balas,"Acción "+nombre)
  comprobar(p.hp==(95 if ave else (88 if tipo==9 else 85)),"Daño "+nombre)
  comprobar(p.shocked==(tipo==Clan.RESCUE),"Descarga "+nombre)
  if not ave:
   for j in 35:s.monsters(DT)
   comprobar(p.hp==(88 if tipo==9 else 85),"Un solo golpe por ataque")
   # Con el rumbo ya fijado, salir de la línea del ataque.
   p.hp=100
   p.hurt=0.
   p.shocked=false
   e.p=p.p+Vector3(.8,0,.6)*1.6
   e.mordisco.rumbo=e.p.direction_to(p.p)
   e.mordisco.cambiar(A.AVISO)
   p.p+=Vector3(-.6,0,.8)*1.4
   for j in 78:s.monsters(DT)
   comprobar(p.hp==100 and s.bolts.is_empty(),"Paso lateral "+nombre)
   e.mordisco.cambiar(A.AVISO)
   e.flash=.12
   s.monsters(DT)
   comprobar(e.mordisco.estado==A.HERIDO,"Interrumpir "+nombre)
  e.life=0
  e.dead=.66
  for frame in 45:
   s.monsters(DT)
   vista.patrullas(g)
  comprobar(vista.agentes[e.id].actor.caido and s.enemies.is_empty(),"Baja "+nombre)
 g.start_over()
 comprobar(vista.agentes.is_empty(),"Reinicio")
 g.queue_free()
 await process_frame
 print("Reparto de Historia · fallos ",fallos)
 quit(int(fallos>0))

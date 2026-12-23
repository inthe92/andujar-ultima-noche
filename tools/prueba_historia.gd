extends SceneTree
# --script tools/prueba_historia.gd -- --centro --solo --historia
var g
var s
var p
var m
var failures=0
var cmd={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"gun":0,"fast":false,"reload":false}
var rendered=false
var reverse_order=false

func check(ok,label):
 if not ok:
  failures+=1
  push_error(label)

func _initialize():run.call_deferred()

func tick():
 s.step({1:cmd},1./60.)

func key(code):
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=code
 g._input(e)

func tap(point):
 var e=InputEventScreenTouch.new()
 e.pressed=true
 e.position=point
 g._input(e)

func snap(tag,aim=Vector3.INF):
 g.reflect()
 if aim!=Vector3.INF:
  var dir=aim-g.pos-Vector3.UP*1.48
  g.yaw=atan2(dir.x,-dir.z)
  g.pitch=atan2(dir.y,Vector2(dir.x,dir.z).length())
 g._process(.05)
 if not rendered:return
 for frame in 3:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://revision/historia-"+tag+".png")

# Defiende la ruta con la pistola real. El recorrido a pie sin defenderse
# ya no sobrevive al regreso de Caldereros con los agentes en carrera.
func defender():
 if p.mag+p.balas+p.ammo==0:return false # sin munición, evitar al enemigo
 var objetivo=null
 var alcance=13.
 for e in s.enemies:
  if e.life<=0 or (not e.has("mordisco") and e.k!=s.Clan.BIRD):continue
  var d=e.p.distance_to(p.p)
  if d<alcance and s.level.visible(p.p+Vector3.UP*1.48,e.p+Vector3.UP*(.20 if e.k==s.Clan.BIRD else 1.35)):
   objetivo=e
   alcance=d
 if not objetivo:return false
 var delta=objetivo.p-p.p
 var altura=.20 if objetivo.k==s.Clan.BIRD else objetivo.mordisco.altura()*.87
 cmd.dir=Vector2(atan2(delta.x,-delta.z),atan2(delta.y+altura-1.48,Vector2(delta.x,delta.z).length()))
 cmd.axes=Vector2.ZERO
 cmd.gun=0 if p.mag+p.balas>0 else (1 if p.ammo>0 else 3)
 cmd.fire=true
 tick()
 cmd.fire=false
 tick() # soltar entre pulsaciones: la pistola de Historia es semiautomática
 return true

func walk(point):
 var distance=p.p.distance_to(point)
 for t in range(int(distance*65.)+90):
  # Antes la pistola tenía reserva infinita. Recoger suministros al pasar.
  g.reflect()
  g.cajas.update(g,.016)
  if g.cajas.near>=0:
   key(KEY_E)
   if g.cajas.showing>=0:
    print("Suministro ",g.cajas.showing," +",g.cajas.amount)
    g.cajas.update(g,.35)
    key(KEY_E)
  var d=point-p.p
  if Vector2(d.x,d.z).length()<.24:return true
  if m.act>=3 and m.act<=5 and not p.elevated:
   var frames=0
   while defender():
    frames+=1
    if p.hp<=0 or frames>900:return false
  cmd.dir=Vector2(atan2(d.x,-d.z),0)
  cmd.axes=Vector2.UP
  tick()
  if p.hp<=0:return false
  if s.tick%6==0:
   g.yaw=cmd.dir.x
   g.reflect()
   g._process(.08)
 return false

func route(point):
 var nav=s.level.nodes
 var path=nav.get_point_path(nav.get_closest_point(p.p),nav.get_closest_point(point))
 check(path.size()>0,"Sin ruta hacia "+str(point))
 for v in path:
  if not walk(v):
   check(false,"Paso obstruido en %s hacia %s, vida %d"%[p.p,v,p.hp])
   return false
 cmd.axes=Vector2.ZERO
 print("Ruta ",m.step_id," → ",p.p," vida ",p.hp," · ",s.level.district(p.p))
 return true

func run():
 rendered=DisplayServer.get_name()!="headless"
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.touch="--tactil" in OS.get_cmdline_user_args()
 reverse_order="--otro-orden" in OS.get_cmdline_user_args()
 g.begin()
 s=g.sim
 p=s.players[1]
 m=s.rescue
 if not m:
  push_error("Falta --historia")
  quit(2)
  return
 var v=g.story_view
 check(not s.items.any(func(i):return i.kind==g.Arms.HEAD_PICKUP),"Historia sin recambios en la calle")
 var halo=g.cajas.boxes[0].get_child(0).texture
 check(halo is GradientTexture2D and halo.gradient.sample(0.).a>0. and halo.gradient.sample(1.).a==0.,"Brillo con el borde transparente")
 print("Objetivos ",m.targets," coches ",m.cars," restos ",v.traces.size()," farolas ",v.lamps.size())
 check(s.enemies.is_empty() and m.act==1 and not v.traces.is_empty() and not v.traces[0].visible,"Ciudad vacía")
 await snap("01")
 g.inventory.open(true)
 await snap("movil")
 g.inventory.close()
 check(v.vallas.all(func(pair):return not pair[1].visible),"Vallas civiles durante la fiesta")
 # Avanzar desde el fondo de Juego Pelotas sin girar ni usar navegación.
 var start=p.p
 check(start.is_equal_approx(g.get_node("InicioJuegoPelotas").global_position),"Inicio en Juego Pelotas")
 check(p.owned==0 and p.mag==0 and p.balas==0 and p.ammo==0,"Inicio desarmado")
 for margen in [-1.2,0.,1.65]:
  var borde=m.salida.affine_inverse()*Vector3(margen,0,-8.6)
  check(not s.level.blocked(borde) and m.salida_alcanzada(borde),"Ancho de salida "+str(margen))
 cmd.fire=true
 cmd.dir=Vector2(g.yaw,0)
 cmd.axes=Vector2.UP
 for i in 600:
  tick()
  if m.act!=1:break
 cmd.axes=Vector2.ZERO
 print("Juego Pelotas → Ollerías ",start," → ",p.p," · ",start.distance_to(p.p)," m")
 check(start.distance_to(p.p)>6. and start.distance_to(p.p)<16. and p.p.distance_to(m.targets[0])<2.5,"Salida directa al cruce")
 cmd.fire=false
 await snap("fiesta",Vector3(47,0,-30))
 check(m.act==2 and s.enemies.is_empty() and p.shots==0 and v.traces[0].visible,"Música antes del arma")
 for paso in [Vector3(45,0,-24.4),Vector3(54.1,0,-28)]:
  check(m.guiar(p.p,paso,p)==p.p and m.aviso_hasta>m.elapsed,"Desvío al cruce")
 if not route(Vector3(38,0,-40)):
  quit(2)
  return
 await snap("rastro",m.pistola)
 if p.p.distance_to(m.pistola)>1.8:walk(m.pistola+Vector3(.65,0,.75))
 check(m.prompt(s)=="Recoger pistola" and p.owned==0,"Pistola junto al agente")
 await snap("hallazgo",m.pistola)
 key(KEY_E)
 check(g.cajas.showing==4 and p.owned==1 and p.mag==7 and p.balas==0 and p.ammo==0,"Pistola con siete balas")
 await snap("pistola")
 g.cajas.update(g,.35)
 key(KEY_E)
 key(KEY_E)
 check(s.enemies.size()==1 and s.enemies[0].puesto==m.PUESTO_CADAVER and p.mag==7,"Recogida única; se reanima el cadáver del arma")
 await snap("02",m.targets[1]+Vector3.UP)
 if not route(Vector3(21,0,-53)):
  quit(2)
  return
 await snap("surco",m.targets[1]+Vector3.UP)
 if not route(m.targets[1]):
  quit(2)
  return
 check(s.enemies.all(func(e):return e.get("puesto",-1)==m.PUESTO_CADAVER),"Sin otros infectados de prólogo")
 check(g.ghosts.used&1,"Falta la aparición ambiental de Ollerías")
 check(m.fallo_ollerias>=0.,"Aviso de las farolas en Ollerías")
 check(m.prompt(s)!="","Primera conversación")
 print("Apariciones ",g.ghosts.used)
 tap(v.menu.action_rect(g.hud.size).get_center())
 check(m.act==3 and m.reading and not s.isolated,"Primer testimonio")
 var population=s.next_id
 var refuerzos=s.enemies.filter(func(e):return e.puesto in m.RELEVO and e.has("reparto"))
 check(refuerzos.size()>=11 and refuerzos.all(func(e):return e.k==m.RELEVO[e.puesto] and not s.level.blocked(e.home,.6)),"Sustitutos de patrulla")
 for kind in [4,5,9]:
  var group=s.enemies.filter(func(e):return e.puesto==e.k and s.Clan.Fauna.station(e.k)==kind)
  print("Puesto ",kind," · ",group.map(func(e):return e.home))
  check(group.size()==(5 if kind==4 else 3),"Puestos de guardia "+str(kind))
  for e in group:
   check(not s.level.blocked(e.home,.6) and s.level.stations[kind].any(func(a):return a.distance_to(e.home)<=11.),"Posición de guardia")
 await snap("ines")
 key(KEY_E)
 check(p.owned==1 and p.balas==0 and p.ammo==0,"El testimonio no regala equipamiento")
 var entrega=g.cajas.boxes.filter(func(b):return b.get_meta("entrega_ines",false))
 check(entrega.size()==3,"Tres recogidas físicas junto a Inés")
 for b in entrega:
  if not route(b.position):
   quit(2)
   return
  g.reflect()
  g.cajas.update(g,.016)
  if b.visible and g.cajas.near>=0:key(KEY_E)
  if g.cajas.showing>=0:
   g.cajas.age=.6
   key(KEY_ENTER)
 check(p.owned==3 and p.brush_left==0 and p.shaker_battery==0 and p.brush_spares==0,"Equipo de Historia limitado a dos armas tras recogerlo")
 check(g.cajas.showing<0 and not g.cajas.desenfoque.visible,"Recuperar foco")
 check(m.limit_move(m.GATE-m.NORMAL*.53,m.GATE-m.NORMAL*.43).distance_to(m.GATE)>.47,"Valla sin colisión")
 for k in [m.RELOJ,m.CUADRO,m.CORTE,m.TRUCO,m.AGENTE]:
  check(m.step_id==k,"Secuencia "+str(k))
  if k==m.CUADRO:
   check(not m.puzzle and m.ladder==m.BUSCAR,"Se necesita escalera")
   if not route(m.nearest(p)):
    quit(2)
    return
   await snap("escalera",m.ladder_at+Vector3.UP)
   key(KEY_E)
   check(m.ladder==m.LLEVAR and not m.puzzle,"Recoger escalera")
  if not route(m.targets[k]):
   quit(2)
   return
  var focus=m.GATE+Vector3.UP if k==m.CORTE else Vector3.INF
  if k==m.CUADRO:focus=v.box.global_position
  await snap("pista"+str(k),focus)
  key(KEY_E)
  if k==m.CUADRO:
   check(m.ladder==m.APOYADA and not m.puzzle,"Apoyar antes de subir")
   await snap("apoyo",m.fuse_at-Vector3.UP)
   tap(v.menu.action_rect(g.hud.size).get_center())
   check(m.puzzle and m.climb==0.,"Subir al cuadro")
   for i in 16:g._process(.08)
   key(KEY_4)
   check(m.live&8 and m.puzzle,"Corriente parcial")
   key(KEY_ESCAPE)
   check(not m.puzzle and m.ladder==m.APOYADA,"Bajar")
   key(KEY_E)
   for i in 16:g._process(.08)
   for n in [5,2]:tap(v.menu.breaker_rect(g.hud.size,n).get_center())
   await snap("cuadro")
   for n in [3,6]:tap(v.menu.breaker_rect(g.hud.size,n).get_center())
   check(m.powered and not m.puzzle and m.reading,"Resolver cuadro")
   key(KEY_E)
  elif k==m.CORTE:
   check(m.puzzle,"Cierre")
   for i in 3:key(KEY_1)
   check(m.error and m.closed(),"Código incorrecto")
   await snap("teclado")
   for n in [3,1,7]:tap(v.menu.key_rect(g.hud.size,n).get_center())
   check(not m.puzzle and not m.closed(),"Código válido táctil")
  elif m.reading:
   await snap("testimonio"+str(k))
   key(KEY_E)
 check(m.act==4 and m.destinations(p).size()==2,"Dos coches")
 if reverse_order:check(s.enemies.all(func(e):return e.id!=0) and m.kills==p.kills and m.kills>0,"Sin reaparición de bajas")
 check(v.vallas.all(func(pair):return pair[1].visible),"Vallas policiales restauradas")
 print("Luces ",v.lamps.size()," · restos ",v.traces.size()," · civiles ",v.civilians.size())
 for i in ([0,1] if reverse_order else [1,0]):
  if not route(m.cars[i]):
   quit(2)
   return
  tap(v.menu.action_rect(g.hud.size).get_center())
  check(m.abiertos.has(m.patrullas[i]) and not m.found&(1<<i),"Abrir con llave")
  key(KEY_E)
  check(m.found&(1<<i) and g.cajas.showing==3,"Recogida")
  g.cajas.update(g,.4)
  key(KEY_E)
  if i==int(not reverse_order):check(m.act==4 and m.found==(1<<i),"Sin duplicar bengalas")
 check(m.act==5 and not m.Roof.gate.visible,"Acceso al andamio")
 check(m.found==3 and s.next_id==population and m.wave==0,"Sin refuerzos")
 if not route(m.Roof.BASE+m.Roof.FRAME.basis*Vector3(1,0,0)):
  quit(2)
  return
 var roof=m.Roof
 walk(roof.BASE+roof.FRAME.basis*Vector3(1,0,0))
 await snap("05",roof.BASE+Vector3.UP*2.)
 cmd.axes=Vector2.UP
 cmd.dir=Vector2(-PI*.5+.165,0.)
 for i in 310:tick()
 check(p.elevated and not p.on_ladder,"Escalera "+str(p.p))
 check(walk(roof.TOP) and walk(roof.PAD),"Acceso a la H")
 var at=roof.FRAME.basis
 var cover=m.barriers[0]
 check(m.limit_move(cover+at.z*.6,cover+at.z*.54).distance_to(cover)>.54,"Parapeto físico")
 check(m.act==6 and m.peak==0 and s.enemies.is_empty(),"Sin oleadas")
 await snap("h",m.PIT+Vector3.UP*14.)
 key(KEY_E)
 check(m.entrance>0. and m.launched==3,"Señal")
 m.impact=true
 m.venom=cover+at.z
 check(m.covered({"p":cover-at.z}) and not m.covered({"p":cover+at.z*.8}),"Protección de la cubierta")
 m.impact=false
 cmd.axes=Vector2.ZERO
 for i in 175:tick()
 await snap("presentacion")
 for i in 1300:
  tick()
  if p.hp<=0:break
 check(p.hp==0,"El veneno debe ser peligroso")
 g.reflect()
 key(KEY_ENTER)
 p=s.players[1]
 check(p.hp>0 and g.state=="play" and m.retries==1 and m.entrance>0.,"Reintento")
 var saved=false
 var dest=roof.PAD
 for i in 5400:
  if m.warning>0. and dest.distance_to(m.venom)<2.7:
   var local=roof.FRAME.inverse()*p.p
   var base=roof.FRAME.inverse()*roof.PAD
   dest=roof.PAD+roof.FRAME.basis*Vector3(4. if local.x<base.x else -4.,0,0)
  var delta=dest-p.p
  cmd.dir.x=atan2(delta.x,-delta.z)
  cmd.axes=Vector2.UP if delta.length()>.23 else Vector2.ZERO
  tick()
  if m.warning>.8 and not saved:
   await snap("veneno",m.Pose.head(m,1.).origin)
   saved=true
  if m.step_id==m.SALIR or p.hp==0:break
 check(m.step_id==m.SALIR and p.hp>0 and s.next_id==population,"Supervivencia sin matar al jefe")
 await snap("evacuacion",roof.PAD+Vector3(-2,3.8,2))
 walk(roof.PAD)
 key(KEY_E)
 check(s.finished and g.state=="won","Embarque")
 g.clock+=4.
 await snap("fin")
 key(KEY_ENTER)
 check(g.sim.rescue.act==1 and g.sim.enemies.is_empty() and g.state=="play","Reinicio")
 print("HISTORIA · fallos ",failures," · bajas ",m.kills," · tiempo ",m.elapsed)
 quit(1 if failures>0 else 0)

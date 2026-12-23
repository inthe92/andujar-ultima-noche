extends SceneTree
# Ejercita la escena que se usa en Visita e Historia, incluida la llamada
# real por arena._process y la fuente AudioStreamPlayer3D. Sin dispositivo
# de salida en headless no valida la percepción acústica humana.
var fallos=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  fallos+=1
  push_error(msg)
func mover(g,p,dt=.016):
 g.pos=p
 g._process(dt)
func cruzar(g,m):
 var p=m.global_position
 var r=m.radio
 for i in 12:
  mover(g,p+Vector3.BACK*(r+1.-i*.24))
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 g.begin()
 g.muted=false
 var muted_antes=AudioServer.is_bus_mute(0)
 AudioServer.set_bus_mute(0,false)
 var t=g.terror_psicologico
 check(t!=null,"Sistema local conectado al Centro")
 if t==null:quit(1);return
 check(t.puntos.size()==9,"Nueve puntos editables")
 for m in t.puntos:
  check(not g.district.blocked(m.global_position,.5),"Punto en calle libre "+str(m.name))
 var m=t.puntos[0]
 var n=t.puntos[1]
 g.yaw=0.
 var antes=g.sim.enemies.size()
 var vida=g.sim.players[1].hp
 if g.story_view:
  check(not t.permitido(g),"Prólogo de celebración sin sobresaltos")
  g.sim.rescue.step_id=preload("res://noche/historia.gd").VOCES
  # Evitar los enemigos de la prueba sin generar ni retirar ninguno.
  g.firing=false;g.flash=0.;g.hurt=0.
 check(g.tour or g.story_view!=null,"Visita/Historia reales")
 check(t.permitido(g),"Activo durante paseo libre")
 t.cooldown=0.
 t.azar.seed=1234
 cruzar(g,m)
 check(t.disparos==1 and t.ultimo_punto==m,"Un cruce, un eco")
 check(t.fuente is AudioStreamPlayer3D and t.fuente.stream!=null and t.fuente.bus==&"Master","Audio espacial real con volumen general")
 var at=t.fuente.global_position
 var atras=Vector3(-sin(g.yaw),0.,cos(g.yaw))
 check((at-g.pos).dot(atras)>1.,"Fuente detrás al activarse")
 var clip=t.ultimo_clip
 check(t.cooldown>=26. and t.cooldown<=38.,"Cooldown global")
 g.yaw=PI
 mover(g,g.pos)
 check(t.fuente.global_position==at,"Al girarse el sonido no se mueve")
 for i in 20:mover(g,g.pos)
 check(t.disparos==1,"No repite al estar quieto")
 t.fuente.stop()
 cruzar(g,n)
 check(t.disparos==1,"No encadena dos puntos durante cooldown")
 t.cooldown=0.
 cruzar(g,m)
 check(t.disparos==1,"Punto usado no vuelve a disparar")
 cruzar(g,n)
 check(t.disparos==2 and t.ultimo_clip!=clip,"Segundo punto pasado el cooldown, clip distinto")
 g.state="pause"
 mover(g,g.pos)
 check(not t.fuente.playing and not t.permitido(g),"Pausa silencia inmediatamente")
 g.state="play"
 g.map=true
 check(not t.permitido(g),"Inventario/mapa silencioso")
 g.map=false
 g.muted=true
 check(not t.permitido(g),"Muted silencioso")
 g.muted=false
 g.net=true
 check(not t.permitido(g),"Cooperativo/PvP excluidos")
 g.net=false
 g.san_miguel_overlay=CanvasLayer.new()
 check(not t.permitido(g),"Interior iglesia excluido")
 g.san_miguel_overlay.free();g.san_miguel_overlay=null
 AudioServer.set_bus_mute(0,true)
 check(not t.permitido(g),"Mute general respetado")
 AudioServer.set_bus_mute(0,false)
 g.screenshots=true
 check(not t.permitido(g),"Captura silenciosa")
 g.screenshots=false
 check(g.sim.enemies.size()==antes and g.sim.players[1].hp==vida,"No crea enemigos ni cambia vida")
 t.reiniciar()
 check(t.utilizados.is_empty() and not t.fuente.playing and t.cooldown==8.,"Reinicio limpia sesión")
 AudioServer.set_bus_mute(0,muted_antes)
 print("TERROR PSICOLÓGICO · ", "Visita" if g.tour else "Historia"," · ",t.puntos.size()," puntos · ",fallos," fallos")
 quit(int(fallos>0))

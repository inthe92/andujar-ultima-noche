extends SceneTree
# Ejercita el Centro de Historia real y preserva el comportamiento arcade.
const A=preload("res://noche/armas.gd")
const Z=preload("res://noche/infectados/mordisco.gd")
const UP=Vector3.UP
const DT=1./60.
var fallos=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  fallos+=1
  push_error(msg)
func key(g,k):
 var ev=InputEventKey.new()
 ev.keycode=k;ev.pressed=true
 g._input(ev)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 if not g.story_view:
  check(false,"Ejecutar -- --centro --solo --historia");quit(1);return
 g.begin()
 g.muted=true
 var s=g.sim
 var p=s.players[1]
 var m=s.rescue
 p.owned=1;p.mag=7;p.balas=0
 var semiauto=p.duplicate(true)
 for i in 90:
  if A.step(semiauto,DT,A.SIDEARM,true,false):A.consume(semiauto)
 check(semiauto.shots==1,"Mantener gatillo sólo dispara una bala en Historia")
 A.step(semiauto,DT,A.SIDEARM,false,false)
 if A.step(semiauto,DT,A.SIDEARM,true,false):A.consume(semiauto)
 check(semiauto.shots==2,"Soltar y pulsar permite otro disparo")
 var arcade=p.duplicate(true)
 arcade.erase("balas")
 for i in 60:
  if A.step(arcade,DT,A.SIDEARM,true,false):A.consume(arcade)
 check(arcade.shots>1,"Arcade conserva disparo por pulsación sostenida")
 var cmd={"fast":true,"axes":Vector2.UP}
 for i in 300:s.sprint_historia(cmd,true,DT)
 check(s.sprint_agotado and not s.sprint_historia(cmd,true,DT),"Sprint limitado")
 cmd.fast=false
 for i in 185:s.sprint_historia(cmd,true,DT)
 cmd.fast=true
 check(s.sprint_historia(cmd,true,DT),"Sprint se recupera descansando")
 cmd.axes=Vector2.DOWN
 check(not s.sprint_historia(cmd,true,DT),"Sin sprint marcha atrás")
 # El testimonio no añade reservas: las recogidas están en el suelo.
 p.p=m.targets[m.VOCES]
 m.change(m.VOCES)
 m.use(s)
 check(m.step_id==m.RELOJ and p.owned==1 and p.balas==0 and p.ammo==0,"Inés no entrega objetos automáticamente")
 m.use(s)
 var entrega=g.cajas.boxes.filter(func(b):return b.get_meta("entrega_ines",false))
 check(entrega.size()==3,"Tres objetos con posición física")
 for b in entrega:
  p.p=b.position
  g.reflect()
  g.cajas.update(g,DT)
  check(g.cajas.near>=0 and g.cajas.boxes[g.cajas.near]==b,"Recogida disponible "+str(b.name))
  key(g,KEY_E)
  check(g.cajas.showing==b.get_meta("kind"),"Interacción real "+str(b.name))
  g.cajas.age=.6
  key(g,KEY_ENTER)
 check(p.owned==3 and p.balas==15 and p.ammo==10 and p.tube==4,"Reservas medidas tras recoger el equipo")
 check(entrega.all(func(b):return not b.visible),"Objetos desaparecen tras recoger")
 # Encuentro aislado en la misma calle, sin modificar la campaña.
 s.enemies.clear()
 p.p=m.targets[m.VOCES]
 var front=Vector3.FORWARD
 for i in 16:
  var dir=Vector3.FORWARD.rotated(UP,TAU*i/16.)
  if not s.level.blocked(p.p+dir*4.,.35) and s.level.visible(p.p+UP,p.p+dir*4.+UP):
   front=dir;break
 var right=front.cross(UP)
 m.infectado(s,p.p+front*4.,0)
 var e=s.enemies.back()
 m.infectado(s,p.p-front*2.,1)
 var otro=s.enemies.back()
 m.infectado(s,m.targets[m.RELOJ],1)
 var lejos=s.enemies.back()
 p.gun=A.SIDEARM;p.mag=7;p.cool=0.;p.stage_r=A.IDLE
 p.dir=Vector2(atan2(front.x,-front.z),atan2(1.05-1.48,4.))
 s.shoot(p,front,right)
 check(e.life<Z.VIDA and e.life>0 and Z.VIDA<120.,"Daño corporal perceptible, sin esponja")
 check(e.has("impacto") and absf(e.impacto.y-e.p.y-1.05)<.2,"Impacto localizado a altura del disparo")
 check(otro.awake and otro.memory>0. and not lejos.awake,"Disparo avisa a los próximos, no a toda la ciudad")
 check(s.retroceso_historia>.01 and s.retroceso_historia<.18,"Retroceso de apuntado")
 g.reflect();g.update_view()
 check(absf(g.camera.rotation.x-g.pitch)>.01,"La cámara refleja el retroceso real")
 check(e.mordisco.estado==Z.HERIDO,"Reacción al impacto")
 e.mordisco.tiempo=.09
 var breve=e.mordisco.duracion_herido
 e.mordisco.reaccionar(40.,true,true,e)
 check(is_equal_approx(e.mordisco.tiempo,.09),"Golpes continuos no reinician el aturdimiento")
 e.mordisco.invulnerable_reaccion=0.
 e.mordisco.cambiar(Z.LIBRE)
 e.mordisco.reaccionar(46.,true,false,e)
 check(e.mordisco.duracion_herido>breve,"Reacción contundente frente a leve")
 g.carnage.impact(g,e,e.p)
 check(g.carnage.pieces.size()>0 and g.carnage.impactos_previos.get(e.id,0)==e.golpes,"Efecto visible generado desde el punto")
 var antes=g.carnage.pieces.size()
 g.carnage.impact(g,e,e.p)
 check(g.carnage.pieces.size()==antes,"Un efecto por impacto, sin repetirlo al redibujar")
 print("COMBATE HISTORIA · ",fallos," fallos · recogidas ",entrega.size())
 quit(int(fallos>0))

extends SceneTree
# Lo que se ve avanza igual de suave a cualquier frecuencia y nadie se queda sin andar.
const Suave=preload("res://noche/arcade/suavizado.gd")
const Demonios=preload("res://noche/arcade/demonios.gd")
const Behavior=preload("res://noche/conducta.gd")
var errores:=0
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func enemigo(alias:String)->Dictionary:
 var row=Demonios.ESPECIES[alias]
 return {"id":3,"brutal":alias,"brutal_altura":row.alto,"brutal_flota":row.get("flota",0.),"brutal_maza":row.get("maza",false),"brutal_bolt":row.bolt,"brutal_windup":.78,"brutal_release":.23,"brutal_rumbo":Vector3.BACK,"life":100.,"flash":0.,"charge":0.,"release":0.,"stride":0.,"phase":0.,"p":Vector3(0,0,-9)}
# Desigualdad del avance entre imágenes: 0 es perfectamente regular.
func tirones(hz:float,suave:bool)->float:
 var e={"p":Vector3.ZERO,"previa":Vector3.ZERO};var paso=3./60.;var ticks=0;var antes=0.;var peor=0.
 for i in range(1,int(hz)):
  var t=float(i)*60./hz
  while ticks<int(t+1e-6):e.previa=e.p;e.p.z+=paso;ticks+=1
  Suave.tramo=t-floorf(t+1e-6) if suave else 1.
  var z=Suave.punto(e).z
  if i>4:peor=maxf(peor,absf((z-antes)/(3./hz)-1.))
  antes=z
 Suave.tramo=1.
 return peor
func _initialize():run.call_deferred()
func run():
 for hz in [90.,120.,144.]:
  var bruto=tirones(hz,false);var suave=tirones(hz,true)
  check(suave<.02 and bruto>.4,"%d Hz: desigualdad del avance del %.0f %% al %.0f %%"%[hz,bruto*100.,suave*100.])
 Suave.tramo=.5
 check(Suave.punto({"p":Vector3(9,0,0),"previa":Vector3.ZERO}).x==9.,"Una reaparición no cruza la calle volando")
 check(Suave.punto({"p":Vector3(9,0,0)}).x==9.,"Lo recién creado se dibuja en su sitio")
 Suave.tramo=1.
 var dem=Demonios.new();dem.cargar();var sp=Sprite3D.new();var quietos=[]
 for alias in Demonios.ESPECIES:
  if dem.manifest[alias].states.walk.size()>1:continue
  var e=enemigo(alias);var vistos={}
  for i in 90:
   Behavior.walk_cycle(e,.04);dem.dibujar(sp,e,Vector3(0,1.5,0),i/60.)
   vistos[roundi(sp.get_meta(&"paso",Vector4.ZERO).x*4.)]=true
  if vistos.size()<20 or not is_equal_approx(e.gesto_paso,1.):quietos.append(alias)
 check(quietos.is_empty(),"Todo demonio con un solo dibujo mueve el cuerpo al andar "+str(quietos))
 var r=enemigo("romero");dem.dibujar(sp,r,Vector3(0,1.5,0),0.)
 check(sp.get_meta(&"paso")==Vector4.ZERO,"Un sprite reutilizado no hereda el paso del anterior")
 var cambios=0;var ultimo=0
 for i in 200:
  r.brutal_rumbo=Vector3.BACK.rotated(Vector3.UP,PI/8.+.04*(1. if i%2 else -1.))
  var ang:int=dem.ficha(r,Vector3(0,0,20),0.).angulo
  if i>0 and ang!=ultimo:cambios+=1
  ultimo=ang
 check(cambios==0,"En la frontera entre dos vistas no parpadea (%d cambios)"%cambios)
 var vueltas={}
 for i in 64:r.brutal_rumbo=Vector3.BACK.rotated(Vector3.UP,i*TAU/64.);vueltas[dem.ficha(r,Vector3(0,0,20),0.).angulo]=true
 check(vueltas.size()==8,"Al girar pasa por las ocho vistas")
 sp.free()
 # En partida: sin nadie a la vista se mira hacia donde se anda.
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.muted=true;g.set_process(false);g.set_physics_process(false);g.set_process_input(false)
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 check(Engine.physics_jitter_fix==0.,"El motor no corrige por su cuenta lo ya interpolado")
 var sim=g.sim;var p=sim.players[1];var ciegos=0;var mal=0
 # La plaza de salida es abierta y todos te ven: aquí hacen falta esquinas.
 p.p=sim.level.nodes.get_point_position(sim.level.nodes.get_closest_point(Vector3(8,0,-72)))
 for i in 900:
  p.hp=100
  sim.step({1:{"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false,"tick":sim.tick}},1./60.)
  g.pos_previa=g.pos;for l in [sim.enemies,sim.bolts]:Suave.recordar(l)
  if i%30==0:g.reflect();g.update_view()
  for e in sim.enemies:
   if e.life>0 and e.has("brutal") and not e.brutal_rumbo.is_finite():mal+=1
   if e.life>0 and e.has("brutal") and e.stride>.001 and not sim.level.visible(e.p+Vector3.UP*1.12,p.p+Vector3.UP*1.08):ciegos+=1
 check(mal==0 and ciegos>0,"Quince segundos de oleada: rumbos válidos, %d pasos sin verte"%ciegos)
 g.free()
 print("ARCADE FLUIDEZ · ",errores," fallos");quit(errores)

extends RefCounted
# Lanzallamas: premio temporal, no un arma del arsenal. Mientras dura sustituye el
# disparo de lo que lleves, sin gastar munición; al acabar sigues con tu arma.
# Quema en abanico a todo lo que tengas delante y el fuego salta entre vecinos.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const UP=Vector3.UP
const PREMIO=5 # clase dentro de los premios del suelo
const DURACION=14.
const ALCANCE=12.
const ANCHO=.80 # coseno del medio abanico: unos 37 grados a cada lado
const TIC=.1
const DANO=24. # por tic: 240 por segundo a cada uno
const JEFE=.45
const QUEMA=3.
const DANO_QUEMA=11. # cada cuarto de segundo, después del chorro
const CONTAGIO=3.2
const PRIMERO=45 # bajas hasta el primero
const CADA=150
const MAX_BOLAS=26
const MAX_ARDIENDO=24
const FUEGO="res://noche/arcade/FuegoPixels.png"
var bolas:Array=[]
var chorro:=false
var tic_quema:=0.
var emision:=0.
var boca:=.34 # bajo la mirada; en vertical el arma queda más abajo
var reloj:=0.
var rng=RandomNumberGenerator.new()
# Qué dibujo de la lámina toca. Sacarlo, reposo con la llama piloto, chorro y apagado.
static func pose(p,estados:Dictionary,ahora:float)->String:
 var saca:Array=estados.select;var fuego:Array=estados.fire;var reposo:Array=estados.idle
 var desde:float=DURACION-float(p.get("arcade_llamas",0.));var abierto:float=p.get("arcade_chorro",0.)
 if abierto>0.:return str(fuego[0] if abierto<.07 else fuego[1+posmod(floori(abierto*13.),2)])
 if float(p.get("arcade_apaga",0.))>0.:return str(fuego[3])
 if desde<.24:return str(saca[0 if desde<.12 else 1])
 return str(reposo[posmod(floori(ahora*6.),2)])
var vista:Node3D
var nubes:MultiMeshInstance3D
var ardiendo:MultiMeshInstance3D
var enemigos:Array=[]
static func activo(p)->bool:return float(p.get("arcade_llamas",0.))>0.
func limpiar():bolas.clear();enemigos=[];chorro=false
func dar(p):
 p.arcade_llamas=DURACION;p.arcade_chorro=0.;p.arcade_apaga=0.
 # Los puños de Berserk y el chorro no caben en las mismas manos.
 if p.get("arcade_berserk",0.)>0.:
  p.arcade_berserk=0.;preload("res://noche/armas.gd").terminar_berserk(p)
func toca(bajas:int)->bool:return bajas>=PRIMERO and (bajas-PRIMERO)%CADA==0
func actualizar(sim,d,p,dt:float):
 reloj+=dt
 for b in bolas.duplicate():
  b.t+=dt;var q:Vector3=b.p+b.v*dt
  if b.t>=b.vida or not sim.level.visible(b.p,q):bolas.erase(b)
  else:b.p=q;b.v*=1.-dt*1.1
 var antes:float=p.get("arcade_llamas",0.)
 if antes>0.:
  p.arcade_llamas=maxf(0.,antes-dt)
  if p.arcade_llamas<=0.:d.anuncio="SE ACABÓ EL LANZALLAMAS";d.aviso=1.4;chorro=false
 else:chorro=false
 # El de un compañero también gasta y también suena.
 if sim.players.size()>1:
  for q in sim.players.values():
   if not is_same(q,p):q.arcade_llamas=maxf(0.,float(q.get("arcade_llamas",0.))-dt)
  chorro=sim.players.values().any(func(q):return q.hp>0 and float(q.get("arcade_chorro",0.))>0. and float(q.get("arcade_llamas",0.))>0.)
 quemar(sim,d,p,dt)
# Sustituye al disparo del arma mientras quede combustible.
func disparar(sim,d,p,dt:float,pulsado:bool):
 chorro=pulsado and activo(p) and p.hp>0
 # Relojes de la lámina: cuánto lleva abierto el chorro y su última bocanada.
 if chorro:p.arcade_chorro=float(p.get("arcade_chorro",0.))+dt;p.arcade_apaga=.22
 else:p.arcade_chorro=0.;p.arcade_apaga=maxf(0.,float(p.get("arcade_apaga",0.))-dt)
 if not chorro:p.arcade_tic=0.;return
 var eye:Vector3=p.p+UP*p.get("arcade_eye",1.48)
 var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var recto=(front+UP*tan(p.dir.y)).normalized();var right=Vector3(-front.z,0,front.x)
 emision-=dt
 var salida:Vector3=eye+recto*.95+right*.05-UP*boca;var rumbo=(eye+recto*7.-salida).normalized()
 while emision<=0. and bolas.size()<MAX_BOLAS:
  emision+=.035
  var hacia=rumbo.rotated(UP,rng.randf_range(-.2,.2))+UP*rng.randf_range(-.05,.10)
  bolas.append({"p":salida,"v":hacia*rng.randf_range(15.,20.),"t":0.,"vida":rng.randf_range(.5,.72),"giro":rng.randf()*TAU,"c":5 if rng.randf()<.75 else 4})
 emision=maxf(emision,0.)
 p.arcade_tic=float(p.get("arcade_tic",0.))-dt
 if p.arcade_tic>0.:return
 p.arcade_tic+=TIC
 var fuerza:float=DANO*float(p.get("arcade_dano",1.))
 for e in sim.enemies.duplicate():
  if e.life<=0. or e.get("arcade_held",false) or not alcanza(sim,eye,recto,e.p+UP*.9):continue
  if not e.get("enterrado",false):e.llamas=QUEMA
  d.resaca.dano(sim,d,p,e,fuerza*(JEFE if e.get("jefe_arcade",false) else 1.))
 for b in d.acciones.barriles:
  if b.vivo and alcanza(sim,eye,recto,b.p+UP*.5):d.acciones.detonar_barriles(sim,d,p,b.p,.6)
 for c in d.cofres.lista:
  if c.t<=0. and alcanza(sim,eye,recto,c.p+UP*.5):d.cofres.romper(d,p,c)
 if d.naranjos:d.naranjos.encender_area(p.p+front*5.,4.,DANO)
func alcanza(sim,eye:Vector3,recto:Vector3,at:Vector3)->bool:
 var v=at-eye;var dist=v.length()
 if dist>ALCANCE:return false
 # A bocajarro no hace falta afinar.
 if dist>1.8 and recto.dot(v/dist)<ANCHO:return false
 return sim.level.visible(eye,at)
func quemar(sim,d,p,dt:float):
 tic_quema+=dt;enemigos=[]
 var pasa=tic_quema>=.25
 if pasa:tic_quema=0.
 for e in sim.enemies.duplicate():
  if float(e.get("llamas",0.))<=0.:continue
  if e.life>0.:
   enemigos.append(e)
   if pasa:
    e.llamas-=.25
    d.resaca.dano(sim,d,p,e,DANO_QUEMA*float(p.get("arcade_dano",1.))*(JEFE if e.get("jefe_arcade",false) else 1.))
  if e.life<=0.:
   # Quien cae ardiendo prende a los que tenga cerca, una vez.
   e.llamas=0.
   for o in sim.enemies:
    if o.life>0. and o.p.distance_squared_to(e.p)<CONTAGIO*CONTAGIO:o.llamas=maxf(float(o.get("llamas",0.)),QUEMA)
func montar(parent:Node3D):
 if parent.has_node("LanzallamasArcade"):parent.get_node("LanzallamasArcade").free()
 vista=Node3D.new();vista.name="LanzallamasArcade";parent.add_child(vista)
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/efectos_graficos.gdshader")
 mat.set_shader_parameter("atlas",load("res://noche/arcade/recursos_propios/efectos_originales.png"));quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=quad
 mm.instance_count=MAX_BOLAS;mm.visible_instance_count=0
 nubes=MultiMeshInstance3D.new();nubes.multimesh=mm;nubes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;vista.add_child(nubes)
 ardiendo=Arte.lote(vista,FUEGO,4,3,MAX_ARDIENDO)
func render():
 if not is_instance_valid(vista):return
 var cam=vista.get_viewport().get_camera_3d();var i=0
 var ventana:Vector2=vista.get_viewport().get_visible_rect().size;boca=.66 if ventana.y>ventana.x else .34
 for b in bolas:
  if i>=MAX_BOLAS or not is_instance_valid(cam):break
  var f=clampf(b.t/b.vida,0.,1.);var tam=lerpf(.35,3.1,f)
  nubes.multimesh.set_instance_transform(i,Transform3D((cam.global_basis*Basis(Vector3.BACK,b.giro)).scaled_local(Vector3(tam,tam,1.)),b.p))
  nubes.multimesh.set_instance_custom_data(i,Color(float(b.c)/255.,.92*(1.-smoothstep(.62,1.,f)),0.,1.));i+=1
 nubes.multimesh.visible_instance_count=i
 i=0
 if not ardiendo:return
 for e in enemigos:
  if i>=MAX_ARDIENDO:break
  if e.life<=0.:continue
  var alto:float=clampf(float(e.get("brutal_altura",1.75))*1.05,1.2,3.4)
  var hacia=((cam.global_position-e.p)*Vector3(1,0,1)).normalized() if is_instance_valid(cam) else Vector3.BACK
  Arte.poner(ardiendo,i,posmod(floori(reloj*14.)+int(e.id)*5,12),e.p+hacia*.35+UP*alto*.5,Vector2(alto*.5,alto),cam);i+=1
 ardiendo.multimesh.visible_instance_count=i

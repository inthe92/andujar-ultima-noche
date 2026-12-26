extends RefCounted
# La Bomba Infernal: un objeto raro, de un solo uso, que se guarda y se detona
# cuando se quiere. Sales disparado al cielo, eliges dónde caer y la onda se lleva
# por delante la ciudad entera, jefes incluidos. El mundo no se detiene en ningún
# momento: la horda sigue abajo mientras vuelas.
# La mejora «Bomba Infernal» de La Taberna decide cuántas salen y lo que arrasan:
# sin ella, una por noche; nivel 1, una cada seis oleadas; nivel 2, dos hongos y
# tres oleadas de golpe; nivel 3, ocho hongos y diez oleadas. San Miguel no se salta.
const Lava=preload("res://noche/arcade/mar_lava.gd")
const Atomica=preload("res://noche/arcade/bomba_atomica.gd")
const UP=Vector3.UP
const DIBUJO=preload("res://noche/arcade/recursos_propios/bomba_infernal.png")
const PRIMERA=7 # oleada en la que aparece la primera, siempre en un tejado
const CADA=6 # oleadas hasta la siguiente, contando desde que la coges
const NUNCA=1000 # sin la mejora no hay segunda
const OLEADAS=[1,1,3,10] # las que se lleva cada nivel
const ALTURAS=[74.,74.,96.,138.]
# Vista desde el aire: cuánto dura, hasta dónde se aleja, cuánto sube y a qué altura mira.
const AEREAS=[[2.1,58.,43.,20.],[2.1,58.,43.,20.],[3.9,84.,44.,30.],[6.4,190.,58.,92.]]
# Hongos que acompañan al tuyo: segundo en que brotan, derecha, fondo, tamaño.
const HONGOS=[[],[],[[.85,56.,30.,1.7]],[
 [.50,-60.,14.,.72],[.74,64.,22.,.78],[.98,-100.,58.,.95],[1.22,98.,66.,.95],[1.46,-44.,96.,1.05],[1.70,50.,104.,1.05],[2.70,0.,-12.,4.3]]]
const RADIO=1.7
const T_PLANTAR=.42
const T_SUBIR=1.05
const T_CIMA=1.15
const T_CAER=1.15
const T_VOLTEO=.55 # arriba del todo la bomba da la vuelta y apunta abajo
const T_ONDA=1.6
const T_VUELTA=.32 # y de ahí a tus ojos
const ALTURA_NAVE=9.5 # dentro de San Miguel, por debajo de las bóvedas
const ALCANCE=250. # el mapa entero
const POR_TIC=5 # bajas por paso, para que un móvil no dé un tirón
const VISTA=156.
const VISTA_ALTA=430.
const MAX_FUEGOS=48
var objeto:Dictionary={} # {"p"} mientras espera en su tejado
var proxima:=PRIMERA
var fase:=""
var t:=0.
var reloj:=0.
var origen:=Vector3.ZERO
var meta:=Vector3.ZERO
var mira:=Vector3.ZERO
var rumbo:=0. # hacia dónde mirabas al despegar
var inclinacion:=0.
var toma:=0. # rumbo de la vista aérea
var altura:=74.
var nivel:=1
var pedidas:=0 # oleadas que faltan por arrasar al acabar la onda
var saltadas:Array=[] # las arrasadas, para ir cantándolas
var caidos:=0
var vetados:Array[AABB]=[] # andamios: se puede andar, pero al caer tapan la vista
var radio_onda:=0.
var barridos:=0
var temblor:=0.
var crater:Dictionary={}
var setas:Array=[] # hongos en pie: sitio, edad (negativa, aún no ha brotado) y tamaño
var sonidos:Array=[]
var fuegos:Array=[]
var previo:=Vector2.ZERO
var suelto:=false # la vista larga la corta una pulsación nueva
var apretado:=false
var girar:=false # la vista tiene que volver al frente al aterrizar
var lejos:=false
var pasos:=0
var aerea:=0. # cuánto dura la toma aérea; en San Miguel no la hay

static func mejora(d)->int:return clampi(d.bendiciones.meta("bomba"),0,3)
static func lleva(p)->bool:return int(p.get("arcade_bomba",0))>0
func volando()->bool:return fase in ["plantar","subir","cima","caer"]
# Mientras manda la cámara no hay arma, ni HUD de combate, ni mandos.
func manda()->bool:return volando() or (fase=="onda" and t<aerea)
func limpiar():
 setas.clear();saltadas.clear();pedidas=0;fase="";t=0.;objeto={};fuegos.clear();crater={};temblor=0.;radio_onda=0.;sonidos.clear()

# --- Conseguirla -------------------------------------------------------------
func empieza_ola(sim,d,p):
 if d.iglesia or not objeto.is_empty() or sim.players.values().any(lleva) or d.ronda<proxima:return
 var sitios:Array=d.tejados.rincones(12,true).filter(func(q):return q.distance_to(p.p)>22. and d.cofres.lista.all(func(c):return c.p.distance_to(q)>2.5))
 if sitios.is_empty():return
 # Ni al lado ni en la otra punta.
 sitios.sort_custom(func(a,b):return absf(a.distance_to(p.p)-45.)<absf(b.distance_to(p.p)-45.))
 objeto={"p":sitios[d.rng.randi()%mini(4,sitios.size())]}
 d.anuncio="¡BOMBA INFERNAL EN %s!  SIGUE LA LUZ"%("LOS TEJADOS" if d.campo==null else d.campo.SITIO);d.aviso=4.
func recoger(d,p):
 objeto={};p.arcade_bomba=1;proxima=(maxi(proxima,d.ronda)+CADA) if mejora(d)>0 else NUNCA;p.collect+=1
 d.anuncio="¡BOMBA INFERNAL!  DETÓNALA CUANDO QUIERAS";d.aviso=3.;sonidos.append(["grito",-6.,.5])

# --- Usarla ------------------------------------------------------------------
# Pasa por aquí la entrada del jugador: detona y, en vuelo, sirve para apuntar.
func entrada(sim,d,p,input:Dictionary,dt:float)->Dictionary:
 if fase=="" and input.get("bomba",false):
  if lleva(p) and p.hp>0 and p.arcade_remate_fx<=0. and not sim.visita_iglesia:detonar(sim,d,p,input.dir)
 if not manda():
  # El gatillo que sigue apretado al volver no cuenta como otro toque.
  if apretado:p.was_down=bool(input.fire);apretado=false
  return input
 # La vista larga se corta disparando, cuando ya no queda nadie en pie.
 if fase=="onda" and nivel>1 and pedidas==0 and t>T_ONDA+.4 and input.fire and suelto:aerea=minf(aerea,t+T_VUELTA)
 if fase=="onda":suelto=suelto or not input.fire
 apretado=input.fire
 var axes:Vector2=input.axes;var dir:Vector2=input.dir
 var pilota:bool=p.get("arcade_pilota",true)
 if fase in ["subir","cima"] and pilota:
  var gira=Vector2(angle_difference(previo.x,dir.x),dir.y-previo.y)
  var paso=Vector3(axes.x,0,axes.y)*48.*dt+Vector3(gira.x,0,-gira.y)*42.
  mira+=paso.rotated(UP,-rumbo)*(altura/ALTURAS[1])
  apuntar(sim,d)
 if pilota:previo=dir
 var quieto=input.duplicate()
 quieto.axes=Vector2.ZERO;quieto.fire=false;quieto.jump=false;quieto.reload=false;quieto.dir=Vector2(rumbo,0.)
 for k in ["kick","grenade","roll","shield","taunt","unload","dropammo","bomba"]:quieto.erase(k)
 return quieto
func detonar(sim,d,p,dir:Vector2):
 for q in sim.players.values():q.arcade_pilota=is_same(q,p)
 suelto=false;p.arcade_bomba=0;fase="plantar";t=0.;origen=p.p;mira=p.p;meta=p.p;rumbo=dir.x;inclinacion=dir.y;previo=dir
 nivel=maxi(1,mejora(d));pedidas=OLEADAS[nivel];saltadas=[];caidos=0
 aerea=0. if d.bajo_techo() else AEREAS[nivel][0]+T_VUELTA
 altura=ALTURA_NAVE if d.bajo_techo() else maxf(ALTURAS[nivel],p.p.y+55.);radio_onda=0.;barridos=0;pasos=0
 p.arcade_roll=0.;p.arcade_ads=false
 if p.arcade_escudo>=0:d.acciones.soltar(sim,d,p)
 d.anuncio="";d.aviso=0.;sonidos.append(["impacto",0.,.55])
# El punto elegido se ajusta al sitio pisable más cercano, sea calle o tejado.
static func centro(d)->Vector3:return Vector3(300,0,0) if d.al_aire else Vector3(Lava.CENTRO.x,0,Lava.CENTRO.y)
func apuntar(sim,d):
 var l=sim.level;var red=l.nodes
 if d.bajo_techo():
  mira.x=clampf(mira.x,origen.x-9.,origen.x+9.);mira.z=clampf(mira.z,origen.z-16.,origen.z+16.)
 else:
  var medio=centro(d);var c=(mira-medio)*Vector3(1,0,1)
  mira=medio+c.limit_length(62. if d.al_aire else 125.)
 var techo:int=-1 if d.bajo_techo() else d.tejados.en(d.tejados.xy(mira))
 var pide=Vector3(mira.x,d.tejados.suelo(techo,d.tejados.xy(mira)) if techo>=0 else (l.alto(mira.x,mira.z) if d.al_aire else 0.),mira.z)
 if techo>=0 or l.blocked(pide,.9):
  var id:int=red.get_closest_point(pide)
  if id<0 or not (d.nodos_aparicion.has(id) or (not d.bajo_techo() and d.tejados.nodos.has(id))):return
  pide=red.get_point_position(id)
 if tapado(pide):
  var cerca:=INF
  for n in d.nodos_aparicion:
   var q:Vector3=red.get_point_position(n)
   if q.distance_squared_to(mira)<cerca and not tapado(q) and not l.blocked(q,.9):cerca=q.distance_squared_to(mira);pide=q
 pide.y=l.surface(pide.x,pide.z,pide.y+.1)
 if not l.blocked(pide,.36):meta=pide

func tapado(q:Vector3)->bool:return vetados.any(func(b):return b.has_point(q+UP))

func actualizar(sim,d,p,dt:float):
 reloj+=dt;temblor=maxf(0.,temblor-dt)
 for s in setas:
  var antes:float=s.t;s.t+=dt
  # Cada uno que brota suena y sacude lo suyo.
  if antes<0. and s.t>=0.:
   temblor=maxf(temblor,.55+.5*s.tam);sonidos.append(["bomba",clampf(-4.+3.*s.tam,-4.,4.),clampf(.72-.13*s.tam,.34,.7)])
   if s.tam>2.:sonidos.append(["descarga",2.,.36]);sonidos.append(["grito",2.,.26]);sonidos.append(["impacto",3.,.32])
 if not setas.is_empty() and (fase!="onda" or t>aerea):setas.clear()
 for f in fuegos:f.t+=dt;f.p+=f.v*dt
 fuegos=fuegos.filter(func(f):return f.t<f.vida)
 if not crater.is_empty():
  crater.t-=dt
  if crater.t<=0.:crater={}
 if not objeto.is_empty() and not d.iglesia and p.p.distance_squared_to(objeto.p)<RADIO*RADIO:recoger(d,p)
 if fase=="":return
 t+=dt
 if volando():
  # Nadie te alcanza mientras no estás, y no te mueves del sitio.
  p.p=origen;p.v=Vector3.ZERO;p.vy=0.;p.safe=maxf(p.safe,.5);p.impulso_aire=false
 match fase:
  "plantar":
   if t>=T_PLANTAR:pasar("subir");explosion(origen,5.,8);temblor=.5;sonidos.append(["bomba",0.,.8]);sonidos.append(["siseo",-2.,.6])
  "subir":
   if t>=T_SUBIR:pasar("cima");sonidos.append(["grito",-5.,.42])
  "cima":
   if t>=T_CIMA:pasar("caer");sonidos.append(["siseo",1.,.42]);sonidos.append(["grito",-3.,.34])
  "caer":
   if t>=T_CAER:impactar(sim,d,p)
  "onda":
   avanzar_onda(sim,d,p)
func pasar(a:String):fase=a;t=0.
func impactar(sim,d,p):
 pasar("onda");p.p=meta;p.v=Vector3.ZERO;p.vy=0.;p.safe=maxf(p.safe,aerea+1.6);girar=true;rumbo=despejado(sim)
 # La toma aérea mira siempre hacia el centro, con la ciudad detrás del hongo.
 var medio=centro(d)-meta;toma=atan2(medio.x,-medio.z) if Vector2(medio.x,medio.z).length()>12. else rumbo
 temblor=1.5;sim.bolts.clear();d.siguiente=maxf(d.siguiente,T_ONDA+.4)
 crater={"p":meta,"t":26.}
 explosion(meta,13.,16)
 setas=[{"p":meta,"t":0.,"tam":1.}] if aerea>0. else []
 if aerea>0.:
  var al_fondo=Vector3(sin(toma),0,-cos(toma));var a_un_lado=Vector3(cos(toma),0,sin(toma))
  for h in HONGOS[nivel]:setas.append({"p":meta+a_un_lado*h[1]+al_fondo*h[2],"t":-h[0],"tam":h[3]})
 for s in [["bomba",3.,.48],["impacto",2.,.42],["descarga",0.,.5]]:sonidos.append(s)
# Se aterriza mirando a la calle más abierta, con preferencia por donde hay demonios.
func despejado(sim)->float:
 var mejor=rumbo;var nota=-INF
 for i in 16:
  var a=TAU*i/16.;var d=Vector3(sin(a),0,-cos(a));var s=0.
  for r in [4.,8.,14.,22.,32.,44.]:
   if not sim.level.visible(meta+UP*1.4,meta+d*r+UP*1.4):break
   s+=1.
  for e in sim.enemies:
   if e.life>0. and d.dot((e.p-meta).normalized())>.8:s+=.12
  if s>nota:nota=s;mejor=a
 return mejor
func explosion(at:Vector3,tam:float,cuantas:int):
 for i in cuantas:
  var a=TAU*i/cuantas;var d=Vector3(cos(a),0,sin(a))
  fuegos.append({"p":at+d*tam*.18+UP*(1.+.9*(i%3)),"v":d*tam*.9+UP*(i%3)*1.6,"t":-.02*(i%4),"vida":.95,"tam":tam*(.62+.12*(i%4)),"tipo":0})
# De cerca a lejos, siguiendo el frente de fuego. Vale para todos por igual.
func avanzar_onda(sim,d,p):
 radio_onda=ALCANCE*pow(clampf(t/T_ONDA,0.,1.),1.45)
 var cae=[]
 for e in sim.enemies:
  if e.life<=0.:continue
  var dist:float=Vector2(e.p.x-meta.x,e.p.z-meta.z).length()
  if dist<=radio_onda or t>=T_ONDA:cae.append([dist,e])
 cae.sort_custom(func(a,b):return a[0]<b[0])
 for i in mini(POR_TIC,cae.size()):barrer(sim,d,p,cae[i][1])
 # Barriles, naranjos y cofres de alrededor, en tres golpes.
 var toca=[8.,20.,38.]
 if pasos<toca.size() and radio_onda>=toca[pasos]:
  if not d.iglesia and not d.al_aire:d.naranjos.encender_area(meta,toca[pasos],100.)
  for b in d.acciones.barriles:
   if b.vivo and b.p.distance_to(meta)<toca[pasos]:
    b.vivo=false;d.resaca.graficos.crear(b.p+UP*.7,d.resaca.graficos.EXPLOSION,3.4)
  pasos+=1
 if t<T_ONDA or cae.size()>POR_TIC:return
 if pedidas>0:
  caidos=barridos
  if pedidas>1:arrasar(sim,d,p)
  pedidas=0
 if t<aerea:return
 fase="";t=0.;radio_onda=0.
 if saltadas.size()>1:d.anuncio="¡%d OLEADAS ARRASADAS!  %d DEMONIOS"%[saltadas.size(),caidos]
 else:d.anuncio=("¡ANDÚJAR ARRASADA!" if d.campo==null else "¡%s ARRASADO!"%d.campo.SITIO)+("  %d DEMONIOS"%caidos if caidos>0 else "")
 d.aviso=3.
# Las oleadas que vienen también caen, con sus jefes. La última misa se pelea.
func arrasar(sim,d,p):
 if d.iglesia:d.pendientes=mini(d.pendientes,1);return
 var desde:int=d.superadas+1
 caidos+=d.arrasar(sim,p,mini(d.superadas+pedidas,d.FINAL_OLA-1))
 saltadas=range(desde,d.superadas+1);proxima=mini(NUNCA,maxi(proxima,d.superadas+CADA))
 # La cuenta atrás espera a que vuelvas a tener el mando.
 d.pausa+=maxf(0.,aerea-t);p.safe=maxf(p.safe,aerea-t+1.5)
func barrer(sim,d,p,e):
 # Sin fases, aturdimientos ni escudos: es la única arma que se los salta.
 if e.has("ley"):d.leyendas.cancelar(e)
 if int(e.id)==int(p.get("arcade_escudo",-1)):p.arcade_escudo=-1;p.arcade_escudo_hp=0
 e.arcade_held=false;e.enterrado=false;e.jefe_stun=0.;e.charge=0.;e.release=0.
 e.life=0.;e.flash=.15;e.dead=1.05 if e.has("brutal") else .66;e.death=0;e.cut=false
 p.kills+=1;barridos+=1
 if e.p.distance_to(p.p)<70. and fuegos.size()<MAX_FUEGOS-4:
  var alto:float=e.get("brutal_altura",1.75)
  fuegos.append({"p":e.p+UP*alto*.5,"v":UP*1.4,"t":0.,"vida":.85,"tam":alto*1.7,"tipo":0})
 d.baja(p,e)

# --- Cámara -------------------------------------------------------------------
func camara(g):
 var cam:Camera3D=g.camera
 if fase=="" and temblor<=0.:
  if lejos:vista_lejana(g,false)
  if is_instance_valid(nave):nave.hide()
  if girar:girar=false
  return
 var p=g.sim.players[1];var ojo:float=p.get("arcade_eye",1.48)
 var vertical:bool=g.hud.size.y>g.hud.size.x
 if girar:
  girar=false
  if p.get("arcade_pilota",true):g.yaw=rumbo;g.pitch=0.
  previo=Vector2(rumbo,0.);cam.rotation=Vector3(0,-rumbo,0)
 if manda():
  if not lejos and fase!="plantar":vista_lejana(g,true)
  var alta=origen*Vector3(1,0,1)+UP*altura;var abajo=-1.42
  match fase:
   "plantar":
    var u=smoothstep(0.,1.,t/T_PLANTAR)
    cam.position=origen+UP*lerpf(ojo,.62,u);cam.rotation=Vector3(lerpf(inclinacion,-1.05,u),-rumbo,0)
   "subir":
    var u=clampf(t/T_SUBIR,0.,1.);var s=1.-pow(1.-u,2.6)
    cam.position=(origen+UP*.62).lerp(alta,s);cam.rotation=Vector3(lerpf(-1.05,abajo,smoothstep(0.,.35,u)),-rumbo,sin(u*PI)*.10)
    cam.fov=lerpf(74.,96.,sin(u*PI))
   "cima":
    cam.position=alta;cam.rotation=Vector3(abajo,-rumbo,0);cam.fov=74.
   "caer":
    # Montado en la bomba: el morro delante y la ciudad viniéndose encima.
    var u=clampf(t/T_CAER,0.,1.);var fin=meta+UP*2.3
    cam.position=(alta+(meta-origen)*Vector3(1,0,1)).lerp(fin,pow(u,2.3))
    cam.rotation=Vector3(lerpf(abajo,-1.55,smoothstep(0.,.3,u)),-rumbo,.16*sin(u*PI*1.6)*(1.-u*.5))
    cam.fov=lerpf(74.,104.,u)
  if fase=="onda":
   # Salto atrás y arriba: se ve el frente correr por las calles, y vuelta a ti.
   var v_:Array=AEREAS[nivel];var fin_=aerea-T_VUELTA
   var frente_=Vector3(sin(toma),0,-cos(toma));var u=clampf(t/v_[0],0.,1.);var v=smoothstep(0.,1.,(t-fin_)/T_VUELTA)
   var k_=1.-pow(1.-u,2.4)
   # El último hongo del nivel 3 te empuja otro tanto hacia atrás.
   if nivel==3:k_=.52*(1.-pow(1.-clampf(t/2.6,0.,1.),2.4))+.48*(1.-pow(1.-clampf((t-2.7)/2.6,0.,1.),3.))
   var atras=lerpf(16.,v_[1],k_);var sube=lerpf(24.,v_[2],k_)
   # Mira a media altura del hongo para que quepa entero.
   # Con dos hongos, el encuadre se corre hacia el segundo.
   var ladea=Vector3(cos(toma),0,sin(toma))*(26.*k_ if nivel==2 else 0.)
   var desde=meta-frente_*atras+ladea+UP*sube;var cae=-atan2(sube-lerpf(5.,v_[3],k_),atras)
   cam.position=desde.lerp(meta+UP*ojo,v);cam.rotation=Vector3(lerpf(cae,0.,v),-lerp_angle(toma,rumbo,v),0);cam.fov=lerpf(74.,68.,v)
  if fase in ["subir","cima"]:
   # La vista acompaña a la mira para que el sitio elegido quede centrado.
   var peso=1. if fase=="cima" else smoothstep(.4,1.,t/T_SUBIR)
   cam.position+=(mira-origen)*Vector3(1,0,1)*peso
  if vertical:cam.fov+=14.
 var fuerza=temblor*temblor*.16+(.05 if fase in ["subir","caer"] else 0.)
 if fuerza>0.:
  cam.position+=cam.basis.x*sin(reloj*71.)*fuerza+cam.basis.y*sin(reloj*93.+1.)*fuerza
  cam.rotation.z+=sin(reloj*57.)*fuerza*.16
 # Va cogida a la cámara: se coloca con ella, no un fotograma después.
 if is_instance_valid(nave):
  nave.visible=volando()
  if nave.visible:
   nave.global_transform=cam.global_transform.orthonormalized()*montura()
   nave.material_override.set_shader_parameter("calor",smoothstep(.15,.95,t/T_CAER) if fase=="caer" else 0.)
 for i in escolta.size():
  var m:MeshInstance3D=escolta[i];m.visible=nivel>1 and i<HONGOS[nivel].size() and (fase=="caer" or (fase=="cima" and t>T_VOLTEO*.8))
  if not m.visible:continue
  m.global_transform=cam.global_transform.orthonormalized()*montura_escolta(i)
  m.material_override.set_shader_parameter("calor",smoothstep(.05,.7,t/T_CAER) if fase=="caer" else 0.)
 orientar(cam)
# Los hongos son planos: miran siempre a la cámara de este mismo fotograma.
func orientar(cam:Camera3D):
 for i in hongos_.size():
  var m:MeshInstance3D=hongos_[i];var s=setas[i] if i<setas.size() else null
  m.visible=s!=null and s.t>=0. and fase=="onda"
  if not m.visible:continue
  var hacia=cam.global_position-s.p;var tarda:float=maxf(1.,aerea-T_VUELTA+s.t-t)
  m.transform=Transform3D(Basis(UP,atan2(hacia.x,hacia.z))*Basis.from_scale(Vector3(s.tam,s.tam,1.)),s.p-UP*.5)
  # Los grandes tardan más en crecer, pero ninguno llega a apagarse en pantalla.
  m.material_override.set_shader_parameter("u",clampf(s.t/clampf(tarda*1.12,2.42,3.2+1.2*s.tam),0.,1.)*.92)
  m.material_override.set_shader_parameter("fuerza",1.-smoothstep(aerea-T_VUELTA,aerea-T_VUELTA*.3,t))
func vista_lejana(g,si:bool):
 lejos=si
 if g.sim.arcade.bajo_techo() and si:lejos=false;return
 g.camera.far=VISTA_ALTA if si else VISTA
 Lava.alcance(g.city,g.camera.far)

# --- Dibujo -------------------------------------------------------------------
var raiz:Node3D
var lote:MultiMeshInstance3D
var espera:MeshInstance3D
var nave:MeshInstance3D
var hongos_:Array[MeshInstance3D]=[]
var escolta:Array[MeshInstance3D]=[] # las bombas que se abren de la tuya
var faro:MeshInstance3D
var sello:MeshInstance3D
var estela:MeshInstance3D
var frente:MeshInstance3D
var quemado:MeshInstance3D
func montar(parent:Node3D):
 if parent.has_node("BombaInfernal"):parent.get_node("BombaInfernal").free()
 raiz=Node3D.new();raiz.name="BombaInfernal";parent.add_child(raiz)
 var quad=QuadMesh.new();quad.size=Vector2.ONE
 var mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/efectos_graficos.gdshader")
 mat.set_shader_parameter("atlas",load("res://noche/arcade/recursos_propios/efectos_originales.png"));quad.material=mat
 var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=quad
 mm.instance_count=MAX_FUEGOS;mm.visible_instance_count=0;mm.custom_aabb=AABB(Vector3(-900,-60,-900),Vector3(1800,400,1800))
 lote=MultiMeshInstance3D.new();lote.multimesh=mm;lote.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;raiz.add_child(lote)
 espera=Atomica.nueva();raiz.add_child(espera);espera.hide()
 nave=Atomica.nueva();raiz.add_child(nave);nave.hide();nave.extra_cull_margin=50.
 var plano=QuadMesh.new();plano.size=Vector2(78.,64.);plano.center_offset=Vector3(0,31.5,0)
 hongos_.clear();escolta.clear()
 for i in 1+HONGOS[3].size():hongos_.append(pieza(plano,preload("res://noche/arcade/bomba_hongo.gdshader"),0));hongos_[i].material_override.set_shader_parameter("semilla",float(i)*3.7)
 for i in HONGOS[3].size():
  var m=Atomica.nueva();raiz.add_child(m);m.hide();m.extra_cull_margin=50.;escolta.append(m)
 vetados.clear()
 var andamio=(parent.get_parent() if parent.get_parent() else parent).find_child("Andamio",true,false)
 if andamio:
  for m in andamio.find_children("*","MeshInstance3D",true,false):
   var caja:AABB=m.global_transform*m.get_aabb()
   if caja.position.y<2.:vetados.append(caja.grow(1.6))
 faro=tubo(.9,.9,90.,0);faro.position.y=45.
 estela=tubo(1.6,3.4,1.,1);frente=tubo(1.,1.,1.,2)
 sello=losa(0);quemado=losa(1)
# Dónde va la bomba respecto a la cámara en cada momento del vuelo.
func montura()->Transform3D:
 # Vista desde el lomo: el morro cerca del centro y la cola justo fuera de cuadro.
 var sitio=Vector3(0,-1.38,-2.45);var cabeceo:=1.18;var giro:=0.
 match fase:
  "plantar":
   var u=smoothstep(0.,1.,t/T_PLANTAR);sitio=Vector3(0,lerpf(-2.6,-.35,u),-2.5);cabeceo=PI*.40;giro=u*2.2
  "subir":
   # Sube por debajo de ti, con la cola echando fuego hacia el suelo.
   var u=smoothstep(0.,.45,t/T_SUBIR);sitio=Vector3(0,-.35,-2.5).lerp(Vector3(0,-.95,-2.7),u);cabeceo=lerpf(PI*.40,PI*.86,u);giro=2.2+t*3.
  "cima":
   var u=smoothstep(0.,1.,t/T_VOLTEO);sitio=Vector3(0,-.95,-2.7).lerp(sitio,u)+Vector3(0,-.75*sin(u*PI),-.5*sin(u*PI))
   cabeceo=lerpf(PI*.86,1.18,u);giro=lerpf(2.2+T_SUBIR*3.,TAU,u)
  "caer":
   var u=t/T_CAER;var tira=sin(minf(1.,u*2.2)*PI)*.45
   # Se te adelanta un momento y luego se clava recta hacia el suelo.
   sitio*=lerpf(1.,.64,u) # el campo de visión se abre: sin esto se haría pequeña
   sitio+=Vector3(sin(reloj*47.)*.012,sin(reloj*61.)*.012-tira*.15,-tira);giro=sin(u*PI*2.)*.14;cabeceo=lerpf(1.18,.98,u)
 # A escala reducida y más cerca: se ve igual y no se mete en el suelo ni en las fachadas.
 return Transform3D(Basis(Vector3.RIGHT,cabeceo-.05)*Basis(Vector3.BACK,giro)*Basis.from_scale(Vector3.ONE*.28),sitio*.28)
# Se separan de la tuya arriba del todo y caen abriéndose en abanico.
func montura_escolta(i:int)->Transform3D:
 var n:int=HONGOS[nivel].size();var u=clampf(t/T_CAER,0.,1.) if fase=="caer" else 0.
 var abre=1. if fase=="caer" else smoothstep(0.,1.,(t-T_VOLTEO*.8)/(T_CIMA-T_VOLTEO*.8))
 var a=(.55 if n==1 else TAU*(i+.5)/n+.25)+u*.5
 var r=(1.9+1.1*u) if n==1 else (2.5+1.5*u)
 var sitio=Vector3(0,-1.38,-2.45).lerp(Vector3(cos(a)*r,sin(a)*r*.72,-4.2-1.1*u),abre)
 sitio+=Vector3(sin(reloj*39.+i*2.),sin(reloj*53.+i),0.)*.02
 return Transform3D(Basis(Vector3.UP,-cos(a)*.35*abre)*Basis(Vector3.RIGHT,lerpf(1.13,.55+.35*sin(a),abre))*Basis(Vector3.BACK,reloj*1.6+i)*Basis.from_scale(Vector3.ONE*.28),sitio*.28)
func tubo(arriba:float,abajo:float,alto:float,tipo:int)->MeshInstance3D:
 var c=CylinderMesh.new();c.top_radius=arriba;c.bottom_radius=abajo;c.height=alto;c.radial_segments=40 if tipo==2 else 16;c.rings=1;c.cap_top=false;c.cap_bottom=false
 return pieza(c,preload("res://noche/arcade/bomba_fuego.gdshader"),tipo)
func losa(tipo:int)->MeshInstance3D:
 var c=PlaneMesh.new();c.size=Vector2.ONE
 return pieza(c,preload("res://noche/arcade/bomba_suelo.gdshader"),tipo)
func pieza(malla:Mesh,shader:Shader,tipo:int)->MeshInstance3D:
 var m=MeshInstance3D.new();m.mesh=malla;var mat=ShaderMaterial.new();mat.shader=shader;mat.set_shader_parameter("tipo",tipo)
 m.material_override=mat;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 m.custom_aabb=AABB(Vector3(-300,-300,-300),Vector3(600,600,600));raiz.add_child(m);m.hide();return m
func render(d):
 if not is_instance_valid(raiz):return
 var cam=raiz.get_viewport().get_camera_3d()
 if not is_instance_valid(cam):return
 var hay:bool=not objeto.is_empty() and not d.iglesia
 espera.visible=hay;faro.visible=hay
 if hay:
  # De pie sobre la cola, algo vencida y girando.
  espera.transform=Transform3D(Basis(UP,reloj*1.3)*Basis(Vector3.RIGHT,PI*.5-.30)*Basis.from_scale(Vector3.ONE*.62),objeto.p+UP*(1.10+.10*sin(reloj*2.4)))
  # De lejos se ensancha para que siga siendo una columna y no un hilo.
  faro.position=objeto.p+UP*45.;var ancho=clampf(cam.global_position.distance_to(objeto.p)/26.,1.,4.);faro.scale=Vector3(ancho,1.,ancho)
 sello.visible=fase in ["plantar","subir"]
 if sello.visible:
  var u=1. if fase=="subir" else ease(t/T_PLANTAR,.4)
  sello.position=origen+UP*.07;sello.scale=Vector3(13.,1.,13.)*maxf(.02,u);sello.rotation.y=reloj*1.4
  sello.material_override.set_shader_parameter("fuerza",1.-(smoothstep(.5,1.,t/T_SUBIR) if fase=="subir" else 0.))
 estela.visible=fase=="subir"
 if estela.visible:
  var pie:Vector3=origen;var tope:float=lerpf(pie.y,cam.global_position.y,.72)
  estela.position=pie+UP*(tope-pie.y)*.5;estela.scale=Vector3(1.,maxf(.1,tope-pie.y),1.)
 # Un frente de fuego por cada hongo grande; el último manda.
 var aro=null
 for h in setas:
  if h.t>=0. and h.t<T_ONDA and (h.tam>=1.4 or h.p==meta):aro=h
 frente.visible=fase=="onda" and ((aro!=null and aro.t>.03) or (setas.is_empty() and radio_onda>1.))
 if frente.visible:
  var edad:float=aro.t if aro!=null else t;var radio:float=ALCANCE*pow(clampf(edad/T_ONDA,0.,1.),1.45);var alto=lerpf(16.,7.,edad/T_ONDA)*(maxf(1.,aro.tam*.8) if aro!=null else 1.)
  frente.position=(aro.p if aro!=null else meta)+UP*(alto*.5-1.);frente.scale=Vector3(maxf(.1,radio),alto,maxf(.1,radio))
  frente.material_override.set_shader_parameter("fuerza",1.-smoothstep(.55,1.,edad/T_ONDA));frente.material_override.set_shader_parameter("vuelta",radio)
 quemado.visible=not crater.is_empty()
 if quemado.visible:
  quemado.position=crater.p+UP*.05;quemado.scale=Vector3(11.,1.,11.)
  quemado.material_override.set_shader_parameter("fuerza",smoothstep(0.,6.,crater.t));quemado.material_override.set_shader_parameter("ascua",smoothstep(10.,26.,crater.t))
 var n=0
 for f in fuegos:
  if n>=MAX_FUEGOS or f.t<0.:continue
  var u:float=f.t/f.vida;var tam:float=f.tam*(.55+.6*ease(u,.4))
  var cuadro:int=(14+clampi(int(u*7.),0,6)) if f.tipo==0 else (7+clampi(int(u*7.),0,6))
  lote.multimesh.set_instance_transform(n,Transform3D(cam.global_basis.orthonormalized().scaled_local(Vector3(tam,tam,1.)),f.p))
  lote.multimesh.set_instance_custom_data(n,Color(float(cuadro)/255.,1.-smoothstep(.65,1.,u),0.,1.));n+=1
 lote.multimesh.visible_instance_count=n

# Capa de pantalla mientras vuelas: blancos marcados y dónde vas a caer.
func dibujar(g,w:float,h:float):
 var c=g.hud;var cam:Camera3D=g.camera;var decor=g.arcade_hud.decor
 var alto:=minf(w,h)
 if fase in ["subir","caer"]:
  # Líneas de viento hacia fuera, con el mismo grano de píxel del juego.
  var centro=Vector2(w,h)*.5
  for i in 34:
   var a=i*2.399+floor(reloj*22.)*.9;var d=Vector2.from_angle(a);var r=alto*(.30+.5*fposmod(i*.37+reloj*2.7,1.))
   c.draw_line(centro+d*r,centro+d*(r+alto*.16),Color(1.,.72,.42,.34),3.)
 if fase=="onda":destello(g,w,h);cantar(g,w,h);return
 var nube:=0.
 if fase=="subir":nube=smoothstep(.62,.80,t/T_SUBIR)*(1.-smoothstep(.88,1.,t/T_SUBIR))*.7
 if fase=="caer":nube=smoothstep(.22,.30,t/T_CAER)*(1.-smoothstep(.34,.48,t/T_CAER))*.7
 if nube>0.:c.draw_rect(Rect2(0,0,w,h),Color(.30,.05,.03,nube*.85))
 if fase=="cima" or (fase=="subir" and t>T_SUBIR*.8) or (fase=="caer" and t<T_CAER*.72):
  var vivos=0
  for e in g.sim.enemies:
   if e.life<=0.:continue
   vivos+=1
   var at:Vector3=e.p+UP*1.
   if cam.is_position_behind(at):continue
   var q=cam.unproject_position(at).round();var jefe:bool=e.get("jefe_arcade",false);var r=(9. if jefe else 5.)+sin(reloj*9.+e.id)*1.2
   c.draw_rect(Rect2(q-Vector2.ONE*(r+2.),Vector2.ONE*(r+2.)*2.),Color(.09,0.,0.,.75))
   c.draw_rect(Rect2(q-Vector2.ONE*r,Vector2.ONE*r*2.),Color("ff4a12") if not jefe else Color("ffd23c"))
   c.draw_rect(Rect2(q-Vector2.ONE*r*.45,Vector2.ONE*r*.9),Color("ffe08a") if not jefe else Color("ff3a10"))
  if not cam.is_position_behind(meta):
   var m=cam.unproject_position(meta);var r=alto*(.060+.008*sin(reloj*10.))
   for k in 3:c.draw_arc(m,r*(1.-k*.27),reloj*(1.5-k)*1.2,reloj*(1.5-k)*1.2+TAU*.82,36,Color("ffcf6a") if k!=1 else Color("ff5a1c"),4.)
   for k in 4:
    var d=Vector2.from_angle(k*PI*.5);c.draw_line(m+d*r*1.05,m+d*r*1.5,Color("ffcf6a"),4.)
  decor.titulo(g,"ELIGE DÓNDE CAER",w*.5,h*.16,minf(w*.9,520.),30,Color("ffd98a"))
  decor.titulo(g,"%d DEMONIOS A TIRO"%vivos if vivos!=1 else "1 DEMONIO A TIRO",w*.5,h*.16+34.,minf(w*.8,400.),19,Color("ff8a4a"))
 if fase=="caer":
  # Envuelto en llamas: la orla de fuego se cierra según te acercas.
  var u=t/T_CAER;var orla=g.arcade_hud.marcos.textura(g.arcade_hud.marcos.FUEGO)
  if orla:g.arcade_hud.marcos.orla(c,orla,Rect2(0,0,w,h).grow(alto*.35*(1.-u)),smoothstep(.2,.6,u))
  c.draw_rect(Rect2(0,0,w,h),Color(1.,.42,.10,.40*pow(u,6.)))
# Encima de todo lo demás, también cuando ya vuelves a jugar.
func destello(g,w:float,h:float):
 if fase!="onda":return
 # Fogonazo por hongo, según lo grande que sea.
 var blanco:=1.-smoothstep(.05,.27,t);var rojo:=1.-smoothstep(.16,1.28,t)
 for i in range(1,setas.size()):
  var s=setas[i]
  if s.t<0.:continue
  var peso:float=clampf(s.tam*.34,0.,1.);var dura=.10+.13*s.tam
  blanco=maxf(blanco,peso*(1.-smoothstep(.02,dura,s.t)));rojo=maxf(rojo,peso*(1.-smoothstep(.1,dura*5.,s.t)))
 if blanco>0.:g.hud.draw_rect(Rect2(0,0,w,h),Color(1.,.96,.86,blanco))
 g.hud.draw_rect(Rect2(0,0,w,h),Color(1.,.36,.06,.24*rojo*(1.-blanco)))
# Las oleadas van cayendo una a una, con la cuenta de demonios corriendo.
func cantar(g,w:float,h:float):
 if saltadas.size()<2:return
 var decor=g.arcade_hud.decor;var fin_=aerea-T_VUELTA;var ini=T_ONDA+.05
 if t<ini or t>fin_+.1:return
 var total=maxf(.5,minf(2.6,fin_-ini-.55));var k=clampf((t-ini)/total,0.,1.)
 var n=mini(saltadas.size()-1,int(k*saltadas.size()));var parcial=fposmod(k*saltadas.size(),1.) if k<1. else 1.
 var letra=clampi(int(minf(w*.080,h*.12)),32,70);var y=h*(.76 if w>h else .72)
 var golpe=1.-smoothstep(0.,.35,parcial)
 var texto="OLEADA %d"%saltadas[n] if k<1. else "%d OLEADAS ARRASADAS"%saltadas.size()
 decor.titulo(g,texto,w*.5,y+letra*.3,w*.94,roundi(letra*(1.+.22*golpe)),Color("ffd98a").lerp(Color.WHITE,golpe*.6))
 decor.titulo(g,"%s DEMONIOS"%decor.miles(roundi(caidos*k)),w*.5,y+letra*.3+letra*.72,w*.8,clampi(int(letra*.45),18,30),Color("ff8a4a"))
static func icono(c:CanvasItem,r:Rect2,reloj_:float):
 c.draw_texture_rect_region(DIBUJO,r,Rect2(posmod(floori(reloj_*5.),4)*96,0,96,96))

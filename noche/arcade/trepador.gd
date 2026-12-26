extends RefCounted
## El Trepador, en La Subida y en el Puente: sale de la lava agarrado al muro, asoma, se
## encarama y salta adentro. Ya en ella, se agacha y se te abalanza: avisa antes
## y cae donde estabas, no donde estás. Se le puede derribar mientras trepa.
const UP=Vector3.UP
const ALIAS="trepador"
const MAYOR="trepador_mayor"
const FAMILIA=[ALIAS,MAYOR]
const ONDA=2.3 # radio del golpe del mayor
const PARTE_MAYOR=.22
const TIEMPOS=[.50,.42,.42,.34,.34] # manos, coronilla, hombros, brazos, rodilla
const ASOMA=[.10,.30,.51,.68,.72] # cuánto se le ve por encima del murete
const AGACHA_MURO=.42
const AGACHA=.52 # antes de abalanzarse
const TOPE=4 # vivos a la vez
const CADA=[4.5,7.]
const BAJO=-.8 # sus saltos van rasos
const DESDE=3.4
const HASTA=7.8
const ALCANCE=1.25
enum {ENCARAMADO=5,VUELA=6,CAE=7} # y de 0 a 4, colgado del muro
var visto:=false
var visto_mayor:=false
var desde:=1 # oleada
var zarpazos:=0
var azar:=RandomNumberGenerator.new()
func reiniciar(d):
 visto=false;visto_mayor=false;desde=1;zarpazos=0;azar.randomize()
 # Sus dibujos se cargan al entrar en el mapa, no en plena oleada.
 for a in FAMILIA:
  if d.demonios.manifest.has(a):
   for n in d.demonios.manifest[a].files:d.demonios.textura(a,n)
# El mayor, desde la segunda oleada en que trepan y nunca dos a la vez.
func quien(sim,d)->String:
 if d.ronda<=desde or azar.randf()>PARTE_MAYOR or sim.enemies.any(func(e):return e.life>0 and e.get("brutal","")==MAYOR):return ALIAS
 return MAYOR
# Un sitio por murete del barranco, entre dos metros de la cuesta. El Puente da los suyos.
static func sitios(l,desde:float,hasta:float)->Array:
 var r:Array=[]
 for m in l.MURETES:
  var at:Vector3=l.en(m[0]);var q:Vector2=l.de(at);var a:float=l.ancho(q.x)
  if q.x<desde or q.x>hasta or absf(q.y-a+.95)>.1:continue
  var ve:Vector3=((l.en(l.sitio(q.x,a-2.5))-at)*Vector3(1,0,1)).normalized()
  # Donde no haya una mata o una peña esperándole.
  for k in [[0.,2.6],[1.1,2.8],[-1.1,2.8],[0.,3.6],[1.5,3.6],[-1.5,3.6],[0.,4.6]]:
   var cae:Vector3=l.en(l.sitio(q.x+k[0],a-k[1]))
   if l.blocked(cae,.55):continue
   r.append({"de":at-UP*.6,"a":cae,"trepa":true,"muro":at+UP*1.02,"ve":ve});break
 return r
static func vivos(sim)->int:return sim.enemies.filter(func(e):return e.life>0 and e.get("brutal","") in FAMILIA).size()
func empezar(sim,d,e,s:Dictionary):
 e.brote={"de":s.de,"a":s.a,"trepa":true,"muro":s.muro,"ve":s.ve,"t0":sim.timer};e.vy=0.;e.stride=0.;e.brutal_rumbo=s.ve;colgar(sim,e,0)
 visto=visto or e.brutal==MAYOR
 if e.brutal==MAYOR and not visto_mayor:visto_mayor=true;d.anuncio="¡TREPADOR MAYOR!";d.aviso=2.6
 if not visto:visto=true;d.anuncio="¡TREPAN POR EL MURO!  DERRÍBALOS";d.aviso=2.6
func colgar(sim,e,pose:int):
 var b=e.brote;e.trepa_pose=pose;e.colgado={"p":b.muro+b.ve*.37,"ve":b.ve}
 var at:Vector3=b.muro+b.ve*.5;var suelo:float=sim.level.surface(at.x,at.z,b.muro.y)
 # Se le da en lo que asoma y en las manos.
 e.p=Vector3(at.x,maxf(suelo,b.muro.y-float(e.brutal_altura)*(1.-ASOMA[pose])),at.z)
func trepar(sim,e,sonidos:Array):
 var b=e.brote;var u:float=sim.timer-b.t0;var pose:=0
 while pose<TIEMPOS.size() and u>=TIEMPOS[pose]:u-=TIEMPOS[pose];pose+=1
 if pose<TIEMPOS.size():
  if pose!=e.trepa_pose:
   colgar(sim,e,pose)
   if pose==1 or pose==3:sonidos.append(["siseo",-10.,.75+.2*pose])
  return
 # Arriba: ya es un salto como los demás.
 e.erase("colgado");e.erase("previa");e.p=b.muro;var de:Vector3=b.muro+UP*.8
 e.brote={"de":de,"a":b.a,"v":sim.arcade.caldera.arco(de,b.a,BAJO),"t0":sim.timer,"seco":true,"agacha":AGACHA_MURO};e.trepa_pose=ENCARAMADO
# Qué pose lleva en el aire; al caer, una más.
func volar(e,u:float):e.trepa_pose=ENCARAMADO if u<0. else VUELA
func caer(sim,d,e,zarpa:bool):
 e.trepa_pose=CAE;e.trepa_fin=sim.timer+.26;e.salto_t=sim.timer+azar.randf_range(CADA[0],CADA[1])
 var mayor:bool=e.brutal==MAYOR;var alcance:float=ONDA if mayor else ALCANCE
 if not zarpa:return
 if mayor:d.resaca.area.impacto(e.id,e.p,ONDA);d.caldera.sonidos.append(["descarga",-7.,.5])
 for p in sim.players.values():
  if p.hp<=0 or Vector2(p.p.x-e.p.x,p.p.z-e.p.z).length()>alcance or absf(p.p.y-e.p.y)>1.:continue
  zarpazos+=1;sim.wound(p,e.brutal_dmg,e.p-p.p)
func actualizar(sim,d):
 for e in sim.enemies:
  if not e.get("brutal","") in FAMILIA or e.life<=0 or e.has("brote"):continue
  if e.get("trepa_pose",-1)>=0 and sim.timer>=float(e.get("trepa_fin",0.)):e.erase("trepa_pose")
  if e.get("jefe_arcade",false) or e.charge>0. or e.flash>0. or sim.timer<float(e.get("salto_t",0.)):continue
  var p=null
  for q in sim.players.values():
   if q.hp>0 and absf(q.p.y-e.p.y)<2.5 and (p==null or q.p.distance_squared_to(e.p)<p.p.distance_squared_to(e.p)):p=q
  if p==null:continue
  var hacia:Vector3=(p.p-e.p)*Vector3(1,0,1);var r:float=hacia.length()
  if r<DESDE or r>HASTA:continue
  e.salto_t=sim.timer+.4
  var l=sim.level;var at:Vector3=p.p-hacia/r*.5;at.y=l.surface(at.x,at.z,p.p.y);var de:Vector3=e.p+UP*.8;var C=d.caldera
  if l.blocked(at,.5) or not l.visible(e.p+UP,p.p+UP) or not C.libre(l,de,at,BAJO):continue
  # Uno detrás de otro: nunca dos en el aire a la vez.
  if sim.enemies.any(func(o):return o.life>0 and o.has("brote") and o.brote.get("zarpa",false)):continue
  e.brote={"de":de,"a":at,"v":C.arco(de,at,BAJO),"t0":sim.timer,"seco":true,"zarpa":true,"agacha":AGACHA+(.16 if e.brutal==MAYOR else 0.)};e.brutal_rumbo=hacia/r;e.vy=0.;e.trepa_pose=ENCARAMADO;e.stride=0.
  d.caldera.sonidos.append(["siseo",-9.,1.15])

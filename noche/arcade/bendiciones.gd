extends RefCounted
# Mejoras de una partida: salen al caer el jefe, nunca en mitad de la oleada.
# Una por jefe, otra por cada nivel subido y otra más cada cinco oleadas. Aquí está el catálogo, el
# sorteo y sus efectos. Sin empezar() no hace nada, y el Arcade queda como estaba.
const Arms=preload("res://noche/armas.gd")
# texto: uno por nivel. pide: 0 siempre, 1 necesita escopeta, 2 necesita sierra o desbrozadora.
const CARTAS={
 # Armas rotas: se acumulan y se alimentan unas a otras.
 "animas":{"nombre":"BALAS PERSEGUIDORAS","icono":100,"arma":true,"texto":["Cada disparo suelta un ánima que persigue y atraviesa paredes","Cada disparo suelta dos ánimas, más fuertes","Cada disparo suelta tres ánimas, más fuertes aún"]},
 "explosivas":{"nombre":"BALAS EXPLOSIVAS","icono":101,"arma":true,"texto":["Cada impacto explota","Explosiones más grandes y más fuertes","Cada impacto es un cohete"]},
 "rebote":{"nombre":"BALA REBOTADA","icono":102,"arma":true,"texto":["El impacto salta a otro demonio","El impacto salta a dos demonios","El impacto salta a cuatro demonios"]},
 "abanico":{"nombre":"ABANICO","icono":103,"arma":true,"texto":["Disparas dos balas más por bala","Disparas cuatro balas más por bala","Disparas seis balas más por bala"]},
 "gatillo":{"nombre":"DEDO SUELTO","icono":104,"arma":true,"texto":["Disparas un 30 % más rápido","Disparas un 60 % más rápido","Disparas el doble de rápido"]},
 "brasas":{"nombre":"BALAS DE BRASA","icono":105,"arma":true,"texto":["Los impactos prenden fuego 3 segundos","El fuego quema el doble","El fuego quema el cuádruple"]},
 "racimo":{"nombre":"MUERTE EN RACIMO","icono":106,"arma":true,"texto":["Cada muerto suelta dos ánimas","Cada muerto suelta cuatro ánimas"]},
 "sinfin":{"nombre":"CARGADOR SIN FIN","icono":107,"arma":true,"texto":["Una de cada tres balas no se gasta","Dos de cada tres balas no se gastan"]},
 # Evoluciones: salen seguro en cuanto tienes las dos mitades.
 "compana":{"nombre":"SANTA COMPAÑA","icono":108,"evolucion":true,"receta":["animas","explosivas"],"texto":["Las ánimas no paran: atraviesan a cinco demonios"]},
 "tormenta":{"nombre":"TORMENTA DE CAMPANAS","icono":109,"evolucion":true,"receta":["rebote","gatillo"],"texto":["Cada rebote también explota"]},
 "tracatra":{"nombre":"TRACATRÁ","icono":110,"evolucion":true,"receta":["abanico","cargador"],"texto":["Cada sexto disparo sale en todas direcciones"]},
 "infierno":{"nombre":"INFIERNO ANDANTE","icono":111,"evolucion":true,"receta":["brasas","polvora"],"texto":["Quien muere ardiendo explota y prende a los de alrededor"]},
 "polvora":{"nombre":"PÓLVORA BENDITA","icono":10,"texto":["Cada remate revienta a los que tenga cerca","El remate revienta mucho más lejos"]},
 "cera":{"nombre":"RASTRO DE CERA","icono":15,"texto":["Cada quinta baja explota","Cada tercera baja explota"]},
 "agonia":{"nombre":"ÚLTIMO ALIENTO","icono":17,"texto":["+40 % de daño con menos de 40 de vida","+80 % de daño con menos de 40 de vida"]},
 "vino":{"nombre":"SANGRE Y VINO","icono":5,"pide":2,"texto":["Matar con motosierra o desbrozadora cura 2","Matar con motosierra o desbrozadora cura 4"]},
 "cargador":{"nombre":"MANOS DE COSTALERO","icono":20,"texto":["Recargas un 35 % más rápido","Recargas un 70 % más rápido"]},
 "botas":{"nombre":"SIN CHINAS EN EL ZAPATO","icono":25,"texto":["Corres un 10 % más","Corres un 20 % más"]},
 "ojo":{"nombre":"OJO CLÍNICO","icono":26,"texto":["+30 % de daño si usas el arma buena","+60 % de daño si usas el arma buena"]},
 "fiesta":{"nombre":"QUE NO PARE","icono":13,"texto":["La racha aguanta el doble de tiempo"]},
 "manto":{"nombre":"MANTO BENDITO","icono":28,"texto":["+30 de armadura al empezar cada oleada"]},
 "traca":{"nombre":"TRACA FINAL","icono":2,"texto":["Los petardos explotan dos veces. Y te llevas 2"]},
 "barril":{"nombre":"BARRA LIBRE","icono":6,"texto":["Los barriles vuelven cada oleada y hacen el doble de daño"]},
 "empujon":{"nombre":"EMPUJÓN DE CAPATAZ","icono":0,"pide":1,"texto":["Las escopetas empujan y aturden"]},
 "despensa":{"nombre":"DESPENSA LLENA","icono":27,"texto":["Cada oleada superada te repone media munición"]},
 "locura":{"nombre":"CAOS SANTO","icono":7,"texto":["+50 % de daño mientras dura el Caos"]},
 "pisoton":{"nombre":"PISOTÓN","icono":11,"texto":["Caer de una plataforma revienta el suelo"]},
 "sangre":{"nombre":"PACTO DE SANGRE","icono":16,"pacto":true,"texto":["+60 % de daño, pero tu vida no pasa de 60"]},
 "sed":{"nombre":"PACTO DE SED","icono":14,"pacto":true,"texto":["Cada remate cura 25, pero los botiquines no curan"]},
 "prisa":{"nombre":"PACTO DEL CONDENADO","icono":23,"pacto":true,"texto":["Doble de créditos, pero los demonios corren un 25 % más"]},
}
# Cuando ya no quedan tres cartas que ofrecer.
const RACIONES={
 "r_vida":{"nombre":"ROSCOS Y VINO","icono":3,"texto":["+50 de vida y +50 de armadura"]},
 "r_traca":{"nombre":"BOLSA DE PETARDOS","icono":2,"texto":["+3 petardos"]},
 "r_balas":{"nombre":"CAJA DE MUNICIÓN","icono":1,"texto":["Toda la munición al máximo"]},
}
const INICIALES=["animas","explosivas","rebote","abanico","gatillo","brasas","polvora","cera","agonia","vino","cargador","botas","ojo","fiesta","manto"]
# Las que abre cada nivel de «Cartas nuevas» en la taberna.
const PAQUETES=[["racimo","traca","barril"],["empujon","despensa"],["sinfin","locura","pisoton"]]
const OTRAS_CR=1500
# Lo que gana cada demonio corriente por nivel de reliquia de arma.
const DUREZA=.15
const PEGADA=.015
const JEFE_GRANDE=5 # cada cinco oleadas, dos
const MAX_COLA=24
const POR_PASO=4
const VIDA_PACTO=60
const VIDA_BAJA=40
var activa:=false
var antigua:=false # partida empezada antes de las cartas: conserva su guardado al morir
var niveles:Dictionary={}
var oferta:Array=[]
var compras:Dictionary={}
var tiradas:=0
var angel:=false
var cuenta:=0
var cola:Array=[] # explosiones aplazadas: nunca dentro de otra explosión
var en_aire:=false
var extra:=0 # manos ganadas que aún no han salido
var bajas:=0
var ganadas:=0 # niveles subidos en esta oleada, se pagan al caer el jefe
var empuje:=0 # niveles ya pagados: la próxima reliquia vale por uno más cada uno
var nivel_jugador:=1
var disparos:=0
var cambio:=false
var mejora=preload("res://noche/arcade/mejora.gd").new()
var balas=preload("res://noche/arcade/balas_rotas.gd").new()

static func carta(id:String)->Dictionary:return CARTAS.get(id,RACIONES.get(id,{}))
func nivel(id:String)->int:return int(niveles.get(id,0))
func meta(id:String)->int:return int(compras.get(id,0))
func texto(id:String)->String:
 var filas:Array=carta(id).texto
 return filas[mini(nivel(id)+saltos(id)-1,filas.size()-1)]
# Cuántos niveles sube de golpe si la coges ahora.
func saltos(id:String)->int:
 return clampi(CARTAS[id].texto.size()-nivel(id),1,1+empuje) if CARTAS.has(id) else 1
func nombre(id:String)->String:return carta(id).nombre+(" ×%d"%saltos(id) if saltos(id)>1 else "")

func empezar(d,p,compradas:Dictionary):
 activa=true;antigua=false;extra=0;bajas=0;ganadas=0;empuje=0;nivel_jugador=1;disparos=0;cambio=false;balas.limpiar();mejora.limpiar();niveles={};oferta=[];tiradas=0;cuenta=0;cola=[];en_aire=false
 compras=compradas.duplicate()
 angel=meta("angel")>0
 p.armour=mini(100,p.armour+15*meta("chaleco"))
 p.arcade_granadas+=meta("mochila")
 aplicar(d,p)
 if meta("salida")>0:mano(d,p)

func aplicar(d,p):
 p.arcade_vida_max=VIDA_PACTO if nivel("sangre")>0 else 100
 p.arcade_sed=nivel("sed")>0
 p.arcade_recarga=1.+.35*nivel("cargador")
 p.arcade_cadencia=1./(1.+[0.,.3,.6,1.][nivel("gatillo")])
 p.arcade_ahorro=[0.,.34,.67][nivel("sinfin")]
 p.arcade_velocidad=1.+.10*nivel("botas")+.03*meta("piernas")
 p.arcade_dano=(1.+.04*meta("brazo"))*(1.6 if nivel("sangre")>0 else 1.)*(1.+.4*nivel("agonia") if p.hp<VIDA_BAJA else 1.)*(1.5 if nivel("locura")>0 and d.caos_tiempo>0. else 1.)

# --- Nivel ------------------------------------------------------------------
# Bajas que cuesta pasar de n a n+1: 16, 24, 32... para que las reliquias
# lleguen casi hasta el final de la noche.
static func bajas_nivel(n:int)->int:return 8+8*n
func progreso()->float:return clampf(float(bajas)/bajas_nivel(nivel_jugador),0.,1.)
func total_armas()->int:
 var n=0
 for id in niveles:
  if CARTAS[id].get("arma",false) or CARTAS[id].get("evolucion",false):n+=int(niveles[id])
 return n
# Cuanto más rota la partida, más llena la calle y más aguantan los jefes.
func horda(n:int)->int:return n+mini(40,int(n*.04*total_armas()))
func vida_jefe(v:int)->int:return roundi(v*(1.+.09*total_armas()))
func dureza()->float:return 1.+DUREZA*total_armas() if activa else 1.
func pegada()->float:return 1.+PEGADA*total_armas() if activa else 1.
func tope_grupo()->int:return 14 if activa else 6
func grupo(base:int)->int:return mini(tope_grupo(),base+1+int(total_armas()/3)) if activa else mini(tope_grupo(),base)
# Una mano nueva, o a la cola si todavía queda otra por elegir.
func mano(d,p):
 if oferta.is_empty():ofrecer(d,p)
 else:extra=mini(9,extra+1)
func evolucion_lista(id:String)->bool:
 var r:Array=CARTAS[id].receta
 return nivel(id)<1 and nivel(r[0])>=CARTAS[r[0]].texto.size() and nivel(r[1])>0
func pista(id:String)->String:
 for ev in CARTAS:
  var r:Array=CARTAS[ev].get("receta",[])
  if id in r and nivel(ev)<1:
   var otra:String=r[1] if id==r[0] else r[0]
   if nivel(otra)>0:return "ENCAJA CON "+CARTAS[otra].nombre
 return ""

# --- Sorteo -----------------------------------------------------------------
func disponibles(p)->Array:
 var ids:Array=INICIALES.duplicate()
 for i in mini(meta("cartas"),PAQUETES.size()):ids.append_array(PAQUETES[i])
 if meta("pactos")>0:ids.append_array(CARTAS.keys().filter(func(id):return CARTAS[id].get("pacto",false)))
 return ids.filter(func(id):
  match int(CARTAS[id].get("pide",0)):
   1:if not p.owned&((1<<Arms.SHOTGUN)|(1<<Arms.DOBLE)):return false
   2:if not p.owned&((1<<Arms.BRUSH)|(1<<Arms.DESBROZADORA)):return false
  return nivel(id)<CARTAS[id].texto.size())
func ofrecer(d,p):
 if not activa:return
 var bolsa=disponibles(p);var n=4 if meta("cuarta")>0 else 3
 oferta=[];var hay_pacto=false
 for id in CARTAS:
  if CARTAS[id].has("receta") and evolucion_lista(id) and oferta.size()<n:oferta.append(id)
 while oferta.size()<n and not bolsa.is_empty():
  var id:String=bolsa.pop_at(d.rng.randi_range(0,bolsa.size()-1))
  # Un pacto por mano como mucho: siempre se puede decir que no.
  if CARTAS[id].get("pacto",false):
   if hay_pacto:continue
   hay_pacto=true
  oferta.append(id)
 for id in RACIONES:
  if oferta.size()>=n:break
  oferta.append(id)
 # Siempre hay al menos una carta de arma, mientras quede alguna.
 if not oferta.any(func(id):return carta(id).get("arma",false) or carta(id).get("evolucion",false)):
  var armas=bolsa.filter(func(id):return CARTAS[id].get("arma",false))
  if not armas.is_empty():oferta[0]=armas[d.rng.randi_range(0,armas.size()-1)]
func gratis()->int:return maxi(0,meta("baraja")-tiradas)
func precio_otras()->int:return 0 if gratis()>0 else OTRAS_CR*(tiradas-meta("baraja")+1)
func otras(d,p)->bool:
 var cuesta=precio_otras()
 if oferta.is_empty() or d.zonas.creditos<cuesta:return false
 d.zonas.creditos-=cuesta;tiradas+=1;ofrecer(d,p);return true
func elegir(d,p,i:int)->String:
 if i<0 or i>=oferta.size():return ""
 var id:String=oferta[i];oferta=[]
 var titulo=nombre(id);var sobra=empuje;empuje=0
 match id:
  "r_vida":p.hp=mini(p.arcade_vida_max,p.hp+50);p.armour=mini(100,p.armour+50)
  "r_traca":p.arcade_granadas+=3
  "r_balas":municion(p,1.)
  _:
   var n=clampi(CARTAS[id].texto.size()-nivel(id),1,1+sobra);sobra-=n-1
   niveles[id]=nivel(id)+n
   if id=="traca":p.arcade_granadas+=2*n
   elif id=="barril":barriles(d)
 var regalo=repartir(d,p,sobra)
 aplicar(d,p);p.hp=mini(p.hp,p.arcade_vida_max)
 cambio=true
 d.anuncio=titulo+(" · Y "+regalo if not regalo.is_empty() else "");d.aviso=1.8 if regalo.is_empty() else 2.8
 # Al volver, un golpe a tu alrededor abre hueco si te habían rodeado.
 cola.append({"p":p.p,"t":.01,"r":4.,"d":45.})
 if extra>0:extra-=1;ofrecer(d,p)
 return id
# Lo que no cabe en la elegida sube otra que ya lleves; si no queda, una de arma.
# Nunca regala un pacto. Devuelve los nombres para el aviso.
func repartir(d,p,n:int)->String:
 var dadas=PackedStringArray()
 for i in n:
  var libres=disponibles(p).filter(func(id):return not CARTAS[id].get("pacto",false))
  var mias=libres.filter(func(id):return nivel(id)>0)
  if mias.is_empty():mias=libres.filter(func(id):return CARTAS[id].get("arma",false))
  if mias.is_empty():mias=libres
  if mias.is_empty():break
  var id:String=mias[d.rng.randi_range(0,mias.size()-1)]
  niveles[id]=nivel(id)+1
  if id=="traca":p.arcade_granadas+=2
  elif id=="barril":barriles(d)
  if not dadas.has(CARTAS[id].nombre):dadas.append(CARTAS[id].nombre)
 return " Y ".join(dadas) if dadas.size()<3 else "%d MÁS"%dadas.size()

# --- Efectos ----------------------------------------------------------------
func municion(p,parte:float):
 if p.owned&(1<<Arms.SHOTGUN):p.ammo=mini(Arms.ARCADE_MAX_CARTUCHOS,p.ammo+ceili(Arms.ARCADE_MAX_CARTUCHOS*parte))
 if p.owned&(1<<Arms.RIFLE):p.reserve=mini(Arms.ARCADE_MAX_BALAS,p.reserve+ceili(Arms.ARCADE_MAX_BALAS*parte))
 for gun in [Arms.DOBLE,Arms.LANZACOHETES,Arms.BALLESTA]:
  if p.owned&(1<<gun):p.arcade_reserva[gun]=mini(Arms.ARCADE_RES_MAX[gun],p.arcade_reserva[gun]+ceili(Arms.ARCADE_RES_MAX[gun]*parte))
func barriles(d):
 for b in d.acciones.barriles:b.vivo=true
func factor_barril()->float:return 2. if nivel("barril")>0 else 1.
func factor_credito()->float:return (1.+.1*meta("cepillo"))*(2. if nivel("prisa")>0 else 1.)
func tiempo_racha()->float:return 7.4 if nivel("fiesta")>0 else 3.7
func cura_remate()->int:return 25 if nivel("sed")>0 else 8+2*meta("botica")
# Las explosiones se encolan: sólo unas pocas por paso y nunca una dentro de otra.
func explotar(at:Vector3,radio:float,dano:float):
 if cola.size()<MAX_COLA:cola.append({"p":at,"t":.03,"r":radio,"d":dano})
# Direcciones añadidas de cada disparo, en radianes.
func abanico(gun:int)->Array:
 var r=[]
 if Arms.firearm(gun):
  for i in range(1,nivel("abanico")+1):r.append_array([.085*i,-.085*i])
  if nivel("tracatra")>0 and gun!=Arms.LANZACOHETES:
   disparos+=1
   if disparos%6==0:
    for i in 11:r.append(TAU*(i+1)/12.)
 return r
# Factor propio de un golpe de arma; m es el multiplicador de debilidad.
func golpe(m:float)->float:return 1.+.3*nivel("ojo") if m>=1.1 else 1.
func empujar(sim,e,gun:int,front:Vector3):
 if nivel("empujon")<1 or gun not in [Arms.SHOTGUN,Arms.DOBLE] or e.life<=0. or e.get("jefe_arcade",false):return
 e.p=sim.level.slide(e.p,front*.8);e.delay=maxf(e.delay,.5)
func remate(p,e):
 if nivel("polvora")>0:cola.append({"p":e.get("p",p.p),"t":.10,"r":3.2 if nivel("polvora")==1 else 5.,"d":80.})
func baja(d,p,e):
 if not activa:return
 bajas+=1
 if bajas>=bajas_nivel(nivel_jugador):
  bajas-=bajas_nivel(nivel_jugador);nivel_jugador+=1;ganadas+=1
  if d.aviso<=0.:d.anuncio="¡NIVEL %d!  LA PRÓXIMA MEJORA VALE POR %d"%[nivel_jugador,1+ganadas+empuje];d.aviso=1.8
 if nivel("infierno")>0 and float(e.get("brasa",0.))>0.:balas.estalla_ardiendo(self,e)
 if nivel("vino")>0 and int(e.get("arcade_baja_arma",-1)) in [Arms.BRUSH,Arms.DESBROZADORA]:p.hp=mini(p.arcade_vida_max,p.hp+2*nivel("vino"))
 if nivel("racimo")>0:balas.racimo(self,e.get("p",p.p))
 cuenta+=1
 if nivel("cera")>0 and cuenta%(5 if nivel("cera")==1 else 3)==0:cola.append({"p":e.get("p",p.p),"t":.14,"r":3.,"d":60.})
func petardo(at:Vector3):
 if nivel("traca")>0:cola.append({"p":at,"t":.38,"r":5.,"d":100.})
func empieza_ola(p):
 if nivel("manto")>0:p.armour=mini(100,p.armour+30)
func superada(d,p):
 if not activa:return
 if nivel("despensa")>0:municion(p,.5)
 if nivel("barril")>0:barriles(d)
 # Una mano por jefe y dos en los grandes. Los niveles no sueltan más manos:
 # hacen más fuerte la siguiente reliquia, y así no hay que elegir cuatro veces.
 empuje=mini(9,empuje+ganadas);ganadas=0
 for i in 1+int(d.superadas%JEFE_GRANDE==0):mano(d,p)
# Una vez por partida, si se ha comprado en la taberna.
func salvar(d,p)->bool:
 if not angel:return false
 angel=false;p.hp=mini(50,p.arcade_vida_max);p.arcade_invul=maxf(p.arcade_invul,3.)
 cola.append({"p":p.p,"t":.01,"r":5.,"d":90.})
 d.anuncio="¡TU ÁNGEL DE LA GUARDA!  NO HAY OTRO";d.aviso=3.
 return true
func actualizar(sim,d,p,dt:float):
 if not activa:return
 aplicar(d,p);p.hp=mini(p.hp,p.arcade_vida_max)
 if nivel("prisa")>0:
  for e in sim.enemies:
   if not e.has("con_prisa"):e.con_prisa=true;e.brutal_velocidad=float(e.get("brutal_velocidad",2.8))*1.25
 mejora.actualizar(sim,d,p,self,dt)
 var aire:bool=p.get("impulso_aire",false)
 if sim.players.size()>1:en_aire=p.get("arcade_en_aire",false);p.arcade_en_aire=aire
 if en_aire and not aire and nivel("pisoton")>0:cola.append({"p":p.p,"t":0.,"r":4.5,"d":90.})
 en_aire=aire
 balas.actualizar(sim,d,p,self,dt)
 # Las que nazcan de estas esperan a la vuelta siguiente.
 var listas=[]
 for c in cola:
  c.t-=dt
  if c.t<=0. and listas.size()<POR_PASO:listas.append(c)
 for c in listas:cola.erase(c)
 for c in listas:d.acciones.explotar(sim,d,p,c.p,c.r,c.d)

# --- Guardado ---------------------------------------------------------------
func guardar()->Dictionary:
 return {"niveles":niveles.duplicate(),"oferta":oferta.duplicate(),"compras":compras.duplicate(),"tiradas":tiradas,"angel":angel,"cuenta":cuenta,"extra":extra,"empuje":empuje,"bajas":bajas,"nivel":nivel_jugador,"antigua":antigua}
static func valido(s)->bool:
 if not s is Dictionary or not s.get("niveles") is Dictionary or not s.get("oferta") is Array or not s.get("compras") is Dictionary:return false
 for id in s.niveles:
  if not CARTAS.has(id) or not s.niveles[id] is int or s.niveles[id]<1 or s.niveles[id]>CARTAS[id].texto.size():return false
 if s.oferta.size()>4 or not s.oferta.all(func(id):return id is String and not carta(id).is_empty()):return false
 for id in s.compras:
  if not id is String or not s.compras[id] is int or s.compras[id]<0 or s.compras[id]>9:return false
 return s.get("tiradas") is int and s.tiradas>=0 and s.tiradas<10000 and s.get("angel") is bool and s.get("cuenta") is int and s.cuenta>=0 and s.get("extra") is int and s.extra>=0 and s.extra<=9 and s.get("empuje",0) is int and s.get("empuje",0)>=0 and s.get("empuje",0)<=9 and s.get("bajas") is int and s.bajas>=0 and s.bajas<10000 and s.get("nivel") is int and s.nivel>=1 and s.nivel<1000 and s.get("antigua") is bool
func restaurar(d,p,s:Dictionary):
 activa=true;cola=[];en_aire=false
 antigua=s.is_empty() or s.antigua
 niveles=s.get("niveles",{}).duplicate();oferta=s.get("oferta",[]).duplicate();compras=s.get("compras",{}).duplicate()
 tiradas=s.get("tiradas",0);angel=s.get("angel",false);cuenta=s.get("cuenta",0);extra=s.get("extra",0);empuje=s.get("empuje",0);bajas=s.get("bajas",0);ganadas=0;nivel_jugador=s.get("nivel",1);disparos=0;cambio=false;balas.limpiar();mejora.limpiar()
 aplicar(d,p)

extends RefCounted
# Mejoras de una partida: salen al caer el jefe, nunca en mitad de la oleada.
# Una por jefe, otra por cada nivel subido y otra más cada cinco oleadas. Aquí está el catálogo, el
# sorteo y sus efectos. Sin empezar() no hace nada, y el Arcade queda como estaba.
const Arms=preload("res://noche/armas.gd")
# texto: uno por nivel. pide: 0 siempre, 1 necesita escopeta, 2 necesita sierra o desbrozadora,
# 3 necesita algo que prenda y 4, algo que explote: ninguna carta sale sin servir de nada.
# Las de arma suben cinco niveles y las de apoyo, tres. La familia da premio al juntar dos y cuatro.
const CARTAS={
 # Armas rotas: se acumulan y se alimentan unas a otras.
 "animas":{"nombre":"BALAS PERSEGUIDORAS","icono":100,"arma":true,"familia":"animas","texto":["Cada disparo suelta un ánima que persigue y atraviesa paredes","El ánima pega casi el doble","Cada disparo suelta dos ánimas","Las dos ánimas pegan un 40 % más","Cada disparo suelta tres ánimas"]},
 "explosivas":{"nombre":"BALAS EXPLOSIVAS","icono":101,"arma":true,"familia":"polvora","texto":["Cada impacto explota","Las explosiones pegan un 50 % más","Explosiones más grandes y más fuertes","Explosiones más grandes y más fuertes aún","Cada impacto es un cohete"]},
 "rebote":{"nombre":"BALA REBOTADA","icono":102,"arma":true,"familia":"campanas","texto":["El impacto salta a otro demonio","El salto pega un 40 % más","El impacto salta a dos demonios","El impacto salta a tres demonios","El impacto salta a cuatro demonios"]},
 "abanico":{"nombre":"ABANICO","icono":103,"arma":true,"familia":"acero","texto":["Disparas una bala más por bala","Disparas dos balas más por bala","Disparas tres balas más por bala","Disparas cuatro balas más por bala","Disparas seis balas más por bala"]},
 "gatillo":{"nombre":"DEDO SUELTO","icono":104,"arma":true,"familia":"acero","texto":["Disparas un 15 % más rápido","Disparas un 30 % más rápido","Disparas un 45 % más rápido","Disparas un 70 % más rápido","Disparas el doble de rápido"]},
 "brasas":{"nombre":"BALAS DE BRASA","icono":105,"arma":true,"familia":"fuego","texto":["Los impactos prenden fuego 3 segundos","El fuego quema un 50 % más","El fuego quema más del doble","El fuego quema casi cuatro veces más","El fuego quema casi seis veces más"]},
 "racimo":{"nombre":"MUERTE EN RACIMO","icono":106,"arma":true,"familia":"animas","texto":["Cada muerto suelta un ánima","Cada muerto suelta dos ánimas","Las ánimas del muerto pegan un 40 % más","Cada muerto suelta tres ánimas","Cada muerto suelta cuatro ánimas"]},
 "sinfin":{"nombre":"CARGADOR SIN FIN","icono":107,"arma":true,"familia":"acero","texto":["Una de cada cinco balas no se gasta","Una de cada tres balas no se gasta","Casi la mitad de las balas no se gasta","Más de la mitad de las balas no se gasta","Dos de cada tres balas no se gastan"]},
 "aceite":{"nombre":"CHARCO DE ACEITE","icono":112,"arma":true,"familia":"fuego","pide":3,"texto":["Dar a uno que arde deja un charco ardiendo","El charco quema la mitad más","Los charcos son más grandes","Los charcos duran el doble","El charco quema casi el triple"]},
 "fuelle":{"nombre":"AIRE DE FUELLE","icono":113,"arma":true,"familia":"fuego","pide":3,"texto":["Disparas un 3 % más rápido por cada demonio que arde cerca. Un jefe vale por diez","Cada demonio que arde cerca: disparas un 4 % más rápido","Cada demonio que arde cerca: disparas un 5 % más rápido","Cada demonio que arde cerca: disparas un 6 % más rápido","Cada demonio que arde cerca: disparas un 8 % más rápido"]},
 "mecha":{"nombre":"MECHA CORTA","icono":114,"arma":true,"familia":"polvora","pide":4,"texto":["Cada explosión seguida pega un 5 % más que la anterior","Cada explosión seguida pega un 7 % más que la anterior","Cada explosión seguida pega un 9 % más que la anterior","Cada explosión seguida pega un 12 % más que la anterior","Cada explosión seguida pega un 15 % más que la anterior"]},
 "metralla":{"nombre":"METRALLA","icono":115,"arma":true,"familia":"polvora","pide":4,"texto":["Cada explosión clava dos esquirlas, que cuentan como balas","Cada explosión clava tres esquirlas","Las esquirlas pegan un 60 % más","Cada explosión clava cuatro esquirlas","Cada explosión clava seis esquirlas"]},
 # Evoluciones: salen seguro en cuanto tienes las dos mitades, y las funden en un solo hueco.
 "compana":{"nombre":"SANTA COMPAÑA","icono":108,"evolucion":true,"familia":"animas","receta":["animas","explosivas"],"texto":["Las ánimas no paran: atraviesan a cuatro demonios"]},
 "tormenta":{"nombre":"TORMENTA DE CAMPANAS","icono":109,"evolucion":true,"familia":"campanas","receta":["rebote","gatillo"],"texto":["Cada rebote también explota"]},
 "tracatra":{"nombre":"TRACATRÁ","icono":110,"evolucion":true,"familia":"acero","receta":["abanico","cargador"],"texto":["Cada sexto disparo sale en todas direcciones"]},
 "infierno":{"nombre":"INFIERNO ANDANTE","icono":111,"evolucion":true,"familia":"fuego","receta":["brasas","polvora"],"texto":["Quien muere ardiendo explota y prende a los de alrededor"]},
 "mar":{"nombre":"MAR DE ACEITE","icono":119,"evolucion":true,"familia":"fuego","receta":["aceite","pies"],"texto":["Los charcos queman el doble y no se apagan mientras sigas matando"]},
 "gran_traca":{"nombre":"LA GRAN TRACA","icono":120,"evolucion":true,"familia":"polvora","receta":["mecha","traca"],"texto":["A las diez explosiones seguidas cae una que barre la calle"]},
 "polvora":{"nombre":"PÓLVORA BENDITA","icono":10,"familia":"polvora","texto":["Cada remate revienta a los que tenga cerca","El remate revienta más lejos","El remate revienta mucho más lejos y más fuerte"]},
 "cera":{"nombre":"RASTRO DE CERA","icono":15,"familia":"fuego","texto":["Cada sexta baja explota y prende","Cada cuarta baja explota y prende","Cada tercera baja explota y prende"]},
 "pies":{"nombre":"LUMBRE EN LOS PIES","icono":116,"familia":"fuego","texto":["Correr deja un rastro ardiendo","El rastro quema más y dura más","El rastro es más ancho y quema mucho más"]},
 "agonia":{"nombre":"ÚLTIMO ALIENTO","icono":17,"familia":"sangre","texto":["+40 % de daño con menos de 50 de vida","+75 % de daño con menos de 50 de vida","Más del doble de daño con menos de 50 de vida"]},
 "vino":{"nombre":"SANGRE Y VINO","icono":5,"pide":2,"familia":"sangre","texto":["Matar con motosierra o desbrozadora cura 2","Matar con motosierra o desbrozadora cura 3","Matar con motosierra o desbrozadora cura 4"]},
 "cargador":{"nombre":"MANOS DE COSTALERO","icono":20,"familia":"acero","texto":["Recargas un 25 % más rápido","Recargas un 50 % más rápido","Recargas un 75 % más rápido"]},
 "botas":{"nombre":"SIN CHINAS EN EL ZAPATO","icono":25,"familia":"comodin","texto":["Corres un 8 % más","Corres un 14 % más","Corres un 20 % más"]},
 "ojo":{"nombre":"OJO CLÍNICO","icono":26,"familia":"acero","texto":["+25 % de daño si usas el arma buena","+45 % de daño si usas el arma buena","+65 % de daño si usas el arma buena"]},
 "fiesta":{"nombre":"QUE NO PARE","icono":13,"familia":"racha","texto":["La racha aguanta la mitad más de tiempo","La racha aguanta el doble de tiempo","La racha aguanta casi el triple de tiempo"]},
 "manto":{"nombre":"MANTO BENDITO","icono":28,"familia":"comodin","texto":["+20 de armadura al empezar cada oleada","+30 de armadura al empezar cada oleada","+40 de armadura al empezar cada oleada"]},
 "traca":{"nombre":"TRACA FINAL","icono":2,"familia":"polvora","texto":["Los petardos explotan dos veces. Y te llevas 1","La segunda explosión pega el doble. Y te llevas 1","Los petardos explotan tres veces. Y te llevas 1"]},
 "barril":{"nombre":"BARRA LIBRE","icono":6,"familia":"polvora","texto":["Los barriles vuelven cada oleada y hacen el doble de daño","Los barriles hacen el triple de daño","Los barriles hacen el cuádruple de daño"]},
 "empujon":{"nombre":"EMPUJÓN DE CAPATAZ","icono":0,"pide":1,"familia":"comodin","texto":["Las escopetas empujan y aturden","Las escopetas empujan y aturden más","Las escopetas barren lo que tengan delante"]},
 "despensa":{"nombre":"DESPENSA LLENA","icono":27,"familia":"acero","texto":["Cada oleada superada te repone un tercio de la munición","Cada oleada superada te repone media munición","Cada oleada superada te repone casi toda la munición"]},
 "locura":{"nombre":"CAOS SANTO","icono":7,"familia":"racha","texto":["+30 % de daño mientras dura el Caos","+50 % de daño mientras dura el Caos","+75 % de daño mientras dura el Caos"]},
 "pisoton":{"nombre":"PISOTÓN","icono":11,"familia":"comodin","texto":["Caer de una plataforma revienta el suelo","El pisotón llega más lejos y pega más","El pisotón arrasa todo a tu alrededor"]},
 "sangre":{"nombre":"PACTO DE SANGRE","icono":16,"pacto":true,"familia":"sangre","texto":["+75 % de daño, pero tu vida no pasa de 75"]},
 "sed":{"nombre":"PACTO DE SED","icono":14,"pacto":true,"familia":"sangre","texto":["Cada remate cura 25, pero los botiquines no curan"]},
 "prisa":{"nombre":"PACTO DEL CONDENADO","icono":23,"pacto":true,"familia":"racha","texto":["Doble de créditos, pero los demonios corren un 25 % más"]},
 "lumbre":{"nombre":"PACTO DE LA LUMBRE","icono":117,"pacto":true,"familia":"fuego","pide":3,"texto":["El fuego quema el doble, pero también te quema a ti"]},
 "estopin":{"nombre":"PACTO DE LA MECHA","icono":118,"pacto":true,"familia":"polvora","pide":4,"texto":["Explosiones el doble de fuertes, pero de cerca te hieren"]},
}
const FAMILIAS={
 "fuego":{"nombre":"FUEGO","color":Color("#ff7a2e"),"dos":"el fuego dura el doble y quien arde pega menos","cuatro":"al morir, el fuego pasa al más cercano"},
 "animas":{"nombre":"ÁNIMAS","color":Color("#9fd8ff"),"dos":"las ánimas atraviesan a uno más","cuatro":"una de cada diez ánimas es gigante"},
 "campanas":{"nombre":"CAMPANAS","color":Color("#ffd98a"),"dos":"los saltos llegan más lejos","cuatro":"los saltos pueden volver una vez al mismo"},
 "polvora":{"nombre":"PÓLVORA","color":Color("#ffb03a"),"dos":"explosiones un 25 % más grandes","cuatro":"una de cada cinco explosiones es doble"},
 "acero":{"nombre":"ACERO","color":Color("#c9d2d8"),"dos":"+12 % de daño con balas","cuatro":"el primer disparo tras recargar pega el triple"},
 "sangre":{"nombre":"SANGRE","color":Color("#ff5a48"),"dos":"cada remate cura 4 más","cuatro":"puedes rematar antes"},
 "racha":{"nombre":"RACHA","color":Color("#ffe04a"),"dos":"la racha aguanta un 50 % más","cuatro":"el Caos llega cada seis bajas"},
 "comodin":{"nombre":"COMODÍN","color":Color("#b8ad9c")},
}
# Sitio para mejoras. El quinto de arma se gana al completar un mapa y el quinto de apoyo, al completar dos.
const HUECOS=4
const PACTOS=1
# Cuando ya no quedan tres cartas que ofrecer.
const RACIONES={
 "r_vida":{"nombre":"ROSCOS Y VINO","icono":3,"texto":["+50 de vida y +50 de armadura"]},
 "r_traca":{"nombre":"BOLSA DE PETARDOS","icono":2,"texto":["+3 petardos"]},
 "r_balas":{"nombre":"CAJA DE MUNICIÓN","icono":1,"texto":["Toda la munición al máximo"]},
}
const INICIALES=["animas","explosivas","rebote","abanico","gatillo","brasas","polvora","agonia","cargador","botas","fiesta","manto"]
# Las que se compran en la taberna, por orden.
const SUELTAS=["sinfin","vino","barril","locura"]
const TRATOS=["sangre","sed","prisa","lumbre","estopin"]
const PRENDEN=["brasas","cera","pies"]
const REVIENTAN=["explosivas","polvora","cera","traca","pisoton","tormenta","infierno"]
const OTRAS_CR=15
const JEFE_GRANDE=5 # cada cinco oleadas, dos
const MAX_COLA=24
const POR_PASO=4
const VIDA_PACTO=75
const VIDA_BAJA=50
const CADENA=1.5 # segundos sin explosiones que cortan la mecha
const CADENA_MAX=20
const GRAN_TRACA=2.5 # como poco, entre una y otra
var activa:=false
var antigua:=false # partida empezada antes de las cartas: conserva su guardado al morir
var abiertas:Array=INICIALES.duplicate() # lo que hay ganado; lo comprado va en compras
var niveles:Dictionary={}
var fresca:=false # recién recargada
var tiro_fresco:=false
var balas_antes:=0
var arma_antes:=-1
var oferta:Array=[]
var compras:Dictionary={}
var tiradas:=0
var angel:=false
var cuenta:=0
var reventadas:=0
var cola:Array=[] # explosiones aplazadas: nunca dentro de otra explosión
var en_aire:=false
var cadena:=0 # explosiones seguidas
var cadena_t:=0.
var traca_t:=0.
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
 activa=true;antigua=false;fresca=false;tiro_fresco=false;arma_antes=-1;extra=0;bajas=0;ganadas=0;empuje=0;nivel_jugador=1;disparos=0;cambio=false;balas.limpiar();mejora.limpiar();niveles={};oferta=[];tiradas=0;cuenta=0;cola=[];en_aire=false;cadena=0;cadena_t=0.;traca_t=0.;p.arcade_fuelle=0
 compras=compradas.duplicate()
 angel=meta("angel")>0
 p.armour=mini(100,p.armour+15*meta("chaleco"))
 p.arcade_granadas+=meta("mochila")
 aplicar(d,p)
 if meta("salida")>0:mano(d,p)

func aplicar(d,p):
 p.arcade_vida_max=VIDA_PACTO if nivel("sangre")>0 else 100
 p.arcade_sed=nivel("sed")>0
 p.arcade_recarga=1.+.25*nivel("cargador")
 p.arcade_cadencia=1./((1.+[0.,.15,.3,.45,.7,1.][nivel("gatillo")])*(1.+[0.,.03,.04,.05,.06,.08][nivel("fuelle")]*int(p.get("arcade_fuelle",0))))
 p.arcade_ahorro=[0.,.2,.34,.47,.58,.67][nivel("sinfin")]
 p.arcade_velocidad=1.+[0.,.08,.14,.20][nivel("botas")]+.03*meta("piernas")
 p.arcade_dano=(1.+.03*meta("brazo"))*(1.75 if nivel("sangre")>0 else 1.)*(1.+[0.,.4,.75,1.1][nivel("agonia")] if p.hp<VIDA_BAJA else 1.)*(1.+[0.,.3,.5,.75][nivel("locura")] if d.caos_tiempo>0. else 1.)*(1.12 if bono("acero")>0 else 1.)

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
# Lo que gana la familia si coges esta: la carta lo cuenta, el resto lo descubres tú.
func aviso_familia(id:String)->String:
 if not CARTAS.has(id) or nivel(id)>0:return ""
 var f:String=CARTAS[id].familia;var n=juntas(f)+1
 if f=="comodin" or n not in [2,4]:return ""
 return "%d DE %s: %s"%[n,FAMILIAS[f].nombre,FAMILIAS[f].dos if n==2 else FAMILIAS[f].cuatro]
# --- Huecos y familias ------------------------------------------------------
static func tipo(id:String)->String:
 var c:Dictionary=CARTAS[id]
 return "pacto" if c.get("pacto",false) else ("arma" if c.get("arma",false) or c.get("evolucion",false) else "apoyo")
func huecos(que:String)->int:
 match que:
  "arma":return HUECOS+int(meta("mapas")>=1)
  "apoyo":return HUECOS+int(meta("mapas")>=2)
 return PACTOS
# Las dos mitades de una evolución ya no ocupan: sólo cuenta ella.
func fundida(id:String)->bool:
 return niveles.keys().any(func(ev):return id in CARTAS[ev].get("receta",[]))
func puestas(que:String)->Array:return niveles.keys().filter(func(id):return tipo(id)==que and not fundida(id))
func cabe(id:String)->bool:return nivel(id)>0 or CARTAS[id].has("receta") or puestas(tipo(id)).size()<huecos(tipo(id))
func juntas(familia:String)->int:return niveles.keys().filter(func(id):return CARTAS[id].familia==familia).size()
# 0, 1 con dos de la familia y 2 con cuatro.
func bono(familia:String)->int:
 var n=juntas(familia)
 return 2 if n>=4 else int(n>=2)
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
func lleva(ids:Array)->bool:return ids.any(func(id):return nivel(id)>0)
func disponibles(p)->Array:
 var ids:Array=abiertas.duplicate()
 for lista in [[SUELTAS,meta("cartas")],[TRATOS,meta("pactos")]]:
  for i in mini(lista[1],lista[0].size()):
   if lista[0][i] not in ids:ids.append(lista[0][i])
 return ids.filter(func(id):
  match int(CARTAS[id].get("pide",0)):
   1:if not p.owned&((1<<Arms.SHOTGUN)|(1<<Arms.DOBLE)):return false
   2:if not p.owned&((1<<Arms.BRUSH)|(1<<Arms.DESBROZADORA)):return false
   3:if not lleva(PRENDEN):return false
   4:if not lleva(REVIENTAN):return false
  return nivel(id)<CARTAS[id].texto.size() and cabe(id))
# Lo que ya llevas y lo de tu familia sale más: la build que buscas acaba llegando.
func peso(id:String)->float:
 var x=1.
 if nivel(id)>0:x+=.6
 var f:String=CARTAS[id].familia
 if f!="comodin":
  var n=juntas(f);x+=0. if n<1 else (.5 if n<2 else 1.2)
 if not pista(id).is_empty():x+=.8
 return x
func sacar(d,bolsa:Array)->String:
 var suma=0.
 for id in bolsa:suma+=peso(id)
 var tiro:float=d.rng.randf()*suma
 for i in bolsa.size():
  tiro-=peso(bolsa[i])
  if tiro<=0. or i==bolsa.size()-1:return bolsa.pop_at(i)
 return ""
func ofrecer(d,p):
 if not activa:return
 var bolsa=disponibles(p);var n=4 if meta("cuarta")>0 else 3
 oferta=[];var hay_pacto=false
 for id in CARTAS:
  if CARTAS[id].has("receta") and evolucion_lista(id) and oferta.size()<n:oferta.append(id)
 while oferta.size()<n and not bolsa.is_empty():
  var id:String=sacar(d,bolsa)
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
   if id=="traca":p.arcade_granadas+=n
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
  if id=="traca":p.arcade_granadas+=1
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
func factor_barril()->float:return 1.+nivel("barril")
func factor_credito()->float:return (1.+.07*meta("cepillo"))*(2. if nivel("prisa")>0 else 1.)
func tiempo_racha()->float:return [3.7,5.5,7.4,10.][nivel("fiesta")]*(1.5 if bono("racha")>0 else 1.)
func cada_caos()->int:return 6 if bono("racha")>1 else 8
func cura_remate()->int:return (25 if nivel("sed")>0 else 8+2*meta("botica"))+(4 if bono("sangre")>0 else 0)
# Con cuatro de Sangre se remata con más vida todavía en el cuerpo.
func vida_remate()->float:return 1.6 if bono("sangre")>1 else 1.
# Las explosiones se encolan: sólo unas pocas por paso y nunca una dentro de otra.
func explotar(at:Vector3,radio:float,dano:float):
 if cola.size()<MAX_COLA:poner(at,.03,radio,dano)
# Toda explosión propia pasa por aquí: la familia Pólvora la agranda y a veces la dobla.
# hiere: con el Pacto de la Mecha, las tuyas también te alcanzan.
func poner(at:Vector3,t:float,radio:float,dano:float,prende:=false,hiere:=true):
 var b=bono("polvora");reventadas+=1
 var x=(2. if b>1 and reventadas%5==0 else 1.)*(2. if nivel("estopin")>0 else 1.)
 var m=nivel("mecha")
 if m>0:
  x*=1.+[.05,.07,.09,.12,.15][m-1]*mini(cadena,CADENA_MAX);cadena+=1;cadena_t=CADENA
  if nivel("gran_traca")>0 and cadena%10==0 and traca_t<=0.:
   traca_t=GRAN_TRACA;cola.append({"p":at,"t":t+.18,"r":11.,"d":420.,"prende":false,"mia":true,"hiere":false})
 cola.append({"p":at,"t":t,"r":radio*(1.25 if b>0 else 1.),"d":dano*x,"prende":prende,"mia":true,"hiere":hiere})
# Direcciones añadidas de cada disparo, en radianes.
func abanico(gun:int)->Array:
 var r=[]
 if Arms.firearm(gun):
  tiro_fresco=fresca and bono("acero")>1;fresca=false
  for i in [0,1,2,3,4,6][nivel("abanico")]:r.append(.085*(1+i/2)*(1. if i%2==0 else -1.))
  if nivel("tracatra")>0 and gun!=Arms.LANZACOHETES:
   disparos+=1
   if disparos%6==0:
    for i in 11:r.append(TAU*(i+1)/12.)
 return r
# Factor propio de un golpe de arma; m es el multiplicador de debilidad.
func golpe(m:float)->float:return (1.+[0.,.25,.45,.65][nivel("ojo")] if m>=1.1 else 1.)*(3. if tiro_fresco else 1.)
func empujar(sim,e,gun:int,front:Vector3):
 if nivel("empujon")<1 or gun not in [Arms.SHOTGUN,Arms.DOBLE] or e.life<=0. or e.get("jefe_arcade",false):return
 var n=nivel("empujon")-1
 e.p=sim.level.slide(e.p,front*[.8,1.2,1.7][n]);e.delay=maxf(e.delay,[.5,.75,1.][n])
func remate(p,e):
 var n=nivel("polvora")
 if n>0:poner(e.get("p",p.p),.10,[3.2,4.2,5.2][n-1],[70.,90.,115.][n-1])
func baja(d,p,e):
 if not activa:return
 bajas+=1
 if bajas>=bajas_nivel(nivel_jugador):
  bajas-=bajas_nivel(nivel_jugador);nivel_jugador+=1;ganadas+=1
  if d.aviso<=0.:d.anuncio="¡NIVEL %d!  LA PRÓXIMA MEJORA VALE POR %d"%[nivel_jugador,1+ganadas+empuje];d.aviso=1.8
 if nivel("infierno")>0 and float(e.get("brasa",0.))>0.:balas.estalla_ardiendo(self,e)
 if nivel("vino")>0 and int(e.get("arcade_baja_arma",-1)) in [Arms.BRUSH,Arms.DESBROZADORA]:p.hp=mini(p.arcade_vida_max,p.hp+1+nivel("vino"))
 if nivel("racimo")>0:balas.racimo(self,e.get("p",p.p))
 cuenta+=1
 if nivel("cera")>0 and cuenta%[6,4,3][nivel("cera")-1]==0:poner(e.get("p",p.p),.14,3.,60.,true)
 if bono("fuego")>1 and float(e.get("brasa",0.))>0.:balas.heredar(e)
 if nivel("mar")>0:balas.avivar()
func petardo(at:Vector3):
 var n=nivel("traca")
 if n>0:poner(at,.38,5.,100. if n==1 else 200.)
 if n>2:poner(at,.76,5.5,200.)
func empieza_ola(p):
 if nivel("manto")>0:p.armour=mini(100,p.armour+10+10*nivel("manto"))
func superada(d,p):
 if not activa:return
 if nivel("despensa")>0:municion(p,[.34,.5,.8][nivel("despensa")-1])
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
 if en_aire and not aire and nivel("pisoton")>0:poner(p.p,0.,[4.5,5.5,7.][nivel("pisoton")-1],[90.,150.,240.][nivel("pisoton")-1],false,false)
 en_aire=aire
 balas.actualizar(sim,d,p,self,dt)
 traca_t=maxf(0.,traca_t-dt);cadena_t=maxf(0.,cadena_t-dt)
 if cadena_t<=0.:cadena=0
 if bono("acero")>1:vigilar_cargador(p)
 # Las que nazcan de estas esperan a la vuelta siguiente.
 var listas=[]
 for c in cola:
  c.t-=dt
  if c.t<=0. and listas.size()<POR_PASO:listas.append(c)
 for c in listas:cola.erase(c)
 for c in listas:
  if c.get("prende",false):balas.prender(self,sim,c.p,c.r)
  d.acciones.explotar(sim,d,p,c.p,c.r,c.d)
  if not c.get("mia",false):continue
  if nivel("metralla")>0:balas.esquirlas(sim,d,p,self,c.p)
  if nivel("estopin")>0 and c.hiere:
   for q in sim.players.values():
    if q.p.distance_to(c.p)<c.r*.6:castigo(sim,q,9,c.p)
# Lo que te haces tú mismo por un pacto duele, pero nunca es lo que te mata.
static func castigo(sim,q,dano:int,de:Vector3):
 var dir:Vector3=de-q.p
 if q.hp>1:sim.wound(q,mini(dano,q.hp-1),dir if dir.length_squared()>.01 else Vector3.UP)
# Recargar deja lista la primera bala: basta ver que el cargador ha subido.
func vigilar_cargador(p):
 var hay:int=int(p.get("mag",0))+int(p.get("tube",0))+int(p.get("rifle",0))
 if p.gun<p.arcade_cargas.size():hay+=int(p.arcade_cargas[p.gun])
 if p.gun==arma_antes and hay>balas_antes:fresca=true
 elif p.gun!=arma_antes:fresca=false
 arma_antes=p.gun;balas_antes=hay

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
 activa=true;cola=[];en_aire=false;cadena=0;cadena_t=0.;traca_t=0.;p.arcade_fuelle=0
 antigua=s.is_empty() or s.antigua
 niveles=s.get("niveles",{}).duplicate();oferta=s.get("oferta",[]).duplicate();compras=s.get("compras",{}).duplicate()
 tiradas=s.get("tiradas",0);angel=s.get("angel",false);cuenta=s.get("cuenta",0);extra=s.get("extra",0);empuje=s.get("empuje",0);bajas=s.get("bajas",0);ganadas=0;nivel_jugador=s.get("nivel",1);disparos=0;cambio=false;balas.limpiar();mejora.limpiar()
 aplicar(d,p)

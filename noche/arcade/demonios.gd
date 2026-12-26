extends RefCounted
# Especies exclusivas del arcade. k conserva el contrato de la IA original;
# las propiedades separadas describen su tamaño y comportamiento ficticios.
# Únicamente los diseños propios de Andújar. Los sprites externos anteriores
# quedan fuera del elenco activo, también si se instaló un PK3 privado.
const ROOT_PROPIO="res://noche/arcade/recursos_propios/"
const Suave=preload("res://noche/arcade/suavizado.gd")
const Caida=preload("res://noche/arcade/caida.gd")
const Bordes=preload("res://noche/arcade/bordes.gd")
const Clan=preload("res://noche/cofradia.gd")
const Cuadrilla=preload("res://noche/arcade/cuadrilla.gd")
const Behavior=preload("res://noche/conducta.gd")
const ESPECIES={
 "romero":{"nombre":"ROMERO INFERNAL","ola":1,"k":0,"hp":64,"alto":2.14,"radio":.42,"vel":2.80,"lanz":true,"alcance":15.,"hold":7.5,"cd":2.55,"bolt":4,"dmg":11},
 "romera":{"nombre":"ROMERA INFERNAL","ola":2,"k":1,"hp":76,"alto":2.02,"radio":.40,"vel":3.25,"lanz":true,"alcance":16.,"hold":8.,"cd":2.48,"bolt":5,"dmg":13},
 "cofrade":{"nombre":"COFRADE INFERNAL","ola":4,"k":2,"hp":125,"alto":2.52,"radio":.54,"vel":2.35,"lanz":true,"alcance":16.,"hold":9.,"cd":3.10,"bolt":4,"dmg":18},
 "caballo":{"nombre":"CORCEL DEL INFIERNO","ola":6,"k":3,"hp":100,"alto":2.62,"radio":.68,"vel":4.45,"lanz":true,"alcance":10.5,"hold":3.2,"cd":2.75,"bolt":4,"dmg":16},
 "paloma":{"nombre":"PALOMA INFERNAL","ola":3,"k":5,"hp":36,"alto":.98,"radio":.36,"vel":4.85,"lanz":true,"alcance":12.,"hold":5.0,"cd":2.25,"bolt":5,"dmg":8,"flota":1.55},
 "cofrade_maza":{"nombre":"COFRADE DE LA MAZA","ola":7,"k":2,"hp":235,"alto":2.84,"radio":.67,"vel":1.85,"lanz":false,"alcance":3.0,"hold":1.35,"cd":2.85,"bolt":-1,"dmg":24,"maza":true},
 "nazareno_fuego":{"nombre":"NAZARENO DEL FUEGO","ola":4,"k":2,"hp":130,"alto":2.6,"radio":.52,"vel":2.5,"lanz":false,"alcance":3.3,"hold":1.45,"cd":3.25,"bolt":-1,"dmg":19,"especial":true,"maza":true,"radio_golpe":2.85,"radio_barrido":3.4,"windup":.88},
 "tamborilero_animas":{"nombre":"TAMBORILERO DE LAS ÁNIMAS","ola":5,"k":0,"hp":115,"alto":2.45,"radio":.62,"vel":2.4,"lanz":true,"alcance":17.,"hold":10.,"cd":3.6,"bolt":4,"dmg":11,"especial":true,"rafaga":3,"windup":.88,"release":.45},
 "portador_trono":{"nombre":"PORTADOR DEL TRONO","ola":10,"k":2,"hp":360,"alto":3.35,"radio":.95,"vel":2.15,"lanz":false,"alcance":4.3,"hold":2.1,"cd":3.15,"bolt":-1,"dmg":27,"especial":true,"boss_only":true,"maza":true,"radio_golpe":3.8,"radio_barrido":4.6,"windup":1.05},
 "cantora_saetas":{"nombre":"CANTORA DE SAETAS","ola":7,"k":5,"hp":90,"alto":2.0,"radio":.62,"vel":3.2,"lanz":true,"alcance":16.,"hold":8.5,"cd":3.1,"bolt":5,"dmg":10,"flota":1.1,"especial":true,"rafaga":3,"windup":.78,"release":.43},
 "borracha_infernal":{"nombre":"BORRACHA INFERNAL","ola":5,"k":1,"hp":92,"alto":2.12,"radio":.45,"vel":3.35,"lanz":true,"alcance":12.,"hold":3.4,"cd":2.6,"bolt":4,"dmg":12,"especial":true,"rafaga":1,"windup":.74,"release":.46},
 "demonio_alada":{"nombre":"LA INCENSARIA ALADA","ola":9,"k":5,"hp":135,"alto":2.35,"radio":.62,"vel":3.05,"lanz":true,"alcance":18.,"hold":10.5,"cd":3.8,"bolt":5,"dmg":15,"flota":1.45,"especial":true,"rafaga":2,"windup":.98,"release":.56},
 "mayordomo_caos":{"nombre":"MAYORDOMO DEL CAOS","ola":9,"k":2,"hp":200,"alto":2.8,"radio":.65,"vel":1.8,"lanz":false,"alcance":3.5,"hold":1.45,"cd":3.3,"bolt":-1,"dmg":24,"especial":true,"maza":true,"radio_golpe":3.1,"radio_barrido":3.7,"windup":.95},
 "virgen_noche":{"nombre":"LA FALSA VIRGEN","ola":20,"k":2,"hp":450,"alto":3.8,"radio":.9,"vel":1.65,"lanz":true,"alcance":20.,"hold":10.,"cd":2.8,"bolt":5,"dmg":16,"especial":true,"boss_only":true,"rafaga":5,"windup":1.05,"release":.60},
 "herrero_yunque":{"nombre":"HERRERO DEL YUNQUE","ola":10,"k":2,"hp":175,"alto":2.7,"radio":.65,"vel":2.05,"lanz":false,"alcance":3.3,"hold":1.45,"cd":3.3,"bolt":-1,"dmg":23,"especial":true,"maza":true,"radio_golpe":3.1,"radio_barrido":3.7,"windup":.95},
 "puntero_cruz":{"nombre":"PUNTERO DE LA CRUZ","ola":11,"k":0,"hp":140,"alto":2.85,"radio":.5,"vel":2.75,"lanz":false,"alcance":3.5,"hold":1.5,"cd":2.9,"bolt":-1,"dmg":21,"especial":true,"maza":true,"radio_golpe":2.9,"radio_barrido":3.5,"windup":.85},
 # Leyendas de Andújar: sólo jefes y con su propia conducta (leyendas.gd).
 "nodriza":{"nombre":"NODRIZA DE LA CASA CUNA","ola":99,"k":2,"hp":300,"alto":3.5,"radio":.80,"vel":2.5,"lanz":true,"alcance":19.,"hold":8.,"cd":2.,"bolt":4,"dmg":11,"flota":.18,"especial":true,"boss_only":true,"leyenda":true},
 "serpiente":{"nombre":"SERPIENTE DE LA JUDERÍA","ola":99,"k":3,"hp":300,"alto":3.6,"radio":1.05,"vel":3.1,"lanz":true,"alcance":18.,"hold":4.5,"cd":2.,"bolt":5,"dmg":13,"especial":true,"boss_only":true,"leyenda":true},
 "comediante":{"nombre":"COMEDIANTE APESTADO","ola":99,"k":2,"hp":300,"alto":3.4,"radio":.80,"vel":3.0,"lanz":true,"alcance":18.,"hold":6.,"cd":2.,"bolt":4,"dmg":11,"especial":true,"boss_only":true,"leyenda":true},
 "atlante":{"nombre":"ATLANTE DE DON GOME","ola":99,"k":2,"hp":300,"alto":4.0,"radio":.95,"vel":2.2,"lanz":true,"alcance":20.,"hold":2.4,"cd":2.,"bolt":4,"dmg":17,"especial":true,"boss_only":true,"leyenda":true},
 "decapitado":{"nombre":"DECAPITADO DEL ALCÁZAR","ola":99,"k":2,"hp":300,"alto":3.75,"radio":.82,"vel":2.8,"lanz":true,"alcance":17.,"hold":2.8,"cd":2.,"bolt":4,"dmg":15,"especial":true,"boss_only":true,"leyenda":true},
 "egilona":{"nombre":"EGILONA","ola":99,"k":2,"hp":200,"alto":3.35,"radio":.80,"vel":2.3,"lanz":true,"alcance":18.,"hold":10.,"cd":2.,"bolt":5,"dmg":11,"flota":.18,"especial":true,"boss_only":true,"leyenda":true},
 "bruja":{"nombre":"BRUJA DE ANDÚJAR","ola":99,"k":2,"hp":300,"alto":3.3,"radio":.80,"vel":2.9,"lanz":true,"alcance":18.,"hold":7.5,"cd":2.,"bolt":5,"dmg":12,"especial":true,"boss_only":true,"leyenda":true},
 "olivo":{"nombre":"BANDOLERO DEL OLIVO","ola":99,"k":2,"hp":300,"alto":4.5,"radio":1.05,"vel":2.1,"lanz":true,"alcance":18.,"hold":5.,"cd":2.,"bolt":4,"dmg":13,"especial":true,"boss_only":true,"leyenda":true},
 "compania":{"nombre":"SANTA COMPAÑA DEL ALTOZANO","ola":99,"k":2,"hp":300,"alto":4.1,"radio":.85,"vel":2.4,"lanz":true,"alcance":19.,"hold":5.5,"cd":2.,"bolt":5,"dmg":12,"especial":true,"boss_only":true,"leyenda":true},
 # La que la sigue también anda suelta por la romería.
 "anima":{"nombre":"ÁNIMA EN PENA","ola":8,"k":0,"hp":60,"alto":2.45,"radio":.45,"vel":2.7,"lanz":true,"alcance":15.,"hold":6.5,"cd":2.9,"bolt":5,"dmg":10,"flota":.22,"especial":true,"windup":.80},
 # Sólo donde hay muro sobre la lava (trepador.gd): no entra en la horda común.
 "trepador":{"nombre":"TREPADOR DEL BARRANCO","ola":99,"k":0,"hp":70,"alto":1.80,"radio":.50,"vel":3.6,"lanz":false,"alcance":2.1,"hold":1.35,"cd":2.3,"bolt":-1,"dmg":11},
 # El mismo, a lo grande y con el fuego azul: sale de uno en uno.
 "trepador_mayor":{"nombre":"TREPADOR MAYOR","ola":99,"k":0,"hp":290,"alto":2.75,"radio":.74,"vel":3.1,"lanz":false,"alcance":2.1,"hold":1.35,"cd":2.6,"bolt":-1,"dmg":17,"azul":true},
 # La cuadrilla de La Subida (cuadrilla.gd).
 "tonelero":{"nombre":"TONELERO DEL INFIERNO","ola":99,"k":2,"hp":190,"alto":2.55,"radio":.66,"vel":2.2,"lanz":true,"alcance":17.,"hold":9.,"cd":3.1,"bolt":4,"dmg":14,"especial":true,"windup":1.0,"release":.55},
 "carretero":{"nombre":"CARRETERO DE LA RUEDA","ola":99,"k":2,"hp":230,"alto":2.75,"radio":.72,"vel":2.2,"lanz":false,"alcance":3.2,"hold":1.4,"cd":2.9,"bolt":-1,"dmg":19,"especial":true,"maza":true,"radio_golpe":2.7,"radio_barrido":3.3,"windup":.85},
 "jabali":{"nombre":"JABALÍ DEL INFIERNO","ola":99,"k":3,"hp":120,"alto":1.95,"radio":.74,"vel":4.2,"lanz":false,"alcance":2.1,"hold":1.5,"cd":2.6,"bolt":-1,"dmg":15,"especial":true},
 "fogonero":{"nombre":"EL FOGONERO","ola":99,"k":2,"hp":300,"alto":4.3,"radio":.98,"vel":2.3,"lanz":true,"alcance":20.,"hold":3.4,"cd":2.,"bolt":4,"dmg":14,"especial":true,"boss_only":true,"leyenda":true}
}
const ELITES={5:"nazareno_fuego",10:"portador_trono",15:"mayordomo_caos",20:"virgen_noche"}
# Metros por ciclo completo de marcha en quienes tienen cuatro poses. Con los
# 0,64 m comunes, el corcel pasaba 28 poses por segundo y parecía temblar.
# Cómo anda cada demonio con un único dibujo de marcha: tipo, cadera, recorrido
# y anchura. Los tipos están explicados en marcha.gdshaderinc.
const PIERNAS=1
const PERFIL=2
const TUNICA=3
const PATAS=4
const ALAS=5
const PORTE={
 "borracha_infernal":[PIERNAS,.62,.15,.24],"cofrade_maza":[PIERNAS,.60,.13,.24],
 "tamborilero_animas":[PIERNAS,.66,.14,.20],"puntero_cruz":[PIERNAS,.68,.15,.16],
 "herrero_yunque":[PIERNAS,.62,.12,.24],"portador_trono":[PIERNAS,.58,.13,.60],
 "nazareno_fuego":[TUNICA,.56,.055,.11],"mayordomo_caos":[TUNICA,.62,.05,.20],
 "virgen_noche":[PATAS,.80,.22,.60],"cantora_saetas":[ALAS,.60,.13,.45],
 "nodriza":[TUNICA,.60,.05,.18],"egilona":[TUNICA,.62,.05,.22],"serpiente":[TUNICA,.35,.03,.50],
 "atlante":[PIERNAS,.62,.12,.24],"decapitado":[PIERNAS,.72,.12,.18],"comediante":[PIERNAS,.70,.12,.20],
 "bruja":[TUNICA,.55,.05,.16],"olivo":[PIERNAS,.50,.10,.34],"compania":[TUNICA,.62,.05,.18],"trepador":[PATAS,.62,.10,.50],"trepador_mayor":[PATAS,.62,.10,.50],"tonelero":[PIERNAS,.66,.12,.22],"carretero":[PIERNAS,.68,.12,.24],"jabali":[PATAS,.52,.12,.45],"fogonero":[PIERNAS,.64,.10,.24],"anima":[TUNICA,.62,.05,.18]}
# Cuánto se junta la zancada vista de perfil.
const CIERRE=.75
# Último fotograma de caída que se enseña a un jefe derribado: del siguiente ya
# no se levantaría nadie.
const DERRIBO={"nazareno_fuego":2,"tamborilero_animas":2,"virgen_noche":1,"portador_trono":1,"mayordomo_caos":1,"nodriza":1,"serpiente":4,"atlante":1,"decapitado":3,"egilona":1,"comediante":4,"bruja":0,"olivo":1,"compania":3,"fogonero":1}
const ZANCADA={"romero":1.15,"romera":1.25,"cofrade":1.1,"caballo":2.0,"jabali":3.0}
# Láminas dibujadas a otra escala que la de marcha: el Mayordomo encogía un
# cuarto cada vez que atacaba o recibía un golpe.
const ESCALA_POSE={"mayordomo_caos":{"ACCION":1.30}}
# Paso de quienes sólo tienen un dibujo de marcha, en fracción de su altura.
const PASO_ALTO=.026
const PASO_LADO=.030
# Metros que el cuerpo recula al preparar, avanza al golpear y acusa al disparar.
const RECULA=.10
const EMBISTE=.26
const RETROCESO=.09
const FASE_POR_METRO=4.2 # la de Behavior.walk_cycle
const MAZA_WINDUP=.78
const MAZA_RELEASE=.42
const MAZA_MAX_VIVOS=2
const MAZA_MAX_OLA=2
const GIRO_COLGADO=.38
const MAX_CADAVERES=36
const MAX_CENIZAS=8
const DURACION_CENIZA=2.2
const DURACION_MUERTE=1.70
var manifest:Dictionary={}
var raiz_recursos:=ROOT_PROPIO
static var cache:Dictionary={}
var cola_precarga:Array[Dictionary]=[]
var siguiente_precarga:=0
var ms_precarga_inicial:=0.0
var vistos:Dictionary={}
var maza_ola=-1
var maza_apariciones=0

var cadaveres:Array[Sprite3D]=[]
var muertes:Array=[]
var orden_muerte:=0
var raiz:Node3D
func cargar():
 manifest.clear();fichas.clear();vistos.clear();maza_ola=-1;maza_apariciones=0
 for alias in ESPECIES:
  var path=ROOT_PROPIO+alias+".json"
  if not FileAccess.file_exists(path):continue
  var raw=JSON.parse_string(FileAccess.get_file_as_string(path))
  if hoja_direccional(raw):manifest[alias]=raw
 preparar_cola_precarga()

# Una hoja frontal o un recorte incompleto no puede entrar en la horda.
func hoja_direccional(raw)->bool:
 if not raw is Dictionary:return false
 var files:Dictionary=raw.get("files",{})
 var states:Dictionary=raw.get("states",{})
 var frames:Dictionary=raw.get("frames",{})
 if files.is_empty() or states.get("walk",[]).is_empty() or states.get("attack",[]).is_empty():return false
 for estado in ["walk","idle","attack","attack_alt","attack_sweep"]:
  for frame in states.get(estado,[]):
   var opciones:Dictionary=frames.get(frame,{})
   for ang in range(1,9):
    var ref:Dictionary=opciones.get(str(ang),{})
    if not files.has(ref.get("name","")):return false
 for item in files.values():
  if not ResourceLoader.exists(ROOT_PROPIO+str(item.file),"Texture2D"):return false
 return true

func nombre(alias:String)->String:
 return ESPECIES.get(alias,{}).get("nombre",alias)

# Desde la ola 15 el número de enemigos ya no crece: lo que cambia es la mezcla.
static func frecuencia_especial(ronda:int)->float:return .28+.03*clampi(ronda-14,0,6)

# Al continuar una partida, las especies de oleadas superadas ya se
# presentaron: la siguiente vuelve a la mezcla normal y sólo estrena las suyas.
func dar_por_vistas(ola:int):
 for alias in ESPECIES:
  if ESPECIES[alias].ola<=ola:vistos[alias]=true

func elegir(ronda:int,pendientes:int,rng:RandomNumberGenerator,elite:bool,pesados=0)->String:
 if manifest.is_empty():return ""
 if elite:
  var especial:String=ELITES.get(ronda,"")
  if manifest.has(especial):return especial
  var elegido="romero" if ronda%10==5 else "romera"
  if ronda<15:elegido="cofrade" if ronda>=4 else "romero"
  if manifest.has(elegido):return elegido
  for a in ["romero","romera","cofrade","caballo"]:
   if manifest.has(a):return a
  return ""
 # Pesado independiente: garantiza su presentación en la ola 7 y un máximo
 # de dos apariciones por ola y dos vivos. No entra en la rotación de jefes.
 if maza_ola!=ronda:maza_ola=ronda;maza_apariciones=0
 if manifest.has("cofrade_maza") and ronda>=ESPECIES.cofrade_maza.ola and pesados<MAZA_MAX_VIVOS and maza_apariciones<MAZA_MAX_OLA:
  if not vistos.has("cofrade_maza") or pendientes%23==0:
   vistos["cofrade_maza"]=true;maza_apariciones+=1;return "cofrade_maza"
 var opciones:Array=[]
 var especiales:Array=[]
 for alias in ESPECIES:
  if alias=="cofrade_maza" or not manifest.has(alias) or ESPECIES[alias].ola>ronda or ESPECIES[alias].get("boss_only",false):continue
  if not vistos.has(alias):
   vistos[alias]=true;return alias
  if ESPECIES[alias].get("especial",false):especiales.append(alias)
  else:opciones.append(alias)
 if not especiales.is_empty() and rng.randf()<frecuencia_especial(ronda):return especiales[rng.randi_range(0,especiales.size()-1)]
 # Todos los actores normales usan la misma dirección artística.
 if opciones.is_empty():return ""
 return opciones[rng.randi_range(0,opciones.size()-1)]
func configurar(e,alias:String,ronda:int):
 var row=ESPECIES[alias]
 e.brutal=alias
 e.brutal_altura=row.alto
 e.brutal_radio=row.radio
 e.brutal_velocidad=row.vel
 e.brutal_alcance=row.alcance
 e.brutal_hold=row.hold
 e.brutal_cd=row.cd
 e.brutal_bolt=row.bolt
 e.brutal_proyectil={"romero":0,"romera":1,"cofrade":4,"caballo":7,"paloma":8,"tamborilero_animas":6,"cantora_saetas":2,"borracha_infernal":0,"demonio_alada":0,"virgen_noche":0,"anima":19}.get(alias,0)
 e.brutal_dmg=ceili(row.dmg*minf(1.50,1.10+.025*ronda))
 e.brutal_flota=row.get("flota",0.)
 e.brutal_rumbo=Vector3.BACK
 e.brutal_cadaver=false
 e.lanzador_arcade=row.lanz
 e.life=roundi(row.hp*minf(1.7,.70+.045*ronda))
 e.arcade_especial=row.get("especial",false)
 e.brutal_maza=row.get("maza",false)
 e.brutal_rafaga=row.get("rafaga",1)
 e.brutal_windup=row.get("windup",.78)
 e.brutal_release=row.get("release",.23)
 e.especial_alt=false;e.especial_secuencia=0
 e.erase("ley");e.erase("pose_ley");Cuadrilla.ficha(e)
 if e.brutal_maza:
  e.maza_tipo=0;e.maza_secuencia=0;e.maza_rumbo=Vector3.BACK

# La maza cambia de modo al comenzar cada nuevo ataque, no durante su fase.
# El rumbo queda fijado al avisar: salir del arco, alejarse o cubrirse evita daño.
func preparar_maza(e,target:Dictionary,dt:float)->int:
 if e.charge>0.:
  e.charge=maxf(0.,e.charge-dt)
  if e.charge>0.:return 1
  e.delay=e.brutal_cd;e.release=MAZA_RELEASE
  return 2
 if e.release>0.:return 1
 if target.is_empty() or e.delay>0. or (e.flash>0. and not Behavior.firme(e)) or e.p.distance_to(target.p)>e.brutal_alcance:return 0
 var rumbo:Vector3=target.p-e.p;rumbo.y=0.
 if rumbo.length_squared()<.001:return 0
 e.maza_rumbo=rumbo.normalized();e.brutal_rumbo=e.maza_rumbo
 e.maza_tipo=e.maza_secuencia%2;e.maza_secuencia+=1
 e.charge=e.get("brutal_windup",MAZA_WINDUP);e.aim=target.p+Vector3.UP*1.08
 return 1

func radio_maza(e)->float:
 var row:Dictionary=ESPECIES.get(e.get("brutal",""),{})
 return row.get("radio_barrido",3.0) if e.get("maza_tipo",0)==1 else row.get("radio_golpe",2.35)

func golpe_maza(sim,d,e,target):
 var barrido=e.get("maza_tipo",0)==1
 var radio:float=radio_maza(e)
 var origen:Vector3=e.p
 var rumbo:Vector3=e.get("maza_rumbo",Vector3.BACK)
 # Efecto visual en el pool común; sin luz, sin partículas ni proyectiles.
 d.resaca.fx(origen+rumbo*.7 if barrido else origen,origen,Color("#ff963e") if barrido else Color("#ff5a37"),radio)
 if not barrido:d.resaca.area.impacto(e.id,origen,radio)
 if target==null:return
 var delta:Vector3=target.p-origen
 if absf(delta.y)>.95:return
 delta.y=0.
 if delta.length()>radio:return
 if barrido and delta.length_squared()>.01 and delta.normalized().dot(rumbo)<.25:return
 if not sim.level.visible(origen+Vector3.UP*.8,target.p+Vector3.UP*.7):return
 if target.has("life"):
  if sim.players.has(1):d.resaca.dano(sim,d,sim.players[1],target,e.brutal_dmg,-1,false,true)
 else:sim.wound(target,e.brutal_dmg if not barrido else maxi(1,e.brutal_dmg-4),origen-target.p)

func textura(alias:String,nombre:String)->Texture2D:
 var k=ROOT_PROPIO+alias+"/"+nombre
 if cache.has(k):return cache[k]
 var item:Dictionary=manifest[alias].files[nombre]
 var tex:Texture2D
 var path=ROOT_PROPIO+str(item.file)
 if ResourceLoader.exists(path,"Texture2D"):tex=ResourceLoader.load(path,"Texture2D")
 if tex!=null:cache[k]=tex
 return tex
# Cargar sólo la primera oleada antes de mostrar la portada. Las demás
# texturas permanecen sin materializar mientras aún no son necesarias.
func preparar_cola_precarga():
 cola_precarga.clear();siguiente_precarga=0
 var orden=manifest.keys()
 orden.sort_custom(func(a,b):return int(ESPECIES[a].ola)<int(ESPECIES[b].ola))
 for alias in orden:
  if ESPECIES[alias].ola>=99:continue # Las leyendas se encolan solas cuando les toca.
  for frame in manifest[alias].files:
   if not cache.has(ROOT_PROPIO+alias+"/"+frame):
    cola_precarga.append({"alias":alias,"frame":frame,"ola":ESPECIES[alias].ola})
func precargar_inicial():
 var inicio=Time.get_ticks_usec()
 while siguiente_precarga<cola_precarga.size() and int(cola_precarga[siguiente_precarga].ola)<=1:
  var row=cola_precarga[siguiente_precarga];textura(row.alias,row.frame);siguiente_precarga+=1
 ms_precarga_inicial=(Time.get_ticks_usec()-inicio)/1000.
 print("ARCADE PRECARGA · primera oleada ",siguiente_precarga," de ",cola_precarga.size()," texturas nuevas · ",snappedf(ms_precarga_inicial,.1)," ms")
# Una textura (a lo sumo dos en portada/intermedio), próximas dos oleadas.
# Nunca carga la cola completa durante una horda. Si un enemigo se muestra
# antes de su turno, textura() garantiza la carga puntual y conserva el caché.
func precargar_paso(ola:int,cap:=1,presupuesto_usec:=1400)->int:
 var inicio=Time.get_ticks_usec()
 var hechas=0
 while siguiente_precarga<cola_precarga.size() and hechas<cap:
  var row=cola_precarga[siguiente_precarga]
  if int(row.ola)>ola:break
  siguiente_precarga+=1
  if cache.has(ROOT_PROPIO+row.alias+"/"+row.frame):continue
  textura(row.alias,row.frame);hechas+=1
  if Time.get_ticks_usec()-inicio>=presupuesto_usec:break
 return hechas
# Suelta las láminas de quien ya no va a salir. Si hay un cadáver a la vista,
# conserva la suya hasta que se retire.
func olvidar(alias:String):
 if not manifest.has(alias):return
 for frame in manifest[alias].files:cache.erase(ROOT_PROPIO+alias+"/"+frame)
 fichas.erase(alias)
func precargar():
 # Ruta explícita de auditoría de la integridad de todas las imágenes.
 for alias in manifest:
  for frame in manifest[alias].files:textura(alias,frame)
 siguiente_precarga=cola_precarga.size()
# Cada pose y ángulo se resuelve una sola vez: textura, recorte y anclaje no
# cambian durante la partida. Se comparten; quien las lea no debe editarlas.
const VISTAS=["0","1","2","3","4","5","6","7","8"]
var fichas:Dictionary={}
func resolver_ficha(alias:String,data:Dictionary,frame:String,ang:int)->Dictionary:
 var opciones:Dictionary=data.frames[frame]
 var elegido=opciones.get("0",opciones.get(VISTAS[ang],opciones.get("1",opciones.values()[0])))
 var item:Dictionary=data.files[elegido.name]
 var tex=textura(alias,elegido.name)
 if tex==null:return {}
 var ajuste=1.
 for prefijo in ESCALA_POSE.get(alias,{}):
  if frame.begins_with(prefijo):ajuste=ESCALA_POSE[alias][prefijo]
 # Quien mezcla poses de carrera con vistas de un solo dibujo mueve las piernas en éstas.
 var solo:bool=data.states.walk.size()==1 and data.states.keys().any(func(s):return str(s).begins_with("walk") and frame in data.states[s]) or data.get("mixta",false) and frame in data.states.walk and str(elegido.name).begins_with("VISTA")
 return {"tex":tex,"item":item,"flip":elegido.flip,"ref":float(data.ref)/ajuste,"zancada":float(ZANCADA.get(alias,.68*float(ESPECIES[alias].alto) if ESPECIES.has(alias) else 1.2)),"porte":porte(alias,ang) if solo else Vector4.ZERO,"eje":clampf(item.ox/item.w,0.,1.),"frame":frame,"angulo":ang,
  "region":Rect2(0,0,item.w,item.h),"offset":Vector2((item.w*.5-item.ox)*(-1. if elegido.flip else 1.),0.),
  "pie":item.oy-item.h*.5,"una_marcha":data.states.walk.size()==1 or solo}

# De perfil las piernas se cruzan; cuadrúpedos, túnicas, patas y alas no.
func porte(alias:String,ang:int)->Vector4:
 var row:Array=PORTE.get(alias,[])
 if row.is_empty():return Vector4.ZERO
 if row[0]==PIERNAS and ang in [3,7] and alias!="portador_trono":return Vector4(PERFIL,CIERRE,.085 if alias=="puntero_cruz" else .5,row[1])
 return Vector4(row[0],row[2],row[3],row[1])

func info_frame(e,cam:Vector3,reloj:float,final=false)->Dictionary:
 var f=ficha(e,cam,reloj,final)
 if f.is_empty():return {}
 return {"tex":f.tex,"item":f.item,"flip":f.flip,"escala":float(e.brutal_altura)/f.ref,"frame":f.frame,"angulo":f.angulo}

func ficha(e,cam:Vector3,reloj:float,final=false)->Dictionary:
 var alias:String=e.get("brutal","")
 if not manifest.has(alias):return {}
 var data:Dictionary=manifest[alias]
 var estado="walk"
 var fase=0.
 if final or e.life<=0:
  estado="death"
  var avance=clampf(e.get("fase_muerte_visual",1.-e.dead/1.05),0.,.999)
  # Reacción inmediata, asentamiento más pausado; todas las poses reales
  # siguen presentes y la duración total/retirada de cenizas no cambia.
  fase=1. if final else 1.-pow(1.-avance,1.30)
  if not final and e.get("aguarda_golpe",false) and not data.states.get("pain",[]).is_empty():estado="pain";fase=0.
 elif e.get("jefe_stun",0.)>0.:
  estado="death"
  var duracion:float=e.get("jefe_stun_total",2.6)
  var tiempo:float=clampf(duracion-e.jefe_stun,0.,duracion)
  var tramo:float=smoothstep(0.,.65,tiempo)*(1.-smoothstep(duracion-.95,duracion,tiempo))
  # Sólo se usan los primeros fotogramas de caída; jamás los de ceniza.
  var ultimo:int=mini(int(data.states.death.size())-1,DERRIBO.get(alias,maxi(1,int(data.states.death.size())-4)))
  fase=(float(roundi(tramo*ultimo))+.25)/float(data.states.death.size())
 elif e.get("pose_ley","")!="":estado="ley"
 elif e.get("trepa_pose",-1)>=0:estado="trepa";fase=(int(e.trepa_pose)+.5)/8.
 elif e.release>0. or (e.charge>0. and (e.flash<=0. or Behavior.firme(e))):
  estado="attack"
  # Cinco poses dibujadas: preparar, apuntar, fogonazo, retroceso, recuperar.
  # El fogonazo coincide con el release real de la simulación y no la carga.
  if e.release>0.:fase=.5 if e.release>.16 else (.7 if e.release>.07 else .95)
  else:fase=.1 if e.charge>.22 else .3
  if e.get("brutal_maza",false):
   if e.get("maza_tipo",0)==1:
    if data.states.has("attack_sweep"):estado="attack_sweep"
    elif data.states.has("attack_alt"):estado="attack_alt"
   fase=lerpf(.50,.99,1.-clampf(e.release/MAZA_RELEASE,0.,1.)) if e.release>0. else lerpf(.03,.41,1.-clampf(e.charge/e.get("brutal_windup",MAZA_WINDUP),0.,1.))
  elif e.get("arcade_especial",false):
   if e.get("especial_alt",false) and data.states.has("attack_alt"):estado="attack_alt"
   fase=lerpf(.42,.99,1.-clampf(e.release/e.brutal_release,0.,1.)) if e.release>0. else lerpf(.03,.40,1.-clampf(e.charge/e.brutal_windup,0.,1.))
 elif e.flash>0.:
  estado="pain";fase=1.-clampf(e.flash/.12,0.,.999)
 elif alias in ["paloma","cantora_saetas","demonio_alada"]:fase=fposmod(reloj*2.7+float(e.id)*.19,1.)
 elif e.stride>.001:fase=fposmod(e.phase/(FASE_POR_METRO*float(ZANCADA.get(alias,.6435))),1.)
 elif data.states.has("idle"):estado="idle"

 if e.has("gremio") and e.brutal=="carretero" and e.gremio.rueda<=0. and data.states.has(estado+"_solo"):estado+="_solo"
 # Hay jefes que cambian de aspecto con cada fase.
 elif e.has("ley") and estado in ["walk","idle"] and int(e.get("jefe_fase",0))>0 and data.states.has("walk_%d"%mini(2,int(e.jefe_fase))):estado="walk_%d"%mini(2,int(e.jefe_fase))
 elif estado=="death" and e.has("colgado") and data.states.has("death_muro"):estado="death_muro"
 var sec:Array=data.states.get(estado,[]) if estado!="ley" else [e.pose_ley]
 if sec.is_empty():sec=data.states.walk
 var frame:String=sec[clampi(int(fase*sec.size()),0,sec.size()-1)]
 var ang=1
 if not estado.begins_with("death"):
  var rumbo:Vector3=e.get("brutal_rumbo",Vector3.BACK)
  var hacia=cam-e.p
  var a=Vector2(rumbo.x,rumbo.z);var b=Vector2(hacia.x,hacia.z)
  if a.length_squared()>.001 and b.length_squared()>.001:
   # En la frontera entre dos vistas se queda la que ya se veía.
   var giro:float=a.angle_to(b)/(TAU/8.);var vista:float=e.get("vista",INF)
   if vista==INF or absf(wrapf(giro-vista,-4.,4.))>.62:vista=roundi(giro);e.vista=vista
   ang=1+posmod(int(vista),8)
 var poses=fichas.get(alias)
 if poses==null:poses={};fichas[alias]=poses
 var angulos=poses.get(frame)
 if angulos==null:
  angulos=[];angulos.resize(VISTAS.size());poses[frame]=angulos
 var f=angulos[ang]
 if f==null:
  f=resolver_ficha(alias,data,frame,ang)
  # Una textura ausente se vuelve a intentar, como antes.
  if not f.is_empty():angulos[ang]=f
 return f

# Desplaza el dibujo, nunca al enemigo: choques, puntería y daño no lo ven.
# Se llega a cada gesto poco a poco, así que cambiar de estado no da saltos.
func gesto(e,info:Dictionary,cam:Vector3,reloj:float)->Vector3:
 var dt:float=clampf(reloj-float(e.get("gesto_reloj",reloj)),0.,.1)
 e.gesto_reloj=reloj
 var quieto:bool=e.get("jefe_stun",0.)>0.
 var libre:bool=not quieto and e.flash<=0. and e.charge<=0. and e.release<=0.
 var vuela:bool=e.get("brutal_flota",0.)>.1
 var paso:float=move_toward(float(e.get("gesto_paso",0.)),1. if info.una_marcha and libre and (vuela or e.stride>.001) else 0.,dt*6.)
 e.gesto_paso=paso
 var meta=0.;var prisa=1.2
 if not quieto and e.release>0.:
  meta=EMBISTE if e.get("brutal_maza",false) or e.get("brutal_bolt",0)<0 else -RETROCESO
  prisa=2.6
 elif not quieto and e.charge>0.:meta=-RECULA;prisa=.35
 var empuje:float=move_toward(float(e.get("gesto_empuje",0.)),meta,dt*prisa)
 e.gesto_empuje=empuje
 var fuera=Vector3.ZERO
 if empuje!=0.:fuera+=Vector3(e.get("brutal_rumbo",Vector3.ZERO))*empuje
 if paso>0.:
  var alto:float=float(e.brutal_altura)*paso
  if vuela:fuera.y+=sin(reloj*2.4+float(e.id))*.03*alto
  else:
   # Un ciclo son dos pisadas: el cuerpo baja en cada una y carga a su lado.
   var fase:float=TAU*(e.phase-(1.-Suave.tramo)*e.stride*FASE_POR_METRO)/(FASE_POR_METRO*info.zancada)
   var hacia:Vector3=e.p-cam;hacia.y=0.
   fuera.y+=absf(sin(fase))*PASO_ALTO*alto
   if hacia.length_squared()>.01:fuera+=hacia.normalized().cross(Vector3.UP)*cos(fase)*PASO_LADO*alto
 return fuera

func dibujar(sp:Sprite3D,e,cam:Vector3,reloj:float,final=false):
 var info=ficha(e,cam,reloj,final)
 if info.is_empty():return false
 var escala:float=float(e.brutal_altura)/info.ref
 # El sprite sólo se rehace al cambiar de pose; moverse no exige repetirlo.
 var misma:bool=is_same(sp.get_meta(&"ficha",false),info) and sp.texture==info.tex
 # Agarrado a un muro mira hacia fuera de él y apenas se vuelve hacia la cámara.
 var colgado:bool=e.has("colgado")
 if colgado!=(sp.billboard==BaseMaterial3D.BILLBOARD_DISABLED):
  misma=false;sp.basis=Basis.IDENTITY;sp.billboard=BaseMaterial3D.BILLBOARD_DISABLED if colgado else BaseMaterial3D.BILLBOARD_FIXED_Y
 if not misma:
  sp.texture=info.tex
  sp.region_enabled=true;sp.region_rect=info.region
  sp.flip_h=info.flip
  sp.alpha_scissor_threshold=.4
  sp.offset=info.offset
  sp.set_meta(&"ficha",info)
 sp.pixel_size=escala
 var lugar:Vector3=Suave.punto(e)+Vector3.UP*info.pie*escala
 var paso=Vector4.ZERO
 if e.life>0:
  lugar+=gesto(e,info,cam,reloj)
  if info.porte.x>0. and e.gesto_paso>0.:
   var fase:float=reloj*6.+float(e.id) if info.porte.x==ALAS else TAU*(e.phase-(1.-Suave.tramo)*e.stride*FASE_POR_METRO)/(FASE_POR_METRO*info.zancada)
   paso=Vector4(fposmod(fase,TAU),e.gesto_paso,info.eje,info.porte.w)
 # Un sprite que se reutiliza no hereda el paso del anterior.
 if paso!=sp.get_meta(&"paso",Vector4.ZERO):
  sp.set_meta(&"paso",paso);sp.set_instance_shader_parameter(&"marcha",paso)
 if colgado:
  var ve:Vector3=e.colgado.ve;var hacia:Vector3=(cam-e.colgado.p)*Vector3(1,0,1)
  var giro:float=clampf(ve.signed_angle_to(hacia,Vector3.UP),-GIRO_COLGADO,GIRO_COLGADO) if hacia.length_squared()>.01 else 0.
  sp.basis=Basis(Vector3.UP,atan2(ve.x,ve.z)+giro);lugar=e.colgado.p+ve*absf(sin(giro))*.55+Vector3.UP*info.pie*escala
 sp.position=lugar
 if not misma:sp.set_instance_shader_parameter(&"porte",info.porte)
 var azul:float=1. if ESPECIES.get(e.brutal,{}).get("azul",false) or e.get("mayor",false) else 0.
 if azul!=sp.get_meta(&"azul",0.):sp.set_meta(&"azul",azul);sp.set_instance_shader_parameter(&"azul",azul)
 if not misma or sp.get_meta(&"borde_visto",-1.)!=Bordes.intensidad:
  Bordes.sprite(sp,e.get("brutal","")=="virgen_noche")
  sp.set_meta(&"borde_visto",Bordes.intensidad)
 sp.visible=true
 return true
func montar(parent:Node3D):
 if parent.has_node("CadaveresBrutal"):parent.get_node("CadaveresBrutal").free()
 cadaveres.clear();muertes.clear();orden_muerte=0
 raiz=Node3D.new();raiz.name="CadaveresBrutal";parent.add_child(raiz)
 for i in MAX_CADAVERES:
  var s=Sprite3D.new();s.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  raiz.add_child(s);s.hide();cadaveres.append(s);muertes.append(null)

# El acontecimiento visual nace con la baja real, no depende de que el
# enemigo siga en la lista de simulación al llegar el siguiente fotograma.
func registrar_muerte(e)->bool:
 if e.get("arcade_muerte_registrada",false):return true
 if cadaveres.is_empty() or not e.has("p") or not e.has("id") or not e.has("k"):return false
 var indice=-1
 var ceniza_vieja=-1
 var animacion_vieja=-1
 for i in muertes.size():
  if muertes[i]==null:indice=i;break
  if muertes[i].terminada:
   if ceniza_vieja<0 or muertes[i].orden<muertes[ceniza_vieja].orden:ceniza_vieja=i
  elif animacion_vieja<0 or muertes[i].orden<muertes[animacion_vieja].orden:animacion_vieja=i
 if indice<0:indice=ceniza_vieja if ceniza_vieja>=0 else animacion_vieja
 if indice<0:return false
 e.arcade_muerte_registrada=true
 var copia:Dictionary=e.duplicate()
 copia.life=0
 # Sin la posición del paso anterior: congelada en la copia, dejaba el cuerpo
 # dibujado a media altura en pantallas que no van justas a 60.
 copia.erase("previa")
 orden_muerte+=1
 muertes[indice]={"e":copia,"t":0.,"orden":orden_muerte,"terminada":false,"t_ceniza":0.,"propio":manifest.has(copia.get("brutal","")),"origen":copia.p}
 cadaveres[indice].hide()
 return true

# La víctima de un remate aguanta en su pose de dolor hasta que llega el golpe.
# Se guarda el propio evento: la cámara externa ajusta en él su momento.
func retener_muerte(evento:Dictionary):
 for m in muertes:
  if m!=null and not m.terminada and int(m.e.id)==int(evento.get("id",-1)):
   m.remate=evento;m.espera=0.;m.e.aguarda_golpe=true

func ceniza_generica(sp:Sprite3D,e:Dictionary,cam:Vector3,reloj:float,suelo:float):
 if manifest.is_empty():sp.hide();return
 var ceniza=e.duplicate()
 ceniza.brutal=manifest.keys()[0]
 ceniza.brutal_altura=float(e.get("brutal_altura",Clan.display_height(e.k)))
 ceniza.p.y=suelo
 sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;sp.basis=Basis.IDENTITY
 if dibujar(sp,ceniza,cam,reloj,true):sp.modulate=Color.WHITE

func avanzar_muertes(dt:float,cam:Vector3,reloj:float,nivel,solo_id:int=-1):
 if muertes.is_empty():return
 for i in muertes.size():
  var m=muertes[i]
  if m==null:continue
  if solo_id>=0 and int(m.e.id)!=solo_id:continue
  if m.terminada:
   m.t_ceniza+=clampf(dt,0.,.12)
   if m.t_ceniza>=DURACION_CENIZA:
    cadaveres[i].hide();muertes[i]=null
   continue
  # Una pausa de nivel o un fotograma web lento no elimina la caída.
  var paso=clampf(dt,0.,.12)
  if m.has("remate"):
   m.espera+=paso
   var sobra:float=m.espera-float(m.remate.get("contacto",0.))
   m.e.aguarda_golpe=sobra<0.
   paso=clampf(sobra,0.,paso)
   if sobra>=0.:m.erase("remate")
  m.t=minf(DURACION_MUERTE,m.t+paso)
  var fase=clampf(m.t/DURACION_MUERTE,0.,1.)
  var e:Dictionary=m.e
  if not m.has("destino"):m.destino=Caida.sitio(nivel,m.origen)
  var destino:Vector3=m.destino
  var suelo:float=destino.y
  var sp=cadaveres[i]
  if m.propio:
   e.fase_muerte_visual=fase
   e.p=destino
   if m.origen.y>suelo+.05:
    var u:float=clampf(m.t/Caida.segundos(m.origen.y-suelo),0.,1.)
    e.p=m.origen.lerp(destino,u);e.p.y=lerpf(m.origen.y,suelo,u*u)
   if not e.has("colgado"):sp.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;sp.basis=Basis.IDENTITY
   sp.modulate=Color.WHITE
   # Tras una ejecución el cuerpo ya vuela en trozos: no se dibuja también entero.
   if m.get("despiezado",false):sp.hide()
   else:dibujar(sp,e,cam,reloj,fase>=1.)
  elif fase<.60:
   # Infectados antiguos sin hoja de muerte propia: caída de la silueta
   # retro y oscurecimiento, sin reutilizar un monstruo prestado.
   var h:float=float(e.get("brutal_altura",Clan.display_height(e.k)))
   sp.billboard=BaseMaterial3D.BILLBOARD_DISABLED;sp.region_enabled=true;sp.offset=Vector2.ZERO
   Clan.dress(sp,e.k,false,Clan.Pose.DOWN,0.,h/Clan.display_height(e.k))
   var a=smoothstep(.04,.53,fase)*PI*.5
   var rumbo=cam-m.origen;rumbo.y=0.
   var yaw=atan2(rumbo.x,rumbo.z)
   sp.basis=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,-a)
   sp.position=Vector3(destino.x,suelo+.045+h*.5*cos(a),destino.z)
   sp.modulate=Color.WHITE.lerp(Color(.38,.17,.10),smoothstep(.35,.60,fase))
   Bordes.sprite(sp)
   sp.show()
  else:
   ceniza_generica(sp,e,cam,reloj,suelo)
  if fase>=1.:m.terminada=true
 # Durante la toma no limpiar ni alterar cadáveres ajenos.
 if solo_id>=0:return
 # 36 animaciones simultáneas; sólo 8 cenizas breves, con caducidad.
 var finales:Array[int]=[]
 for i in muertes.size():
  if muertes[i]!=null and muertes[i].terminada:finales.append(i)
 if finales.size()>MAX_CENIZAS:
  finales.sort_custom(func(a,b):return muertes[a].orden<muertes[b].orden)
  for i in finales.size()-MAX_CENIZAS:
   var idx=finales[i];cadaveres[idx].hide();muertes[idx]=null

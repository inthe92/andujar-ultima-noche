extends RefCounted
# Cuenta lo que ya decide resaca.multiplicador: aquí no se cambia ningún daño.
# Todo se deduce de esa función, así que no hay una segunda tabla que mantener.
const Arms=preload("res://noche/armas.gd")
const Pickups=preload("res://noche/arcade/pickups.gd")
const NEUTRO=0
const BUENO=1
const FLOJO=-1
const DESDE_BUENO=1.1
const HASTA_FLOJO=.8
const DURACION=3.6
const PAUSA=7.
# Cada demonio se explica una vez mientras el juego siga abierto.
static var explicados:Dictionary={}
var consejo:="";var tiempo:=0.;var espera:=0.
# Sellos rotos: no se manda a buscar un arma que aún no se puede coger.
var superadas:=0

# Se mide antes de aplicar el golpe: el daño puede cortar el ataque del demonio.
func medir(resaca,e,gun:int)->int:
 if gun<0:return NEUTRO
 # En la caída final un jefe sólo admite el remate.
 if e.get("jefe_arcade",false) and int(e.get("jefe_fase",0))==3 and e.get("jefe_stun",0.)>0.:return FLOJO
 var m:float=resaca.multiplicador(e,gun)
 return BUENO if m>=DESDE_BUENO else (FLOJO if m<=HASTA_FLOJO else NEUTRO)

# Un disparo que toca a varios es bueno si lo es para alguno.
static func resumir(efectos:Array)->int:
 if efectos.has(BUENO):return BUENO
 return FLOJO if not efectos.is_empty() and not efectos.has(NEUTRO) else NEUTRO

func con_carga(p,gun:int)->bool:
 match gun:
  Arms.SHOTGUN:return p.ammo>0
  Arms.RIFLE:return p.rifle+p.reserve>0
  Arms.DOBLE,Arms.LANZACOHETES,Arms.BALLESTA:return p.arcade_cargas[gun]+p.arcade_reserva[gun]>0
 return true

# La mejor arma contra ese demonio cuando no está atacando; -1 si da igual.
func mejor(resaca,alias:String,p={},olas:=99)->int:
 var elegida=-1;var tope=DESDE_BUENO-.0001
 for gun in Arms.ARCADE_ACTIVAS:
  if not p.is_empty() and (not p.owned&(1<<gun) or not con_carga(p,gun)):continue
  if p.is_empty() and Pickups.sellada(gun,olas):continue
  var m:float=resaca.multiplicador({"brutal":alias},gun)
  if m>tope:tope=m;elegida=gun
 return elegida

func al_atacar(resaca,alias:String)->bool:
 return Arms.ARCADE_ACTIVAS.any(func(gun):return resaca.multiplicador({"brutal":alias,"release":1.},gun)>resaca.multiplicador({"brutal":alias},gun))

func golpe(resaca,demonios,p,e,gun:int,efecto:int):
 var alias:String=e.get("brutal","")
 if gun<0 or efecto==BUENO or tiempo>0. or espera>0. or explicados.has(alias) or p.get("arcade_berserk",0.)>0.:return
 if not demonios.ESPECIES.has(alias) or (e.get("jefe_arcade",false) and e.get("jefe_stun",0.)>0.):return
 var gana=mejor(resaca,alias,p);var tuya=gana>=0
 if not tuya:gana=mejor(resaca,alias,{},superadas)
 if gana<0:return
 explicados[alias]=true;tiempo=DURACION;espera=PAUSA
 consejo="%s · %s %s%s"%[demonios.ESPECIES[alias].nombre,"MEJOR CON" if tuya else "BUSCA",Arms.ARCADE_NAMES[gana]," O CUANDO ATACA" if tuya and al_atacar(resaca,alias) else ""]

func actualizar(dt:float):
 tiempo=maxf(0.,tiempo-dt);espera=maxf(0.,espera-dt)

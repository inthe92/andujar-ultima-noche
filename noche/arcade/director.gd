extends RefCounted
# Olas sin límite de tiempo, presupuesto finito de actores simultáneos.
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
const MAX_VIVOS=36
const NOMBRES=["¡SE HA ACABADO LA BARRA LIBRE!","ROMEROS DEL MÁS ALLÁ","LA CUADRILLA DE LOS IMPOSIBLES","CORTEJO FÚNEBRE","EL ÚLTIMO TERCIO"]
const FINAL_OLA=20
const VENTANA_GRUPOS=53.
const REPOSO_OLA=3.2
var superadas:=0
var victoria:=false
var iglesia:=false
var abrir_iglesia:Callable
var intervalo:=1.
var lote:=1
var ronda:=0
var pendientes:=0
var pausa:=.6
var siguiente:=0.
var grupos:Array[int]=[]
var separaciones:Array[float]=[]
var grupo_indice:=0
var grupo_restante:=0
var respiro_anunciado:=false
var puntuacion:=0
var combo:=0
var combo_tiempo:=0.
var mejor_combo:=0
var caos_tiempo:=0.
var caos_activaciones:=0
var elite_pendiente:=false
var jefe_derrotado:=false
var anuncio:=""
var aviso:=0.
var rng:=RandomNumberGenerator.new()
var acciones=preload("res://noche/arcade/brutal_acciones.gd").new()
var demonios=preload("res://noche/arcade/demonios.gd").new()
var pickups=preload("res://noche/arcade/pickups.gd").new()
var botin=preload("res://noche/arcade/botin_municion.gd").new()
var cohetes=preload("res://noche/arcade/cohetes.gd").new()
var resaca=preload("res://noche/arcade/resaca.gd").new()
var zonas=preload("res://noche/arcade/zonas.gd").new()
var naranjos=preload("res://noche/arcade/naranjos.gd").new()
var natal:Vector3
var puntos:Array[Vector3]=[]
func preparar(sim):
 rng.randomize()
 demonios.cargar()
 sim.enemies.clear()
 sim.bolts.clear()
 sim.drops.clear()
 sim.next_id=0
 sim.bells=0
 # Elegir solo puntos navegables de la componente donde comienza la partida.
 var l=sim.level
 zonas.preparar(l)
 natal=Vector3(-8,0,-88)
 var origin=l.nodes.get_closest_point(natal)
 if origin<0:return
 natal=l.nodes.get_point_position(origin)
 refrescar_puntos(l)
 acciones.preparar(l,puntos)
 pickups.preparar(l,puntos,natal)
func refrescar_puntos(l):
 puntos.clear()
 var origin=l.nodes.get_closest_point(natal)
 if origin<0:return
 var seen={origin:true}
 var cola:Array[int]=[origin]
 var i=0
 while i<cola.size():
  var id=cola[i];i+=1
  puntos.append(l.nodes.get_point_position(id))
  for j in l.nodes.get_point_connections(id):
   if not seen.has(j) and not l.nodes.is_point_disabled(j):seen[j]=true;cola.append(j)
func equipar(p):
 p.arcade=true
 acciones.equipar(p)
 p.arcade_caos=false
 p.p=natal
 p.owned=1
 p.gun=Arms.SIDEARM
 p.arcade_cargas=[];p.arcade_cargas.resize(Arms.ARCADE_COUNT);p.arcade_cargas.fill(0)
 p.arcade_reserva=[];p.arcade_reserva.resize(Arms.ARCADE_COUNT);p.arcade_reserva.fill(0)
 p.ammo=0
 p.tube=0
 p.mag=Arms.PISTOL
 p.rifle=0
 p.reserve=0
 p.armour=45
 p.brush_spares=2
 p.safe=2.
func vivos(sim)->int:
 var n=0
 for e in sim.enemies:
  if e.life>0:n+=1
 return n
func restantes(sim)->int:return pendientes+vivos(sim)
func jefe(sim):
 for e in sim.enemies:
  if e.get("jefe_arcade",false) and e.life>0:return e
 return null
func empezar(p):
 ronda+=1
 pendientes=mini(12+5*ronda+(8 if ronda%5==0 else 0),90)
 lote=mini(6,1+int(ronda/3))
 # Pulsos de oleada: grupos cortos, separados por treguas variables, pero
 # la ventana de aparecimiento conserva 53 s para no inflar la duración.
 planificar_grupos(pendientes-1,lote)
 siguiente=.01
 pausa=0.
 elite_pendiente=ronda%5==0
 jefe_derrotado=false
 if ronda>1:
  p.hp=mini(100,p.hp+15)
  p.armour=mini(100,p.armour+8)
  p.brush_spares=mini(2,p.brush_spares+1)
 anuncio="OLEADA %02d · %s"%[ronda,NOMBRES[(ronda-1)%NOMBRES.size()]]
 if ronda%5==0:anuncio="OLEADA %02d · ¡NOCHE DE LOCURA!"%ronda
 aviso=2.7
# El último lugar de cada ola queda reservado al jefe. Los grupos sólo
# asignan normales; nunca cambian el total ni presupuesto de enemigos.
func planificar_grupos(normales:int,base:int):
 grupos.clear();separaciones.clear();grupo_indice=0;grupo_restante=0;respiro_anunciado=false
 var restantes_=normales
 var i=0
 while restantes_>0:
  var tam=mini(restantes_,mini(6,base+(1 if i%3==1 else 0)))
  grupos.append(tam);restantes_-=tam;i+=1
 var patrones=[[.60,1.40,.72,1.28],[.72,.72,1.56,1.0],[1.40,.60,.8,1.20]]
 var patron:Array=patrones[(ronda-1)%patrones.size()]
 var suma=0.
 for j in maxi(0,grupos.size()-1):
  var peso:float=patron[j%patron.size()]
  separaciones.append(peso);suma+=peso
 if suma>0.:
  for j in separaciones.size():separaciones[j]=VENTANA_GRUPOS*separaciones[j]/suma
 intervalo=VENTANA_GRUPOS/maxi(1,grupos.size()-1)
 grupo_restante=grupos[0] if not grupos.is_empty() else 0

func terminar_grupo():
 if grupos.is_empty():
  siguiente=intervalo;return
 if grupo_indice<separaciones.size():siguiente=separaciones[grupo_indice]
 else:siguiente=.65
 grupo_indice+=1
 grupo_restante=grupos[grupo_indice] if grupo_indice<grupos.size() else 0
 respiro_anunciado=false

func sector_aparicion(q:Vector3,p:Vector3)->int:
 return posmod(roundi(atan2(q.z-p.z,q.x-p.x)/(TAU/8.)),8)

func punto(sim,p)->Vector3:
 if puntos.is_empty():return Vector3.INF
 var sectores=[0,0,0,0,0,0,0,0]
 for e in sim.enemies:
  if e.life>0:sectores[sector_aparicion(e.p,p.p)]+=1
 var candidato=Vector3.INF
 var mejor=-INF
 # Muestreo acotado: cerca, en el mismo mapa navegable y sin solapar.
 for i in 200:
  var q=puntos[rng.randi_range(0,puntos.size()-1)]
  var d=q.distance_to(p.p)
  if d<(5.5 if iglesia else 9.) or d>29. or sim.level.blocked(q,.54):continue
  var libre=true
  for e in sim.enemies:
   if e.life>0 and e.p.distance_squared_to(q)<2.25:libre=false;break
  if not libre:continue
  var score=30.-absf(d-16.)+rng.randf()*8.
  # Favorecer distintos cruces sin recorrer la horda por cada candidato.
  score-=1.4*sectores[sector_aparicion(q,p.p)]
  if sim.level.visible(q+Vector3.UP,p.p+Vector3.UP):score+=4.
  if score>mejor:mejor=score;candidato=q
 if candidato!=Vector3.INF:return candidato
 # Un barrio estrecho puede tener pocos nodos válidos. No confiar en
 # otro sorteo global (podría elegir demasiado lejos o no acertar).
 # Primero se agotan TODOS los nodos cercanos; sólo después ampliar radio.
 for rango in [Vector2(5.5 if iglesia else 9.,29.),Vector2(4.5 if iglesia else 7.5,30.),Vector2(4.5 if iglesia else 7.5,55.)]:
  var mejor_local=-INF;var encontrado=Vector3.INF
  for q in puntos:
   var distancia=q.distance_to(p.p)
   if distancia<rango.x or distancia>rango.y or sim.level.blocked(q,.54):continue
   if sim.enemies.any(func(e):return e.life>0 and e.p.distance_squared_to(q)<2.25):continue
   var score=30.-absf(distancia-16.)-1.4*sectores[sector_aparicion(q,p.p)]
   if sim.level.visible(q+Vector3.UP,p.p+Vector3.UP):score+=4.
   if score>mejor_local:mejor_local=score;encontrado=q
  if encontrado!=Vector3.INF:return encontrado
 return Vector3.INF
func punto_jefe(sim,p)->Vector3:
 # El jefe aparece una sola vez: preferir un corredor amplio y visible a
 # media distancia, pero no atascar el final de una ola por el espacio.
 var mejor=-INF;var candidato=Vector3.INF
 for q in puntos:
  var distancia=Vector2(q.x-p.p.x,q.z-p.p.z).length()
  if distancia<(5.5 if iglesia else 7.5) or distancia>34. or sim.level.blocked(q,.74):continue
  var s=28.-absf(distancia-13.)
  if sim.level.visible(q+Vector3.UP*1.35,p.p+Vector3.UP*1.25):s+=18.
  if s>mejor:mejor=s;candidato=q
 if candidato!=Vector3.INF:return candidato
 return punto(sim,p)

func sacar_jefe(sim,p)->bool:
 var at=punto_jefe(sim,p)
 if at==Vector3.INF:return false
 var variante:int=int((ronda-1)/3)%3
 var k:int=[2,10,11][variante]
 var alias=""
 # Conserva reyes originales en 5/10 y usa los nuevos demonios de
 # Andújar en los cierres 15/20. Los demás jefes alternan diseños propios.
 if elite_pendiente:
  k=9;alias=demonios.elegir(ronda,1,rng,true)
 elif ronda%3!=1:
  var candidatos:Array[String]=[]
  for a in demonios.ESPECIES:
   # La paloma sigue siendo un enemigo ligero, nunca un jefe gigante.
   if a not in ["paloma","cofrade_maza"] and demonios.manifest.has(a) and demonios.ESPECIES[a].ola<=ronda:candidatos.append(a)
  if not candidatos.is_empty():alias=candidatos[(ronda-1)%candidatos.size()]
 if not alias.is_empty():k=demonios.ESPECIES[alias].k
 sim.add_enemy(at,k)
 var e=sim.enemies.back()
 e.arcade=true;e.jefe_arcade=true;e.elite_arcade=elite_pendiente
 var altura=3.35+minf(.45,float(ronda-1)*.025)
 var vida=145+mini(24*(ronda-1),640)
 if alias.is_empty():
  e.brutal_altura=altura;e.brutal_radio=.80;e.brutal_velocidad=2.35
  e.brutal_cd=2.55;e.lanzador_arcade=true
  e.jefe_nombre="REY DE LA ROMERÍA" if elite_pendiente else ["CAPATAZ COLOSAL","TITÁN DE LA HERMANDAD","GRAN PEREGRINO"][variante]
 else:
  demonios.configurar(e,alias,ronda)
  e.brutal_altura=maxf(e.brutal_altura,altura)
  e.brutal_radio=maxf(e.brutal_radio,.80)
  if elite_pendiente and ronda>=15:vida=maxi(vida,640 if ronda==15 else 820)
  e.jefe_nombre=("CAPATAZ DEL INFIERNO" if alias=="romero" else "SEÑORA DE LAS BRASAS") if elite_pendiente else demonios.nombre(alias)+" ALFA"
 e.life=vida;e.jefe_vida=vida
 e.delay=1.15;e.last_seen=p.p;e.memory=60.;e.awake=true
 pendientes=0;elite_pendiente=false
 anuncio="¡JEFE DE OLEADA!";aviso=2.4
 return true


func actualizar(sim,dt):
 if not sim.players.has(1):return
 var p=sim.players[1]
 if p.hp<=0:return
 if not victoria and iglesia and superadas>=FINAL_OLA:
  victoria=true
  sim.finished=true
  return
 aviso=maxf(0.,aviso-dt)
 caos_tiempo=maxf(0.,caos_tiempo-dt)
 p.arcade_caos=caos_tiempo>0.
 naranjos.avanzar(dt)
 acciones.actualizar(sim,self,p,dt)
 botin.actualizar(sim,p,dt)
 pickups.actualizar(sim,p,botin,dt)
 resaca.actualizar(sim,self,p,dt)
 cohetes.actualizar(sim,self,p,dt)
 combo_tiempo=maxf(0.,combo_tiempo-dt)
 if combo_tiempo<=0.:combo=0
 if restantes(sim)==0:
  if ronda>0 and pausa<=0. and superadas<ronda:
   tras_tick(sim)
   return
  pausa-=dt
  if pausa<=0.:
   if not iglesia and ronda==FINAL_OLA-1:
    # La ruta es libre: tras la 19 se pasa directamente a San Miguel
    # desde cualquier calle, sin obligar a atravesar la ciudad.
    if not abrir_iglesia.is_valid() or not abrir_iglesia.call():
     anuncio="PREPARANDO SAN MIGUEL";aviso=1.5;return
    iglesia=true
   empezar(p)
   if iglesia and ronda==FINAL_OLA:
    anuncio="OLEADA 20 · LA ÚLTIMA MISA";aviso=4.

  return
 siguiente-=dt
 # La última plaza de cada oleada siempre pertenece al jefe; no aparece
 # hasta que hayan caído todos los demás. Un escudo retenido tampoco
 # puede impedir que se alcance este cierre.
 if pendientes==1:
  if vivos(sim)==1 and p.arcade_escudo>=0:acciones.soltar(sim,self,p,true)
  if vivos(sim)==0 and siguiente<=0.:
   if not sacar_jefe(sim,p):siguiente=.4
  return
 if pendientes<=0:return
 if siguiente>0.:
  if siguiente>=1.8 and aviso<=0. and vivos(sim)==0 and not respiro_anunciado:
   anuncio="RESPIRA · PRÓXIMO GRUPO";aviso=minf(1.7,siguiente);respiro_anunciado=true
  return
 if vivos(sim)>=MAX_VIVOS:return
 # Si el grupo no cabe o falla una aparición, se completa en el siguiente
 # intento breve. No se pierde una plaza ni se reprograma la pausa larga.
 var objetivo=grupo_restante if not grupos.is_empty() else lote
 if objetivo<=0.:objetivo=lote
 var cantidad=mini(pendientes-1,mini(objetivo,MAX_VIVOS-vivos(sim)))
 var creados=0
 var pesados=sim.enemies.filter(func(e):return e.life>0 and e.get("brutal","")=="cofrade_maza").size()
 for i in cantidad:
  var at=punto(sim,p)
  if at==Vector3.INF:break
  var tipos=[0,1,7,8,6,9,10,11,2,5,4,3]
  var n=mini(tipos.size(),5+int(ronda/2.))
  var k:int=tipos[rng.randi_range(0,n-1)]
  if ronda%5==0 and rng.randf()<.68:k=[1,7,8][rng.randi_range(0,2)]
  # Una mezcla de enemigos de contacto y portadores de ofrendas.
  if pendientes%7==0:k=1
  elif pendientes%9==0:k=0
  var brutal=demonios.elegir(ronda,pendientes,rng,false,pesados)
  if brutal=="cofrade_maza":pesados+=1
  if not brutal.is_empty():k=demonios.ESPECIES[brutal].k
  sim.add_enemy(at,k)
  var e=sim.enemies.back()
  e.arcade=true
  e.lanzador_arcade=Clan.projectile(k)>=0 and (k in [Clan.POLICE,Clan.RESCUE] or pendientes%7==0 or pendientes%9==0 or rng.randf()<.26)
  e.life=roundi(Clan.HP[k]*minf(1.7,.70+.045*ronda))
  if not brutal.is_empty():demonios.configurar(e,brutal,ronda)
  e.delay=.6+rng.randf()*.7
  e.last_seen=p.p
  e.memory=60.
  e.awake=true
  pendientes-=1;creados+=1
 if not grupos.is_empty():grupo_restante=maxi(0,grupo_restante-creados)
 if pendientes==1:siguiente=.65
 elif creados<cantidad or (not grupos.is_empty() and grupo_restante>0):siguiente=.25
 else:terminar_grupo()
func baja(p,e):
 demonios.registrar_muerte(e)
 var final_jefe:bool=e.get("jefe_arcade",false)
 var premio=500 if e.get("elite_arcade",false) else (250 if final_jefe else 0)
 zonas.creditos+=resaca.credito()+premio
 combo=mini(99,combo+1)
 combo_tiempo=3.7
 mejor_combo=maxi(mejor_combo,combo)
 puntuacion+=(100*mini(6,1+int(combo/4))+(50 if e.k in [2,3,4,5,9,10,11] else 0))*(2 if caos_tiempo>0. else 1)
 # Munición física: ni las bajas ni las oleadas reponen cargadores.
 botin.baja(p,e)
 acciones.baja(p,e)
 if combo%8==0 and caos_tiempo<=0.:
  caos_activaciones+=1
  caos_tiempo=8.
  p.arcade_caos=true
  p.armour=mini(100,p.armour+8)
  anuncio="¡CAOS!  MUNICIÓN GRATIS · PUNTOS ×2"
  aviso=2.8
 elif p.kills%7==0:
  p.hp=mini(100,p.hp+6)
  anuncio="COMBO %d · RONDA INVITADA"%combo
  aviso=1.1
 if final_jefe:
  jefe_derrotado=true
  p.hp=mini(100,p.hp+8)
  puntuacion+=300+ronda*40
  anuncio="¡JEFE ABATIDO! +%d CR"%premio
  aviso=2.7
func tras_tick(sim):
 if ronda>0 and superadas<ronda and restantes(sim)==0 and pausa<=0. and jefe_derrotado:
  pausa=REPOSO_OLA
  puntuacion+=ronda*250
  zonas.creditos+=250
  superadas=maxi(superadas,ronda)
  anuncio="¡JEFE ABATIDO · OLEADA LIMPIA!  +%d PTS"% (ronda*250)
  aviso=3.2

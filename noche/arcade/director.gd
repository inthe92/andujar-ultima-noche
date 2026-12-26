extends RefCounted
# Olas sin límite de tiempo, presupuesto finito de actores simultáneos.
const Arms=preload("res://noche/armas.gd")
const Clan=preload("res://noche/cofradia.gd")
const Coop=preload("res://noche/arcade/coop.gd")
const MAX_VIVOS=36
const NOMBRES=["¡SE HA ACABADO LA BARRA LIBRE!","ROMEROS DEL MÁS ALLÁ","LA CUADRILLA DE LOS IMPOSIBLES","CORTEJO FÚNEBRE","EL ÚLTIMO TERCIO"]
const FINAL_OLA=20
func total_olas()->int:return FINAL_OLA if cuesta==null else campo.OLAS
# Bajas seguidas, sin perder la racha, para cada ronda invitada.
const RONDA_CADA=7
const Actos=preload("res://noche/arcade/actos.gd")
# Lo que se paga: un demonio, un crédito.
const PAGA_JEFE=5
const PAGA_GRANDE=10
const PAGA_OLEADA=2
const REPOSO_OLA=10. # contador a la vista, para coger munición y moverse
const VIGILAR_CADA=.65
const LEJOS=27.
const LEJOS_SEGUNDOS=2.5
const ATASCO_SEGUNDOS=4.5
const PISO_SEGUNDOS=2.6
const REUBICAR_CADA=.8
const MAX_REUBICACIONES=3
const DIST_MIN=6.5
const DIST_MAX=18.
const DIST_FLEX=24.
const RUTA_MAX=34.
var superadas:=0
var derrota:=false # en cooperativo, cuando no queda nadie en pie
var relevo:=Coop.RELEVO
var turno_guia:=0
var gentio:=1. # más demonios cuantos más seáis
var aguante_jefe:=1.
static var semilla:=0 # la que comparten las pantallas de una misma partida; 0, al azar
var victoria:=false
var iglesia:=false
var mirada_mapa:=0.
var mapa:="plaza"
var campo=null # el nivel, si es un mapa de fuera de la ciudad
var al_aire:=false # la última ola se juega sin techo (mapas con cuestas)
var abrir_iglesia:Callable
# Lo que depende de estar encerrado entre cuatro paredes, no de que sea el final.
func ultima()->String:return "LA ÚLTIMA MISA" if campo==null else campo.ULTIMA
func bajo_techo()->bool:return iglesia and not al_aire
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
var adelanto:=0. # segundos que has ahorrado limpiando deprisa
var refuerzos:=0
var picos:=0.
var reloj_vigilancia:=0.
var espera_reubicar:=0.
var recuperados:=0
var fallos_spawn:=0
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
var pentagramas=preload("res://noche/arcade/pentagrama.gd").new()
var acciones=preload("res://noche/arcade/brutal_acciones.gd").new()
var demonios=preload("res://noche/arcade/demonios.gd").new()
var pickups=preload("res://noche/arcade/pickups.gd").new()
var botin=preload("res://noche/arcade/botin_municion.gd").new()
var cohetes=preload("res://noche/arcade/cohetes.gd").new()
var resaca=preload("res://noche/arcade/resaca.gd").new()
var debilidades=preload("res://noche/arcade/debilidades.gd").new()
var bendiciones=preload("res://noche/arcade/bendiciones.gd").new()
var cofres=preload("res://noche/arcade/cofres.gd").new()
var lanzallamas=preload("res://noche/arcade/lanzallamas.gd").new()
var bomba=preload("res://noche/arcade/bomba_infernal.gd").new()
var presentacion=preload("res://noche/arcade/presentacion.gd").new()
var leyendas=preload("res://noche/arcade/leyendas.gd").new()
var infierno=preload("res://noche/arcade/infierno_balas.gd").new()
var grietas=preload("res://noche/arcade/grietas.gd").new()
var caldera=preload("res://noche/arcade/caldera.gd").new()
var cuadrilla=preload("res://noche/arcade/cuadrilla.gd").new()
var cuesta=null # sólo en «La Subida»
var zonas=preload("res://noche/arcade/zonas.gd").new()
var tejados=preload("res://noche/arcade/tejados.gd").new()
var naranjos=preload("res://noche/arcade/naranjos.gd").new()
var natal:Vector3
var puntos:Array[Vector3]=[]
var nodos_aparicion:Dictionary={}
var ancla_aparicion=-1
var vecinos_aparicion:Array=[]
var distancias_aparicion:Dictionary={}
func preparar(sim):
 if semilla==0:rng.randomize()
 else:rng.seed=semilla
 demonios.cargar()
 leyendas.limpiar();leyendas.barajar(rng);infierno.limpiar();grietas.limpiar();caldera.limpiar()
 sim.enemies.clear()
 sim.bolts.clear()
 sim.drops.clear()
 sim.next_id=0
 sim.bells=0
 # Elegir solo puntos navegables de la componente donde comienza la partida.
 var l=sim.level
 zonas.preparar(l)
 if l.tejados==null:tejados.preparar(l)
 else:tejados=l.tejados
 al_aire=l.get("ladera")==true
 campo=l if al_aire else null;mapa=l.ID if al_aire else "plaza"
 if al_aire:mirada_mapa=l.mirada
 cuesta=preload("res://noche/arcade/cuesta.gd").new() if al_aire and "via" in l else null
 leyendas.fogon=cuesta!=null
 pickups.vale=Callable()
 if cuesta:cuesta.preparar(self,l)
 natal=l.arranque if al_aire else Vector3(-38,0,72) # Plaza de España: 14 m libres alrededor
 var origin=l.nodes.get_closest_point(natal)
 if origin<0:return
 natal=l.nodes.get_point_position(origin)
 refrescar_puntos(l);caldera.preparar(self,l)
 if al_aire:
  # Cada mapa trae apuntado dónde va lo suyo.
  pickups.repartir(l,puntos)
  acciones.preparar(l,puntos,pickups.objetos,l.sitios(l.BARRILES))
  cofres.preparar(l,puntos,pickups.objetos,acciones.barriles,l.sitios(l.COFRES))
  return
 pickups.preparar(l,puntos,natal)
 acciones.preparar(l,puntos,pickups.objetos)
 cofres.preparar(l,puntos,pickups.objetos,acciones.barriles)
# Al final, cuando ya se sabe dónde hay armas, barriles, cofres e impulsos.
func preparar_subidas(sim):
 var ocupado:Array=[]
 for fila in [pickups.objetos,acciones.barriles,cofres.lista,sim.impulsos.pads,sim.items]:
  for o in fila:ocupado.append(o.p)
 tejados.colocar_subidas(natal,puntos,ocupado)
 for q in tejados.rincones(cofres.MAX_TEJADO):cofres.lista.append({"p":q,"t":0.})
func mirada_inicial()->float:
 if al_aire:return mirada_mapa
 for obj in pickups.objetos:
  if obj.gun==Arms.SHOTGUN:
   var delta:Vector3=obj.p-natal
   return atan2(delta.x,-delta.z)
 return 2.46

func refrescar_puntos(l):
 puntos.clear();nodos_aparicion.clear();vecinos_aparicion.clear();distancias_aparicion.clear();ancla_aparicion=-1
 var origin=l.nodes.get_closest_point(natal)
 if origin<0:return
 var seen={origin:true}
 var cola:Array[int]=[origin]
 var i=0
 while i<cola.size():
  var id=cola[i];i+=1
  puntos.append(l.nodes.get_point_position(id));nodos_aparicion[id]=true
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
 p.armour=25
 p.brush_spares=2
 p.safe=2.
func vivos(sim)->int:
 var n=0
 for e in sim.enemies:
  if e.life>0:n+=1
 return n
# Segundos hasta la siguiente oleada, o cero si no toca contar.
func cuenta_atras(sim)->int:
 return ceili(pausa) if ronda>0 and pausa>0. and superadas>=ronda and restantes(sim)==0 and not sim.finished else 0
func restantes(sim)->int:return pendientes+vivos(sim)
# La cámara no es la del jugador: ni arma, ni HUD de combate, ni mandos.
func toma()->bool:return bomba.manda() or presentacion.activa()
func jefe(sim):
 for e in sim.enemies:
  if e.get("jefe_arcade",false) and e.life>0:return e
 return null
func tamano(n:int)->int:return roundi((float(Actos.demonios(n)) if cuesta==null else mini(12+5*n+(8 if n%5==0 else 0),90)*campo.GENTIO)*gentio)
func ventana(n:int)->float:return Actos.ventana(n) if cuesta==null else campo.VENTANA
# Fijas por oleada y mapa: las mejoras no hacen más duros a los demonios.
func dureza()->float:return Actos.vida(ronda,mapa)
func pegada()->float:return Actos.golpe(ronda,mapa)
# Da por limpias las oleadas hasta la indicada, con sus jefes, y paga lo mismo que
# matándolos sin racha. Una sola mano al final: cada oleada saltada sube la reliquia.
func arrasar(sim,p,hasta:int)->int:
 if hasta<=superadas:return 0
 var total=pendientes
 for n in range(ronda+1,hasta+1):total+=tamano(n)
 var premio=0
 for n in range(superadas+1,hasta+1):
  if n>ronda or not jefe_derrotado:premio+=PAGA_GRANDE if n%5==0 else PAGA_JEFE
  if n<hasta:puntuacion+=n*250;zonas.creditos+=PAGA_OLEADA
 zonas.creditos+=roundi((total*resaca.credito()+premio)*bendiciones.factor_credito())
 puntuacion+=total*100;p.kills+=total
 bendiciones.empuje=mini(9,bendiciones.empuje+hasta-superadas-1)
 pendientes=0;grupos.clear();separaciones.clear();grupo_restante=0;elite_pendiente=false;jefe_derrotado=true
 ronda=hasta;botin.ronda=hasta;pausa=0.;tras_tick(sim)
 return total
func empezar(p):
 ronda+=1
 botin.ronda=ronda
 bendiciones.empieza_ola(p)
 pendientes=tamano(ronda)
 lote=Actos.grupo(ronda) if cuesta==null else campo.FILA+ronda/3
 adelanto=0.;refuerzos=0
 # Pulsos de oleada: grupos cortos, separados por treguas variables, dentro
 # de la ventana que marca cada acto.
 planificar_grupos(pendientes-1,lote)
 siguiente=.01
 pausa=0.
 elite_pendiente=ronda%5==0
 jefe_derrotado=false
 leyendas.jefes.clear();leyendas.siervos=0;leyendas.fijo={campo.OLAS:"fogonero"} if cuesta else {};leyendas.precargar(demonios,ronda);infierno.limpiar()
 # La cuesta ya trae su lava: sin grietas.
 if cuesta==null:grietas.empieza_ola(self)
 if ronda>1:
  # Sin curación ni blindaje automáticos al iniciar una oleada.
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
  var tam=mini(restantes_,mini(14 if cuesta==null else 8,base+(1 if i%3==1 else 0)))
  grupos.append(tam);restantes_-=tam;i+=1
 var patrones=[[.60,1.40,.72,1.28],[.72,.72,1.56,1.0],[1.40,.60,.8,1.20]]
 var patron:Array=patrones[(ronda-1)%patrones.size()]
 var suma=0.
 for j in maxi(0,grupos.size()-1):
  var peso:float=patron[j%patron.size()]
  separaciones.append(peso);suma+=peso
 if suma>0.:
  for j in separaciones.size():separaciones[j]=ventana(ronda)*separaciones[j]/suma
 intervalo=ventana(ronda)/maxi(1,grupos.size()-1)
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

# La cercanía real depende de la red de calles, no de un sorteado en
# todo Andújar. Cacheamos caminos cortos medidos por aristas de AStar.
func preparar_vecindad(sim,p):
 var grafo=sim.level.nodes
 if nodos_aparicion.is_empty():return
 if en_tejado(sim,p):
  # Arriba la horda sale por los tejados; se rehace cada par de metros.
  var cuadro=-2-posmod(floori(p.p.x/2.)*4099+floori(p.p.z/2.),1<<30)
  if cuadro!=ancla_aparicion:ancla_aparicion=cuadro;vecinos_aparicion=tejados.vecinos_de(p.p)
  return
 var suelo=Vector3(p.p.x,sim.level.surface(p.p.x,p.p.z,p.p.y if al_aire else 0.),p.p.z)
 var origen=grafo.get_closest_point(suelo)
 if not nodos_aparicion.has(origen):
  var menor=INF
  for id in nodos_aparicion:
   var distancia=grafo.get_point_position(id).distance_squared_to(suelo)
   if distancia<menor:menor=distancia;origen=id
 if origen==ancla_aparicion:return
 ancla_aparicion=origen;vecinos_aparicion.clear();distancias_aparicion.clear()
 if origen<0:return
 var frontera:Array[int]=[origen]
 distancias_aparicion[origen]=0.
 var cerrados={}
 var limite=RUTA_MAX if not bajo_techo() else 24.
 # Dijkstra local: las conexiones existentes ya evitan paredes y vehículos.
 while not frontera.is_empty():
  var mejor_i=0
  for i in range(1,frontera.size()):
   if distancias_aparicion[frontera[i]]<distancias_aparicion[frontera[mejor_i]]:mejor_i=i
  var id=frontera.pop_at(mejor_i)
  if cerrados.has(id):continue
  var ruta:float=distancias_aparicion[id]
  if ruta>limite:break
  cerrados[id]=true
  var q=grafo.get_point_position(id)
  vecinos_aparicion.append({"p":q,"ruta":ruta})
  for j in grafo.get_point_connections(id):
   if not nodos_aparicion.has(j) or cerrados.has(j):continue
   var nueva=ruta+q.distance_to(grafo.get_point_position(j))
   if nueva>limite or nueva>=float(distancias_aparicion.get(j,INF)):continue
   distancias_aparicion[j]=nueva
   if j not in frontera:frontera.append(j)

func en_tejado(sim,p)->bool:return not iglesia and sim.level==tejados.nivel and p.p.y>7. and tejados.sobre(p.p)
func seleccionar_cercano(sim,p,radio:float,jefe=false,reubicar=false,excluir=-1)->Vector3:
 if puntos.is_empty():return Vector3.INF
 if cuesta:return campo.aparecer(self,sim,p,radio,jefe,excluir)
 preparar_vecindad(sim,p)
 var sectores=[0,0,0,0,0,0,0,0]
 var ocupados:Array[Vector3]=[]
 for e in sim.enemies:
  if e.life>0 and e.id!=excluir:
   sectores[sector_aparicion(e.p,p.p)]+=1;ocupados.append(e.p)
 var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
 var techo=bajo_techo()
 var minima=5.0 if techo else (7. if jefe else DIST_MIN)
 var maxima=12. if techo else DIST_MAX
 var ideal=8. if techo else (12. if jefe else 10.5)
 # Primera corona: presión inmediata. Segunda: espacio estrecho/azotea.
 # No aparecer al otro barrio aun cuando se agoten los nodos de la primera.
 for rango in [Vector3(minima,maxima,19. if techo else 25.),Vector3(3.8 if techo else 4.5,17. if techo else DIST_FLEX,24. if techo else RUTA_MAX)]:
  var candidatos=[]
  for item in vecinos_aparicion:
   var q:Vector3=item.p
   var delta=q-p.p;delta.y=0.
   var dist=delta.length()
   if dist<rango.x or dist>rango.y or item.ruta>rango.z:continue
   # Calles y coches no cambian: cada nodo se comprueba una vez por radio.
   if not item.has(radio):item[radio]=not sim.level.blocked(q,radio)
   if not item[radio]:continue
   var ocupado=false
   for at in ocupados:
    if at.distance_squared_to(q)<2.25:ocupado=true;break
   if ocupado:continue
   var detras=frente.dot(delta.normalized())<-.25
   var score=35.-absf(dist-ideal)*1.6-maxf(0.,float(item.ruta)-dist)*.45
   score-=1.4*sectores[sector_aparicion(q,p.p)]
   if detras:score+=3.
   if not reubicar:score+=rng.randf()*3.
   candidatos.append({"p":q,"score":score,"detras":detras})
  candidatos.sort_custom(func(a,b):return a.score>b.score)
  var reserva=Vector3.INF;var mejor=-INF
  # Rayos acotados, sin recorrer edificios y toda la ciudad cada aparición.
  for i in mini(32,candidatos.size()):
   var c=candidatos[i]
   # Van de mayor a menor y ocultarse suma 5 como mucho: ya no hay mejor.
   if float(c.score)+5.<=mejor:break
   var visible=sim.level.visible(p.p+Vector3.UP*1.35,c.p+Vector3.UP*.9)
   if reubicar and visible and not c.detras:continue
   var s=float(c.score)+(5. if not visible else 0.)
   if s>mejor:mejor=s;reserva=c.p
  if reserva!=Vector3.INF:return reserva
 return Vector3.INF

func punto(sim,p,radio=.54)->Vector3:
 return seleccionar_cercano(sim,p,radio)
func punto_jefe(sim,p)->Vector3:
 return seleccionar_cercano(sim,p,.74,true)

func sacar_jefe(sim,p)->bool:
 var at=punto_jefe(sim,p)
 if at==Vector3.INF:return false
 var alias=demonios.elegir(ronda,1,rng,true) if elite_pendiente else ""
 var leyenda:String=leyendas.jefe_de(ronda)
 if not demonios.manifest.has(leyenda):leyenda=""
 if not leyenda.is_empty():return sacar_leyenda(sim,p,at,leyenda)
 if not elite_pendiente:
  var candidatos:Array[String]=[]
  for a in demonios.ESPECIES:
   if a not in ["paloma","cofrade_maza"] and demonios.manifest.has(a) and demonios.ESPECIES[a].ola<=ronda and not demonios.ESPECIES[a].get("especial",false):candidatos.append(a)
  if not candidatos.is_empty():alias=candidatos[(ronda-1)%candidatos.size()]
 if alias.is_empty():return false
 var e=coronar(sim,p,at,alias)
 pendientes=0;elite_pendiente=false
 anuncio="¡JEFE DE OLEADA!";aviso=2.4
 return true

func sacar_leyenda(sim,p,at:Vector3,alias:String)->bool:
 leyendas.jefes.clear();leyendas.presentar(alias)
 var pareja:Array=leyendas.PAREJAS.get(alias,[])
 var e=coronar(sim,p,at,alias,pareja[1] if not pareja.is_empty() else 1.)
 e.jefe_nombre=demonios.nombre(alias);leyendas.preparar(e)
 if not pareja.is_empty():
  # Si no hubiera otro sitio libre, sale a su lado.
  var otro=punto_jefe(sim,p)
  var o=coronar(sim,p,otro if otro!=Vector3.INF else at,pareja[0],pareja[2])
  o.jefe_nombre=demonios.nombre(pareja[0]);leyendas.preparar(o);o.delay=2.1
 pendientes=0;elite_pendiente=false
 anuncio="¡"+leyendas.ENTRADA[alias]+"!";aviso=3.2
 return true

func coronar(sim,p,at:Vector3,alias:String,parte:=1.):
 sim.add_enemy(at,demonios.ESPECIES[alias].k)
 var e=sim.enemies.back()
 e.arcade=true;e.jefe_arcade=true;e.elite_arcade=elite_pendiente
 var altura=3.35+minf(.45,float(ronda-1)*.025)
 # Más resistencia que un enemigo corriente incluso ante armas avanzadas.
 var vida=700+mini(115*(ronda-1),3600)
 if elite_pendiente:vida=roundi(vida*1.35)
 vida=roundi(vida*Actos.jefe(ronda,mapa)*parte*aguante_jefe)
 demonios.configurar(e,alias,ronda)
 e.brutal_altura=maxf(e.brutal_altura,altura)
 e.brutal_radio=maxf(e.brutal_radio,.80)
 e.jefe_stun=0.;e.jefe_fase=0
 if elite_pendiente:
  e.jefe_nombre=demonios.nombre(alias) if demonios.ESPECIES[alias].get("especial",false) else ("REY DE LA ROMERÍA" if ronda<15 else ("CAPATAZ DEL INFIERNO" if alias=="romero" else "SEÑORA DE LAS BRASAS"))
 else:e.jefe_nombre=demonios.nombre(alias)+" ALFA"
 e.life=vida;e.jefe_vida=vida
 if bendiciones.activa and ronda>=resaca.TOPE_DESDE:e.jefe_aguante=vida*resaca.TOPE_JEFE*.5
 e.brutal_dmg=roundi(e.brutal_dmg*1.35*Actos.golpe_jefe(ronda,mapa))
 e.delay=1.15;e.last_seen=p.p;e.memory=60.;e.awake=true
 pentagramas.aparecer(Vector3(at.x,sim.level.surface(at.x,at.z,at.y),at.z),e.get("brutal_radio",.80))
 return e

# Un demonio corriente ya listo para pelear.
func nacer(sim,p,at:Vector3,alias:String,brote:={}):
 sim.add_enemy(at,demonios.ESPECIES[alias].k)
 var e=sim.enemies.back()
 e.arcade=true
 demonios.configurar(e,alias,ronda)
 e.life=roundi(e.life*dureza());e.brutal_dmg=ceili(e.brutal_dmg*pegada());e.remate_de=dureza()*bendiciones.vida_remate()
 botin.marcar(e)
 if brote.is_empty():pentagramas.aparecer(Vector3(at.x,sim.level.surface(at.x,at.z,at.y),at.z),e.get("brutal_radio",.55))
 else:caldera.echar(sim,e,brote)
 e.delay=.6+rng.randf()*.7
 e.last_seen=p.p
 e.memory=60.
 e.awake=true
 if cuesta:campo.formar(e)
 return e

# La horda puede quedarse detrás al correr entre barrios, especialmente
# si su ruta está bloqueada por un coche. Vigilar sólo una vez por segundo.
# No eliminar, puntuar ni saltar enemigos: recuperar algún rezagado sin
# contacto visual y con la misma identidad y vida.
func vigilar_rezagados(sim,p,dt):
 reloj_vigilancia+=dt
 espera_reubicar=maxf(0.,espera_reubicar-dt)
 if reloj_vigilancia<VIGILAR_CADA:return
 var paso=reloj_vigilancia;reloj_vigilancia=0.
 var sospechosos=[]
 for e in sim.enemies:
  if e.life<=0:continue
  if e.get("enterrado",false) or e.get("presenta",false) or e.has("carro"):continue
  if e.get("arcade_held",false):
   if sim.players.values().any(func(q):return e.id==q.get("arcade_escudo",-1)):continue
   e.arcade_held=false;e.delay=maxf(e.delay,.7)
  if e.get("jefe_stun",0.)>0. or e.has("brote"):continue # conservar el remate temporal
  var at:Vector3=e.p
  p=Coop.cerca(sim,at,p)
  var invalido=not at.is_finite()
  var distancia=Vector2(at.x-p.p.x,at.z-p.p.z).length() if not invalido else INF
  var previa:Vector3=e.get("watch_pos",at)
  var previo=float(e.get("watch_dist",distancia))
  var avance=not invalido and previa.is_finite() and (at.distance_squared_to(previa)>.18*.18 or distancia<previo-.2)
  e.watch_pos=at;e.watch_dist=distancia
  e.watch_lejos=float(e.get("watch_lejos",0.))+paso if distancia>LEJOS else 0.
  # Uno en la calle y otro en los tejados: tras unos segundos, te sigue.
  var piso:bool=not invalido and not bajo_techo() and absf(at.y-float(e.get("brutal_flota",0.))-p.p.y)>5.
  e.watch_piso=float(e.get("watch_piso",0.))+paso if piso else 0.
  e.watch_atasco=float(e.get("watch_atasco",0.))+paso if distancia>(12. if bajo_techo() else DIST_MAX) and not avance else 0.
  if espera_reubicar>0.:continue
  if not (invalido or e.watch_lejos>=LEJOS_SEGUNDOS or e.watch_atasco>=ATASCO_SEGUNDOS or e.watch_piso>=PISO_SEGUNDOS):continue
  # No desaparecer en pantalla. Incluso si el jugador sólo gira la
  # cámara, esperar hasta perder línea de visión o quedar a su espalda.
  if not invalido and e.watch_piso<PISO_SEGUNDOS*2.5 and sim.level.visible(p.p+Vector3.UP*1.35,at+Vector3.UP*.9):
   var delta=at-p.p;delta.y=0.
   var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
   if distancia<LEJOS or frente.dot(delta.normalized())>-.35:continue
  var s=(1000. if invalido else minf(distancia,150.))+float(e.watch_atasco)*2.+float(e.watch_piso)*3.+(12. if e.get("jefe_arcade",false) else 0.)
  sospechosos.append({"e":e,"s":s})
 if sospechosos.is_empty():return
 sospechosos.sort_custom(func(a,b):return a.s>b.s)
 # Reaproximar varios actores (no nuevas bajas) cuando se corre entre
 # barrios. Las apariciones llevan el mismo aviso visual que la horda.
 for i in mini(MAX_REUBICACIONES,sospechosos.size()):
  var elegido=sospechosos[i].e
  p=Coop.cerca(sim,elegido.p,p)
  var at=destino_rezagado(sim,p,elegido)
  if at==Vector3.INF:continue
  elegido.p=at+Vector3.UP*float(elegido.get("brutal_flota",0.))
  elegido.home=at;elegido.goal=p.p;elegido.way=at;elegido.path=0.;elegido.vy=0.
  elegido.charge=0.;elegido.release=0.;elegido.delay=maxf(elegido.delay,.85)
  elegido.last_seen=p.p;elegido.memory=60.;elegido.awake=true
  elegido.watch_pos=elegido.p;elegido.watch_dist=Vector2(at.x-p.p.x,at.z-p.p.z).length()
  elegido.watch_lejos=0.;elegido.watch_atasco=0.;elegido.watch_piso=0.
  pentagramas.aparecer(Vector3(at.x,sim.level.surface(at.x,at.z,at.y),at.z),elegido.get("brutal_radio",.54))
  recuperados+=1
 espera_reubicar=REUBICAR_CADA

func destino_rezagado(sim,p,e)->Vector3:
 var radio=maxf(.54,minf(.80,float(e.get("brutal_radio",.54))))
 return seleccionar_cercano(sim,p,radio,e.get("jefe_arcade",false),true,e.id)

# Donde el río es de lava, meter los pies quema.
func lava(sim,dt:float):
 if campo==null or not campo.doble:return
 for p in sim.players.values():
  if p.hp<=0:continue
  p.arcade_quema=maxf(0.,float(p.get("arcade_quema",0.))-dt)
  if p.arcade_quema<=0. and campo.arde(p.p):p.arcade_quema=.5;sim.wound(p,9,Vector3(sin(p.dir.x),0,-cos(p.dir.x)))
func actualizar(sim,dt):
 lava(sim,dt)
 var p=Coop.guia(sim,self,dt)
 if p==null:return
 if cuesta:
  if not toma():cuesta.actualizar(sim,self,p,dt)
  if p.hp<=0:return
  # El tramo se acaba arriba, con sus oleadas limpias.
  if not victoria and superadas>=campo.OLAS and pausa<REPOSO_OLA-3.:victoria=true;sim.finished=true;return
 gentio=Coop.horda(sim);aguante_jefe=Coop.jefe(sim)
 if not victoria and iglesia and superadas>=FINAL_OLA:
  victoria=true
  sim.finished=true
  return
 aviso=maxf(0.,aviso-dt)
 caos_tiempo=maxf(0.,caos_tiempo-dt)
 resaca.reponer_aguante(sim,dt)
 p.arcade_caos=caos_tiempo>0.
 naranjos.avanzar(dt)
 debilidades.superadas=superadas
 debilidades.actualizar(dt)
 pentagramas.actualizar(dt)
 if not iglesia and sim.level==tejados.nivel:tejados.desatascar(p)
 acciones.actualizar(sim,self,p,dt)
 var quien=Coop.toca(sim,self,p)
 botin.actualizar(sim,quien,dt)
 pickups.actualizar(sim,quien,botin,dt)
 cofres.actualizar(sim,quien,dt)
 resaca.actualizar(sim,self,p,dt)
 leyendas.actualizar(sim,self,p,dt)
 cohetes.actualizar(sim,self,p,dt)
 lanzallamas.actualizar(sim,self,p,dt)
 bomba.actualizar(sim,self,p if bomba.fase!="" or bomba.objeto.is_empty() else Coop.cerca(sim,bomba.objeto.p,p),dt)
 presentacion.actualizar(sim,self,p,dt)
 infierno.actualizar(sim,self,p,dt)
 grietas.actualizar(sim,self,p,dt)
 if caldera.trepador.visto:caldera.trepador.actualizar(sim,self)
 bendiciones.actualizar(sim,self,p,dt)
 if Coop.varios(sim):Coop.demas(sim,self,p,dt)
 # La racha espera durante el contador: no hay a quién disparar.
 if cuenta_atras(sim)<=0:combo_tiempo=maxf(0.,combo_tiempo-dt)
 if combo_tiempo<=0.:combo=0
 vigilar_rezagados(sim,p,dt)
 if restantes(sim)==0:
  if ronda>0 and pausa<=0. and superadas<ronda:
   if not jefe_derrotado:
    # Reparar sólo una reserva perdida de jefe, nunca regalar una victoria.
    pendientes=1;elite_pendiente=ronda%5==0;siguiente=.5
   else:tras_tick(sim)
   return
  pausa-=dt
  if pausa<=0.:
   if not iglesia and ronda==FINAL_OLA-1:
    # La ruta es libre: tras la 19 se pasa directamente a San Miguel
    # desde cualquier calle, sin obligar a atravesar la ciudad.
    if not abrir_iglesia.is_valid() or not abrir_iglesia.call():
     anuncio="PREPARANDO "+ultima();aviso=1.5;return
    iglesia=true
   empezar(p)
   for q in sim.players.values():
    if not is_same(q,p):bendiciones.empieza_ola(q);q.brush_spares=mini(2,q.brush_spares+1)
   bomba.empieza_ola(sim,self,p)
   if iglesia and ronda==FINAL_OLA:
    anuncio="OLEADA 20 · "+ultima();aviso=4.

  return
 siguiente-=dt
 # Con las armas rotas la calle se vacía antes: el siguiente grupo no espera, y el
 # tiempo que te has ahorrado se llena con más gente, que también paga.
 if bendiciones.activa and siguiente>.5 and vivos(sim)<=2 and cuesta==null and pendientes>1:
  adelanto+=siguiente-.5;siguiente=.5
  var base:int=tamano(ronda);var mas=mini(int(adelanto*base/ventana(ronda)*Actos.REFUERZO),int(base*Actos.REFUERZO_TOPE)-refuerzos)
  if mas>=lote/2:
   adelanto=0.;refuerzos+=mas;pendientes+=mas
   for i in ceili(float(mas)/lote):grupos.append(mini(lote,mas-i*lote));separaciones.append(2.4)
   if aviso<=0.:anuncio="¡VIENEN MÁS!";aviso=1.4
 # La última plaza de cada oleada siempre pertenece al jefe; no aparece
 # hasta que hayan caído todos los demás. Un escudo retenido tampoco
 # puede impedir que se alcance este cierre.
 if pendientes==1:
  if vivos(sim)==1 and p.arcade_escudo>=0:acciones.soltar(sim,self,p,true)
  if vivos(sim)==0 and siguiente<=0.:
   if not sacar_jefe(sim,p):fallos_spawn+=1;siguiente=.9
   else:
    fallos_spawn=0
    if not bomba.manda():presentacion.empezar(sim,self,p)
  return
 if pendientes<=0:return
 if siguiente>0.:
  if siguiente>=1.8 and aviso<=0. and vivos(sim)==0 and not respiro_anunciado and cuesta==null:
   anuncio="RESPIRA · PRÓXIMO GRUPO";aviso=minf(1.7,siguiente);respiro_anunciado=true
  return
 var caben:int=MAX_VIVOS if cuesta==null else campo.MAX_VIVOS
 if vivos(sim)>=caben:return
 # Si el grupo no cabe o falla una aparición, se completa en el siguiente
 # intento breve. No se pierde una plaza ni se reprograma la pausa larga.
 var objetivo=grupo_restante if not grupos.is_empty() else lote
 if objetivo<=0.:objetivo=lote
 var cantidad=mini(pendientes-1,mini(objetivo,caben-vivos(sim)))
 var creados=0
 var pesados=sim.enemies.filter(func(e):return e.life>0 and e.get("brutal","")=="cofrade_maza").size()
 for i in cantidad:
  var toca:Dictionary=cuadrilla.turno(sim,self,p)
  var brote:Dictionary=caldera.elegir(sim,self,p) if toca.is_empty() else {}
  var at:Vector3=toca.p if not toca.is_empty() else (punto(sim,p) if brote.is_empty() else brote.a)
  if at==Vector3.INF:fallos_spawn+=1;break
  fallos_spawn=0
  var brutal=demonios.elegir(ronda,pendientes,rng,false,pesados)
  if brutal.is_empty():fallos_spawn+=1;break
  if brote.has("trepa"):brutal=caldera.trepador.quien(sim,self)
  if not toca.is_empty():brutal=toca.a
  if brutal=="cofrade_maza":pesados+=1
  var e=nacer(sim,p,at,brutal,brote)
  if not toca.is_empty():cuadrilla.presentar(self,e)
  # Preservar la mezcla de contacto y disparos, sin medallas ni ramos.
  if brutal not in ["cofrade_maza","trepador","trepador_mayor"] and not e.arcade_especial:
   var lanzador=pendientes%9==0 or pendientes%7==0
   e.lanzador_arcade=lanzador or brutal=="paloma" or rng.randf()<(.28 if cuesta==null else .1)
   if not e.lanzador_arcade:
    e.brutal_bolt=-1;e.brutal_hold=1.35;e.brutal_alcance=2.1
  pendientes-=1;creados+=1
 if not grupos.is_empty():grupo_restante=maxi(0,grupo_restante-creados)
 if pendientes==1:siguiente=.65
 elif creados<cantidad or (not grupos.is_empty() and grupo_restante>0):siguiente=.9 if fallos_spawn>0 else .25
 else:terminar_grupo()
# El aviso sólo promete lo que el arma en mano recibe de verdad.
func aviso_caos(gun:int)->String:
 if not Arms.firearm(gun):return "¡CAOS!  GOLPES RÁPIDOS · PUNTOS ×2"
 return "¡CAOS!  PUNTOS ×2" if Arms.semiautomatica(gun) else "¡CAOS!  RÁFAGA GRATIS · PUNTOS ×2"
# Los picos del Cepillo no se pierden: se guardan hasta sumar un crédito.
func cobrar_bajas(cuanto:float):
 picos+=cuanto;var n=int(picos+.0001);picos-=n;zonas.creditos+=n
func baja(p,e):
 demonios.registrar_muerte(e)
 var final_jefe:bool=e.get("jefe_arcade",false)
 var premio=PAGA_GRANDE if e.get("elite_arcade",false) else (PAGA_JEFE if final_jefe else 0)
 cobrar_bajas((resaca.credito()+premio)*bendiciones.factor_credito())
 bendiciones.baja(self,p,e)
 # Sin tope: el Caos salta cada ocho bajas y con un máximo dejaba de llegar.
 combo+=1
 combo_tiempo=bendiciones.tiempo_racha()
 mejor_combo=maxi(mejor_combo,combo)
 puntuacion+=(100*mini(6,1+int(combo/4))+(50 if e.k in [2,3,4,5,9,10,11] else 0))*(2 if caos_tiempo>0. else 1)
 # Munición física: ni las bajas ni las oleadas reponen cargadores.
 var invita=combo%RONDA_CADA==0
 var soltado:String=botin.baja(p,e,invita)
 acciones.baja(self,p,e)
 if combo%bendiciones.cada_caos()==0 and caos_tiempo<=0.:
  caos_activaciones+=1
  caos_tiempo=4.
  p.arcade_caos=true
  anuncio=aviso_caos(p.gun)
  aviso=2.8
  if invita and soltado.is_empty():convidar(p)
 elif invita:
  anuncio="¡RONDA INVITADA!  "+(soltado if not soltado.is_empty() else convidar(p))
  aviso=1.9
 if final_jefe:
  puntuacion+=300+ronda*40
  anuncio="¡JEFE ABATIDO! +%d CR"%premio
  aviso=2.7
  # Con pareja, la oleada no acaba hasta que caen los dos.
  if e.has("ley") and leyendas.baja(self,e):
   anuncio="¡CAE %s! QUEDA %s"%[demonios.nombre(e.brutal),leyendas.pareja_viva(e).jefe_nombre]
  else:jefe_derrotado=true
# Si no te hace falta munición, la ronda se paga de otra forma.
func convidar(p)->String:
 if int(p.get("arcade_granadas",0))<botin.MAX_PETARDOS:p.arcade_granadas=int(p.get("arcade_granadas",0))+1;return "PETARDO +1"
 var tope:int=p.get("arcade_vida_max",100)
 if p.hp<tope:p.hp=mini(tope,p.hp+10);return "+10 VIDA"
 puntuacion+=300
 return "+300 PTS"
func tras_tick(sim):
 if ronda>0 and superadas<ronda and restantes(sim)==0 and pausa<=0. and jefe_derrotado:
  pausa=REPOSO_OLA
  puntuacion+=ronda*250
  zonas.creditos+=PAGA_OLEADA
  superadas=maxi(superadas,ronda)
  if sim.players.has(1):
   var p=sim.players[1]
   for q in sim.players.values():
    if not is_same(q,p) and bendiciones.nivel("despensa")>0:bendiciones.municion(q,[.34,.5,.8,1.,1.,1.][bendiciones.ef("despensa")-1])
   bendiciones.superada(self,p)
   if not iglesia:acciones.acercar_barriles(sim,self,Coop.cerca(sim,p.p,p))
  anuncio="¡JEFE ABATIDO · OLEADA LIMPIA!  +%d PTS"% (ronda*250)
  aviso=3.2
  if not leyendas.huellas.is_empty():anuncio="LOS NIÑOS CALLAN · SIGUE LAS HUELLAS";aviso=4.
  for d in pickups.liberadas(superadas):anuncio="¡SELLO ROTO!  %s EN %s"%[Arms.ARCADE_NAMES[d.gun],str(sim.level.district(d.p)).to_upper()]

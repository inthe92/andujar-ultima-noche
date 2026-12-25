extends RefCounted
## Vista 2D de Arcade: ilustraciones propias prioritarias, con respaldo local o Freedoom BSD. No simulación.
## dibujar() se llama desde el evento draw del CanvasItem; devuelve false para
## que el juego use su representación habitual si faltan recursos.
const Arms=preload("res://noche/armas.gd")
const Acciones=preload("res://noche/arcade/brutal_acciones.gd")
const ROOT="res://noche/arcade/recursos_brutal/"
const ROOT_LIBRE="res://noche/arcade/recursos_freedoom/"
const ROOT_PROPIO="res://noche/arcade/recursos_propios/"
const ALIAS=["pistola","escopeta","sierra","punos_berserk","fusil","ballesta","doble","minigun","plasma","bfg","desbrozadora","lanzacohetes"]
const LONA=Vector2(320,168)
var ruta_recursos:=ROOT
var manifest:Dictionary={}
var cache:Dictionary={}
var grupos_propios:Dictionary={}
var cache_sonidos:Dictionary={}
var revisado:=false

func cargar()->bool:
 if revisado:return not manifest.is_empty()
 revisado=true
 if ruta_recursos==ROOT and (OS.has_feature("web") or "--freedoom" in OS.get_cmdline_user_args() or not FileAccess.file_exists(ROOT+"manifest.json")):
  ruta_recursos=ROOT_LIBRE
 var p=ruta_recursos+"manifest.json"
 if not FileAccess.file_exists(p):return false
 var d=JSON.parse_string(FileAccess.get_file_as_string(p))
 if d is Dictionary:manifest=d
 if not manifest.is_empty():
  var p_propio=ROOT_PROPIO+"armas_propias.json"
  if FileAccess.file_exists(p_propio):
   var propias=JSON.parse_string(FileAccess.get_file_as_string(p_propio))
   if propias is Dictionary:
    for alias in propias.get("sets",{}):
     var grupo:Dictionary=propias.sets[alias]
     var reposo:Array=grupo.get("states",{}).get("idle",[])
     if reposo.is_empty() or grupo.get("frames",{}).is_empty():continue
     var cuadro:Dictionary=grupo.frames.get(str(reposo[0]),{})
     if cuadro.is_empty() or not ResourceLoader.exists(ROOT_PROPIO+str(cuadro.get("file","")),"Texture2D"):continue
     manifest.sets[alias]=grupo
     grupos_propios[alias]=true
 return not manifest.is_empty()

func raiz_grupo(grupo:String)->String:
 return ROOT_PROPIO if grupos_propios.has(grupo) else ruta_recursos

func disponible(kind:int)->bool:
 if kind<0 or kind>=ALIAS.size() or not cargar():return false
 var grupo:Dictionary=manifest.get("sets",{}).get(ALIAS[kind],{})
 var idle:Array=grupo.get("states",{}).get("idle",[])
 return not idle.is_empty() and _textura(ALIAS[kind],str(idle[0]))!=null

func _textura(grupo:String,nombre:String)->Texture2D:
 var clave=grupo+"/"+nombre
 if cache.has(clave):return cache[clave]
 var fotograma:Dictionary=manifest.get("sets",{}).get(grupo,{}).get("frames",{}).get(nombre,{})
 if fotograma.is_empty():return null
 var origen=raiz_grupo(grupo)
 var ruta=origen+str(fotograma.file)
 var tex:Texture2D
 if origen in [ROOT_LIBRE,ROOT_PROPIO] and ResourceLoader.exists(ruta):
  tex=load(ruta) as Texture2D
 elif not OS.has_feature("web") and FileAccess.file_exists(ruta):
  var img=Image.load_from_file(ProjectSettings.globalize_path(ruta))
  if img!=null and not img.is_empty():tex=ImageTexture.create_from_image(img)
 if tex!=null:cache[clave]=tex
 return tex

func _elegir(lista:Array,progreso:float)->String:
 if lista.is_empty():return ""
 return str(lista[clampi(int(progreso*lista.size()),0,lista.size()-1)])

# Una llama larga parece un arma congelada. El destello usa sólo una
# fracción breve del ciclo real, dejando las demás poses para el peso y
# recuperación. No cambia la cadencia ni la munición de la simulación.
func disparo_propio(lista:Array,tiempo:float,duracion:float)->String:
 if lista.size()<2 or duracion<=0.:return _elegir(lista,0.)
 var n=0
 for pose in lista:
  if not str(pose).begins_with("destello"):break
  n+=1
 if n==0 or n==lista.size():return _elegir(lista,tiempo/duracion)
 var destello=minf(.065,duracion*.43)
 if tiempo<destello:return str(lista[clampi(int(tiempo/destello*n),0,n-1)])
 var fase=clampf((tiempo-destello)/(duracion-destello),0.,.999)
 return str(lista[n+clampi(int(fase*(lista.size()-n)),0,lista.size()-n-1)])

# La recarga es un gesto seguido: el arma baja con su pose de reposo, cambia de
# dibujo en el punto más hundido, trabaja y vuelve a subir ya cargada. Reposo y
# recarga están dibujados con distinta inclinación; el giro acerca una a la otra
# justo en el cambio. No altera duración, munición ni ningún PNG.
const RECARGA_INICIO=.13
const RECARGA_FIN=.80
# La ballesta ya está inclinada en reposo: entra antes en faena.
const BALLESTA_INICIO=.09
# La escopeta abre y cierra en 0,12 s: necesita un recorrido más corto.
const GESTO_PESO={"pistola":.42,"escopeta":.68,"fusil":.9,"doble":1.1,"ballesta":1.05,"lanzacohetes":.8}
const GESTO_BAJA=.13
const GESTO_GIRO=.17
const GESTO_PASO_BAJA=.05
const GESTO_PASO_GIRO=.06
# Poses de trabajo, sin la de reposo con la que acaban algunas listas.
func trabajo(lista:Array)->Array:return lista.filter(func(n):return n!="lista" and n!="reposo")
func pose_recarga(s:Dictionary,etapa:int,t:float)->String:
 var reposo:Array=s.get("idle",[])
 match etapa:
  Arms.OPEN:return str(reposo[0]) if t<.5 else _elegir(trabajo(s.get("open",reposo)),(t-.5)*2.)
  Arms.INSERT:return _elegir(s.get("insert",reposo),t)
  Arms.CLOSE:
   var cierre:Array=s.get("close",reposo)
   return str(cierre[0] if t<.5 else cierre.back())
 var lista:Array=s.get("reload",reposo)
 if t<RECARGA_INICIO:return str(reposo[0])
 if t>=RECARGA_FIN:return str(lista.back())
 return _elegir(trabajo(lista),(t-RECARGA_INICIO)/(RECARGA_FIN-RECARGA_INICIO))
# Cambios de dibujo de la etapa: [momento, entra, sale, tipo]. Tipo 0 es un paso
# del trabajo; 1, de reposo a trabajo; 2, de trabajo a reposo.
func cortes(grupo:String,etapa:int)->Array:
 match etapa:
  Arms.OPEN:return [[.5,.5,.5,1],[1.,.4,0.,0]]
  # Cada cartucho: la mano baja a por él, sube y empuja.
  Arms.INSERT:return [[0.,0.,.45,0],[1.,.35,0.,0]]
  Arms.CLOSE:return [[0.,0.,.4,0],[.5,.4,.5,2]]
  Arms.MAG:
   if grupo=="ballesta":return [[BALLESTA_INICIO,BALLESTA_INICIO,.16,0],[.32,.12,.20,0],[.628,.14,.30,0]]
   var n:int=trabajo(manifest.sets[grupo].states.get("reload",[])).size()
   var salida=[[RECARGA_INICIO,RECARGA_INICIO,.26,1],[RECARGA_FIN,.15,1.-RECARGA_FIN,2]]
   for i in range(1,n):salida.append([lerpf(RECARGA_INICIO,RECARGA_FIN,float(i)/n),.10,.18,0])
   return salida
 return []
# x,y en fracción del lado corto; z, giro en radianes. Empieza y acaba en cero.
func gesto_recarga(grupo:String,p:Dictionary)->Vector3:
 var etapa=int(p.get("stage_r",0))
 if not p.get("arcade",false) or not GESTO_PESO.has(grupo) or not grupos_propios.has(grupo) or etapa<=0 or etapa>=Arms.TIMES.size() or float(p.get("swap_time",0.))>0.:return Vector3.ZERO
 var t=clampf(float(p.get("progress",0.))/float(Arms.TIMES[etapa]),0.,1.)
 var suma=Vector3.ZERO
 for c in cortes(grupo,etapa):
  var antes:bool=t<c[0]
  var ancho:float=c[1] if antes else c[2]
  if ancho<=0.:
   if t!=c[0]:continue
   ancho=1.
  var x:float=absf(t-c[0])/ancho
  if x>=1.:continue
  # Entra acelerando; sale con un rebote corto, como algo que pesa.
  var f:float=cos(PI*.5*x)*cos(PI*.5*x) if antes else (1.-x)*(1.-x)*cos(3.2*x)
  if c[3]==0:suma+=Vector3(.012,GESTO_PASO_BAJA,GESTO_PASO_GIRO)*f
  else:suma+=Vector3(0.,GESTO_BAJA,GESTO_GIRO*(-1. if antes==(c[3]==1) else 1.))*f
 # Vueltas de manivela de la ballesta.
 if grupo=="ballesta" and etapa==Arms.MAG and t>BALLESTA_INICIO and t<.32:
  var v=(t-BALLESTA_INICIO)/(.32-BALLESTA_INICIO);suma+=Vector3(.006*sin(v*TAU*2.),.008*(1.-cos(v*TAU*2.)),.022*sin(v*TAU*2.))*sin(v*PI)
 return suma*float(GESTO_PESO[grupo])

# Aplica el gesto a las cuatro esquinas ya colocadas. Tras girar baja lo justo
# para que ninguna esquina inferior, donde se cortan los antebrazos, se asome.
func mover_esquinas(pol:Array,gesto:Vector3,lado:float,eje:Vector2):
 var antes=INF
 var despues=INF
 for i in 4:
  if i>=2:antes=minf(antes,pol[i].p.y)
  pol[i].p=eje+(pol[i].p-eje).rotated(gesto.z)+Vector2(gesto.x,gesto.y)*lado
  if i>=2:despues=minf(despues,pol[i].p.y)
 for v in pol:v.p.y+=maxf(0.,antes-despues)

## Estado visual reproducible a partir de los datos ya existentes del arma.
func alias_para(p:Dictionary,kind:int)->String:
 return "lanzallamas" if float(p.get("arcade_llamas",0.))>0. and grupos_propios.has("lanzallamas") else ALIAS[kind]
func fotograma(p:Dictionary,kind:int,reloj:float)->String:
 if not disponible(kind):return ""
 var s:Dictionary=manifest.sets[alias_para(p,kind)].states
 var reposo:Array=s.get("idle",[])
 if alias_para(p,kind)=="lanzallamas":return preload("res://noche/arcade/lanzallamas.gd").pose(p,s,reloj)
 var estado="idle"
 var fase=0.
 var cambio=float(p.get("swap_time",0.))
 var recarga=int(p.get("stage_r",0))
 var shot=float(p.get("shot",0.))
 var cooldown=float(p.get("cool",0.))
 # La nueva hoja de ballesta distingue una cámara vacía de una cargada.
 # El destello es breve y la recuperación acaba en vacío hasta la recarga.
 if kind==Arms.BALLESTA and grupos_propios.has("ballesta") and s.has("empty"):
  var cargas:Array=p.get("arcade_cargas",[])
  var cargada=cargas.size()>kind and int(cargas[kind])>0
  if recarga>0 and recarga<Arms.TIMES.size():
   var progreso=float(p.get("progress",0.))/float(Arms.TIMES[recarga])
   if progreso<BALLESTA_INICIO and p.get("arcade",false) and not cargada:return str(s.empty[0])
   var animacion:Array=s.get("reload",reposo)
   return str(animacion[0] if progreso<.32 else (animacion[1] if not cargada else animacion[2]))
  if cambio<=0. and cooldown>0. and int(p.get("shots",0))>0:
   var ciclo=float(p.get("arcade_ciclo",Arms.ARCADE_CAD[kind]))
   if ciclo<=0.:ciclo=Arms.cadencia(p,kind)
   var tiempo=maxf(0.,ciclo-cooldown)
   var fuego:Array=s.get("fire",reposo)
   return str(fuego[0] if tiempo<.075 else (fuego[1] if tiempo<.38 else fuego[2]))
  return str(reposo[0] if cargada else s.empty[0])
 if cambio>0.:
  if cambio<=.105:
   estado="select";fase=1.-cambio/.105
  else:
   estado="select";fase=(cambio-.105)/.105
 elif recarga>0 and recarga<Arms.TIMES.size():
  estado={Arms.OPEN:"open",Arms.INSERT:"insert",Arms.CLOSE:"close"}.get(recarga,"reload")
  fase=clampf(float(p.get("progress",0.))/float(Arms.TIMES[recarga]),0.,.999)
  if p.get("arcade",false) and GESTO_PESO.has(alias_para(p,kind)) and grupos_propios.has(alias_para(p,kind)):
   return pose_recarga(s,recarga,fase)
 elif kind==Arms.BRUSH and p.get("arcade",false) and grupos_propios.has("sierra") and shot>0.:
  # El daño sigue a su frecuencia real; seis poses de corte forman un
  # bucle independiente en vez de reiniciar la escena en cada contacto.
  var cortes:Array=s.get("fire",reposo)
  if not p.get("was_down",true) and shot<.07:return str(cortes.back())
  var t=float(p.get("arcade_anim_sierra",0.))
  return _elegir(cortes,fposmod(t,.32)/.32)
 elif kind==10:
  if shot>0.:
   estado="fire"
   var visual_ciclo=float(Arms.ARCADE_CAD[kind]) if kind<Arms.ARCADE_CAD.size() else .32
   if kind<Arms.ARCADE_CAD.size():visual_ciclo=Arms.cadencia(p,kind)
   fase=1.-clampf(shot/(visual_ciclo+.025),0.,1.)
  # Motor al ralentí: alterna sus dos poses de reposo.
  else:fase=fposmod(reloj*8.,1.)
 elif kind==Arms.SHAKER and p.get("arcade",false) and shot>0.:
  estado="fire_alt" if int(p.get("shots",0))%2==0 and s.has("fire_alt") else "fire"
  fase=1.-clampf(shot/(maxf(.1,float(p.get("arcade_ciclo",Arms.ARCADE_CAD[kind])))+.025),0.,1.)
 elif kind in [Arms.BRUSH,Arms.SHAKER] and shot>0.:
  estado="fire"
  fase=1.-clampf(shot/(float(Arms.RATE[kind])+.025),0.,1.)
 elif Arms.firearm(kind) and cooldown>0. and int(p.get("shots",0))>0:
  # El ciclo se fija al disparar y no cambia si entra/sale el modo Caos
  # en mitad del fotograma. Nunca reinicia por otro toque del gatillo.
  var cadencia=float(p.get("arcade_ciclo",0.))
  if cadencia<=0.:cadencia=float(Arms.cadencia(p if p.get("arcade",false) or kind<Arms.COUNT else {"arcade":true},kind))
  var tiempo=maxf(0.,cadencia-cooldown)
  var duracion=cadencia if kind in [Arms.SHOTGUN,Arms.SIDEARM,Arms.BALLESTA] else minf(.55 if kind==Arms.LANZACOHETES else (.46 if kind==Arms.DOBLE else .21),cadencia)
  if tiempo<duracion:
   if p.get("arcade",false) and grupos_propios.has(alias_para(p,kind)):
    return disparo_propio(s.get("fire",reposo),tiempo,duracion)
   estado="fire";fase=clampf(tiempo/duracion,0.,.999)
 elif kind==Arms.BRUSH:
  fase=fposmod(reloj*8.,1.)
 var lista:Array=s.get(estado,reposo)
 var nombre=_elegir(lista,fase)
 return nombre if nombre!="" else _elegir(reposo,0.)

# Encuadre exclusivo de la motosierra propia. Transformación uniforme de la
# lona original: giro y desplazamiento equilibrados para que los dos bordes
# de los guantes (incluido el extremo inferior derecho) queden detrás del HUD.
# El icono conserva su orientación y proporciones.
const SIERRA_ANGULO=-25.*PI/180.
const SIERRA_AUMENTO=1.45
const SIERRA_PIVOTE=Vector2(160,168)
const SIERRA_DESPLAZA=Vector2(25,40)
# La hoja de la desbrozadora muestra el cuerpo desde la parte inferior y
# los brazos salen por ambos lados. Compensar ambos cortes con su propio
# encuadre, dejando el disco entero, visible a la izquierda de la retícula.
const DESBROZADORA_ANGULO=-30.*PI/180.
const DESBROZADORA_AUMENTO=1.55
const DESBROZADORA_DESPLAZA=Vector2(56,66)
func aplicar_encuadre_desbrozadora(logica:Vector2,origen:Vector2,escala:float)->Vector2:
 return origen+(SIERRA_PIVOTE+DESBROZADORA_DESPLAZA+(logica-SIERRA_PIVOTE).rotated(DESBROZADORA_ANGULO)*DESBROZADORA_AUMENTO)*escala

# Ilustración propia del lanzacohetes arcade: encuadre uniforme que mantiene
# ambos antebrazos bajo el HUD. La textura conserva dos muestras por punto.
func aplicar_encuadre_lanzacohetes(logica:Vector2,origen:Vector2,escala:float)->Vector2:
 return origen+(SIERRA_PIVOTE+Vector2(25,26)+(logica-SIERRA_PIVOTE)*1.12)*escala

func aplicar_encuadre_sierra(logica:Vector2,origen:Vector2,escala:float)->Vector2:
 return origen+(SIERRA_PIVOTE+SIERRA_DESPLAZA+(logica-SIERRA_PIVOTE).rotated(SIERRA_ANGULO)*SIERRA_AUMENTO)*escala

# Recorta el cuadrilátero ya girado contra la ventana y el borde superior
# del HUD, con interpolación UV exacta. No recorta las texturas en disco ni
# depende de que el color del HUD tape lo que queda por debajo.
func contorno_sierra(frame:Dictionary,tam:Vector2,origen:Vector2,escala:float,clip:Rect2,grupo:String="sierra",gesto:=Vector3.ZERO,lado:=0.)->Array:
 var pol:Array=[]
 # PNG de detalle 2x, posición y tamaño de la lona siguen en puntos lógicos.
 var logico=tam/maxf(1.,float(frame.get("density",1)))
 for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
  var pos=Vector2(frame.x,frame.y)+uv*logico
  var at=aplicar_encuadre_desbrozadora(pos,origen,escala) if grupo=="desbrozadora" else (aplicar_encuadre_lanzacohetes(pos,origen,escala) if grupo=="lanzacohetes" else origen+pos*escala if grupo=="lanzallamas" else aplicar_encuadre_sierra(pos,origen,escala))
  pol.append({"p":at,"uv":uv})
 if gesto!=Vector3.ZERO:mover_esquinas(pol,gesto,lado,Vector2(origen.x+160.*escala,clip.end.y))
 return recortar(pol,clip)

func recortar(pol:Array,clip:Rect2)->Array:
 for borde in 4:
  var eje:int=borde/2
  var menor=borde%2==0
  var limite:float=clip.position[eje] if menor else clip.end[eje]
  var salida:Array=[]
  if pol.is_empty():return salida
  var previo=pol.back()
  var queda=previo.p[eje]>=limite if menor else previo.p[eje]<=limite
  for actual in pol:
   var dentro=actual.p[eje]>=limite if menor else actual.p[eje]<=limite
   if queda!=dentro:
    var t=clampf((limite-previo.p[eje])/(actual.p[eje]-previo.p[eje]),0.,1.)
    salida.append({"p":previo.p.lerp(actual.p,t),"uv":previo.uv.lerp(actual.uv,t)})
   if dentro:salida.append(actual)
   previo=actual;queda=dentro
  pol=salida
 return pol

func dibujar_sierra(canvas:CanvasItem,tex:Texture2D,frame:Dictionary,origen:Vector2,escala:float,clip:Rect2,grupo:String="sierra",gesto:=Vector3.ZERO,lado:=0.):
 pintar(canvas,tex,contorno_sierra(frame,Vector2(tex.get_size()),origen,escala,clip,grupo,gesto,lado))

func pintar(canvas:CanvasItem,tex:Texture2D,pol:Array):
 if pol.size()<3:return
 var puntos=PackedVector2Array()
 var uv=PackedVector2Array()
 var colores=PackedColorArray()
 for v in pol:
  puntos.append(v.p);uv.append(v.uv);colores.append(Color.WHITE)
 canvas.draw_polygon(puntos,colores,uv,tex)

# Encuadre por familia, constante durante todas las poses. La lona real
# sigue siendo 320×168; no reescalamos o estiramos PNG de manera individual.
const PERFILES={
 # Tamaño horizontal, vertical y margen de antebrazo bajo la interfaz.
 "pistola":Vector3(1.16,1.35,7.),
 "escopeta":Vector3(1.16,1.43,8.),
 "fusil":Vector3(1.19,1.45,8.),
 "doble":Vector3(1.19,1.44,8.),
 "ballesta":Vector3(1.11,1.38,10.),
 "punos_berserk":Vector3(.98,1.14,9.),
 "sierra":Vector3(1.04,.92,0.),
 "desbrozadora":Vector3(1.04,.94,0.),
 "lanzacohetes":Vector3(1.04,.93,0.),
 "lanzallamas":Vector3(1.12,1.10,0.),
 "accion_patada":Vector3(1.22,1.30,6.),
 "accion_granada":Vector3(1.15,1.28,7.),
 "accion_remate":Vector3(1.35,1.43,8.)
}
# El arma no es la retícula. Offset artístico relativo al lado corto:
# las armas de una mano a la derecha, ballesta algo a la izquierda,
# doble y puños simétricos; máquinas largas conservan su propio giro.
const LADO={"pistola":.10,"escopeta":.055,"fusil":.063,"doble":-.018,"ballesta":-.04,"punos_berserk":0.}
# Cuánto se aparta al recargar: lo justo para no tapar la mira y sin meter las
# manos detrás de los paneles de vida y munición.
const LADO_RECARGA={"pistola":-.36,"escopeta":.45,"fusil":.45,"doble":-.30,"ballesta":-.10,"lanzacohetes":.10}
# Envolvente máxima real de cada hoja propia, incluyendo destellos, recarga
# y los tres encuadres girados. Mantiene escala constante a lo largo del
# ciclo; la retícula no depende de la posición del arma. Reservar el 58%
# superior en horizontal y mantener tamaño natural en vertical.
const LIMITE_SUPERIOR={"pistola":0.,"escopeta":5.,"fusil":17.,"doble":16.,"ballesta":9.,"punos_berserk":17.,"sierra":-11.,"desbrozadora":-20.,"lanzacohetes":20.,"lanzallamas":65.,"accion_patada":7.,"accion_granada":12.,"accion_remate":1.}
# Las armas largas en reposo son más pequeñas que sus poses de fogonazo o
# recarga. Su escala base se calcula sobre la pose de partida, no sobre un
# extremo transitorio. Sólo el fotograma alto baja un poco hacia el borde,
# con límite de desplazamiento para no esconder la parte útil del sprite.
const LIMITE_REPOSO={"pistola":73.,"escopeta":69.,"fusil":68.,"doble":74.,"ballesta":22.}
const MIRA_LIBRE=.56
const REPOSO_LIBRE=.62
const HUNDIMIENTO_MAX=.065
func escala_segura(grupo:String,w:float,h:float,bottom:float,perfil:Vector3)->float:
 var reposo=LIMITE_REPOSO.has(grupo)
 var alto=maxf(1.,168.-perfil.z-float(LIMITE_REPOSO.get(grupo,LIMITE_SUPERIOR.get(grupo,0.))))
 # Margen máximo de ADS y de movimiento, pero no reduce por cada pose.
 var reserva=minf(w,h)*.022+2.
 return maxf(.05,(bottom-h*(REPOSO_LIBRE if reposo else MIRA_LIBRE)-reserva)/alto)
func encuadre(grupo:String,w:float,h:float,bottom:float,tactil:bool)->Vector3:
 var perfil:Vector3=PERFILES.get(grupo,Vector3(1.,.86,6.))
 var vertical=tactil and w<h
 var escala=minf(minf(w,h)*.00365,w/320.)*(perfil.y if vertical else perfil.x)
 escala=minf(escala,escala_segura(grupo,w,h,bottom,perfil))
 var centro=w*.5+minf(w,h)*float(LADO.get(grupo,0.))
 var origen=Vector2(centro-LONA.x*escala*.5,bottom-(LONA.y-perfil.z)*escala)
 return Vector3(origen.x,origen.y,escala)

func fase_lateral(p:Dictionary)->float:
 var stage=int(p.get("stage_r",0))
 if stage<=0 or stage>=Arms.TIMES.size():return 0.
 var t=clampf(float(p.get("progress",0.))/float(Arms.TIMES[stage]),0.,1.)
 match stage:
  Arms.OPEN:return smoothstep(0.,.72,t)
  Arms.INSERT:return 1.
  Arms.CLOSE:return 1.-smoothstep(.15,1.,t)
  _:return smoothstep(0.,.20,t)*(1.-smoothstep(.78,1.,t))

func encuadre_pose(grupo:String,w:float,h:float,bottom:float,tactil:bool,p:Dictionary,frame:Dictionary,logico:Vector2)->Vector3:
 var ajuste=encuadre(grupo,w,h,bottom,tactil)
 var perfil:Vector3=PERFILES.get(grupo,Vector3(1.,.86,6.))
 var especial=grupo in ["sierra","desbrozadora","lanzacohetes","lanzallamas"]
 var lateral=fase_lateral(p) if LADO_RECARGA.has(grupo) else 0.
 var centro=ajuste.x+LONA.x*ajuste.z*.5
 centro+=minf(w*.13,minf(w,h)*.22)*lateral*float(LADO_RECARGA.get(grupo,0.))
 var escala=ajuste.z*lerpf(1.,.79 if LIMITE_REPOSO.has(grupo) else (.86 if w<h else .92),lateral)
 if not especial:
  # Ajuste sólo de encuadre: en los brazos anchos de la recarga, el
  # sprite se desplaza y baja sin que el PNG se deforme ni salga de pantalla.
  var izquierda=maxf(1.,160.-float(frame.x))
  var derecha=maxf(1.,float(frame.x)+logico.x-160.)
  var maximo=minf((centro-6.)/izquierda,(w-centro-6.)/derecha)
  escala=minf(escala,maximo)
  # Mantener una silueta de tamaño razonable y permitir que el centro se
  # corrija antes que encoger demasiado una pose lateral.
  if escala<ajuste.z*.74:
   escala=maxf(ajuste.z*.74,escala)
   var limite_izq=6.+izquierda*escala;var limite_der=w-6.-derecha*escala
   if limite_izq<=limite_der:centro=clampf(centro,limite_izq,limite_der)
   else:
    escala=minf(escala,(w-12.)/(izquierda+derecha))
    centro=clampf(centro,6.+izquierda*escala,w-6.-derecha*escala)
  # Mantener destellos dentro de la parte visible aunque la vista sea baja.
  var alto=168.-float(frame.y)-perfil.z
  if alto>0.:
   var hundimiento=h*HUNDIMIENTO_MAX if LIMITE_REPOSO.has(grupo) else 0.
   escala=minf(escala,maxf(1.,bottom-h*MIRA_LIBRE-minf(w,h)*.022-2.+hundimiento)/alto)
 var y=bottom-(168.-perfil.z)*escala+lateral*minf(w,h)*.025
 if not especial:
  # Incluso en ventana baja o ADS, el extremo del antebrazo no debe flotar.
  y+=maxf(0., minf(w,h)*.015+1.-perfil.z*escala)
  if LIMITE_REPOSO.has(grupo):
   y+=maxf(0.,h*MIRA_LIBRE+minf(w,h)*.022+2.-(y+float(frame.y)*escala))
 return Vector3(centro-160.*escala,y,escala)

# El estado visual recibe los temporizadores de gameplay. No produce
# daño, granadas ni remates; si falta el arte retorna al sprite habitual.
func accion_visual(p:Dictionary)->Dictionary:
 if not cargar():return {}
 # ejecucion.gd decide el arma del remate: machete o patada.
 var remate="accion_remate" if p.get("arcade_remate_evento",{}).get("arma","")=="machete" else "accion_patada"
 var opciones=[[remate,"arcade_remate_fx",Acciones.DURACION_REMATE],["accion_patada","arcade_kick_fx",.3],["accion_granada","arcade_grenade_fx",.48],["accion_burla","arcade_taunt_fx",.56]]
 for accion in opciones:
  var tiempo=float(p.get(accion[1],0.))
  if tiempo<=0. or not manifest.get("sets",{}).has(accion[0]):continue
  var sec:Array=manifest.sets[accion[0]].states.get("idle",[])
  if sec.is_empty():continue
  var avance=1.-tiempo/float(accion[2])
  if accion[1]=="arcade_remate_fx":
   # La quinta de las ocho poses es la del golpe y llega con él.
   var toca:float=Acciones.CONTACTO_PATADA/Acciones.DURACION_REMATE
   avance=avance/toca*.5 if avance<toca else .5+(avance-toca)/(1.-toca)*.5
  var pose=_elegir(sec,clampf(avance,0.,.999))
  if _textura(accion[0],pose):return {"grupo":accion[0],"nombre":pose}
 return {}

# El remate es lo único que puede cruzar el centro: el mundo está parado y no se
# apunta. Entra desde abajo, carga hacia atrás, se echa encima al golpear y se va.
func dibujar_remate(canvas:CanvasItem,tex:Texture2D,frame:Dictionary,machete:bool,w:float,h:float,bottom:float,resta:float):
 var t:float=Acciones.DURACION_REMATE-resta;var c:float=Acciones.CONTACTO_PATADA;var tau=t-c
 var vertical=h>w
 # Machete: la lona de 168 puntos llena la pantalla; los antebrazos salen por los lados.
 var alto:float=(minf(h*.62,w*1.22) if vertical else h*1.16) if machete else minf(w,h)*(.86 if vertical else .92)
 var golpe=exp(-tau*9.) if tau>=0. else 0.
 var carga=sin(PI*clampf(t/c,0.,1.)) if tau<0. else 0.
 var sale=smoothstep(.62,1.,t/Acciones.DURACION_REMATE)
 var escala=alto/168.*(1.+(.16 if machete else .30)*golpe-.05*carga)
 var lugar=Vector2(w*.5,bottom+alto*(.17 if machete and not vertical else .02))
 lugar.y+=alto*(.55*pow(1.-clampf(t/.07,0.,1.),2.)+.85*sale*sale+.03*carga)
 if machete:
  # El tajo barre de arriba a la derecha hacia abajo a la izquierda.
  var tajo=smoothstep(c*.72,c+.05,t)
  lugar+=Vector2(lerpf(.07*clampf(t/(c*.7),0.,1.),-.05,tajo),lerpf(-.05*clampf(t/(c*.7),0.,1.),.02,tajo))*minf(w,h)
 lugar+=Vector2(sin(tau*83.),cos(tau*67.))*minf(w,h)*.012*golpe
 var logico=Vector2(tex.get_size())/float(frame.get("density",2))
 var origen=lugar+(Vector2(float(frame.x),float(frame.y))-Vector2(160.,168.))*escala
 var dibujo=Rect2(origen,logico*escala)
 var clip=dibujo.intersection(Rect2(0,0,w,minf(h,bottom+1.)))
 if not clip.has_area():return
 var paso=Vector2(tex.get_size())/dibujo.size
 canvas.draw_texture_rect_region(tex,clip,Rect2((clip.position-dibujo.position)*paso,clip.size*paso))

# Cada hoja tiene entre seis y dieciocho poses, sin dibujos intermedios. Al
# cambiar de pose el arma entra baja y sube hasta su sitio en una décima, con
# más golpe en el disparo: el salto se lee como peso y no como un corte.
# Sólo desplaza el dibujo; ni la mira ni la cadencia lo ven.
const ASIENTO=.11
const GOLPE={"pistola":.020,"fusil":.013,"escopeta":.040,"doble":.050,"ballesta":.032,"lanzacohetes":.046}
var pose_vista:=""
var pose_desde:=-1.
var pose_fuerza:=0.
func asiento(grupo:String,nombre:String,disparo:bool,reloj:float)->float:
 var pose=grupo+"/"+nombre
 if pose!=pose_vista:
  pose_vista=pose;pose_desde=reloj
  # Las máquinas y los golpes ya son un bucle rápido: no se les suma nada.
  pose_fuerza=0. if grupo in ["sierra","desbrozadora","lanzallamas","punos_berserk"] or grupo.begins_with("accion_") else (float(GOLPE.get(grupo,.02)) if disparo and nombre.begins_with("destello") else .012)
 var t=clampf((reloj-pose_desde)/ASIENTO,0.,1.)
 return pose_fuerza*(1.-t)*(1.-t)

func dibujar(canvas:CanvasItem,p:Dictionary,gun:int,w:float,h:float,bottom:float,reloj:float,pasos:float,velocidad:float,tactil:bool=false)->bool:
 if p.is_empty():return false
 var kind:int=Arms.displayed(p,gun)
 var accion=accion_visual(p)
 var grupo:String
 var nombre:String
 if not accion.is_empty():
  grupo=accion.grupo;nombre=accion.nombre
 else:
  if not disponible(kind):return false
  nombre=fotograma(p,kind,reloj)
  grupo=alias_para(p,kind)
 var accion_propia=grupo.begins_with("accion_") and grupos_propios.has(grupo)
 var tex=_textura(grupo,nombre)
 if tex==null:return false
 var frame:Dictionary=manifest.sets[grupo].frames[nombre]
 if float(p.get("arcade_remate_fx",0.))>0. and grupo in ["accion_remate","accion_patada"]:
  dibujar_remate(canvas,tex,frame,grupo=="accion_remate",w,h,bottom,p.arcade_remate_fx)
  return true
 var density=maxf(1.,float(frame.get("density",1)))
 var logico=Vector2(tex.get_size())/density
 if frame.has("logical_size"):logico=Vector2(float(frame.logical_size[0]),float(frame.logical_size[1]))
 var ajuste=encuadre_pose(grupo,w,h,bottom,tactil,p,frame,logico)
 var escala=ajuste.z
 var bob=0. if accion_propia else clampf(velocidad/8.0,0.,1.)
 var x=ajuste.x+bob*cos(pasos)*5.
 var y=ajuste.y+bob*absf(sin(pasos))*5.
 # Confirmación táctil visual, sin mover cámara/retícula ni modificar la simulación.
 var confirmacion=clampf(float(p.get("hit",0.))/.16,0.,1.)
 if not accion_propia and confirmacion>0. and p.get("arcade",false):
  y+=sin(PI*confirmacion)*minf(w,h)*.006*float(1+.25*p.get("arcade_confirm_kind",1))

 var cambio=float(p.get("swap_time",0.))
 if not accion_propia and cambio>0.:y+=sin(PI*clampf(cambio/.21,0.,1.))*minf(w,h)*.18
 if grupo=="accion_patada" and not accion_propia:y-=sin(PI*p.arcade_kick_fx/.3)*minf(w,h)*.125
 if not accion_propia and p.get("arcade_ads",false):y-=minf(w,h)*.015
 var gesto=Vector3.ZERO if not accion.is_empty() else gesto_recarga(grupo,p)
 if p.get("arcade",false):
  var golpe=asiento(grupo,nombre,int(p.get("stage_r",0))==0,reloj)
  # Durante la recarga ya manda el gesto: no se suman dos golpes.
  if int(p.get("stage_r",0))==0 or not GESTO_PESO.has(grupo):y+=minf(w,h)*golpe
 if grupo in ["sierra","desbrozadora","lanzacohetes","lanzallamas"] and grupos_propios.has(grupo):
  dibujar_sierra(canvas,tex,frame,Vector2(x,y),escala,Rect2(0,0,w,minf(h,bottom+1.)),grupo,gesto,minf(w,h))
  return true
 var offset=Vector2(float(frame.x),float(frame.y))
 # Respeta los offsets originales grAb. Limita la parte que atravesaría la
 # barra inferior y conserva su alineación entre fotogramas de distinto tamaño.
 var dibujo=Rect2(Vector2(x,y)+offset*escala,logico*escala)
 if gesto!=Vector3.ZERO:
  var pol:Array=[]
  for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:pol.append({"p":dibujo.position+uv*dibujo.size,"uv":uv})
  mover_esquinas(pol,gesto,minf(w,h),Vector2(x+160.*escala,bottom))
  pintar(canvas,tex,recortar(pol,Rect2(0,0,w,minf(h,bottom+1.))))
  return true
 var clip=dibujo.intersection(Rect2(0,0,w,minf(h,bottom+1.)))
 if not clip.has_area():return true
 var pixels_por_punto=Vector2(tex.get_size())/dibujo.size
 var region=Rect2((clip.position-dibujo.position)*pixels_por_punto,clip.size*pixels_por_punto)
 canvas.draw_texture_rect_region(tex,clip,region)
 return true

## Carga de audio local para integración opcional; nunca se reproduce de forma
## automática (el juego conserva su propio sistema de eventos y volumen).
func sonido(nombre:String)->AudioStream:
 if not cargar():return null
 if cache_sonidos.has(nombre):return cache_sonidos[nombre]
 var rel=str(manifest.get("sounds",{}).get(nombre,""))
 if rel.is_empty():return null
 var ruta=ruta_recursos+rel
 var stream:AudioStream
 if ruta_recursos==ROOT_LIBRE and ResourceLoader.exists(ruta):stream=load(ruta) as AudioStream
 elif not OS.has_feature("web") and FileAccess.file_exists(ruta):
  var absoluta=ProjectSettings.globalize_path(ruta)
  if rel.ends_with(".ogg"):stream=AudioStreamOggVorbis.load_from_file(absoluta)
  elif rel.ends_with(".wav"):stream=AudioStreamWAV.load_from_file(absoluta)
 if stream is AudioStreamWAV and nombre=="sierra_loop":
  stream=stream.duplicate()
  stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
  stream.loop_end=roundi(stream.get_length()*stream.mix_rate)
 if stream!=null:cache_sonidos[nombre]=stream
 return stream

func icono(kind:int)->Texture2D:
 if not disponible(kind):return null
 var grupo=ALIAS[kind]
 return _textura(grupo,str(manifest.sets[grupo].states.idle[0]))

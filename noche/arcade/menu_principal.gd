extends RefCounted
## Menú exclusivo de Arcade. Usa los mismos rectángulos para dibujo e input.
const Archivo=preload("res://noche/arcade/archivo_leyendas.gd")
const PERFIL="user://arcade-ajustes.cfg"
var vista="principal"
var seleccionado=0
var aviso=""
var confirmar=""
var volumen=10
var persistir=true
var stick_menu=Vector2.ZERO
var prefs_ruta=PERFIL
var mapa_nuevo="" # el que se acaba de elegir
var mapa_coop="plaza"
var leyenda=0 # página abierta del archivo
var cuadro=Rect2() # leyenda destacada de la portada; también se toca

func configurar(g,guardar:bool):
 persistir=guardar
 if persistir:
  var cfg=ConfigFile.new()
  if cfg.load(prefs_ruta)==OK:
   volumen=clampi(int(cfg.get_value("audio","volumen",10)),0,10)
   for i in 2:g.pad_input.sensitivity[i]=clampi(int(cfg.get_value("camara",str(i),g.pad_input.sensitivity[i])),0,g.pad_input.GAIN.size()-1)
   g.pad_input.invert=bool(cfg.get_value("camara","invertir",g.pad_input.invert))
   g.pad_input.ayuda_apuntado=bool(cfg.get_value("arcade","asistencia",g.pad_input.ayuda_apuntado))
   if g.deck:
    g.deck.gyro_activo=g.deck.gyro_activo and bool(cfg.get_value("deck","gyro",true))
    if g.deck.vibracion.fuerza>0:g.deck.vibracion.fuerza=clampi(int(cfg.get_value("deck","vibracion",2)),0,3)
    g.deck.mandos.esquema=clampi(int(cfg.get_value("deck","mandos",0)),0,1)
  if g.grafica:
   if g.grafica.pc:
    for par in [["nitidez",g.grafica.NITIDECES],["limite_pc",g.grafica.LIMITES],["ventana",g.grafica.VENTANAS]]:g.grafica.set(par[0],clampi(int(cfg.get_value("imagen",par[0],0)),0,par[1].size()-1))
    g.grafica.vsync=bool(cfg.get_value("imagen","vsync",true));g.grafica.ritmo()
   g.grafica.efectos=clampi(int(cfg.get_value("imagen","efectos",g.grafica.efectos)),0,g.grafica.tope());g.grafica.escalado=clampi(int(cfg.get_value("imagen","escalado",g.grafica.escalado)),0,1);g.grafica.aplicar(g)
   if g.grafica.pc:g.grafica.pantalla(g,bool(cfg.get_value("imagen","completa",OS.has_feature("template"))))
  if "actualizador" in g and g.actualizador:g.actualizador.modo=clampi(int(cfg.get_value("juego","actualizar",g.actualizador.modo)),0,2)
  aplicar_volumen(g)
 reiniciar(g)

var casilla:LineEdit
var ultima_ip:=""
func reiniciar(g):
 quitar_casilla()
 vista="principal";confirmar="";aviso="";stick_menu=Vector2.ZERO
 seleccionado=1 if g.state=="title" and g.checkpoint_disponible() else 0

func abrir_taberna():vista="taberna";seleccionado=0;aviso=""

# Sale solo al caer el jefe; con otra mano pendiente, enseña la siguiente.
func abrir_mejora(g,siguiente:=false):
 vista="mejora";aviso="";seleccionado=0;stick_menu=Vector2.ZERO;g.sim.arcade.bendiciones.mejora.abrir(g.sim.arcade.bendiciones,siguiente)

func abrir_leyendas():vista="leyendas";leyenda=Archivo.destacada();seleccionado=1;aviso=""
func pasar(delta:int):leyenda=posmod(leyenda+delta,Archivo.FICHAS.size())

func guardar_prefs(g):
 if not persistir:return
 var cfg=ConfigFile.new()
 cfg.set_value("audio","volumen",volumen)
 if g.grafica:cfg.set_value("imagen","efectos",g.grafica.efectos);cfg.set_value("imagen","escalado",g.grafica.escalado);cfg.set_value("imagen","completa",g.grafica.completa)
 if g.grafica and g.grafica.pc:
  for clave in ["nitidez","limite_pc","ventana","vsync"]:cfg.set_value("imagen",clave,g.grafica.get(clave))
 if "actualizador" in g and g.actualizador:cfg.set_value("juego","actualizar",g.actualizador.modo)
 if g.deck:
  for par in [["gyro",g.deck.gyro_activo],["vibracion",g.deck.vibracion.fuerza],["mandos",g.deck.mandos.esquema]]:cfg.set_value("deck",par[0],par[1])
 else:
  # Fuera de la Deck se conserva lo que se eligió en ella.
  var previa=ConfigFile.new()
  if previa.load(prefs_ruta)==OK and previa.has_section("deck"):
   for clave in previa.get_section_keys("deck"):cfg.set_value("deck",clave,previa.get_value("deck",clave))
 for i in 2:cfg.set_value("camara",str(i),g.pad_input.sensitivity[i])
 cfg.set_value("camara","invertir",g.pad_input.invert)
 cfg.set_value("arcade","asistencia",g.pad_input.ayuda_apuntado)
 cfg.save(prefs_ruta)

func aplicar_volumen(g):
 AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,float(volumen)*.1)))
 # Si el jugador ajusta el volumen, no le deja accidentalmente silenciado.
 g.muted=false;AudioServer.set_bus_mute(0,false)

func opciones(g)->Array:
 if vista=="taberna":
  var filas=g.taberna.ARTICULOS.map(func(a):return {"id":"articulo","txt":a.nombre})
  filas.append({"id":"devolver","txt":"DEVOLVER TODO","activo":g.taberna.gastado()>0});filas.append({"id":"volver","txt":"VOLVER"})
  return filas
 if vista=="mejora":return g.sim.arcade.bendiciones.mejora.opciones(g.sim.arcade)
 if vista=="leyendas":return [{"id":"anterior","txt":"ANTERIOR"},{"id":"siguiente","txt":"SIGUIENTE · %d DE %d"%[leyenda+1,Archivo.FICHAS.size()]},{"id":"volver","txt":"VOLVER"}]
 if vista=="mandos":return [{"id":"esquema","txt":"BOTONES · "+g.deck.mandos.ESQUEMAS[g.deck.mandos.esquema]},{"id":"volver","txt":"VOLVER"}]
 if vista=="coop":
  if g.net:return [{"id":"cancelar_coop","txt":"CANCELAR"}]
  var salas=[{"id":"crear_coop","txt":"CREAR PARTIDA"}]
  for ip in g.coop.hallados.keys().slice(0,3):
   var s=g.coop.hallados[ip]
   salas.append({"id":"unirse_coop","ip":ip,"activo":s.n<g.Coop.MAXIMO,"txt":"%s · %d DE %d · OLEADA %d"%[s.nombre,s.n,g.Coop.MAXIMO,maxi(1,s.ola)]})
  if g.mapas.abiertos().size()>1:salas.insert(1,{"id":"mapa_coop","txt":"MAPA · "+g.Mapas.ficha(mapa_coop).nombre,"ajuste":true})
  salas.append({"id":"ip_coop","txt":"UNIRSE POR DIRECCIÓN"});salas.append({"id":"volver","txt":"VOLVER"});return salas
 if vista=="mapas":
  var filas=range(g.Mapas.ORDEN.size()).map(func(i):return {"id":"mapa","n":i,"mapa":g.Mapas.ORDEN[i].id,"txt":g.Mapas.ORDEN[i].nombre,"cerrado":not g.mapas.abierto(i)})
  filas.append({"id":"volver","txt":"VOLVER"});return filas
 if vista=="confirmar":return [{"id":"si","txt":"CONFIRMAR"},{"id":"no","txt":"CANCELAR"}]
 if vista=="ajustes":
  var a=[{"id":"vol","txt":"VOLUMEN · %d%%"%(volumen*10),"ajuste":true},
   {"id":"h","txt":"SENSIBILIDAD H · %d%%"%roundi(100*g.pad_input.GAIN[g.pad_input.sensitivity[0]]),"ajuste":true},
   {"id":"v","txt":"SENSIBILIDAD V · %d%%"%roundi(100*g.pad_input.GAIN[g.pad_input.sensitivity[1]]),"ajuste":true},
   {"id":"invert","txt":"INVERTIR EJE V · "+("SÍ" if g.pad_input.invert else "NO")}]
  if g.touch:a.append({"id":"assist","txt":"AYUDA DE APUNTADO · "+("SÍ" if g.pad_input.ayuda_apuntado else "NO")})
  if g.perfil_deck and g.deck:a.append({"id":"gyro","txt":"GIROSCOPIO · "+("SÍ" if g.deck.gyro_activo else "NO")})
  if "clasico_arcade" in g and g.clasico_arcade:a.append({"id":"clasico","txt":"MODO CLÁSICO DOOM · "+("SÍ" if g.clasico_arcade.activo else "NO")})
  if g.grafica and g.grafica.pc:a.append({"id":"video","txt":"VÍDEO"})
  elif g.grafica:
   a.append({"id":"efectos","txt":"EFECTOS · "+g.grafica.EFECTOS[g.grafica.efectos],"ajuste":true})
   if g.grafica.Luces.sirve():a.append({"id":"escalado","txt":"ESCALADO · "+g.grafica.ESCALADOS[g.grafica.escalado],"ajuste":true})
  if "actualizador" in g and g.actualizador:a.append({"id":"actualizaciones","txt":"ACTUALIZAR · "+g.actualizador.MODOS[g.actualizador.modo]})
  if g.perfil_deck and g.deck:
   a.append({"id":"vibracion","txt":"VIBRACIÓN · "+g.deck.vibracion.FUERZAS[g.deck.vibracion.fuerza],"ajuste":true})
   a.append({"id":"mandos","txt":"VER MANDOS"})
  a.append({"id":"volver","txt":"VOLVER"});return a
 if vista=="video":
  var f=g.grafica;var pide:int=f.LIMITES[f.limite_pc]
  var a=[{"id":"pantalla","txt":"PANTALLA · "+("COMPLETA" if f.completa else "VENTANA")},
   {"id":"ventana","txt":"TAMAÑO DE VENTANA · "+f.rotulo_ventana(f.ventana),"ajuste":true,"activo":not f.completa,"porque":"A pantalla completa se usa la resolución del monitor. Baja la nitidez si va justo."},
   {"id":"nitidez","txt":"NITIDEZ · "+("AUTOMÁTICA" if f.nitidez==0 else "%d%%"%roundi(f.NITIDECES[f.nitidez]*100.)),"ajuste":true},
   {"id":"efectos","txt":"EFECTOS · "+(f.EFECTOS[f.efectos] if f.vulkan else "SIN VULKAN"),"ajuste":true,"activo":f.vulkan,"porque":SIN_VULKAN},
   {"id":"escalado","txt":"ESCALADO · "+(f.ESCALADOS[f.escalado] if f.vulkan else "SIN VULKAN"),"ajuste":true,"activo":f.vulkan,"porque":SIN_VULKAN},
   {"id":"limite","txt":"LÍMITE DE FPS · "+("PANTALLA" if pide==0 and f.vsync else ("SIN LÍMITE" if pide==0 else str(pide))),"ajuste":true},
   {"id":"vsync","txt":"SINCRONIZACIÓN VERTICAL · "+("SÍ" if f.vsync else "NO")},{"id":"volver","txt":"VOLVER"}]
  return a
 if g.net and g.state!="title":return [{"id":"continuar","txt":"CONTINUAR"},{"id":"ajustes","txt":"AJUSTES"},{"id":"salir_menu","txt":"DEJAR LA PARTIDA"}]
 if g.state=="title":return [{"id":"nueva","txt":"NUEVA PARTIDA"},{"id":"continuar_guardado","txt":"CONTINUAR · OLA %d"%g.checkpoint_siguiente() if g.checkpoint_disponible() else "CONTINUAR · SIN GUARDADO","activo":g.checkpoint_disponible()},{"id":"taberna","txt":"TABERNA · %s CR"%preload("res://noche/arcade/hud_metal.gd").miles(g.taberna.cr)},{"id":"leyendas","txt":"LEYENDAS"},{"id":"ajustes","txt":"AJUSTES"},{"id":"salir","txt":"SALIR"}]+([{"id":"coop","txt":"COOPERATIVO"}] if con_coop(g) else [])+([{"id":"actualizar","txt":g.actualizador.texto()}] if con_nueva(g) else [])
 return [{"id":"continuar","txt":"CONTINUAR"},{"id":"guardar","txt":"GUARDAR"},{"id":"ajustes","txt":"AJUSTES"},{"id":"salir_menu","txt":"SALIR AL MENÚ"}]

func con_nueva(g)->bool:return "actualizador" in g and g.actualizador!=null and g.actualizador.estado>=2
func con_coop(g)->bool:return "coop" in g and g.Coop.puede()

func rectangulo(g,i:int)->Rect2:
 var w:float=g.hud.size.x;var h:float=g.hud.size.y
 var cant=opciones(g).size()
 if vista=="mejora":return g.sim.arcade.bendiciones.mejora.rectangulo(w,h,i,cant-1)
 if vista=="taberna":
  var cols=2 if h>w else 3;var n=cant-2;var filas_=ceili(float(n)/cols)
  var arriba=h*(.115 if h>w else .165);var abajo=h*(.86 if h>w else .80)
  var ancho=(w*(.96 if h>w else .94)-8.*(cols-1))/cols;var alto=minf((abajo-arriba)/filas_-7.,96.)
  # La que queda suelta en la última fila la ocupa entera: es la más cara.
  if i==n-1 and n%cols==1:return Rect2(w*.5-(ancho*cols+8.*(cols-1))*.5,arriba+(filas_-1)*(alto+7.),ancho*cols+8.*(cols-1),alto)
  if i<n:return Rect2(w*.5-(ancho*cols+8.*(cols-1))*.5+(i%cols)*(ancho+8.),arriba+floori(float(i)/cols)*(alto+7.),ancho,alto)
  var boton=minf(w*.44,300.);return Rect2(w*.5-boton-5. if i==n else w*.5+5.,h*(.925 if h>w else .885),boton,clampf(h*.08,40.,54.))
 if vista=="leyendas":
  var alto=clampf(h*.085,38.,54.)
  if w>=h:
   var ancho=minf(w*.93,1100.);var parte=[.28,.42,.30];var x=(w-ancho)*.5
   for j in i:x+=ancho*parte[j]
   return Rect2(x+4.,h*.985-alto,ancho*parte[i]-8.,alto)
  alto=minf(alto,h*.055)
  if i==2:return Rect2(w*.04,h*.985-alto,w*.92,alto)
  return Rect2(w*.04+(0. if i==0 else w*.36+8.),h*.985-alto*2.-7.,w*.36 if i==0 else w*.56-8.,alto)
 if vista=="mandos":
  var ancho=w*.455
  return Rect2(w*.5-ancho-8. if i==0 else w*.5+8.,h*.905,ancho,h*.075)
 if vista=="ajustes" and g.perfil_deck and w>h:
  # Dos columnas: filas que un pulgar acierta en siete pulgadas.
  var por=ceili(cant*.5);var ancho=minf(w*.455,560.);var alto=minf(h*.095,(h*.72)/por-10.)
  return Rect2(w*.5-ancho-8. if i<por else w*.5+8.,h*.19+(i%por)*(alto+10.),ancho,alto)
 if de_ajustes():
  var ancho=minf(w*.91,570.)
  var hueco=minf(8.,h*.014)
  var alto=minf(clampf(h*.093,32.,62.),(h*.74-hueco*(cant-1))/cant)
  var paso=alto+hueco
  var inicio=(h-paso*cant+hueco)*.5+minf(20.,h*.038)
  return Rect2((w-ancho)*.5,inicio+i*paso,ancho,alto)
 if vista=="coop":
  var ancho=minf(w*.9,560.);var alto=clampf(h*.095,42.,62.)
  return Rect2((w-ancho)*.5,h*(.34 if w>=h else .30)+i*(alto+8.),ancho,alto)
 if vista=="mapas":
  # Un cartel por mapa: al lado en apaisado, uno encima de otro en vertical.
  var n=cant-1;var boton=clampf(h*.085,40.,54.)
  if i==n:return Rect2(w*.5-minf(w*.4,170.),h*.975-boton,minf(w*.8,340.),boton)
  if w>=h:
   var hueco=clampf(w*.014,8.,20.);var ancho=minf((w*.96-hueco*(n-1))/n,h*.56);var alto=h*.935-boton-h*.17-26.
   return Rect2(w*.5-(ancho*n+hueco*(n-1))*.5+i*(ancho+hueco),h*.17,ancho,alto)
  var libre=h*.965-boton-h*.125-34.;var alto=minf((libre-12.*(n-1))/n,w*.92/1.25)
  return Rect2(w*.04,h*.125+i*(alto+12.),w*.92,alto)
 if vista=="confirmar":
  var ancho=minf(w*.43,280.) if w>=h else w*.76
  var alto=clampf(h*.10,44.,62.)
  if w>=h:return Rect2(w*.5-ancho-6. if i==0 else w*.5+6.,h*.63,ancho,alto)
  return Rect2((w-ancho)*.5,h*.62+i*(alto+10.),ancho,alto)
 if g.state=="title" and i==cant-1 and con_nueva(g):
  var largo=minf(w*.86,350.);return Rect2(w-largo-10.,10.,largo,clampf(h*.075,36.,46.))
 if w>=h:
  var ancho=minf(w*.44,340.);var alto=minf(clampf(h*.09,34.,56.),(h*.22-7.)*.5)
  if g.state=="title" and i<2 and con_coop(g):ancho=(ancho*2.+12.-16.)/3.;return Rect2(w*.5-ancho*1.5-8.+i*(ancho+8.),h*.735,ancho,alto)
  if g.state=="title" and i==6:ancho=(ancho*2.+12.-16.)/3.;return Rect2(w*.5+ancho*.5+8.,h*.735,ancho,alto)
  var inicio=h*.735 if g.state=="title" else h*.45
  if g.state=="title" and i>=2:
   # Segunda fila del título: taberna y leyendas más anchas que ajustes y salir.
   var todo=ancho*2.+12.-24.;var parte=[.34,.26,.22,.18];var x=w*.5-ancho-6.
   for j in i-2:x+=todo*parte[j]+8.
   return Rect2(x,inicio+alto+7.,todo*parte[i-2],alto)
  return Rect2(w*.5-ancho-6. if i%2==0 else w*.5+6.,inicio+floori(float(i)/2.)*(alto+7.),ancho,alto)
 var ancho=minf(w*.82,380.);var alto=minf(clampf(h*.055,32.,59.),(h*.245-24.)*.2) if g.state=="title" else clampf(h*.075,46.,64.)
 var inicio=h*.72 if g.state=="title" else h*.38
 # En vertical, ajustes y salir comparten la última fila.
 if g.state=="title" and con_coop(g) and i in [2,3]:return Rect2((w-ancho)*.5+(i-2)*(ancho*.5+3.),inicio+3*(alto+6.),ancho*.5-3.,alto)
 if g.state=="title" and i==6:return Rect2((w-ancho)*.5,inicio+2*(alto+6.),ancho,alto)
 if g.state=="title" and i>=4:return Rect2((w-ancho)*.5+(i-4)*(ancho*.5+3.),inicio+4*(alto+6.),ancho*.5-3.,alto)
 return Rect2((w-ancho)*.5,inicio+i*(alto+6.),ancho,alto)

func mover(g,delta:int):
 var filas=opciones(g)
 for i in filas.size():
  seleccionado=posmod(seleccionado+delta,filas.size())
  if filas[seleccionado].get("activo",true):break
 aviso=""

# Arriba y abajo según cómo esté colocada cada pantalla.
func vertical(g,dir:int):
 var ancho:bool=g.hud.size.x>=g.hud.size.y;var n=opciones(g).size()
 if vista=="taberna":
  var cols=3 if ancho else 2;var destino=seleccionado+dir*cols
  if seleccionado>=n-2:destino=n-2-cols if dir<0 else 0
  elif destino>=n-2:destino=n-1
  elif destino<0:destino=n-1
  seleccionado=destino;aviso="";return
 if vista=="mapas" or (vista=="principal" and g.state=="title" and con_coop(g)):al_lado(g,Vector2(0,dir));return
 if vista=="principal" and g.state=="title":
  var destino:int
  if ancho:destino=(2+seleccionado*2) if seleccionado<2 else (0 if seleccionado<4 else 1)
  else:destino=(4 if dir>0 else 3) if seleccionado==(3 if dir>0 else 4) or (dir<0 and seleccionado==5) else (0 if seleccionado>=4 else posmod(seleccionado+dir,5))
  # Continuar sin guardado no se puede elegir.
  if not opciones(g)[destino].get("activo",true):destino=0 if ancho or dir<0 else destino+1
  seleccionado=destino;aviso="";return
 mover(g,dir*(2 if vista=="principal" and ancho else 1))
# La opción más cercana hacia ese lado; si no hay ninguna, da la vuelta.
func al_lado(g,dir:Vector2):
 var filas=opciones(g);var de:Vector2=rectangulo(g,seleccionado).get_center();var mejor=INF;var destino=seleccionado
 for vuelta in [0.,4000.]:
  for i in filas.size():
   if i==seleccionado or not filas[i].get("activo",true):continue
   var v:Vector2=rectangulo(g,i).get_center()-de+dir*vuelta
   var largo:float=v.dot(dir);var ancho:float=absf(v.dot(dir.orthogonal()))
   if largo<8. or (vuelta==0. and dir.x!=0. and ancho>8.):continue
   var nota=largo+ancho*(.6 if dir.y!=0. else 6.)
   if nota<mejor:mejor=nota;destino=i
  if destino!=seleccionado:break
 seleccionado=destino;aviso=""
# A los lados: pasa página, cambia un ajuste o va a la opción de al lado.
func horizontal(g,dir:int):

 if vista=="mapas" and seleccionado<opciones(g).size()-1:
  seleccionado=posmod(seleccionado+dir,opciones(g).size()-1);aviso=""
 elif vista=="principal" and g.state=="title" and con_coop(g):al_lado(g,Vector2(dir,0))
 elif vista=="leyendas":pasar(dir);seleccionado=1 if dir>0 else 0
 elif de_ajustes() and opciones(g)[seleccionado].get("ajuste",false):activar(g,seleccionado,dir)
 else:mover(g,dir)

const SIN_VULKAN="Tu gráfica ha arrancado en OpenGL. Actualiza sus controladores para tener luces y sombras."
func de_ajustes()->bool:return vista in ["ajustes","video"]
func a_ajustes(g):vista="ajustes";aviso="";seleccionado=maxi(0,opciones(g).map(func(f):return f.id).find("video"))
func retroceder(g):
 if vista=="video":a_ajustes(g)
 elif vista!="principal":reiniciar(g)
 elif g.state=="pause":g.clear_input();g.begin()

func pedir_confirmacion(accion:String):
 vista="confirmar";confirmar=accion;seleccionado=1;aviso=""

func activar(g,i:int,direccion:int=0):
 var filas=opciones(g)
 if i<0 or i>=filas.size():return
 var fila=filas[i];seleccionado=i
 if vista=="mejora":
  var d=g.sim.arcade;var b=d.bendiciones
  if not b.mejora.armada():return
  if g.net:
   if fila.id=="otras" and not fila.activo:aviso="Os faltan %d CR."%(b.precio_otras()-d.zonas.creditos);return
   var cual=-1 if fila.id=="otras" else i
   if g.client:g.gesto_red.rpc_id(1,var_to_bytes({"carta":cual}))
   else:g.coop.elegir(g,1,cual)
   g.audio("recoge",-8.,1.1);return
  if fila.id=="otras":
   if fila.activo:b.otras(d,g.sim.players[1]);b.mejora.abierta=Time.get_ticks_msec();seleccionado=0;aviso="";g.audio("recoge",-12.,.9)
   else:aviso="Te faltan %d CR."%(b.precio_otras()-d.zonas.creditos)
   return
  b.elegir(d,g.sim.players[1],i);g.audio("recoge",-8.,1.1)
  if g.deck:
   for k in 3:g.deck.vibracion.golpe(.35+.2*k,.3+.3*k,.09,.10*k)
  if not b.oferta.is_empty():abrir_mejora(g,true)
  else:reiniciar(g);b.mejora.limpiar();g.clear_input();g.begin()
  return
 if not fila.get("activo",true):aviso=fila.get("porque","No hay punto de control todavía." if vista=="principal" else "No has comprado nada todavía.");return
 var id:String=fila.id
 var paso=1 if direccion>=0 else -1
 match id:
  "vol":volumen=clampi(volumen+paso,0,10);aplicar_volumen(g);guardar_prefs(g)
  "h","v":
   var eje=0 if id=="h" else 1
   g.pad_input.sensitivity[eje]=clampi(g.pad_input.sensitivity[eje]+paso,0,g.pad_input.GAIN.size()-1);guardar_prefs(g)
  "invert":g.pad_input.invert=not g.pad_input.invert;guardar_prefs(g)
  "assist":g.pad_input.ayuda_apuntado=not g.pad_input.ayuda_apuntado;guardar_prefs(g)
  "gyro":g.deck.gyro_activo=not g.deck.gyro_activo;guardar_prefs(g)
  "efectos":g.grafica.efectos=clampi(g.grafica.efectos+paso,0,g.grafica.tope());g.grafica.aplicar(g);guardar_prefs(g)
  "pantalla":g.grafica.pantalla(g,not g.grafica.completa);guardar_prefs(g)
  "escalado":g.grafica.escalado=1-g.grafica.escalado;g.grafica.aplicar(g);guardar_prefs(g)
  "video":vista="video";seleccionado=0;aviso=""
  "ventana":g.grafica.otra_ventana(g,paso);guardar_prefs(g)
  "nitidez":g.grafica.nitidez=posmod(g.grafica.nitidez+paso,g.grafica.NITIDECES.size());g.grafica.fijar_nitidez(g);guardar_prefs(g)
  "limite":g.grafica.limite_pc=posmod(g.grafica.limite_pc+paso,g.grafica.LIMITES.size());g.grafica.ritmo();guardar_prefs(g)
  "vsync":g.grafica.vsync=not g.grafica.vsync;g.grafica.ritmo();guardar_prefs(g)
  "actualizar":g.actualizador.pulsar()
  "actualizaciones":
   g.actualizador.modo=(g.actualizador.modo+1)%3;guardar_prefs(g)
   if g.actualizador.modo!=2:g.actualizador.empezar()
  "vibracion":
   var v=g.deck.vibracion;v.fuerza=clampi(v.fuerza+paso,0,3);v.golpe(.7,1.,.28);guardar_prefs(g)
  "mandos":vista="mandos";seleccionado=1;aviso=""
  "esquema":g.deck.mandos.esquema=1-g.deck.mandos.esquema;guardar_prefs(g)
  "taberna":abrir_taberna()
  "coop":
   # Quien se une entra en marcha: lo pesado se lee antes de buscar partida.
   var abrir=func():vista="coop";seleccionado=0;aviso="";g.hud.queue_redraw()
   if not g.tras_carga("coop",abrir):abrir.call()
  "crear_coop":
   if not g.crear_coop(mapa_coop):aviso="No se ha podido abrir la partida."
  "unirse_coop":conectar(g,fila.ip)
  "ip_coop":pedir_ip(g)
  "cancelar_coop":g.cerrar_coop();aviso=""
  "leyendas":abrir_leyendas()
  "anterior":pasar(-1)
  "siguiente":pasar(1)
  "articulo":
   var a:Dictionary=g.taberna.ARTICULOS[i]
   if g.taberna.completo(a.id):aviso="%s ya está al máximo."%a.nombre
   elif g.taberna.comprar(a.id):aviso="¡Comprado! %s, nivel %d."%[a.nombre,g.taberna.nivel(a.id)]
   else:aviso="Te faltan %d CR."%(g.taberna.precio(a.id)-g.taberna.cr)
  "devolver":g.taberna.devolver();aviso="Todo devuelto. Tienes %d CR."%g.taberna.cr
  "clasico":g.clasico_arcade.cambiar()
  "ajustes":vista="ajustes";seleccionado=0;aviso=""
  "volver","no":
   if vista=="video":a_ajustes(g)
   else:reiniciar(g)
  "nueva":
   vista="mapas";seleccionado=maxi(0,opciones(g).map(func(f):return f.get("mapa","")).find(g.mapa));aviso=""
  "mapa":
   if fila.cerrado:aviso=g.mapas.motivo(fila.n);g.audio("recoge",-14.,.5);return
   mapa_nuevo=fila.mapa
   if g.checkpoint_disponible():pedir_confirmacion("nueva")
   else:g.iniciar_arcade(false,mapa_nuevo)
  "mapa_coop":
   var claves=g.mapas.abiertos();mapa_coop=claves[posmod(claves.find(mapa_coop)+paso,claves.size())]
  "continuar_guardado":g.iniciar_arcade(true)
  "continuar":g.clear_input();g.begin()
  "guardar":
   if g.checkpoint_arcade and g.checkpoint_arcade.guardar(g.sim):
    aviso="PUNTO GUARDADO · OLA %d"%g.checkpoint_siguiente() if g.checkpoint_arcade.persistido else "PUNTO EN MEMORIA · SIN ALMACENAMIENTO"
   elif g.checkpoint_disponible():aviso="Ya guardado: ola %d. Termina el combate para actualizar."%g.checkpoint_siguiente()
   else:aviso="Termina una oleada para guardar."
  "salir_menu":pedir_confirmacion("salir_menu")
  "salir":g.salir_arcade()
  "si":
   var accion=confirmar
   reiniciar(g)
   if accion=="nueva":g.iniciar_arcade(false,mapa_nuevo)
   elif accion=="salir_menu":g.volver_menu_arcade()

func conectar(g,ip:String):
 aviso="Conectando con %s…"%ip
 if not g.unirse_coop(ip):aviso="Esa dirección no vale."
 seleccionado=0
# Una sola casilla: sirve el teclado, el de Android y el de la Deck.
func pedir_ip(g):
 if is_instance_valid(casilla):casilla.grab_focus();return
 casilla=LineEdit.new();casilla.placeholder_text="192.168.1.34";casilla.text=ultima_ip;casilla.max_length=60;casilla.alignment=HORIZONTAL_ALIGNMENT_CENTER
 casilla.virtual_keyboard_type=LineEdit.KEYBOARD_TYPE_URL;casilla.add_theme_font_size_override("font_size",26)
 var w:float=g.hud.size.x;var h:float=g.hud.size.y;var ancho=minf(w*.8,420.)
 casilla.position=Vector2((w-ancho)*.5,h*.22);casilla.size=Vector2(ancho,48.);g.hud.add_child(casilla);casilla.grab_focus()
 aviso="Escribe la dirección de quien creó la partida."
 casilla.text_submitted.connect(func(t):
  ultima_ip=t.strip_edges();quitar_casilla()
  if not ultima_ip.is_empty():conectar(g,ultima_ip)
  else:aviso="")
func quitar_casilla():
 if is_instance_valid(casilla):casilla.queue_free()
 casilla=null

func puntero(g,p:Vector2):
 var filas=opciones(g)
 for i in filas.size():
  var r=rectangulo(g,i)
  if r.has_point(p):
   # En la taberna el primer toque enseña qué hace; el segundo compra.
   if vista=="taberna" and filas[i].id=="articulo" and i!=seleccionado:seleccionado=i;aviso="";return
   var direccion=-1 if filas[i].get("ajuste",false) and p.x<r.get_center().x else 1
   activar(g,i,direccion);return
 if vista=="principal" and g.state=="title" and cuadro.has_point(p):abrir_leyendas()

func entrada(g,e):
 if is_instance_valid(casilla):
  if e.is_action_pressed("ui_cancel"):quitar_casilla();aviso=""
  return
 seleccionado=clampi(seleccionado,0,opciones(g).size()-1)
 if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:puntero(g,e.position)
 if vista=="mejora":
  if e is InputEventMouseMotion:
   for i in opciones(g).size():
    if rectangulo(g,i).has_point(e.position):seleccionado=i
  if e is InputEventKey and e.pressed and not e.echo and e.keycode>=KEY_1 and e.keycode<KEY_1+opciones(g).size()-1:activar(g,e.keycode-KEY_1);return
 if e is InputEventKey and e.pressed and not e.echo:
  match e.keycode:
   KEY_UP:vertical(g,-1)
   KEY_DOWN:vertical(g,1)
   KEY_LEFT,KEY_RIGHT:
    horizontal(g,-1 if e.keycode==KEY_LEFT else 1)
   KEY_ENTER,KEY_SPACE:activar(g,seleccionado)
   KEY_ESCAPE,KEY_P:retroceder(g)
 if e is InputEventJoypadButton and e.pressed:
  match e.button_index:
   JOY_BUTTON_DPAD_UP:vertical(g,-1)
   JOY_BUTTON_DPAD_DOWN:vertical(g,1)
   JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT:
    horizontal(g,-1 if e.button_index==JOY_BUTTON_DPAD_LEFT else 1)
   JOY_BUTTON_A:activar(g,seleccionado)
   JOY_BUTTON_B,JOY_BUTTON_START:retroceder(g)
 if e is InputEventJoypadMotion and e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
  var eje=0 if e.axis==JOY_AXIS_LEFT_X else 1
  var anterior=stick_menu[eje];stick_menu[eje]=e.axis_value
  if absf(anterior)<.62 and absf(e.axis_value)>=.62:
   var delta=1 if e.axis_value>0. else -1
   if eje==1:vertical(g,delta)
   else:horizontal(g,delta)

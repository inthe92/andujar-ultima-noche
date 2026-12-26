extends RefCounted
const Arms=preload("res://noche/armas.gd")
const Metal=preload("res://noche/arcade/hud_metal.gd")
const ALMA=Metal.ALMA
const ORO=Metal.ORO
const PORTADA="res://noche/arcade/marca/logo.png"
const TABERNA="res://noche/arcade/recursos_propios/taberna.webp"
const CIELO="res://noche/arcade/recursos_propios/cielo/boveda.webp"
var decor=Metal.new()
var indicador_remate=preload("res://noche/arcade/indicador_remate.gd").new()
var mostrar_fps:=true
# Sólo ocupan memoria mientras se ve la portada.
var portada:Texture2D
var taberna:Texture2D # sólo en memoria mientras se ve
var cielo:Texture2D
var records=preload("res://noche/arcade/records.gd").new()

# El nombre de la calle se busca al avanzar medio metro, no en cada fotograma.
var barrio_nombre:=""
var barrio_en:=Vector3.INF
const Roge=preload("res://noche/arcade/pantallas_roge.gd")
const Archivo=preload("res://noche/arcade/archivo_leyendas.gd")
var archivo=Archivo.new()
var marcos=preload("res://noche/arcade/marcos.gd").new()
var barrio_nivel=null
func barrio(g)->String:
 var p:Vector3=g.sim.players[1].p
 if barrio_nivel!=g.sim.level or not barrio_en.is_finite() or barrio_en.distance_squared_to(p)>.25:
  barrio_nivel=g.sim.level;barrio_en=p;barrio_nombre=g.sim.level.district(p)
 return barrio_nombre

func reiniciar():
 records.reiniciar()
 decor.reiniciar_cara()
func guardar(score:int,ola:int,combo:int,victoria_ms:int=0):
 records.guardar(score,ola,combo,victoria_ms)

func dibujar_records(g,w:float,y:float,paso:float,final:bool):
 var f=clampi(int(paso*.72),14,19)
 decor.texto_fino(g,records.resumen(),w*.5,y,w*.9,f,decor.TENUE)
 decor.texto_fino(g,records.resumen_victoria(),w*.5,y+paso,w*.9,f,decor.TENUE)
 if final and not records.nuevos.is_empty():decor.texto_fino(g,records.anuncio(),w*.5,y+paso*2.,w*.9,f+2,decor.ORO)

func ruta(g,d)->String:
 if g.sim.visita_iglesia:return "SAN MIGUEL · OLEADA EN PAUSA"
 if d.iglesia:return ("SAN MIGUEL" if d.campo==null else d.campo.NOMBRE)+" · "+("SUPERVIVENCIA INFINITA" if d.victoria else d.ultima().trim_prefix("LA "))
 return barrio(g)+("" if d.al_aire else " · CIUDAD ABIERTA")

# Avisos bajo la cabecera, uno debajo de otro: jefe, anuncio, poderes y, si no
# hay nada más urgente, la calle.
func avisos(g,d,w:float,y:float,extra:String=""):
 var cx=w*.5;var vertical=w<g.hud.size.y
 if d.bendiciones.activa and not g.sim.visita_iglesia:y=Roge.nivel(self,g,w,y)
 if d.carreta:d.carreta.marcador(g,decor,w,y+9.,w*.80 if vertical else minf(w*.40,430.));y+=42.
 var boss=null if g.sim.visita_iglesia else d.jefe(g.sim)
 if boss!=null:y=decor.jefe(g,boss,cx,y+4.,w*.86 if vertical else minf(w*.44,460.))
 if d.aviso>0. and not g.sim.visita_iglesia:
  decor.titulo(g,d.anuncio,cx,y+27.,w*(.94 if vertical else .52),24,ALMA);y+=30.
 var cuenta:int=0 if g.sim.visita_iglesia else d.cuenta_atras(g.sim)
 if cuenta>0:decor.titulo(g,"OLEADA %d EN %d"%[d.ronda+1,cuenta],cx,y+33.,w*(.94 if vertical else .5),30,ORO if cuenta>3 else decor.SANGRE);y+=36.
 var poder:PackedStringArray=[]
 if g.weapon.get("arcade_llamas",0.)>0.:poder.append("LANZALLAMAS %d s"%ceili(g.weapon.arcade_llamas))
 if g.weapon.get("arcade_berserk",0.)>0.:poder.append("BERSERK %d s"%ceili(g.weapon.arcade_berserk))
 if g.weapon.get("arcade_invul",0.)>0.:poder.append("INVULNERABLE")
 if d.caos_tiempo>0.:poder.append("CAOS %d s"%ceili(d.caos_tiempo))
 if not extra.is_empty():poder.append(extra)
 if not poder.is_empty():decor.titulo(g," · ".join(poder),cx,y+21.,w*(.94 if vertical else .5),18,ORO);y+=24.
 var cartel:String="" if g.sim.visita_iglesia else d.pickups.cartel
 if not cartel.is_empty():
  decor.titulo(g,cartel,cx,y+21.,w*(.94 if vertical else .6),17,ORO);y+=20.
 if d.debilidades.tiempo>0.:
  # En vertical no cabe en una línea sin encogerse demasiado.
  for linea in (d.debilidades.consejo.split(" · ") if vertical else [d.debilidades.consejo]):
   decor.titulo(g,linea,cx,y+21.,w*(.94 if vertical else .6),17,ORO);y+=20.
 elif cartel.is_empty() and poder.is_empty() and boss==null and d.aviso<=0. and cuenta==0:decor.titulo(g,ruta(g,d),cx,y+20.,w*(.94 if vertical else .5),16,ALMA)

func dibujar(g):
 var w:float=g.hud.size.x;var h:float=g.hud.size.y
 var cx=w*.5
 decor.empezar(g)
 if g.state!="title" or g.menu_arcade.vista!="principal":portada=null;cielo=null
 if g.menu_arcade.vista!="taberna" or g.state!="title":taberna=null
 if g.state!="title" or g.menu_arcade.vista!="mapas":carteles.clear()
 if g.state!="title":archivo.soltar()
 var d=g.sim.arcade
 if d==null:return
 if g.touch and g.state=="play":dibujar_tactil(g,d,w,h);return
 if g.touch:g.pad_input.layout(g.hud.size)
 if g.state=="title":
  if g.menu_arcade.vista=="principal":dibujar_portada(g,w,h)
  else:dibujar_menu_arcade(g,w,h)
  return
 if g.state=="pause":dibujar_menu_arcade(g,w,h);return
 if g.state!="play":dibujar_final(g,d,w,h);return
 if d.toma():(d.bomba if d.bomba.manda() else d.presentacion).dibujar(g,w,h);return
 var y=h-decor.altura(w,h)
 g.draw_gun(w,h,h)
 g.screen_damage.veil(g.hud,Vector2(w,h),g.hp,g.clock,1. if g.screen_damage.electric else .3)
 marcos.dibujar(g,Rect2(0.,0.,w,h));d.infierno.dibujar(g,Rect2(0.,0.,w,y))
 g.ejecucion.dibujar(g,w,h,y)
 g.draw_reticle()
 var banner=decor.superior(g,d,w,h,mostrar_fps)
 decor.dibujar(g,d,w,h,y)
 var p=g.weapon
 var extra=""
 if p.get("arcade_escudo",-1)>=0:
  extra="ESCUDO %d"%p.arcade_escudo_hp
  var retenido=d.acciones.buscar_escudo(g.sim,p)
  if retenido!=null:
   var info=d.demonios.info_frame(retenido,g.pos,g.clock)
   if not info.is_empty():
    var tam:Vector2=info.tex.get_size();var alto=w*.15
    g.hud.draw_texture_rect(info.tex,Rect2(w*.13,y-alto,alto*tam.x/tam.y,alto),false)
   elif retenido.k<3:
    g.hud.draw_texture_rect_region(preload("res://noche/romeros.png"),Rect2(w*.1,y-w*.15,w*.15,w*.15),preload("res://noche/cofradia.gd").region(retenido.k,false))
 if g.net:g.coop.dibujar(g,decor,w,h)
 guia_arma(g,d,w,h)
 avisos(g,d,w,banner,extra)
 if g.perfil_deck and g.rueda_deck and not g.rueda_deck.usada:g.deck.mandos.aviso(g,"R1","MANTÉN: RUEDA",Vector2(w-104.,banner+22.),24.)
 if p.get("impulso_aire",false):decor.titulo(g,"¡IMPULSO!",cx,h*.67,240.,24,Color("#48ebff"))
 elif p.get("arcade_kick_fx",0.)>0. and p.get("arcade_remate_fx",0.)<=0.:decor.titulo(g,"¡PATADA!",cx,h*.67,240.,24,decor.SANGRE)
 elif p.get("note",0.)>0. and ["MUNICIÓN","SALUD","ESCUDO:","CARGADOR"].any(func(pre):return str(p.get("msg","")).begins_with(pre)):decor.titulo(g,p.msg,cx,h*.67,w*.6,20,ORO)
 indicador_remate.dibujar(g,d,w,y)
 if d.bomba.lleva(p):
  aviso_bomba(g,rect_bomba_deck(g),"" if g.perfil_deck else ("B" if Input.get_connected_joypads().is_empty() else "R3"))
  if g.perfil_deck:g.deck.mandos.glifo(g,g.deck.mandos.rotulo("bomba"),rect_bomba_deck(g).end-Vector2(8.,8.),34.,true)
 d.bomba.destello(g,w,h)

# Hacia el arma más cercana que ya puedes coger: un rombo encima si la tienes
# delante, y pegado al borde con una flecha si te queda de lado o a la espalda.
# Con la vida en las últimas, lleva a lo más cercano que cure.
func guia_arma(g,d,w:float,h:float):
 if g.map or g.sim.visita_iglesia or g.conduciendo():return
 var jugador=g.sim.players[1];var apuro:bool=jugador.hp<=d.cofres.APURO
 var o:Dictionary=d.cofres.cura_cerca(d,jugador) if apuro else {}
 apuro=not o.is_empty()
 if not apuro and not d.iglesia and d.jefe(g.sim)==null:o=d.pickups.proxima(jugador)
 # La bomba manda sobre las armas: es rara y está arriba.
 var arriba:bool=not apuro and not d.bomba.objeto.is_empty() and not d.iglesia
 if arriba:o={"p":d.bomba.objeto.p,"dist":d.bomba.objeto.p.distance_to(jugador.p)}
 if o.is_empty():return
 var tinte:Color=decor.SANGRE if apuro or arriba else ORO
 var delta:Vector3=o.p-g.sim.players[1].p
 var giro=wrapf(atan2(delta.x,-delta.z)-g.yaw,-PI,PI)
 var rotulo="%s · %d m"%["VIDA" if apuro else "BOMBA" if arriba else Arms.ARCADE_NAMES[o.gun],roundi(o.dist)]
 var ancho=minf(w*.42,190.);var margen=ancho*.5+12.;var y=h*.36
 var en=Vector2.ZERO;var delante=absf(giro)<PI*.45
 if delante:
  en=g.camera.unproject_position(o.p+Vector3.UP*2.1)*Vector2(w,h)/Vector2(g.camera.get_viewport().get_visible_rect().size)
  delante=en.x>margen and en.x<w-margen
 if delante:
  y=clampf(en.y,h*.24,h*.52)
  decor.rombo(Vector2(en.x,y),8.,decor.NOCHE);decor.rombo(Vector2(en.x,y),5.5,tinte)
  decor.titulo(g,rotulo,en.x,y-12.,ancho,15,tinte)
 else:
  var lado=signf(giro) if giro!=0. else 1.
  decor.titulo(g,rotulo+"  ▶" if lado>0. else "◀  "+rotulo,w-margen if lado>0. else margen,y,ancho,15,tinte)

func boton(g,rect:Rect2,etiqueta:String,col:Color=ALMA,activo=false,cuerpo=18):
 decor.panel(g,rect,activo)
 decor.rotulo(g,etiqueta,decor.hueco(rect).grow_individual(-6. if rect.size.x>120. else 2.,0.,-6. if rect.size.x>120. else 2.,0.),cuerpo,ORO if activo else col)

# --- Portada, menús y final -------------------------------------------------
func fondo(g,w:float,h:float,col:Color):g.bar(0,0,w,h,col)
func dibujar_portada(g,w:float,h:float):
 var cx=w*.5
 fondo(g,w,h,decor.NOCHE)
 if portada==null:portada=load(PORTADA);cielo=load(CIELO)
 # El mismo cielo del juego, muy apagado, para que el emblema no flote en negro.
 var tam:Vector2=cielo.get_size();var k=maxf(w/tam.x,h*.62/tam.y);var trozo=Vector2(w,h*.62)/k
 decor.trozo(cielo,Rect2(0.,0.,w,h*.62),Rect2((tam-trozo)*Vector2(.5,.2),trozo),Color(.42,.36,.36))
 for i in 24:decor.mancha(Rect2(0.,h*(.30+i*.0134),w,h*.0136),Color(decor.NOCHE,float(i)/23.))
 var logo:Vector2=portada.get_size();var escala=minf(w*.97/logo.x,h*.50/logo.y)
 var medida=logo*escala
 var marca=Rect2(Vector2(cx-medida.x*.5,h*.025+(h*.50-medida.y)*.5),medida)
 decor.imagen(portada,marca)
 g.menu_arcade.cuadro=Archivo.hueco_portada(w,h,marca);archivo.portada(g,decor,g.menu_arcade.cuadro)
 var fs=clampi(int(minf(w,h)*.034),15,22);var paso=fs*1.32;var y=h*.555
 decor.texto_fino(g,"AVISO IMPORTANTÍSIMO",cx,y,w*.94,fs,decor.SANGRE)
 decor.texto_fino(g,"Este juego es ficción y humor negro.",cx,y+paso,w*.94,fs,ALMA)
 decor.texto_fino(g,"Si alguien se siente ofendido, lo sentimos mucho.",cx,y+paso*2.,w*.94,fs,ALMA)
 decor.texto_fino(g,"Bueno… que os den.",cx,y+paso*3.,w*.94,fs,ORO)
 if g.menu_arcade.aviso.is_empty() and (records.datos.puntos>0 or records.datos.oleada>0):
  decor.texto_fino(g,records.resumen()+" · "+records.tiempo(records.datos.victoria_ms),cx,h*.712,w*.94,clampi(int(h*.030),13,17),decor.TENUE)
 filas_menu(g,w,h)
 decor.texto_fino(g,(g.actualizador.carga.nombre()+" · " if g.actualizador else "")+"Música: David KBD · CC BY 4.0 · Himno: funkphenom663",cx,h*.985,w*.94,14,decor.APAGADO)

func filas_menu(g,w:float,h:float):
 var m=g.menu_arcade
 var filas=m.opciones(g)
 var final=0.
 for i in filas.size():
  var fila=filas[i];var r:Rect2=m.rectangulo(g,i)
  final=maxf(final,r.end.y)
  var vale:bool=fila.get("activo",true)
  var marcado=i==m.seleccionado and vale
  var cuerpo=clampi(int(r.size.y*.44),15,22)
  var partes=String(fila.txt).split(" · ")
  if fila.id=="mapa":cartel_mapa(g,r,fila,marcado);continue
  if (not m.de_ajustes() and not fila.get("ajuste",false)) or partes.size()<2:
   boton(g,r,fila.txt,ALMA if vale else decor.APAGADO,marcado,cuerpo);continue
  # Ajustes: nombre a la izquierda y valor a la derecha. − y + quedan cada
  # uno en la mitad de la fila que los activa.
  decor.panel(g,r,marcado)
  var d=decor.hueco(r).grow_individual(-8.,0.,-8.,0.)
  if fila.get("ajuste",false):
   decor.rotulo(g,"−",Rect2(d.position,Vector2(22.,d.size.y)),cuerpo+6,ORO)
   decor.rotulo(g,"+",Rect2(d.end.x-22.,d.position.y,22.,d.size.y),cuerpo+6,ORO)
  d=d.grow_individual(-32.,0.,-32.,0.)
  # En el ordenador hay valores largos: medio renglón para cada uno.
  var corte=.58 if m.Pc.es(m.vista) else .74
  decor.rotulo(g,partes[0],Rect2(d.position,Vector2(d.size.x*corte,d.size.y)),cuerpo,ALMA if not marcado and vale else (ORO if marcado else decor.APAGADO),-1)
  decor.rotulo(g,partes[1],Rect2(d.position+Vector2(d.size.x*corte,0.),Vector2(d.size.x*(1.-corte),d.size.y)),cuerpo,decor.TENUE if partes[1]=="NO" or not vale else ORO,1)
 if not m.aviso.is_empty():
  decor.texto_fino(g,m.aviso,w*.5,(m.rectangulo(g,filas.size()-2).end.y+24. if m.vista=="mapas" else h*.965 if m.de_ajustes() else (h*.712 if g.state=="title" else final+24.)),w*.94,clampi(int(h*.032),14,18),ORO)

# Elegir mapa: la estampa llena el cartel y el nombre va en su faldón.
const CARTELES="res://noche/arcade/recursos_propios/mapas/"
var carteles:Dictionary={}
func cartel_mapa(g,r:Rect2,fila:Dictionary,marcado:bool):
 var ficha:Dictionary=g.Mapas.ORDEN[fila.n];var espera:bool=fila.mapa.is_empty()
 if not carteles.has(fila.mapa):carteles[fila.mapa]=load(CARTELES+fila.mapa+".webp") if not espera and ResourceLoader.exists(CARTELES+fila.mapa+".webp") else null
 decor.panel(g,r,marcado)
 var d=r.grow(-minf(r.size.x,r.size.y)*.035-6.);var tex:Texture2D=carteles[fila.mapa]
 if tex:
  var tam=tex.get_size();var k=maxf(d.size.x/tam.x,d.size.y/tam.y);var de=d.size/k
  decor.trozo(tex,d,Rect2((tam-de)*.5,de),Color(.20,.17,.18) if fila.cerrado else (Color.WHITE if marcado else Color(.62,.57,.57)))
 var cuerpo=clampi(int(minf(d.size.x*.105,d.size.y*.17)),16,32);var faldon=cuerpo*2.3
 if fila.cerrado:
  var c=Vector2(d.get_center().x,d.position.y+(d.size.y-faldon)*.5)
  if espera:decor.titulo(g,"?",c.x,c.y+cuerpo*.9,d.size.x*.5,int(cuerpo*2.4),decor.APAGADO)
  else:candado(g,c-Vector2(0,minf(cuerpo*1.25,(d.size.y-faldon)*.22)*.62),minf(cuerpo*1.25,(d.size.y-faldon)*.22),g.mapas.llevas(fila.n),g.mapas.piden(fila.n))
 decor.mancha(Rect2(d.position.x,d.end.y-faldon,d.size.x,faldon),Color("#0b0706d9"))
 decor.titulo(g,fila.txt,d.get_center().x,d.end.y-faldon+cuerpo*1.12,d.size.x*.96,cuerpo,decor.TENUE if fila.cerrado else (ORO if marcado else ALMA))
 var lema:String="COMPLETADO" if g.mapas.hechos.has(fila.mapa) else ("Completa los %d anteriores"%g.mapas.piden(fila.n) if fila.cerrado and not espera else ficha.lema)
 decor.texto_fino(g,lema,d.get_center().x,d.end.y-cuerpo*.44,d.size.x*.95,clampi(int(cuerpo*.64),13,19),ALMA if marcado else decor.TENUE)
# Candado de hierro y, debajo, un rombo por cada mapa que hay que completar.
func candado(_g,c:Vector2,r:float,llevas:int,total:int):
 var hierro=Color("#8d8378");var sombra=Color("#0b0706")
 for par in [[r*.62,sombra,r*.42],[r*.62,hierro,r*.26]]:
  var ant=c+Vector2(-par[0],-r*.1)
  for i in range(1,13):
   var a=PI-PI*i/12.;var q=c+Vector2(cos(a)*par[0],-r*.38-sin(a)*r*.62)
   decor.linea(ant,q,par[1],par[2]);ant=q
  decor.linea(ant,c+Vector2(par[0],-r*.1),par[1],par[2])
 decor.mancha(Rect2(c.x-r*1.06,c.y-r*.26,r*2.12,r*1.52),sombra);decor.mancha(Rect2(c.x-r*.96,c.y-r*.16,r*1.92,r*1.32),hierro)
 decor.rombo(c+Vector2(0,r*.40),r*.30,sombra);decor.linea(c+Vector2(0,r*.4),c+Vector2(0,r*.92),sombra,r*.2)
 for i in total:decor.rombo(c+Vector2((i-(total-1)*.5)*r*.95,r*2.0),r*.30,ORO if i<llevas else Color("#4a4038"))

# Losa que abraza las opciones y su cabecera, siempre dentro de la pantalla.
func losa_menu(g,w:float,h:float,arriba:float,abajo:float,margen:float):
 var m=g.menu_arcade
 var caja:Rect2=m.rectangulo(g,0)
 for i in m.opciones(g).size():caja=caja.merge(m.rectangulo(g,i))
 var x=maxf(6.,caja.position.x-margen)
 decor.losa(g,Rect2(x,arriba,w-2.*x,minf(h-6.,caja.end.y+abajo)-arriba),arriba>24.)

func dibujar_menu_arcade(g,w:float,h:float):
 var m=g.menu_arcade;var cx=w*.5
 if m.vista=="leyendas":archivo.pagina(self,g,w,h);return
 if m.vista=="mejora":g.sim.arcade.bendiciones.mejora.dibujar(self,g,w,h);return
 fondo(g,w,h,Color("#080605d9") if m.vista!="taberna" else Color("#0b0908f2"))
 if m.vista=="taberna":
  if taberna==null:taberna=load(TABERNA)
  # Cubre la pantalla entera; en vertical se ve el lado de la lumbre.
  var tam:Vector2=taberna.get_size();var k=maxf(w/tam.x,h/tam.y);var trozo=Vector2(w,h)/k
  decor.trozo(taberna,Rect2(0.,0.,w,h),Rect2((tam-trozo)*Vector2(.94 if h>w else .5,.5),trozo),Color(.62,.58,.58))
  Roge.taberna(self,g,w,h);return
 if m.de_ajustes():
  var primera:Rect2=m.rectangulo(g,0)
  var cuerpo=clampi(int(h*.066),28,40);var y=maxf(primera.position.y-18.,cuerpo*.9)
  losa_menu(g,w,h,maxf(4.,y-cuerpo*1.15),16.,24.)
  decor.texto_fino(g,m.titulo(),cx,y,w*.9,cuerpo,ORO)
  if g.touch and g.giroscopio.disponible:decor.texto_fino(g,"Giroscopio web: usa el botón superior del navegador.",cx,h*.975,w*.94,15,decor.TENUE)
  elif g.grafica and m.aviso.is_empty():decor.texto_fino(g,g.grafica.resumen(),cx,h*.965,w*.94,17,decor.TENUE)
  elif not g.touch and m.aviso.is_empty():decor.texto_fino(g,"Flechas / D-pad · Aceptar / A · Atrás / B",cx,h*.965,w*.94,16,decor.TENUE)
 elif m.vista=="mandos":
  decor.texto_fino(g,"MANDOS",cx,h*.115,w*.9,44,ORO)
  g.deck.mandos.lamina(g,w,h)
 elif m.vista=="coop":
  losa_menu(g,w,h,h*.05,58.,30.)
  decor.texto_fino(g,"COOPERATIVO",cx,h*(.135 if h<w else .11),w*.9,clampi(int(h*.08),30,46),ORO)
  decor.filete(cx,h*(.165 if h<w else .13),minf(w*.6,320.))
  if not is_instance_valid(m.casilla):
   decor.texto_fino(g,"De dos a cuatro, en la misma red o por dirección.",cx,h*.225,w*.86,20,ALMA)
   decor.texto_fino(g,"Conectando…" if g.net else ("Buscando partidas en tu red…" if g.coop.hallados.is_empty() else "Partidas en tu red:"),cx,h*.285,w*.86,17,decor.TENUE)
 elif m.vista=="mapas":
  var cuerpo=clampi(int(minf(w,h)*.088),30,46)
  decor.texto_fino(g,"ELIGE MAPA",cx,h*(.115 if h<w else .085),w*.9,cuerpo,ORO)
  decor.filete(cx,h*(.142 if h<w else .102),minf(w*.6,320.))
 elif m.vista=="confirmar":
  losa_menu(g,w,h,h*.21,34.,40.)
  decor.texto_fino(g,"¿SEGURO?",cx,h*.335,w*.9,40,decor.SANGRE)
  decor.filete(cx,h*.375,minf(w*.6,320.))
  decor.texto_fino(g,"La partida nueva sustituirá el guardado." if m.confirmar=="nueva" else (("Si te vas, se acaba para todos." if not g.client else "Los demás siguen sin ti.") if g.net else "La pelea actual no se guarda."),cx,h*.455,w*.84,22,ALMA)
  if m.confirmar=="salir_menu" and not g.net:decor.texto_fino(g,"Conservarás el último punto de control.",cx,h*.515,w*.84,18,decor.TENUE)
 else:
  losa_menu(g,w,h,h*.10,44.,36.)
  decor.texto_fino(g,"PARTIDA EN RED" if g.net else "PAUSA",cx,h*.225,w*.9,clampi(int(h*.092),34,52),ORO)
  decor.filete(cx,h*.26,minf(w*.6,320.))
  decor.texto_fino(g,"OLA %d · %s PTS"%[g.sim.arcade.ronda,decor.miles(g.sim.arcade.puntuacion)],cx,h*.325,w*.84,22,ALMA)
  if g.net:decor.texto_fino(g,"La pelea sigue · "+("tu dirección: "+" o ".join(PackedStringArray(g.Coop.propias().slice(0,2))) if not g.client else "%d en la partida"%g.sim.players.size()),cx,h*.365,w*.84,17,decor.TENUE)
  if g.checkpoint_disponible():decor.texto_fino(g,"Punto de control · Ola %d"%g.checkpoint_siguiente(),cx,h*.365,w*.84,17,decor.TENUE)
  Roge.resumen(self,g,w,h*(.70 if h>w else .38))
 filas_menu(g,w,h)

func dibujar_final(g,d,w:float,h:float):
 var cx=w*.5;var ganada:bool=g.state=="won"
 fondo(g,w,h,Color("#080605e0"))
 var ancho=minf(w*.94,640.)
 # La losa termina donde acaban los botones de cada caso.
 var guardado:bool=not ganada and g.checkpoint_disponible()
 var fin:bool=not ganada and not guardado
 var teclas=Rect2(cx-ancho*.36,h*.75,ancho*.72,48.)
 var ultimo:Rect2=g.checkpoint_rect(1) if not ganada else (g.pad_input.rect_fin(1 if ganada else 2) if g.touch else teclas)
 decor.losa(g,Rect2(cx-ancho*.5,h*.13,ancho,minf(h-6.,ultimo.end.y+28.)-h*.13),false)
 var cara=minf(h*.20,120.)
 decor.retrato(g,Rect2(cx-cara*.5,h*.13-cara*.5,cara,cara))
 decor.texto_fino(g,g.Mapas.ficha(g.mapa).final if ganada else "TE HAS QUEDADO SECO",cx,h*.315,ancho-24.,clampi(int(h*.082),32,48),ORO if ganada else decor.SANGRE)
 decor.filete(cx,h*.356 if w>h else h*.342,ancho*.6)
 decor.texto_fino(g,decor.miles(d.puntuacion)+" PUNTOS",cx,h*.432 if w>h else h*.405,ancho-24.,36,ALMA)
 var datos=[["OLA",d.ronda],["BAJAS",g.killed],["RACHA",d.mejor_combo]]
 var col=minf(ancho*.28,150.)
 for i in 3:
  var r=Rect2(cx+(float(i)-1.5)*col,h*.455,col,minf(h*.105,62.))
  decor.rotulo(g,str(datos[i][1]),Rect2(r.position,r.size*Vector2(1.,.6)),clampi(int(r.size.y*.56),22,32),ORO)
  decor.rotulo(g,datos[i][0],Rect2(r.position+Vector2(0.,r.size.y*.62),r.size*Vector2(1.,.38)),14,decor.TENUE)
  if i>0:decor.linea(r.position+Vector2(0.,4.),Vector2(r.position.x,r.end.y-4.),Color("#8c6844aa"))
 var linea=minf(h*.042,26.);var alto_records=h*.612
 if d.bendiciones.activa:
  decor.texto_fino(g,"+%s CR PARA LA TABERNA · TIENES %s"%[decor.miles(g.taberna.cobrado),decor.miles(g.taberna.cr)],cx,alto_records,w*.9,19,ORO)
 if d.bendiciones.activa and not ganada:
  decor.texto_fino(g,g.taberna.siguiente(),cx,alto_records+linea*2.1,w*.9,18,ALMA)
  decor.texto_fino(g,records.anuncio() if not records.nuevos.is_empty() else records.resumen(),cx,alto_records+linea*1.15,w*.9,17,ORO if not records.nuevos.is_empty() else decor.TENUE)
 else:dibujar_records(g,w,alto_records+(linea if d.bendiciones.activa else 0.),linea,true)
 if guardado or fin:botones_checkpoint(g,w,h,guardado);return
 if g.touch or (g.perfil_deck and ganada):
  if ganada:
   boton(g,g.pad_input.rect_fin(0),"MODO INFINITO"+("" if g.touch else " · Y"),ALMA,true,20)
   boton(g,g.pad_input.rect_fin(1),"NUEVA PARTIDA"+("" if g.touch else " · A"),ALMA,false,20)
  return
 boton(g,teclas,"E / Y: INFINITO · INTRO / A: NUEVA PARTIDA",ALMA,true,20)

func botones_checkpoint(g,_w:float,_h:float,guardado:bool):
 var continuar="CONTINUAR · OLA %d"%g.checkpoint_siguiente() if guardado else "OTRA ROMERÍA"
 var nueva="NUEVA PARTIDA" if guardado else "TABERNA"
 if not g.touch:
  continuar+=(" · A" if g.perfil_deck or g.arcade_ultimo_mando else " · INTRO")
  nueva+=(" · Y" if g.perfil_deck or g.arcade_ultimo_mando else (" · N" if guardado else " · T"))
 boton(g,g.checkpoint_rect(0),continuar,ALMA,true,20)
 boton(g,g.checkpoint_rect(1),nueva,ALMA,false,20)

# --- Móvil ------------------------------------------------------------------
# La vista móvil no dibuja el HUD de escritorio encima de los pulgares: marco
# superior e inferior compactos y el centro de la pantalla libre.
func cabecera_tactil(g,d,w:float)->float:
 var x=g.pad_input.seguro;var ancho=w-2.*x
 var t=int(g.sim.timer)
 var creditos="%d CR"%d.zonas.creditos;var bajas="%d BAJAS"%g.killed
 var ola="OLA %d%s · %d"%[d.ronda," ∞" if d.victoria else "/%d"%d.total_olas(),d.restantes(g.sim)]
 var puntos=decor.miles(d.puntuacion)+" PTS";var combo=["×%d"%d.combo,.5,ORO if d.combo>1 else decor.TENUE]
 var tiempo="%02d:%02d"%[t/60,t%60]
 if g.pad_input.size.y>g.pad_input.size.x:
  # La pausa ocupa el hueco derecho de la segunda fila.
  decor.tira(g,Rect2(x,1.,ancho,38.),[[creditos,.9,ALMA],[bajas,1.,ALMA],[ola,1.4,decor.SANGRE]],18)
  decor.tira(g,Rect2(x,40.,ancho*.715,38.),[[puntos,1.6,ALMA],combo,[tiempo,.9,ALMA]],18)
  return 78.
 decor.tira(g,Rect2(x,2.,ancho,42.),[[creditos,.8,ALMA],[bajas,.9,ALMA],[ola,1.2,decor.SANGRE],[puntos,1.3,ALMA],combo,[tiempo,.7,ALMA]],20)
 return 44.

func pie_tactil(g,w:float,h:float,y:float):
 var safe=g.pad_input.seguro
 var ancho=w-2.*safe
 var recarga:Rect2=g.pad_input.buttons.reload.grow(-1.5)
 var cambiar:Rect2=g.pad_input.buttons.weapon.grow(-1.5)
 decor.celda_municion(g,recarga)
 decor.celda_arma(g,cambiar)
 if h>w:
  # Vida y armadura encima; munición y arma, que se pulsan, debajo.
  var izq=ancho*.405
  decor.estado(g,Rect2(safe,y,izq,44.).grow(-1.5),true)
  decor.estado(g,Rect2(safe+ancho*.595,y,izq,44.).grow(-1.5),false)
  decor.retrato(g,Rect2(safe+izq,y,ancho*.19,h-y))
  return
 var alto=h-y;var ancho_est=minf(ancho*.285,255.)
 var x=safe+alto*.90
 decor.estado(g,Rect2(x,y,ancho_est,alto*.5).grow(-1.),true)
 decor.estado(g,Rect2(x,y+alto*.5,ancho_est,alto*.5).grow(-1.),false)
 decor.retrato(g,Rect2(safe,y,alto,alto))

func aro(g,at:Vector2,r:float,relleno:Color,filo:Color):
 g.hud.draw_circle(at,r,relleno)
 g.hud.draw_arc(at,r,0.,TAU,48,filo,2.5,true)
 g.hud.draw_arc(at,r-5.,0.,TAU,48,Color(filo,.35),1.,true)

func mandos_tactil(g):
 var p=g.pad_input
 var start:Vector2=p.origin if p.move_id!=-1 else p.centers.move
 var r:float=p.radii.move
 var corre:bool=p.move_id>=0 and p.sprinting()
 aro(g,start,r,Color("#0e0c0a90"),ORO if corre else decor.BRONCE)
 for i in 4:
  var dir=Vector2.from_angle(i*TAU*.25);var lado=dir.orthogonal()
  var punta=start+dir*(r-9.)
  g.hud.draw_colored_polygon(PackedVector2Array([punta,punta-dir*7.+lado*6.,punta-dir*7.-lado*6.]),Color(decor.ALMA,.6))
 var mando=start+p.stick*r*.62
 g.hud.draw_circle(mando,r*.36,Color("#d9bd8ccc"))
 g.hud.draw_arc(mando,r*.36,0.,TAU,40,Color("#3a2c1ecc"),2.,true)
 if corre:decor.titulo(g,"CORRER",start.x,start.y-r-8.,120.,17,ORO)
 for k in (["fire"] if g.clasico_arcade.activo else ["fire","jump"]):
  var at:Vector2=p.centers[k];var radio:float=p.radii[k]
  var fuego=k=="fire"
  var activo=p.fire_id>=0 if fuego else p.jump_id>=0
  aro(g,at,radio,Color("#a43722d8") if activo else (Color("#4a1c12b0") if fuego else Color("#14110eb0")),decor.SANGRE if fuego else decor.BRONCE)
  decor.rotulo(g,"FUEGO" if fuego else "SALTO",Rect2(at-Vector2.ONE*radio*.86,Vector2.ONE*radio*1.72),21 if fuego else 17,ALMA)
 boton(g,p.buttons.pause.grow(-1.),"PAUSA",ALMA,false,18)

func aviso_bomba(g,r:Rect2,tecla:String):
 var late=.5+.5*sin(g.clock*5.)
 g.hud.draw_circle(r.get_center(),r.size.x*.50,Color(.45,.04,.02,.35+.30*late))
 preload("res://noche/arcade/bomba_infernal.gd").icono(g.hud,r,g.clock)
 if not tecla.is_empty():decor.titulo(g,tecla,r.end.x-8.,r.end.y-2.,40.,19,ORO)
func rect_arma(g)->Rect2:
 var w:float=g.hud.size.x;var h:float=g.hud.size.y;var a:float=decor.altura(w,h)
 return Rect2(w-minf(w*.31,380.),h-a-16.,minf(w*.31,380.),a+16.)
func rect_bomba_deck(g)->Rect2:
 return Rect2(g.hud.size.x-94.,g.hud.size.y-decor.altura(g.hud.size.x,g.hud.size.y)-108.,78.,78.)
func rect_bomba(g)->Rect2:
 var p=g.pad_input;var r:float=maxf(58.,p.radii.jump*1.7)
 var at:Vector2=p.centers.jump+Vector2(0.,-p.radii.jump-r*.72)
 return Rect2(at-Vector2.ONE*r*.5,Vector2.ONE*r)

func dibujar_tactil(g,d,w:float,h:float):
 var p=g.pad_input
 p.layout(g.hud.size)
 if d.toma():(d.bomba if d.bomba.manda() else d.presentacion).dibujar(g,w,h);return
 var y=h-p.limite_hud
 # En vertical el pie ocupa todo el ancho y tapaba las manos al recargar: el
 # arma se apoya a media altura del pie, con fondo para que no asome el corte.
 var apoyo:float=h-p.limite_hud*.52 if h>w else h
 g.draw_gun(w,h,apoyo)
 if h>w:decor.mancha(Rect2(0.,apoyo,w,h-apoyo),decor.NOCHE)
 g.screen_damage.veil(g.hud,Vector2(w,h),g.hp,g.clock,1. if g.screen_damage.electric else .3)
 # En vertical, entre la cabecera y el pie: debajo de ellos no se vería.
 marcos.dibujar(g,Rect2(0.,w*.155,w,y-w*.155) if h>w else Rect2(0.,0.,w,h));d.infierno.dibujar(g,Rect2(0.,0.,w,y))
 g.ejecucion.dibujar(g,w,h,y)
 g.draw_reticle()
 if g.net:g.coop.dibujar(g,decor,w,h)
 guia_arma(g,d,w,h)
 avisos(g,d,w,cabecera_tactil(g,d,w))
 if g.weapon.get("impulso_aire",false):decor.titulo(g,"¡IMPULSO!",w*.5,h*.63,240.,24,Color("#48ebff"))
 pie_tactil(g,w,h,y)
 mandos_tactil(g)
 if d.bomba.lleva(g.weapon):aviso_bomba(g,rect_bomba(g),"")
 d.bomba.destello(g,w,h)
 var objetivo=indicador_remate.objetivo_tactil(g)
 if objetivo!=null:
  var r=indicador_remate.rect_tactil(g)
  boton(g,r,"EJECUTAR" if objetivo.get("jefe_arcade",false) else "REMATAR",ALMA,true,clampi(int(r.size.x*.11),17,22))

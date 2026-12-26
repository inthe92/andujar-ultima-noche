extends RefCounted
const Idioma=preload("res://noche/idioma/idioma.gd")
# Piezas de la interfaz Arcade: bronce, hierro y una sola tipografía.
# Los marcos son independientes de las cifras y se adaptan al área segura.
const Arms=preload("res://noche/armas.gd")
const CARTELA=preload("res://noche/arcade/recursos_propios/hud_metal/cartela.png")
const RETRATO=preload("res://noche/arcade/recursos_propios/hud_metal/retrato.png")
const ROSTROS=preload("res://noche/arcade/recursos_propios/hud_metal/rostros.png")
const CORAZON=preload("res://noche/arcade/recursos_propios/hud_metal/corazon.png")
const ESCUDO=preload("res://noche/arcade/recursos_propios/hud_metal/escudo.png")
const CALAVERA=preload("res://noche/arcade/recursos_propios/hud_metal/calavera.png")
const ROJO=preload("res://noche/arcade/recursos_propios/hud_metal/rojo.png")
const AMBAR=preload("res://noche/arcade/recursos_propios/hud_metal/ambar.png")
const TIPOGRAFIA=preload("res://noche/tipos/cormorantgaramond.ttf")
const ICONOS=preload("res://noche/arcade/recursos_propios/iconos_armas.png")
# Paleta única. Nada de la interfaz Arcade usa otros colores de texto.
const ALMA=Color("#f4dbad")
const TENUE=Color("#a8957a")
const APAGADO=Color("#6f665a")
const ALMA_FRIA=Color("#8fffe5")
const ORO=Color("#ffd079")
const SANGRE=Color("#ff715b")
const BRONCE=Color("#8c6844")
const NOCHE=Color("#0b0908")
# Lo que no es un arma del cinturón también tiene su dibujo en la lámina.
const LLAMAS=100
const PETARDO=101
const BOMBA=102
# Contorno justo de cada dibujo en la lámina de iconos.
const REGIONES={Arms.SIDEARM:Rect2(9,4,237,248),Arms.SHOTGUN:Rect2(260,23,248,209),Arms.DOBLE:Rect2(516,18,248,220),Arms.RIFLE:Rect2(772,27,248,201),Arms.BRUSH:Rect2(4,293,248,182),Arms.DESBROZADORA:Rect2(260,294,248,180),Arms.LANZACOHETES:Rect2(516,289,248,190),Arms.BALLESTA:Rect2(772,281,248,205),LLAMAS:Rect2(4,532,248,215),Arms.SHAKER:Rect2(264,516,239,248),PETARDO:Rect2(540,516,199,248),BOMBA:Rect2(772,526,248,228)}
# Esquina completa de la cartela y grosor de su canto, en píxeles de la lámina.
const ESQUINA=100.
const CANTO=34.
# Altura de las mayúsculas de la tipografía, en fracción del cuerpo.
const MAYUSCULA=.63

var font=FontVariation.new()
var iconos={}
func _init():
 font.base_font=TIPOGRAFIA
 font.variation_opentype={2003265652:700} # wght: negrita dibujada, no engordada
 font.variation_embolden=.25
 font.opentype_features={1819178349:1} # lnum: cifras de altura uniforme
 for i in REGIONES:
  var tex=AtlasTexture.new()
  tex.atlas=ICONOS;tex.region=REGIONES[i];tex.filter_clip=true
  iconos[i]=tex

# --- Capa propia -----------------------------------------------------------
# Los marcos son láminas grandes que se reducen mucho: con el filtro de píxel
# de las armas salían machacados. Esta capa los reduce con filtro suave y
# mipmaps, y no toca el filtro del arma ni del mundo.
var capa:=RID()
var capa_de:=0
func empezar(g):
 if not capa.is_valid() or capa_de!=g.hud.get_instance_id():
  soltar()
  capa=RenderingServer.canvas_item_create();capa_de=g.hud.get_instance_id()
  RenderingServer.canvas_item_set_parent(capa,g.hud.get_canvas_item())
  RenderingServer.canvas_item_set_default_texture_filter(capa,RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
  # Delante del arma y detrás de la rueda y del resto de hijos del HUD.
  RenderingServer.canvas_item_set_draw_index(capa,-1)
 RenderingServer.canvas_item_clear(capa)
func soltar():
 if capa.is_valid():RenderingServer.free_rid(capa)
 capa=RID();capa_de=0
func _notification(que):
 # Al destruirse ya no se pueden llamar funciones propias.
 if que==NOTIFICATION_PREDELETE and capa.is_valid():RenderingServer.free_rid(capa)
func imagen(tex:Texture2D,r:Rect2,col:Color=Color.WHITE):tex.draw_rect(capa,r,false,col)
func trozo(tex:Texture2D,r:Rect2,de:Rect2,col:Color=Color.WHITE):tex.draw_rect_region(capa,r,de,col)
func mancha(r:Rect2,col:Color):RenderingServer.canvas_item_add_rect(capa,r,col)
func linea(a:Vector2,b:Vector2,col:Color,ancho:float=1.4):RenderingServer.canvas_item_add_line(capa,a,b,col,ancho)
func disco(p:Vector2,r:float,col:Color):RenderingServer.canvas_item_add_circle(capa,p,r,col)
func rombo(p:Vector2,r:float,col:Color):
 RenderingServer.canvas_item_add_polygon(capa,PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),PackedColorArray([col]))

# --- Texto -----------------------------------------------------------------
# Los rótulos se repiten casi todos entre fotogramas: medir una vez cada uno.
# Las cifras cambian sin fin, así que la memoria se vacía al llenarse.
const MAX_MEDIDAS=256
var medidas:Dictionary={}
func encajar(s:String,w:float,f:int)->Vector2:
 var clave=[s,w,f]
 var medida=medidas.get(clave)
 if medida!=null:return medida
 var sz=f
 while sz>8 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w-8.:sz-=1
 medida=Vector2(sz,font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x)
 if medidas.size()>=MAX_MEDIDAS:medidas.clear()
 medidas[clave]=medida
 return medida
# Texto centrado en x, con y como línea base.
func texto_fino(_g,s:String,x:float,y:float,w:float,f:int,col:Color=ALMA):
 s=Idioma.t(s);var medida=encajar(s,w,f)
 font.draw_string(capa,Vector2(roundf(x-medida.y*.5),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,int(medida.x),col)
# Texto corrido alineado a la izquierda, ya partido en líneas.
func renglon(s:String,x:float,y:float,f:int,col:Color=ALMA):
 s=Idioma.t(s)
 font.draw_string(capa,Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,f,col)
# Sobre el mundo, sin panel detrás: el borde oscuro lo separa del escenario.
func titulo(_g,s:String,x:float,y:float,w:float,f:int,col:Color=ALMA):
 s=Idioma.t(s);var medida=encajar(s,w,f)
 var en=Vector2(roundf(x-medida.y*.5),roundf(y))
 font.draw_string_outline(capa,en,s,HORIZONTAL_ALIGNMENT_LEFT,-1,int(medida.x),clampi(int(medida.x*.28),4,9),NOCHE)
 font.draw_string(capa,en,s,HORIZONTAL_ALIGNMENT_LEFT,-1,int(medida.x),col)
# Texto dentro de un hueco: centrado en vertical por la altura de sus letras.
func rotulo(_g,s:String,r:Rect2,f:int,col:Color=ALMA,lado:int=0):
 if r.size.x<10.:return
 s=Idioma.t(s);var medida=encajar(s,r.size.x+8.,f)
 var x=r.position.x if lado<0 else (r.end.x-medida.y if lado>0 else r.get_center().x-medida.y*.5)
 font.draw_string(capa,Vector2(roundf(x),roundf(r.get_center().y+medida.x*MAYUSCULA*.5)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,int(medida.x),col)
static func miles(n:int)->String:
 var s=str(absi(n));var i=s.length()-3
 while i>0:s=s.insert(i,"," if Idioma.ingles else ".");i-=3
 return ("-" if n<0 else "")+s

# --- Marcos ----------------------------------------------------------------
func borde(r:Rect2)->float:return clampf(minf(r.size.x,r.size.y)*.30,9.,21.)
func hueco(r:Rect2)->Rect2:return r.grow(-(borde(r)*CANTO/ESQUINA+3.))
func panel(_g,r:Rect2,active:bool=false):
 if r.size.x<20. or r.size.y<20.:return
 # Nueve cortes por fuera del adorno: las esquinas nunca se estiran.
 var t=CARTELA.get_size();var e=ESQUINA;var b=borde(r)
 var xs=[0.,e,t.x-e,t.x];var ys=[0.,e,t.y-e,t.y]
 var dx=[r.position.x,r.position.x+b,r.end.x-b,r.end.x]
 var dy=[r.position.y,r.position.y+b,r.end.y-b,r.end.y]
 for j in 3:
  for i in 3:trozo(CARTELA,Rect2(dx[i],dy[j],dx[i+1]-dx[i],dy[j+1]-dy[j]),Rect2(xs[i],ys[j],xs[i+1]-xs[i],ys[j+1]-ys[j]))
 if active:
  var d=r.grow(-b*CANTO/ESQUINA)
  mancha(d,Color("#a13a2255"))
  linea(d.position,Vector2(d.end.x,d.position.y),ORO,1.5);linea(Vector2(d.position.x,d.end.y),d.end,ORO,1.5)
# Fondo de las pantallas de menú: una losa oscura con filo de bronce.
func losa(_g,r:Rect2,adorno:bool=true):
 mancha(r,Color("#0d0a09e6"))
 for k in [[0.,BRONCE],[4.,Color("#8c684455")]]:
  var d=r.grow(-k[0])
  for par in [[d.position,Vector2(d.end.x,d.position.y)],[Vector2(d.end.x,d.position.y),d.end],[d.end,Vector2(d.position.x,d.end.y)],[Vector2(d.position.x,d.end.y),d.position]]:linea(par[0],par[1],k[1])
 for p in [r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)]:rombo(p,5.,BRONCE);rombo(p,2.5,NOCHE)
 if adorno:
  var alto=40.;var ancho=alto*CALAVERA.get_width()/CALAVERA.get_height()
  imagen(CALAVERA,Rect2(r.get_center().x-ancho*.5,r.position.y-alto*.5,ancho,alto))
func filete(x:float,y:float,ancho:float):
 linea(Vector2(x-ancho*.5,y),Vector2(x-9.,y),BRONCE);linea(Vector2(x+9.,y),Vector2(x+ancho*.5,y),BRONCE)
 rombo(Vector2(x,y),4.,ORO)
func medidor(_g,x:float,y:float,w:float,h:float,f:float,col:Color):
 if w<10. or h<2.:return
 var r=Rect2(x,y,w,h)
 mancha(r.grow(1.),Color("#87725a"));mancha(r,Color("#151311"))
 var tex=ROJO if col==SANGRE else AMBAR
 var t=clampf(f,0.,1.)
 if t>0.:trozo(tex,Rect2(r.position,Vector2(w*t,h)),Rect2(Vector2.ZERO,tex.get_size()*Vector2(t,1.)))

# --- Retrato ---------------------------------------------------------------
var ultimo_hp=-1
var ultimas_bajas=-1
var ultimo_yaw=0.
var dolor_hasta=0.
var sonrisa_hasta=0.
var mirar_hasta=0.
var mirada=0
func reiniciar_cara():
 ultimo_hp=-1;ultimas_bajas=-1;ultimo_yaw=0.;dolor_hasta=0.;sonrisa_hasta=0.;mirar_hasta=0.;mirada=0
func elegir_cara(hp:int,dolor:bool,poder:bool,sonrisa:bool,disparo:bool,direccion:int)->int:
 if hp<=0:return 11
 if dolor:return 8
 if poder:return 9
 if hp<=25:return 7
 if sonrisa:return 3
 if disparo:return 10
 if hp<=45:return 6
 if hp<=65:return 5
 if hp<=85:return 4
 return clampi(direccion,0,2)
func indice_cara(g)->int:
 var t:float=g.clock
 if ultimo_hp<0:
  ultimo_hp=g.hp;ultimas_bajas=g.killed;ultimo_yaw=g.yaw
 if g.hp<ultimo_hp:dolor_hasta=t+.48
 if g.killed>ultimas_bajas:sonrisa_hasta=t+.55
 var giro=wrapf(g.yaw-ultimo_yaw,-PI,PI)
 if absf(giro)>.025:
  mirada=2 if giro>0. else 1;mirar_hasta=t+.32
 ultimo_hp=g.hp;ultimas_bajas=g.killed;ultimo_yaw=g.yaw
 var poder=bool(g.weapon.get("arcade_invul",0.)>0. or g.weapon.get("arcade_berserk",0.)>0. or g.sim.arcade.caos_tiempo>0.)
 return elegir_cara(g.hp,t<dolor_hasta,poder,t<sonrisa_hasta,g.weapon.get("shot",0.)>0.,mirada if t<mirar_hasta else 0)
func retrato(g,r:Rect2):
 var lado=minf(r.size.x,r.size.y)
 if lado<18.:return
 var c=r.get_center();var a=lado*.562;var cara=indice_cara(g)
 trozo(ROSTROS,Rect2(c-Vector2.ONE*a*.5,Vector2.ONE*a),Rect2((cara%4)*256,(cara/4)*256,256,256))
 imagen(RETRATO,Rect2(c-Vector2.ONE*lado*.5,Vector2.ONE*lado))

# --- Indicadores -----------------------------------------------------------
func icono(g,i:int)->Texture2D:
 return iconos.get(i,g.vista_brutal.icono(i) if g.vista_brutal else null)
func icono_en(g,arma:int,r:Rect2):
 # Conduciendo, el arma es la bola que lleva el cañón.
 if g.conduciendo() and arma==g.gun:
  var c=g.sim.arcade.carreta;var o=r.get_center();var a=minf(r.size.x,r.size.y)*.34;var col:Color=c.TIPOS[c.tipo][1]
  disco(o,a+2.,Color("#0b0706"));disco(o,a,col.darkened(.45));disco(o-Vector2(a,a)*.18,a*.68,col);disco(o-Vector2(a,a)*.36,a*.2,Color("#fff4dc"));return
 if arma==g.gun and g.weapon.get("arcade_llamas",0.)>0.:arma=LLAMAS
 var tex=icono(g,arma)
 if tex==null:return
 var tam=tex.get_size();tam*=minf(r.size.x/tam.x,r.size.y/tam.y)
 imagen(tex,Rect2(r.get_center()-tam*.5,tam))
func altura(w:float,h:float)->float:
 return clampf(minf(w,h)*.148,64.,102.)
func nombre_arma(g)->String:
 if g.conduciendo():return g.sim.arcade.carreta.TIPOS[g.sim.arcade.carreta.tipo][0]
 return "LANZALLAMAS" if g.weapon.get("arcade_llamas",0.)>0. else Arms.ARCADE_NAMES[g.gun]
func ammo_text(g)->String:
 if g.conduciendo():return "∞"
 var p=g.weapon
 if p.get("arcade_llamas",0.)>0.:return "%d s"%ceili(p.arcade_llamas)
 if not Arms.firearm(g.gun):return "∞"
 if g.gun==Arms.SIDEARM:return "%d / ∞"%Arms.loaded(p)
 if g.gun==Arms.SHOTGUN:return "%d / %d"%[p.tube,maxi(0,p.ammo-p.tube)]
 if g.gun==Arms.RIFLE:return "%d / %d"%[p.rifle,p.reserve]
 return "%d / %d"%[Arms.loaded(p),p.arcade_reserva[g.gun]]
# Medallón, cifra y barra en una línea. El medallón ya dice qué es cada una.
func estado(g,r:Rect2,hp:bool):
 # Conduciendo, tu blindaje es la carreta.
 var carreta:bool=not hp and g.conduciendo()
 var v:int=g.hp if hp else (ceili(g.sim.arcade.carreta.vida/g.sim.arcade.carreta.VIDA*100.) if carreta else g.armour)
 var col=SANGRE if hp else (ALMA_FRIA if carreta else ORO)
 panel(g,r)
 var d=hueco(r);var lado=minf(d.size.y+2.,34.)
 imagen(CORAZON if hp else ESCUDO,Rect2(d.position.x+1.,d.get_center().y-lado*.5,lado,lado))
 var f=clampi(int(d.size.y*1.02),15,30);var x=d.position.x+lado+5.;var cifra=f*1.62
 rotulo(g,str(v),Rect2(x,d.position.y,cifra,d.size.y),f,col)
 x+=cifra+5.
 var alto=clampf(d.size.y*.40,6.,12.)
 medidor(g,x,d.get_center().y-alto*.5,d.end.x-x-4.,alto,float(v)/100.,col)
func celda_municion(g,r:Rect2):
 panel(g,r)
 var d=hueco(r)
 rotulo(g,"MUNICIÓN",Rect2(d.position,Vector2(d.size.x,d.size.y*.34)),clampi(int(d.size.y*.30),11,14),TENUE)
 rotulo(g,ammo_text(g),Rect2(d.position+Vector2(0.,d.size.y*.34),d.size*Vector2(1.,.66)),clampi(int(d.size.y*.66),18,32),ORO)
func celda_arma(g,r:Rect2):
 panel(g,r)
 var d=hueco(r);var parte=d.size.x*.44
 icono_en(g,g.gun,Rect2(d.position+Vector2(2.,d.size.y*.10),Vector2(parte-4.,d.size.y*.80)))
 rotulo(g,nombre_arma(g),Rect2(d.position+Vector2(parte+2.,0.),Vector2(d.size.x-parte-4.,d.size.y)),clampi(int(d.size.y*.40),13,20),ALMA)
# Varias cifras en un mismo marco, separadas por un filo de bronce.
func tira(g,r:Rect2,partes:Array,f:int):
 panel(g,r)
 var d=hueco(r);var total=0.
 for p in partes:total+=p[1]
 var x=d.position.x
 for i in partes.size():
  var ancho=d.size.x*float(partes[i][1])/total
  rotulo(g,partes[i][0],Rect2(x+4.,d.position.y,ancho-8.,d.size.y),f,partes[i][2])
  x+=ancho
  if i<partes.size()-1:linea(Vector2(x,d.position.y+4.),Vector2(x,d.end.y-4.),Color("#8c6844aa"))
func superior(g,d,w:float,h:float,mostrar_fps:bool)->float:
 var alto=clampf(h*.066,34.,46.)
 var t=int(g.sim.timer);var f=clampi(int(alto*.46),14,21)
 var derecha=[["%d BAJAS"%g.killed,1.3,ALMA],["%02d:%02d"%[t/60,t%60],1.,ALMA]]
 if mostrar_fps:derecha.append(["%d FPS"%Engine.get_frames_per_second(),.9,TENUE])
 tira(g,Rect2(8.,5.,w*.31-8.,alto),[["%d CR"%d.zonas.creditos,1.,ALMA],[miles(d.puntuacion)+" PTS",1.6,ALMA],["×%d"%d.combo,.75,ORO if d.combo>1 else TENUE]],f)
 tira(g,Rect2(w*.69,5.,w*.31-8.,alto),derecha,f)
 var centro=Rect2(w*.325,5.,w*.35,alto)
 panel(g,centro)
 var c=hueco(centro);var skull=alto*1.02;var lado=(c.size.x-skull)*.5
 rotulo(g,"OLEADA %d%s"%[d.ronda," ∞" if d.victoria else " / %d"%d.total_olas()],Rect2(c.position,Vector2(lado,c.size.y)),f,SANGRE)
 rotulo(g,"%d RESTAN"%d.restantes(g.sim),Rect2(c.end.x-lado,c.position.y,lado,c.size.y),f,ORO)
 var ancho=skull*CALAVERA.get_width()/CALAVERA.get_height()
 imagen(CALAVERA,Rect2(centro.get_center()-Vector2(ancho,skull)*.5,Vector2(ancho,skull)))
 return alto+5.
# Nombre y vida del jefe. Devuelve dónde acaba, para apilar lo siguiente.
# Con pareja, cada uno tiene su media barra.
func jefe(g,boss,cx:float,y:float,ancho:float)->float:
 var otro=g.sim.arcade.leyendas.pareja_viva(boss) if boss.has("ley") else null
 var r=Rect2(cx-ancho*.5,y,ancho,44.)
 panel(g,r)
 var d=hueco(r).grow_individual(-6.,0.,-6.,0.)
 var fila=Rect2(d.position,Vector2(d.size.x,d.size.y*.62))
 var aturdido=boss.get("jefe_stun",0.)>0.
 var remate:float=boss.jefe_stun if aturdido and boss.get("jefe_fase",0)==3 else 0.
 if otro!=null and otro.get("jefe_stun",0.)>0. and otro.get("jefe_fase",0)==3:remate=maxf(remate,otro.jefe_stun)
 var cifra=Rect2(fila.end.x-96.,fila.position.y,96.,fila.size.y)
 if otro!=null:
  var mitad:float=(d.size.x-8.)*.5
  for i in 2:
   var e=boss if i==0 else otro;var x:float=d.position.x+(mitad+8.)*i
   rotulo(g,e.jefe_nombre,Rect2(x,fila.position.y,mitad,fila.size.y),14,ORO if e.get("jefe_stun",0.)>0. else ALMA,-1)
   medidor(g,x,d.end.y-8.,mitad,6.,float(e.life)/float(e.jefe_vida),SANGRE)
  y=r.end.y
  if remate>0.:titulo(g,"ACÉRCATE Y EJECUTA · %d s"%ceili(remate),cx,y+20.,ancho*1.2,18,ORO);y+=24.
  return y
 rotulo(g,boss.jefe_nombre,Rect2(fila.position,Vector2(fila.size.x-100.,fila.size.y)),17,ALMA,-1)
 rotulo(g,"ATURDIDO" if aturdido else "%d / %d"%[maxi(0,ceili(boss.life)),boss.jefe_vida],cifra,15,ORO if aturdido else TENUE,1)
 medidor(g,d.position.x,d.end.y-8.,d.size.x,6.,float(boss.life)/float(boss.jefe_vida),SANGRE)
 y=r.end.y
 if remate>0.:
  titulo(g,"ACÉRCATE Y EJECUTA · %d s"%ceili(remate),cx,y+20.,ancho*1.2,18,ORO);y+=24.
 return y
func dibujar(g,_d,w:float,h:float,_y:float):
 # Dos islas en las esquinas. Ninguna franja cruza la zona central del arma.
 var a=altura(w,h);var ancho=minf(w*.33,340.);var y=h-a-8.
 var x=8.+a*.90;var alto=(a-4.)*.5
 estado(g,Rect2(x,y,ancho-a*.90,alto),true)
 estado(g,Rect2(x,y+alto+4.,ancho-a*.90,alto),false)
 retrato(g,Rect2(8.,y,a,a))
 var arma_w=minf(w*.28,290.);var r=Rect2(w-arma_w-8.,y,arma_w,a)
 panel(g,r)
 var d=hueco(r);var parte=d.size.x*.46;var pie=d.size.y*.27
 icono_en(g,g.gun,Rect2(d.position+Vector2(4.,2.),Vector2(parte-8.,d.size.y-pie-4.)))
 # Los petardos que llevas, uno a uno: se cuentan sin leer.
 var quedan:int=g.weapon.get("arcade_granadas",0);var lado=minf(pie*1.05,(parte-6.)/5.)
 for i in 5:imagen(iconos[PETARDO],Rect2(d.position.x+(parte-lado*5.)*.5+i*lado+lado*.10,d.end.y-lado*1.02,lado*.80,lado),Color.WHITE if i<quedan else Color(.20,.17,.15,.75))
 linea(Vector2(d.position.x+parte,d.position.y+5.),Vector2(d.position.x+parte,d.end.y-5.),Color("#8c6844aa"))
 var der=Rect2(d.position.x+parte+6.,d.position.y,d.size.x-parte-8.,d.size.y)
 rotulo(g,nombre_arma(g),Rect2(der.position,Vector2(der.size.x,der.size.y*.36)),clampi(int(a*.21),14,21),ALMA)
 rotulo(g,ammo_text(g),Rect2(der.position+Vector2(0.,der.size.y*.36),der.size*Vector2(1.,.62)),clampi(int(a*.44),26,46),ORO)

extends RefCounted
const Idioma=preload("res://noche/idioma/idioma.gd")
# Taberna y resumen de mejoras. Sólo dibujo: qué hay y dónde lo decide menu_principal.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Hud=preload("res://noche/arcade/hud_metal.gd")

# Parte un texto en líneas que quepan sin encoger la letra.
static func lineas(decor,s:String,ancho:float,f:int)->Array:
 s=Idioma.t(s).replace(" %","\u00a0%");var filas=[];var actual=""
 for palabra in s.split(" "):
  var prueba=palabra if actual.is_empty() else actual+" "+palabra
  if not actual.is_empty() and decor.font.get_string_size(prueba,HORIZONTAL_ALIGNMENT_LEFT,-1,f).x>ancho:filas.append(actual.replace("\u00a0"," "));actual=palabra
  else:actual=prueba
 if not actual.is_empty():filas.append(actual.replace("\u00a0"," "))
 return filas
static func icono(decor,celda:int,r:Rect2,col:=Color.WHITE):
 var tex=Arte.icono(celda)
 if tex:decor.imagen(tex,r,col)
# Con muchos niveles se juntan: al lado va el precio.
static func separa(total:int)->float:return 15. if total<6 else 9.5
# Un rombo por nivel: lleno si ya lo tienes.
static func niveles(decor,x:float,y:float,tiene:int,total:int,nuevo:=-1):
 if total<2 and nuevo<0:return
 var paso:=separa(total);var gordo:=5.5 if total<6 else 4.5
 for i in total:
  var at=Vector2(x+(float(i)-float(total-1)*.5)*paso,y)
  decor.rombo(at,gordo,Hud.BRONCE)
  decor.rombo(at,gordo-2.,Hud.SANGRE if i==nuevo else (Hud.ORO if i<tiene else Hud.NOCHE))

static func taberna(hud,g,w:float,h:float):
 var m=g.menu_arcade;var decor=hud.decor;var t=g.taberna
 var filas=m.opciones(g);var vertical=h>w
 decor.texto_fino(g,"LA TABERNA",w*.5,h*(.062 if vertical else .083),w*.9,clampi(int(minf(w,h)*.066),26,38),Hud.ORO)
 decor.texto_fino(g,"%s CR"%Hud.miles(t.cr),w*.5,h*(.095 if vertical else .135),w*.9,20,Hud.ALMA)
 for i in filas.size():
  var fila=filas[i];var r:Rect2=m.rectangulo(g,i);var marcada=i==m.seleccionado
  if fila.id!="articulo":
   hud.boton(g,r,fila.txt,Hud.ALMA if fila.get("activo",true) else Hud.APAGADO,marcada and fila.get("activo",true),17);continue
  var a:Dictionary=t.ARTICULOS[i];var lleno:bool=t.completo(a.id);var llega:bool=t.cr>=t.precio(a.id)
  decor.panel(g,r,marcada)
  var d:Rect2=decor.hueco(r).grow(-1.);var lado=minf(d.size.y,d.size.x*.28)
  icono(decor,a.icono,Rect2(d.position+Vector2(1.,(d.size.y-lado)*.5),Vector2.ONE*lado),Color.WHITE if lleno or llega else Color(.62,.58,.56))
  var tx=d.position.x+lado+6.;var tw=d.end.x-tx-2.;var fila_alto=d.size.y*.5
  decor.rotulo(g,a.nombre,Rect2(tx,d.position.y,tw,fila_alto),clampi(int(fila_alto*.74),12,17),Hud.ORO if marcada else Hud.ALMA,-1)
  var ancho=float(a.precios.size())*separa(a.precios.size())
  niveles(decor,tx+ancho*.5+2.,d.position.y+fila_alto*1.5,t.nivel(a.id),a.precios.size(),t.nivel(a.id) if a.precios.size()<2 and lleno else -1)
  decor.rotulo(g,"COMPLETO" if lleno else Hud.miles(t.precio(a.id)),Rect2(tx+ancho+4.,d.position.y+fila_alto,tw-ancho-4.,fila_alto),clampi(int(fila_alto*.72),12,17),Hud.TENUE if lleno else (Hud.ORO if llega else Hud.APAGADO),1)
 var pie=""
 var i:int=m.seleccionado
 if not m.aviso.is_empty():pie=m.aviso
 elif i<t.ARTICULOS.size():
  pie=t.texto(t.ARTICULOS[i].id)
  if t.completo(t.ARTICULOS[i].id):pie+=" · completo"
  elif t.cr<t.precio(t.ARTICULOS[i].id):pie+=" · te faltan "+Hud.miles(t.precio(t.ARTICULOS[i].id)-t.cr)
  else:pie+=" · pulsa otra vez para comprar"
 elif filas[i].id=="devolver":pie="Recuperas todo lo gastado y eliges de nuevo"
 var y0:float=m.rectangulo(g,t.ARTICULOS.size()).position.y
 var cuerpo=17;var partes=lineas(decor,pie,w*.92,cuerpo)
 for j in partes.size():decor.texto_fino(g,partes[j],w*.5,y0-12.-(partes.size()-1-j)*19.,w*.94,cuerpo,Hud.ORO)

# Barra de nivel bajo el marcador. Devuelve dónde sigue lo demás.
static func nivel(hud,g,w:float,y:float)->float:
 var b=g.sim.arcade.bendiciones;var ancho=w*(.62 if w<g.hud.size.y else .35);var x=w*.5-ancho*.5
 hud.decor.rotulo(g,"NIVEL %d"%b.nivel_jugador,Rect2(x,y+1.,74.,16.),14,Hud.ORO,-1)
 g.bar(x+76.,y+6.,ancho-76.,7.,Hud.NOCHE)
 g.bar(x+77.,y+7.,(ancho-78.)*b.progreso(),5.,Hud.SANGRE if b.oferta.is_empty() else Hud.ORO)
 return y+16.

# Lo que llevas, en la pausa: los huecos de arma, los de apoyo y el pacto. Las dos mitades de una
# evolución ya no ocupan sitio.
static func resumen(hud,g,w:float,y:float):
 var b=g.sim.arcade.bendiciones
 if not b.activa:return
 var ids:Array=[]
 for que in ["arma","apoyo","pacto"]:
  var hay:Array=b.puestas(que);ids.append_array(hay)
  if que!="pacto":
   for i in b.huecos(que)-hay.size():ids.append("")
 var lado=minf(38. if w<g.hud.size.y else 33.,(w*(.9 if w<g.hud.size.y else .72))/ids.size());var x=w*.5-lado*ids.size()*.5
 for i in ids.size():
  var r=Rect2(x+i*lado,y,lado-2.,lado-2.)
  if ids[i].is_empty():
   hud.decor.mancha(r.grow(-3.),Color(Hud.BRONCE,.35));hud.decor.mancha(r.grow(-4.5),Color(Hud.NOCHE,.9));continue
  var c:Dictionary=b.carta(ids[i])
  icono(hud.decor,c.icono,r)
  if c.texto.size()>1:hud.decor.rotulo(g,str(b.nivel(ids[i])),Rect2(x+i*lado+lado*.5,y+lado*.55,lado*.5,lado*.45),14,Hud.ORO)

extends RefCounted
# Elegir mejora: la partida se para y no hay reloj. Se leen las cartas con calma,
# se coge una y se sigue. Lo que se ofrece es siempre la mano pendiente
# (bendiciones.oferta): ni la pausa ni un guardado la pierden.
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Hud=preload("res://noche/arcade/hud_metal.gd")
const Roge=preload("res://noche/arcade/pantallas_roge.gd")
const ESPERA=.9 # se ve caer al jefe antes de abrir
const GUARDA=.5 # el dedo que venía disparando no elige sin querer
const COLORES={"arma":Color("#ffb03a"),"evolucion":Color("#8fe3ff"),"pacto":Color("#ff5a48"),"bendicion":Color("#fff0c8")}
const CLASES={"arma":"ARMA","evolucion":"EVOLUCIÓN","pacto":"PACTO","bendicion":"APOYO"}
var espera:=0.
var abierta:=0 # milisegundos en que salió esta mano
var tanda:=1
var tandas:=1
func limpiar():espera=0.;tanda=1;tandas=1
static func clase(b,id:String)->String:
 var c:Dictionary=b.carta(id)
 for k in ["evolucion","pacto","arma"]:
  if c.get(k,false):return k
 return "bendicion"
# Sólo con la escena quieta: ni a mitad de una cinemática ni volando.
func actualizar(sim,d,p,b,dt:float):
 if b.oferta.is_empty() or sim.visita_iglesia or p.hp<=0 or d.toma() or p.get("impulso_aire",false) or float(p.get("arcade_remate_fx",0.))>0.:espera=0.;return
 espera+=dt
func lista(b)->bool:return espera>=ESPERA and not b.oferta.is_empty()
func abrir(b,siguiente:=false):
 abierta=Time.get_ticks_msec()
 if siguiente:tanda+=1
 else:tanda=1;tandas=1+b.extra
func segundos()->float:return (Time.get_ticks_msec()-abierta)*.001
func armada()->bool:return segundos()>=GUARDA

func opciones(d)->Array:
 var b=d.bendiciones;var filas=b.oferta.map(func(id):return {"id":"mejora","txt":b.nombre(id)})
 var cuesta:int=b.precio_otras()
 filas.append({"id":"otras","txt":"EL AVARO NO CAMBIA" if b.nivel("avaro")>0 else "CAMBIAR TODAS · "+("GRATIS" if cuesta==0 else Hud.miles(cuesta)+" CR"),"activo":d.zonas.creditos>=cuesta and b.nivel("avaro")<1})
 return filas
# Apaisado, cartas en pie una al lado de otra; en vertical, apiladas y tumbadas.
static func rectangulo(w:float,h:float,i:int,n:int)->Rect2:
 if i>=n:
  var ancho=minf(w*.8,360.)
  return Rect2((w-ancho)*.5,h*(.915 if h>w else .875),ancho,clampf(h*.075,38.,52.))
 if h>w:
  var alto=minf((h*.755)/n-9.,210.);return Rect2(w*.03,h*.135+i*(alto+9.),w*.94,alto)
 var ancho=minf((w*.95-11.*(n-1))/n,330.);var x=(w-ancho*n-11.*(n-1))*.5
 return Rect2(x+i*(ancho+11.),h*.185,ancho,h*.665)

func dibujar(hud,g,w:float,h:float):
 var d=g.sim.arcade;var b=d.bendiciones;var m=g.menu_arcade;var decor=hud.decor;var vertical=h>w
 var n:int=b.oferta.size();var pasa:=segundos()
 hud.fondo(g,w,h,Color("#080605d2"))
 decor.texto_fino(g,"ELIGE TU MEJORA",w*.5,h*(.062 if vertical else .088),w*.9,clampi(int(minf(w,h)*.072),28,44),Hud.ORO)
 var nota="Arma %d de %d · Apoyo %d de %d · la partida espera"%[b.puestas("arma").size(),b.huecos("arma"),b.puestas("apoyo").size(),b.huecos("apoyo")]
 if g.net:nota="La primera que elija cualquiera vale para todos"
 elif tandas>1:nota="Mejora %d de %d · la partida espera"%[tanda,tandas]
 elif b.empuje>0:nota="Subiste de nivel: vale por %d"%(1+b.empuje)
 decor.texto_fino(g,nota,w*.5,h*(.098 if vertical else .143),w*.92,18,Hud.ALMA)
 for i in n:
  # Entran escalonadas y enseguida se quedan quietas para leer.
  var k:=clampf((pasa-i*.07)/.22,0.,1.);k=1.-pow(1.-k,3.)
  if k<=0.:continue
  var r:=rectangulo(w,h,i,n);r.position.y+=(1.-k)*h*.10
  carta(g,decor,b,b.oferta[i],r,i==m.seleccionado,vertical)
 var filas=opciones(d);var ultima:Dictionary=filas[n]
 hud.boton(g,rectangulo(w,h,n,n),ultima.txt,Hud.ALMA if ultima.activo else Hud.APAGADO,m.seleccionado==n and ultima.activo,17)
 if not m.aviso.is_empty():decor.texto_fino(g,m.aviso,w*.5,h*(.905 if vertical else .868),w*.9,16,Hud.SANGRE)
 var pie="Toca la que quieras" if g.touch else ("Cruceta y A para elegir · o tócala" if g.perfil_deck else "Izquierda / derecha · A para elegir" if g.arcade_ultimo_mando else "Clic, flechas e Intro o teclas 1 a %d"%n)
 if not vertical:decor.texto_fino(g,pie,w*.5,h*.982,w*.94,15,Hud.TENUE)

func carta(g,decor,b,id:String,r:Rect2,marcada:bool,vertical:bool):
 var c:Dictionary=b.carta(id);var tipo:=clase(b,id);var col:Color=COLORES[tipo]
 if marcada:decor.mancha(r.grow(3.),Color(col,.55))
 decor.mancha(r.grow(-3.),Color("#14100df5"));decor.panel(g,r,marcada)
 var q:Rect2=decor.hueco(r).grow(-4.);var tiene:int=b.nivel(id);var total:int=c.texto.size();var sube:int=b.saltos(id)
 var etiqueta:String=CLASES[tipo] if tiene<1 else "NIVEL %d → %d"%[tiene,tiene+sube]
 if tiene<1 and sube>1:etiqueta+=" · NIVEL %d"%sube
 if c.has("familia") and c.familia!="comodin":etiqueta=b.FAMILIAS[c.familia].nombre+" · "+etiqueta
 var nombre:String=c.nombre;var pista:String=b.pista(id)
 if pista.is_empty():pista=b.aviso_familia(id)
 if c.has("receta"):pista=b.carta(c.receta[0]).nombre+" + "+b.carta(c.receta[1]).nombre
 if vertical:
  var lado:=minf(q.size.y*.80,q.size.x*.24);var tx:=q.position.x+lado+12.;var tw:=q.end.x-tx-2.
  Roge.icono(decor,c.icono,Rect2(q.position+Vector2(4.,(q.size.y-lado)*.5-6.),Vector2.ONE*lado))
  if total>1:marcas(decor,q.position.x+4.+lado*.5,q.end.y-7.,tiene,sube,total)
  var cuerpo:=clampi(int(q.size.y*.145),15,22);var y:=q.position.y+cuerpo*.9
  decor.renglon(etiqueta,tx,y,14,Color(col,.85));y+=cuerpo*1.25
  for l in Roge.lineas(decor,nombre,tw,cuerpo+4):decor.renglon(l,tx,y,cuerpo+4,col);y+=(cuerpo+4)*1.05
  y+=3.
  for l in Roge.lineas(decor,b.texto(id),tw,cuerpo+1):decor.renglon(l,tx,y,cuerpo+1,Hud.ALMA);y+=(cuerpo+1)*1.12
  if tiene>0 and y<q.end.y-14.:
   for l in Roge.lineas(decor,"Ahora: "+String(c.texto[tiene-1]),tw,maxi(14,cuerpo-3)):
    if y<q.end.y-2.:decor.renglon(l,tx,y,maxi(14,cuerpo-3),Hud.TENUE);y+=maxi(14,cuerpo-3)*1.12
  if not pista.is_empty() and y<q.end.y+4.:
   for l in Roge.lineas(decor,pista,tw,14):decor.renglon(l,tx,y+2.,14,Hud.ORO);y+=15.
  return
 var cx:=q.get_center().x;var f:=clampi(int(q.size.y*.064),16,26)
 decor.texto_fino(g,etiqueta,cx,q.position.y+f*.95,q.size.x,maxi(14,f-5),Color(col,.85))
 var lado:=minf(q.size.x*.60,q.size.y*.35);var y:=q.position.y+f*1.35
 Roge.icono(decor,c.icono,Rect2(cx-lado*.5,y,lado,lado));y+=lado+f*.55
 if total>1:marcas(decor,cx,y,tiene,sube,total)
 y+=f*1.45
 for l in Roge.lineas(decor,nombre,q.size.x-6.,f+2):decor.texto_fino(g,l,cx,y,q.size.x-2.,f+2,col);y+=(f+2)*1.06
 y+=f*.25
 for l in Roge.lineas(decor,b.texto(id),q.size.x-10.,f):decor.texto_fino(g,l,cx,y,q.size.x-6.,f,Hud.ALMA);y+=f*1.12
 var ahora:="" if tiene<1 else "Ahora: "+String(c.texto[tiene-1])
 var tope:=q.end.y-(float(f)*1.6 if not pista.is_empty() else 4.)
 for l in (Roge.lineas(decor,ahora,q.size.x-10.,maxi(14,f-4)) if tiene>0 else []):
  if y+f*.25>tope:break
  decor.texto_fino(g,l,cx,y+f*.25,q.size.x-6.,maxi(14,f-4),Hud.TENUE);y+=maxi(14,f-4)*1.1
 if not pista.is_empty():
  var filas=Roge.lineas(decor,pista,q.size.x-8.,maxi(14,f-4))
  for j in filas.size():decor.texto_fino(g,filas[j],cx,maxf(y+f*.3,q.end.y-(filas.size()-1)*f*.95-6.)+j*f*.95,q.size.x-6.,maxi(14,f-4),Hud.ORO)
# Lo que llevas en oro y lo que ganas en rojo.
static func marcas(decor,x:float,y:float,tiene:int,sube:int,total:int):
 for i in total:
  var at=Vector2(x+(float(i)-float(total-1)*.5)*17.,y)
  decor.rombo(at,6.5,Hud.BRONCE)
  decor.rombo(at,4.5,Hud.ORO if i<tiene else (Hud.SANGRE if i<tiene+sube else Hud.NOCHE))

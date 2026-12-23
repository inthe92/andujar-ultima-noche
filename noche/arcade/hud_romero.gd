extends RefCounted
# Interfaz original inspirada en la referencia del usuario: hierro, madera,
# latón y un retrato central. La imagen se usa sólo como región del retrato.
const Arms=preload("res://noche/armas.gd")
const ORO=Color("#e4c487")
const LATON=Color("#947142")
const VIVO=Color("#ffdd90")
const HIERRO=Color("#444046")
const SOMBRA=Color("#201b16")
const MADERA=Color("#3a3926")
const ROJO=Color("#f05239")
const VERDE=Color("#84c46d")
var retrato:Texture2D
func _init():
 if ResourceLoader.exists("res://noche/arcade/referencia_hud.jpg"):
  retrato=load("res://noche/arcade/referencia_hud.jpg")
func altura(w:float,h:float)->float:
 return clampf(h*.20,94.,168.) if w>=h else 92.
func remache(g,x:float,y:float,r:float):
 g.hud.draw_circle(Vector2(x,y),r+1.,SOMBRA)
 g.hud.draw_circle(Vector2(x,y),r,LATON)
 g.hud.draw_circle(Vector2(x-r*.25,y-r*.25),r*.42,ORO)
func marco(g,x:float,y:float,w:float,h:float):
 g.bar(x,y,w,h,SOMBRA)
 g.bar(x+2.,y+2.,w-4.,h-4.,HIERRO)
 g.bar(x+5.,y+5.,w-10.,h-10.,LATON)
 g.bar(x+7.,y+7.,w-14.,h-14.,MADERA)
 if retrato and w>40.:
  g.hud.draw_texture_rect_region(retrato,Rect2(x+7.,y+7.,w-14.,h-14.),Rect2(1411,1047,36,47),Color(.82,.83,.80))
 # Vetado discreto y remaches; todo son primitivas 2D económicas.
 for i in 5:
  var y_=y+10.+(h-20.)*(i+.5)/5.
  g.hud.draw_line(Vector2(x+9.,y_),Vector2(x+w-9.,y_+sin(i*1.9)*1.5),Color("#353423"),1.)
 for at in [Vector2(x+5,y+5),Vector2(x+w-5,y+5),Vector2(x+5,y+h-5),Vector2(x+w-5,y+h-5)]:
  remache(g,at.x,at.y,2.)
func placa(g,x:float,y:float,w:float,s:String,font:int):
 var t=minf(w-18.,maxf(54.,float(s.length())*font*.59+18.))
 var left=x+(w-t)*.5
 var pol=PackedVector2Array([Vector2(left+5,y-3),Vector2(left+t-5,y-3),Vector2(left+t+2,y+5),Vector2(left+t-5,y+17),Vector2(left+5,y+17),Vector2(left-2,y+5)])
 g.hud.draw_colored_polygon(pol,SOMBRA)
 var inner=PackedVector2Array([Vector2(left+6,y-1),Vector2(left+t-6,y-1),Vector2(left+t-1,y+5),Vector2(left+t-6,y+15),Vector2(left+6,y+15),Vector2(left+1,y+5)])
 g.hud.draw_colored_polygon(inner,LATON)
 g.hud.draw_line(Vector2(left+7,y),Vector2(left+t-7,y),ORO,1.)
 g.txt(s,x+w*.5,y+12.,font,Color("#fff2da"))
func medidor(g,x:float,y:float,w:float,h:float,f:float,col:Color):
 g.bar(x-2,y-2,w+4,h+4,SOMBRA)
 g.bar(x-1,y-1,w+2,h+2,LATON)
 g.bar(x,y,w,h,Color("#252218"))
 g.bar(x,y,w*clampf(f,0.,1.),h,col)
 g.bar(x,y,w*clampf(f,0.,1.),2.,col.lightened(.25))
func dibujar(g,d,w:float,h:float,y:float):
 var alto=h-y
 var p=g.weapon
 var f=clampi(int(w/100.),9,14)
 var grande=clampi(int(alto*.33),22,46)
 var limites=[0.,.20,.435,.565,.79,.90,1.]
 # Portrait centred, ammunition and health at the left, weapons and armour right.
 g.bar(0,y-3,w,alto+3,SOMBRA)
 g.bar(0,y-2,w,4.,LATON)
 for i in 6:
  var x=w*limites[i]
  var ancho=w*(limites[i+1]-limites[i])
  marco(g,x,y,ancho,alto)
 var x=w*.10
 placa(g,0,y+11,w*.20,"MUNICIÓN",f)
 var actual="∞";var reserva="CUERPO A CUERPO"
 match g.gun:
  Arms.SIDEARM:actual=str(p.mag);reserva="RESERVA ∞"
  Arms.SHOTGUN:actual=str(p.tube);reserva="%d EN RESERVA"%maxi(0,p.ammo-p.tube)
  Arms.RIFLE:actual=str(p.rifle);reserva="%d EN RESERVA"%p.reserve
  _:
   if g.gun>=Arms.COUNT:actual=str(Arms.loaded(p));reserva="%d EN RESERVA"%p.arcade_reserva[g.gun]
 if w>=h:
  g.txt(actual,x,y+alto*.60,grande,ROJO if actual=="0" else VIVO)
  g.txt(reserva,x,y+alto*.79,clampi(int(w/95.),9,14),ORO)
  g.txt(Arms.ARCADE_NAMES[g.gun],x,y+alto*.91,clampi(int(w/110.),9,13),ORO)
 else:
  g.txt(actual,x,y+alto*.62,23,VIVO)
  g.txt(reserva,x,y+alto*.84,8,ORO)
 placa(g,w*.20,y+11,w*.235,"SALUD",f)
 g.txt("%d%%"%g.hp,w*.3175,y+alto*.61,grande,ROJO if g.hp<30 else VIVO)
 medidor(g,w*.225,y+alto*.75,w*.185,7.,float(g.hp)/100.,VERDE if g.hp>=30 else ROJO)
 # Retrato del romero, marco arqueado original de la referencia.
 if retrato:
  # Contorno calcado de la moldura en el atlas original (píxeles). El
  # cielo/camino de la referencia no debe aparecer sobre el HUD.
  var silueta=[
   Vector2(898,865),Vector2(951,865),Vector2(960,858),Vector2(971,852),
   Vector2(982,847),Vector2(991,844),Vector2(1000,842),Vector2(1000,837),
   Vector2(1002,835),Vector2(1045,835),Vector2(1047,837),Vector2(1047,842),
   Vector2(1057,845),Vector2(1068,849),Vector2(1079,855),Vector2(1096,865),
   Vector2(1150,865),Vector2(1150,1152),Vector2(898,1152)]
  var escala=minf((w*.13-8.)/252.,alto/287.)
  var origen=Vector2(w*.5-252.*escala*.5,h-320.*escala)
  var vertices=PackedVector2Array()
  var uv=PackedVector2Array()
  for pt in silueta:
   vertices.append(origen+(pt-Vector2(898,832))*escala)
   uv.append(pt/retrato.get_size())
  var tint=Color(1.,.79,.79) if g.hp<30 else Color.WHITE
  g.hud.draw_polygon(vertices,PackedColorArray([tint]),uv,retrato)
 else:
  g.txt("ROMERO",w*.5,y+alto*.6,clampi(int(w/65.),12,20),ORO)
 placa(g,w*.565,y+11,w*.225,"ARMAS",f)
 var gw=(w*.225-16.)/5.
 var gh=(alto-38.)/2.
 for i in Arms.ARCADE_COUNT:
  var gx=w*.565+8.+(i%5)*gw
  var gy=y+31.+floori(float(i)/5.)*gh
  var propio=bool(p.owned&(1<<i))
  var sel=g.gun==i
  g.bar(gx+1,gy+1,gw-2,gh-2,LATON if propio else Color("#514b3d"))
  g.bar(gx+3,gy+3,gw-6,gh-6,Color("#725936") if sel else SOMBRA)
  var clave="0" if i==9 else str(i+1)
  var tex:Texture2D=g.vista_brutal.icono(i) if g.vista_brutal else null
  if tex and w>=h:
   var tam=tex.get_size()
   var escala=minf((gw-9.)/tam.x,(gh-12.)/tam.y)
   var dibujo=tam*escala
   g.hud.draw_texture_rect(tex,Rect2(Vector2(gx+(gw-dibujo.x)*.5,gy+gh-dibujo.y-3.),dibujo),false,Color.WHITE if propio else Color(.45,.44,.41,.42))
   g.txt(clave,gx+9.,gy+12.,clampi(int(gw*.27),9,15),VIVO if propio else Color("#777364"))
  else:g.txt(clave,gx+gw*.5,gy+gh*.72,clampi(int(gw*.4),10,20),VIVO if propio else Color("#777364"))
 placa(g,w*.79,y+11,w*.11,"BLINDAJE",clampi(f-1,8,12))
 g.txt("%d%%"%g.armour,w*.845,y+alto*.61,clampi(grande-9,15,36),ORO)
 medidor(g,w*.807,y+alto*.75,w*.076,7.,float(g.armour)/100.,Color("#93b4bb"))
 placa(g,w*.90,y+11,w*.10,"BAJAS",f)
 g.txt(str(g.killed),w*.95,y+alto*.61,clampi(grande-2,18,38),VIVO)
 g.txt("×%d"%d.combo,w*.95,y+alto*.83,clampi(f+2,10,16),ROJO if d.combo>1 else ORO)

# Una sola franja de información, con los mismos paneles que el HUD inferior.
# Las cinco secciones se ajustan al ancho de pantalla sin invadir el visor.
func superior(g,d,w:float,h:float,mostrar_fps:bool,siguiente:String)->float:
 var alto=clampf(h*.074,53.,66.) if w>=h else 62.
 var limites=[0.,.16,.43,.63,.82,1.]
 var f=clampi(int(w/114.),8,12)
 var grande=clampi(int(w/64.),13,22)
 var xs=PackedFloat32Array()
 var r=d.resaca
 for i in 5:
  var left=w*limites[i]
  var ancho=w*(limites[i+1]-limites[i])
  xs.append(left+ancho*.5)
  marco(g,left,0.,ancho,alto)
  g.txt(["CRÉDITOS","EXPERIENCIA","OLEADA","PUNTUACIÓN","TIEMPO"][i],left+ancho*.5,alto*.25,f,ORO)
 g.txt("%d CR"%d.zonas.creditos,xs[0],alto*.60,grande,VIVO)
 if d.caos_tiempo>0.:
  g.txt("CAOS ×2",xs[0],alto*.82,f,ROJO)
  medidor(g,w*.032,alto*.87,w*.096,3.,d.caos_tiempo/8.,ROJO)
 else:g.txt("ZONA %d/5"%[d.zonas.zona+1],xs[0],alto*.84,f,ORO)
 var xp_w=w*.27-31.
 g.txt("NV %d  ·  %d/%d XP"%[r.nivel,r.xp,r.coste()],xs[1],alto*.52,clampi(grande-7,10,16),VIVO)
 medidor(g,xs[1]-xp_w*.5,alto*.61,xp_w,4.,float(r.xp)/r.coste(),Color("#6ed0be"))
 g.txt("SIGUIENTE: "+siguiente,xs[1],alto*.88,clampi(int(w/120.),8,11),ORO)
 g.txt("%02d / INFINITO"%d.ronda if d.victoria else "%02d / %02d"%[d.ronda,d.FINAL_OLA],xs[2],alto*.60,grande,VIVO)
 g.txt("RESTAN %d"%d.restantes(g.sim),xs[2],alto*.84,f,ORO)
 g.txt("%07d"%d.puntuacion,xs[3],alto*.60,grande,VIVO)
 if d.combo>1 and d.combo_tiempo>0.:
  g.txt("RACHA ×%d"%d.combo,xs[3],alto*.82,f,ROJO)
  medidor(g,w*.65,alto*.87,w*.15,3.,d.combo_tiempo/3.7,ROJO)
 else:g.txt("PUNTOS",xs[3],alto*.84,f,ORO)
 var segundos=int(g.sim.timer)
 g.txt("%02d:%02d"%[segundos/60,segundos%60],xs[4],alto*.60,grande,VIVO)
 if mostrar_fps:
  var fps=Engine.get_frames_per_second()
  g.txt("%d FPS"%fps,xs[4],alto*.84,f,VERDE if fps>=120 else ORO)
 var activos=[]
 for i in range(3,8):
  if r.rangos[i]>0:activos.append(i)
 if not activos.is_empty():
  var extra=20.
  marco(g,0.,alto,w,extra)
  var ancho=w/float(activos.size())
  for j in activos.size():
   var k:int=activos[j]
   var evolved=r.evolucionados.has(k)
   var nombre=r.EVOLUCIONES[k][1] if evolved else r.TITULOS[k]
   if w<h:nombre=nombre.split(" ")[0]
   g.txt("%s %s"%[nombre,"★" if evolved else str(r.rangos[k])],(j+.5)*ancho,alto+14.,clampi(int(w/120.),8,11),r.color(k))
  alto+=extra
 return alto

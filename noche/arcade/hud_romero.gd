extends RefCounted
# Interfaz original inspirada en la referencia del usuario: hierro, madera,
# latón y un retrato central. La imagen se usa sólo como región del retrato.
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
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
 if w>=h and w*.20>135.:
  var municion=Arte.icono(Arte.CARTUCHOS if g.gun in [Arms.SHOTGUN,Arms.DOBLE] else (2 if g.gun in [Arms.PLASMA,Arms.BFG,Arms.LANZACOHETES] else Arte.BALAS))
  if municion:g.hud.draw_texture_rect(municion,Rect2(8,y+8,26,26),false)
 var actual="∞";var reserva="CUERPO A CUERPO"
 match g.gun:
  Arms.SIDEARM:actual=str(p.mag);reserva="RESERVA ∞"
  Arms.SHOTGUN:actual=str(p.tube);reserva="%d EN RESERVA"%maxi(0,p.ammo-p.tube)
  Arms.RIFLE:actual=str(p.rifle);reserva="%d EN RESERVA"%p.reserve
  _:
   if g.gun>=Arms.COUNT and Arms.firearm(g.gun):actual=str(Arms.loaded(p));reserva="%d EN RESERVA"%p.arcade_reserva[g.gun]
 if w>=h:
  g.txt(actual,x,y+alto*.60,grande,ROJO if actual=="0" else VIVO)
  g.txt(reserva,x,y+alto*.79,clampi(int(w/95.),9,14),ORO)
  g.txt(Arms.ARCADE_NAMES[g.gun],x,y+alto*.91,clampi(int(w/110.),9,13),ORO)
 else:
  g.txt(actual,x,y+alto*.62,23,VIVO)
  g.txt(reserva,x,y+alto*.84,8,ORO)
 placa(g,w*.20,y+11,w*.235,"SALUD",f)
 if w>=h and w*.235>135.:
  var botiquin=Arte.icono(Arte.BOTIQUIN)
  if botiquin:g.hud.draw_texture_rect(botiquin,Rect2(w*.20+8,y+8,26,26),false)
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
 var gw=(w*.225-16.)/float(Arms.ARCADE_ACTIVAS.size())
 var gh=alto-38.
 for slot in Arms.ARCADE_ACTIVAS.size():
  var i:int=Arms.ARCADE_ACTIVAS[slot]
  var gx=w*.565+8.+slot*gw
  var gy=y+31.
  var propio=bool(p.owned&(1<<i))
  var sel=g.gun==i
  g.bar(gx+1,gy+1,gw-2,gh-2,LATON if propio else Color("#514b3d"))
  g.bar(gx+3,gy+3,gw-6,gh-6,Color("#725936") if sel else SOMBRA)
  var clave=str(slot+1)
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
 if w>=h and w*.10>86.:
  var cr=Arte.icono(Arte.CALAVERA if d.combo>1 else Arte.CALAVERA+1)
  if cr:g.hud.draw_texture_rect(cr,Rect2(w*.90+7,y+8,18,18),false)
 g.txt(str(g.killed),w*.95,y+alto*.61,clampi(grande-2,18,38),VIVO)
 g.txt("×%d"%d.combo,w*.95,y+alto*.83,clampi(f+2,10,16),ROJO if d.combo>1 else ORO)

# El marco fino ocupa el 50% de la altura anterior. Conserva la textura y
# los remaches del HUD inferior pero reduce las molduras a 3 píxeles.
func marco_fino(g,x:float,y:float,w:float,h:float):
 g.bar(x,y,w,h,SOMBRA)
 g.bar(x+1.,y+1.,w-2.,h-2.,HIERRO)
 g.bar(x+2.,y+2.,w-4.,h-4.,LATON)
 g.bar(x+4.,y+4.,w-8.,h-8.,MADERA)
 if retrato and w>40.:
  g.hud.draw_texture_rect_region(retrato,Rect2(x+4.,y+4.,w-8.,h-8.),Rect2(1411,1047,36,47),Color(.82,.83,.80))
 for at in [Vector2(x+3,y+3),Vector2(x+w-3,y+3),Vector2(x+3,y+h-3),Vector2(x+w-3,y+h-3)]:
  remache(g,at.x,at.y,1.3)

func texto_fino(g,s:String,x:float,y:float,w:float,f:int,col:Color):
 var tam=f
 while tam>8 and g.hud_font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,tam).x>w-12.:tam-=1
 g.txt(s,x,y,tam,col)

func superior(g,d,w:float,h:float,mostrar_fps:bool)->float:
 var alto=clampf(h*.037,26.5,33.) if w>=h else 32.
 var limites=[0.,.16,.43,.63,.82,1.]
 var f=clampi(int(w/78.),10,16)
 var segundos=int(g.sim.timer)
 var tiempo="%02d:%02d"%[segundos/60,segundos%60]
 var fps=Engine.get_frames_per_second()
 var col_tiempo=VERDE if mostrar_fps and fps>=120 else VIVO
 if mostrar_fps:tiempo+=" · %d FPS"%fps
 var creditos="%d CR"%d.zonas.creditos
 if d.caos_tiempo>0.:creditos="%d CR · CAOS ×2"%d.zonas.creditos
 var oleada=("OLA %02d ∞ · %d RESTAN"%[d.ronda,d.restantes(g.sim)]) if d.victoria else ("OLA %02d/%02d · %d RESTAN"%[d.ronda,d.FINAL_OLA,d.restantes(g.sim)])
 var score="%07d PTS"%d.puntuacion
 if d.combo>1 and d.combo_tiempo>0.:score+=" · ×%d"%d.combo
 var armas=0
 for i in Arms.ARCADE_ACTIVAS:
  if int(g.weapon.get("owned",1))&(1<<i):armas+=1
 var exp="ARMAS %d/%d · EXPLORA"%[armas,Arms.ARCADE_ACTIVAS.size()]
 var datos=[creditos,exp,oleada,score,tiempo]
 var cols=[ROJO if d.caos_tiempo>0. else VIVO,ORO,VIVO,ROJO if d.combo>1 else VIVO,col_tiempo]
 for i in 5:
  var left=w*limites[i]
  var ancho=w*(limites[i+1]-limites[i])
  marco_fino(g,left,0.,ancho,alto)
  texto_fino(g,datos[i],left+ancho*.5,alto*(.60 if i==1 else .66),ancho,f,cols[i])
  if i==0 and d.caos_tiempo>0.:
   medidor(g,left+9.,alto-7.,ancho-18.,2.,d.caos_tiempo/8.,ROJO)
  elif i==3 and d.combo>1 and d.combo_tiempo>0.:
   medidor(g,left+9.,alto-7.,ancho-18.,2.,d.combo_tiempo/3.7,ROJO)
 return alto


# El medallón original, ajustado a las dos barras táctiles. La máscara
# recorta el marco inclinado sin incluir la calle del JPG original.
func retrato_tactil(g,rect:Rect2,extra:float):
 marco(g,rect.position.x,rect.position.y,rect.size.x,rect.size.y)
 if not retrato:
  texto_fino(g,"ROMERO",rect.get_center().x,rect.get_center().y+4.,rect.size.x,12,ORO)
  return
 var silueta=[
  Vector2(898,865),Vector2(951,865),Vector2(960,858),Vector2(971,852),
  Vector2(982,847),Vector2(991,844),Vector2(1000,842),Vector2(1000,837),
  Vector2(1002,835),Vector2(1045,835),Vector2(1047,837),Vector2(1047,842),
  Vector2(1057,845),Vector2(1068,849),Vector2(1079,855),Vector2(1096,865),
  Vector2(1150,865),Vector2(1150,1152),Vector2(898,1152)]
 var escala=minf((rect.size.x-6.)/252.,(rect.size.y+extra)/320.)
 var origen=Vector2(rect.get_center().x-252.*escala*.5,rect.end.y-320.*escala)
 var vertices=PackedVector2Array()
 var uv=PackedVector2Array()
 for pt in silueta:
  vertices.append(origen+(pt-Vector2(898,832))*escala)
  uv.append(pt/retrato.get_size())
 g.hud.draw_polygon(vertices,PackedColorArray([Color(1.,.79,.79) if g.hp<30 else Color.WHITE]),uv,retrato)

# Celdas táctiles no decorativas: la placa y el valor entero son tocables.
func celda_tactil(g,rect:Rect2,titulo_:String,valor:String,col:Color,icono:Texture2D=null,medida=-1.):
 marco(g,rect.position.x,rect.position.y,rect.size.x,rect.size.y)
 var f=clampi(int(rect.size.x/10.),10,14)
 placa(g,rect.position.x,rect.position.y+7.,rect.size.x,titulo_,f)
 var centro=rect.get_center().x
 var espacio=rect.size.x
 if icono and rect.size.x>=118.:
  var tam=icono.get_size()
  var escala=minf(30./tam.y,44./tam.x)
  var dim=tam*escala
  g.hud.draw_texture_rect(icono,Rect2(Vector2(rect.position.x+11.+(35.-dim.x)*.5,rect.position.y+rect.size.y*.61-dim.y*.5),dim),false)
  centro+=17.
  espacio-=38.
 texto_fino(g,valor,centro,rect.position.y+rect.size.y*.72,espacio,clampi(int(rect.size.y*.35),18,25),col)
 if medida>=0.:
  medidor(g,rect.position.x+12.,rect.end.y-10.,rect.size.x-24.,3.,medida,col)

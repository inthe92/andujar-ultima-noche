extends RefCounted
# HUD de metal oscuro y bronce envejecido, en la paleta de las armas HD.
# Conserva la hoja original y el retrato animado; todas las cifras son dinámicas.
const Arms=preload("res://noche/armas.gd")
const INK=Color("#141313")
const PAPER=Color("#f3dfb8")
const RED=Color("#c04d35")
const DIM=Color("#a89983")
const GOLD=Color("#ddb67c")
const BRONCE=Color("#8c6844")
const SOMBRA=Color("#080707e8")
const HIERRO=Color("#292522ef")
const ACERO=Color("#74959b")
var plantilla:Texture2D=preload("res://noche/arcade/recursos_propios/hud_referencia.png")
# La segunda referencia del usuario aporta la chapa real, sin dibujar
# encima de ella sus rótulos ni valores estáticos. Regiones sólo de metal.
var chapa:Texture2D=preload("res://noche/arcade/recursos_propios/hud_metal_referencia.jpg")
const CHAPA_TEXTURA=Rect2(1377,737,132,108)
const CHAPA_BANDA=Rect2(7,686,182,32)
const CHAPA_MARCO=Color("#36312d")
const DISPLAY_RED=Color("#ef7259")

const REG_HP=Rect2(0,895,465,257)
const REG_ARM=Rect2(444,910,335,242)
const REG_AMMO=Rect2(1565,900,483,252)
const REG_CARA=Rect2(775,825,540,327)
const REG_ARMA=Rect2(1800,263,238,84)
const REG_ACTIVA=Rect2(1660,598,388,137)
const REG_PUNTOS=Rect2(1610,10,430,191)
var face:Texture2D=preload("res://noche/arcade/recursos_propios/retrato_comic.png")
const CARA_CELDA=Vector2(400.,350.)
var ultimo_hp=-1
var ultimas_bajas=-1
var ultimo_yaw=0.
var dolor_hasta=0.
var sonrisa_hasta=0.
var mirar_hasta=0.
var mirada=0
var font=FontVariation.new()
var icon_atlas:Texture2D=preload("res://noche/arcade/recursos_propios/pickups_armas_giro.png")
var iconos={}
const FILAS={Arms.DOBLE:0,Arms.SHOTGUN:1,Arms.RIFLE:2,Arms.BRUSH:3,Arms.DESBROZADORA:4,Arms.LANZACOHETES:5}
func _init():
 font.base_font=ThemeDB.fallback_font
 font.variation_embolden=.4
 font.variation_transform=Transform2D(Vector2(.95,0),Vector2(0,1.),Vector2.ZERO)
 for i in FILAS:
  var tex=AtlasTexture.new()
  tex.atlas=icon_atlas;tex.region=Rect2(512,FILAS[i]*256+92,256,156);tex.filter_clip=true
  iconos[i]=tex
func icono(g,i:int)->Texture2D:
 return iconos.get(i,g.vista_brutal.icono(i) if g.vista_brutal else null)
func altura(w:float,h:float)->float:
 return clampf(h*.105,68.,90.)
func arte(g,dest:Rect2,src:Rect2):
 g.hud.draw_texture_rect_region(plantilla,dest,src,Color.WHITE)
func local(dest:Rect2,src:Rect2,point:Vector2)->Vector2:
 return dest.position+(point-src.position)*dest.size/src.size
func dato(g,dest:Rect2,src:Rect2,point:Vector2,s:String,maxw:float,f:float,col:Color=PAPER):
 var p=local(dest,src,point)
 var sx=dest.size.x/src.size.x;var sy=dest.size.y/src.size.y
 texto_fino(g,s,p.x,p.y,maxw*sx,maxi(8,int(f*minf(sx,sy))),col)
func cara_en(g,rect:Rect2):
 var frame=indice_cara(g)
 g.hud.draw_texture_rect_region(face,rect,Rect2(Vector2(frame%4,frame/4)*CARA_CELDA,CARA_CELDA),Color.WHITE)
func shape(g,r:Rect2,c:Color,slant:float=9.):
 var s=minf(slant,r.size.x*.16)
 g.hud.draw_colored_polygon(PackedVector2Array([r.position+Vector2(s,0),Vector2(r.end.x,r.position.y),r.end-Vector2(s,0),Vector2(r.position.x,r.end.y)]),c)
func panel(g,r:Rect2,active:bool=false):
 if r.size.x<8. or r.size.y<8.:return
 # Dos regiones exactas de la chapa ilustrada suministrada por Seba.
 # Los bordes tienen ancho fijo en píxeles de pantalla; así no se deforman
 # los elementos del marco al cambiar de orientación.
 var borde=clampf(r.size.y*.105,3.,8.)
 g.hud.draw_rect(r,SOMBRA)
 var dentro=r.grow(-1.)
 g.hud.draw_texture_rect_region(chapa,dentro,CHAPA_TEXTURA,Color.WHITE)
 var banda=Rect2(dentro.position,Vector2(dentro.size.x,borde))
 g.hud.draw_texture_rect_region(chapa,banda,CHAPA_BANDA,Color.WHITE)
 var hueco=r.grow(-borde)
 g.hud.draw_rect(hueco,Color("#100e0da0") if not active else Color("#211611a8"))
 g.hud.draw_line(hueco.position,Vector2(hueco.end.x,hueco.position.y),Color("#060505"),1.5)
 g.hud.draw_line(Vector2(hueco.position.x,hueco.end.y),hueco.end,Color("#a08d75"),1.)
 for at in [r.position+Vector2(borde*.6,borde*.6),Vector2(r.end.x-borde*.6,r.position.y+borde*.6),r.end-Vector2(borde*.6,borde*.6),Vector2(r.position.x+borde*.6,r.end.y-borde*.6)]:
  var radio=maxf(1.0,borde*.28)
  g.hud.draw_circle(at,radio+0.6,SOMBRA)
  g.hud.draw_circle(at,radio,Color("#807267"))
  g.hud.draw_line(at-Vector2(radio*.7,radio*.4),at+Vector2(radio*.7,radio*.4),CHAPA_MARCO,1.)
 if active:
  g.hud.draw_line(r.position+Vector2(7.,2.),Vector2(r.end.x-7.,r.position.y+2.),GOLD,2.)
# Siete segmentos: números calculados en tiempo real, no los 50/100
# impresos en el arte de referencia. Se comparten vida, armadura y munición.
const DIGITOS={
 "0":[0,1,2,3,4,5],"1":[1,2],"2":[0,1,6,4,3],"3":[0,1,2,3,6],
 "4":[5,6,1,2],"5":[0,5,6,2,3],"6":[0,5,4,3,2,6],"7":[0,1,2],
 "8":[0,1,2,3,4,5,6],"9":[0,1,2,3,5,6]
}
func rectangulos_segmentos(x:float,y:float,w:float,h:float)->Array[Rect2]:
 var t=maxf(1.,h*.11)
 return [Rect2(x+t,y,w-2.*t,t),Rect2(x+w-t,y+t,t,h*.5-1.6*t),Rect2(x+w-t,y+h*.5+.6*t,t,h*.5-1.6*t),Rect2(x+t,y+h-t,w-2.*t,t),Rect2(x,y+h*.5+.6*t,t,h*.5-1.6*t),Rect2(x,y+t,t,h*.5-1.6*t),Rect2(x+t,y+h*.5-t*.5,w-2.*t,t)]
func digital(g,s:String,cx:float,base:float,ancho:float,alto:float,col:Color=DISPLAY_RED):
 if s.is_empty() or ancho<15.:return
 var h=minf(alto,ancho/(.73*float(s.length())))
 if h<9.:
  texto_fino(g,s,cx,base,ancho,maxi(8,int(alto)),col)
  return
 var w=h*.57;var paso=h*.73
 var x=cx-(paso*float(s.length())-(paso-w))*.5
 var y=base-h
 for i in s.length():
  var ch=s[i]
  var dx=x+i*paso
  if DIGITOS.has(ch):
   var segs=rectangulos_segmentos(dx,y,w,h)
   for k in 7:
    g.hud.draw_rect(segs[k],col if k in DIGITOS[ch] else Color("#351b18"))
  elif ch=="/":
   g.hud.draw_line(Vector2(dx+w*.12,y+h*.86),Vector2(dx+w*.88,y+h*.12),col,maxf(1.,h*.055))
  elif ch!=" ":
   texto_fino(g,ch,dx+w*.5,base,w+4.,maxi(9,int(h)),col)
func texto_fino(g,s:String,x:float,y:float,w:float,f:int,col:Color=PAPER):
 var medida=encajar(s,w,f)
 g.hud.draw_string(font,Vector2(roundf(x-medida.y*.5),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,int(medida.x),col)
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
func marco_fino(g,x:float,y:float,w:float,h:float):
 panel(g,Rect2(x+1.,y+1.,w-2.,h-2.))
func medidor(g,x:float,y:float,w:float,h:float,f:float,col:Color):
 if w<10. or h<2.:return
 var r=Rect2(x,y,w,h)
 g.hud.draw_rect(r,Color("#100d0c"))
 g.hud.draw_rect(Rect2(r.position,Vector2(w*clampf(f,0.,1.),h)),col)
 g.hud.draw_rect(Rect2(r.position,Vector2(w*clampf(f,0.,1.),1.)),col.lightened(.23))
func burst(g,p:Vector2,r:float):
 var a=PackedVector2Array()
 var b=PackedVector2Array()
 for i in 16:
  var v=Vector2.from_angle(i*TAU/16.)
  var rad=r if i%2==0 else r*.43
  a.append(p+v*rad);b.append(p+v*rad*.72)
 g.hud.draw_colored_polygon(a,INK);g.hud.draw_colored_polygon(b,RED)
 g.hud.draw_circle(p,r*.24,PAPER)
func plaque(g,rect:Rect2,label:String,value:String,col:Color=PAPER,measure:float=-1.,icon:Texture2D=null,small:bool=false):
 panel(g,rect)
 var label_w=minf(rect.size.x*.87,maxf(35.,font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+14.))
 var tag=Rect2(rect.position+Vector2(6.,-3.),Vector2(label_w,18.))
 shape(g,tag,RED,4.)
 shape(g,tag.grow(-2.),PAPER,3.)
 texto_fino(g,label,tag.get_center().x,tag.position.y+13.,tag.size.x,12,INK)
 var gap=0.
 if icon and rect.size.x>130.:
  var dim=icon.get_size()
  var scale_=minf(rect.size.y*.32/dim.y,rect.size.x*.21/dim.x)
  dim*=scale_
  g.hud.draw_texture_rect(icon,Rect2(Vector2(rect.end.x-dim.x-12.,rect.position.y+rect.size.y*.32),dim),false)
  gap=rect.size.x*.20
 var fs=clampi(int(rect.size.y*(.47 if small else .58)),16,46)
 texto_fino(g,value,rect.get_center().x-gap*.5,rect.position.y+rect.size.y*(.79 if measure<0. else .71),rect.size.x-gap-8.,fs,col)
 if measure>=0.:medidor(g,rect.position.x+12.,rect.end.y-10.,rect.size.x-24.,5.,measure,RED)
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
func retrato_tactil(g,r:Rect2,_extra:float):
 # No retrato sobredimensionado sobre el arma: queda dentro de la barra.
 var ancho=minf(r.size.x-4.,r.size.y*1.12)
 var alto=minf(r.size.y-3.,ancho*350./400.)
 if alto<12.:return
 var rect=Rect2(Vector2(r.get_center().x-ancho*.5,r.end.y-alto),Vector2(ancho,alto))
 panel(g,rect)
 var frame=indice_cara(g)
 var src=Rect2(Vector2(frame%4,frame/4)*CARA_CELDA,CARA_CELDA)
 g.hud.draw_texture_rect_region(face,rect.grow(-2.),src,Color.WHITE)
func ammo_text(g)->String:
 var p=g.weapon
 if not Arms.firearm(g.gun):return "∞"
 if g.gun==Arms.SIDEARM:return "%d / ∞"%Arms.loaded(p)
 if g.gun==Arms.SHOTGUN:return "%d / %d"%[p.tube,maxi(0,p.ammo-p.tube)]
 if g.gun==Arms.RIFLE:return "%d / %d"%[p.rifle,p.reserve]
 return "%d / %d"%[Arms.loaded(p),p.arcade_reserva[g.gun]]
func compass(g,c:Vector2,r:float):
 # Brújula pequeña de latón, no una pegatina gigante sobre el escenario.
 g.hud.draw_circle(c,r,Color("#151210d4"))
 g.hud.draw_arc(c,r,0.,TAU,32,BRONCE,1.5)
 g.hud.draw_arc(c,r-4.,0.,TAU,32,Color("#5f4934"),1.)
 for i in 8:
  var dir=Vector2.from_angle(i*TAU/8.)
  g.hud.draw_line(c+dir*(r-5.),c+dir*(r-2.),GOLD,1.)
 var n=Vector2.from_angle(-PI*.5-g.yaw)
 g.hud.draw_line(c,c+n*(r-7.),GOLD,2.)
 texto_fino(g,"N",c.x+n.x*(r*.54),c.y+n.y*(r*.54)+3.,20.,10,GOLD)
func superior(g,d,w:float,h:float,mostrar_fps:bool)->float:
 var alto=clampf(h*.045,30.,40.)
 var t=int(g.sim.timer)
 var datos=["OLA %d%s · %d RESTAN"%[d.ronda," ∞" if d.victoria else "/%d"%d.FINAL_OLA,d.restantes(g.sim)],"%d CR"%d.zonas.creditos,"%07d PTS · ×%d"%[d.puntuacion,d.combo],"%d BAJAS"%g.killed,"%02d:%02d%s"%[t/60,t%60," · %d FPS"%Engine.get_frames_per_second() if mostrar_fps else ""]]
 var limites=[0.,.26,.40,.65,.79,1.]
 for i in datos.size():
  var r=Rect2(w*limites[i],0.,w*(limites[i+1]-limites[i]),alto)
  marco_fino(g,r.position.x,r.position.y,r.size.x,r.size.y)
  texto_fino(g,datos[i],r.get_center().x,r.position.y+r.size.y*.67,r.size.x-9.,clampi(int(alto*.47),12,18),GOLD if i==0 else PAPER)
 return alto
func sombrear_medidor(g,dst:Rect2,src:Rect2,value:float,hp:bool):
 var f=clampf(value,0.,1.)
 if f>=1.:return
 var a=Vector2(276,1039) if hp else Vector2(493,1076)
 var b=Vector2(443,1013) if hp else Vector2(737,1030)
 var c=Vector2(435,1046) if hp else Vector2(729,1059)
 var d=Vector2(268,1069) if hp else Vector2(487,1099)
 g.hud.draw_colored_polygon(PackedVector2Array([local(dst,src,a.lerp(b,f)),local(dst,src,b),local(dst,src,c),local(dst,src,d.lerp(c,f))]),Color("#211117db"))
func dibujar(g,d,w:float,h:float,y:float):
 # La misma y que usa draw_gun: ya no se superpone una franja del 28,4%.
 var alto=h-y
 g.hud.draw_rect(Rect2(0,y,w,alto),SOMBRA)
 var limites=[0.,.23,.42,.55,.80,1.]
 var rects:Array[Rect2]=[]
 for i in 5:rects.append(Rect2(w*limites[i],y,w*(limites[i+1]-limites[i]),alto))
 celda_tactil(g,rects[0],"VIDA",str(g.hp),RED if g.hp<30 else PAPER,null,float(g.hp)/100.)
 celda_tactil(g,rects[1],"ARMADURA",str(g.armour),PAPER,null,float(g.armour)/100.)
 retrato_tactil(g,rects[2],0.)
 celda_tactil(g,rects[3],"ARMA",Arms.ARCADE_NAMES[g.gun],GOLD,icono(g,g.gun))
 celda_tactil(g,rects[4],"MUNICIÓN",ammo_text(g),PAPER)
 # Ocho indicadores discretos, sin columna que tape el campo visual.
 var ancho=rects[3].size.x-18.
 var slotw=ancho/Arms.ARCADE_ACTIVAS.size()
 for i in Arms.ARCADE_ACTIVAS.size():
  var arma:int=Arms.ARCADE_ACTIVAS[i]
  var rect=Rect2(rects[3].position+Vector2(9.+i*slotw,alto-17.),Vector2(slotw-2.,12.))
  var propio=bool(int(g.weapon.owned)&(1<<arma))
  g.hud.draw_rect(rect,BRONCE if arma==g.gun else (Color("#514436") if propio else Color("#1b1918")))
  texto_fino(g,str(i+1),rect.get_center().x,rect.end.y-2.,rect.size.x,10,PAPER if propio else DIM)

func celda_tactil(g,r:Rect2,titulo_:String,valor:String,col:Color,icono:Texture2D=null,medida:float=-1.):
 var rect=r.grow(-2.)
 if rect.size.x<8.:return
 panel(g,rect,titulo_=="ARMA")
 var titulo=titulo_
 var compacta=rect.size.y<48. and medida>=0.
 var label_size=9 if compacta else clampi(int(rect.size.y*.23),9,15)
 texto_fino(g,titulo,rect.get_center().x,rect.position.y+label_size+(2. if compacta else 4.),rect.size.x-10.,label_size,Color("#e6a184"))
 var img_w=0.
 if icono and rect.size.x>=92.:
  var dim=Vector2(icono.get_size())
  dim*=minf(rect.size.y*.44/dim.y,rect.size.x*.25/dim.x)
  img_w=dim.x+8.
  g.hud.draw_texture_rect(icono,Rect2(Vector2(rect.position.x+7.,rect.position.y+rect.size.y*.56-dim.y*.5),dim),false)
 var valor_size=clampi(int(rect.size.y*(.38 if titulo_=="ARMA" else .45)),12,35)
 if compacta:valor_size=clampi(valor_size,12,15)
 var base=rect.position.y+rect.size.y*.73
 if titulo_=="ARMA" and not g.touch:base=rect.position.y+rect.size.y*.59
 if medida>=0. or titulo_.begins_with("MUNICIÓN"):
  var max_alto=maxf(9.,base-(rect.position.y+label_size+(5. if compacta else 8.)))
  var dig_alto=minf(float(valor_size),max_alto)
  var centro=rect.get_center().x+img_w*.5
  var pantalla=minf(rect.size.x-img_w-12.,maxf(dig_alto*1.65,dig_alto*.73*float(valor.length())+10.))
  if pantalla>4.:
   g.hud.draw_rect(Rect2(centro-pantalla*.5,base-dig_alto-2.,pantalla,dig_alto+4.),Color("#0c0a09dc"))
  digital(g,valor,centro,base,rect.size.x-img_w-10.,dig_alto,DISPLAY_RED)
 else:
  texto_fino(g,valor,rect.get_center().x+img_w*.5,base,rect.size.x-img_w-10.,valor_size,col)
 if medida>=0.:
  medidor(g,rect.position.x+10.,rect.end.y-9.,rect.size.x-20.,4.,medida,ACERO if titulo_=="ARMADURA" else RED)

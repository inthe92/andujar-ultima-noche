extends RefCounted
# HUD de cómic original: tinta negra, papel crema, rojo y placas oblicuas.
# Mantiene los controles táctiles de la partida; no contiene números rasterizados.
const Arms=preload("res://noche/armas.gd")
const INK=Color("#101014")
const PAPER=Color("#fff0cf")
const RED=Color("#d92731")
const DIM=Color("#9c9190")
const GOLD=PAPER
var plantilla:Texture2D=preload("res://noche/arcade/recursos_propios/hud_referencia.png")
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
 font.variation_embolden=.65
 font.variation_transform=Transform2D(Vector2(.90,0),Vector2(-.10,1.),Vector2.ZERO)
 for i in FILAS:
  var tex=AtlasTexture.new()
  tex.atlas=icon_atlas;tex.region=Rect2(512,FILAS[i]*256+92,256,156);tex.filter_clip=true
  iconos[i]=tex
func icono(g,i:int)->Texture2D:
 return iconos.get(i,g.vista_brutal.icono(i) if g.vista_brutal else null)
func altura(w:float,h:float)->float:
 return clampf(h*.15,82.,125.)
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
 shape(g,Rect2(r.position+Vector2(4,4),r.size),RED,12.)
 shape(g,r,PAPER,12.)
 shape(g,r.grow(-3.),RED if active else INK,8.)
func texto_fino(g,s:String,x:float,y:float,w:float,f:int,col:Color=PAPER):
 var sz=f
 while sz>8 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w-8.:sz-=1
 var sw=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
 g.hud.draw_string(font,Vector2(roundf(x-sw*.5),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func marco_fino(g,x:float,y:float,w:float,h:float):
 arte(g,Rect2(x+2.,y+1.,w-4.,h-2.),REG_ARMA)
func medidor(g,x:float,y:float,w:float,h:float,f:float,_col:Color):
 if w<10. or h<2.:return
 shape(g,Rect2(x,y,w,h),Color("#482027"),3.)
 for i in 10:
  if float(i)/10.>=clampf(f,0.,1.):break
  shape(g,Rect2(x+i*w*.1,y,maxf(1.,w*.1-2.),h),RED,2.)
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
 var width=minf(r.size.x+22.,r.size.y*1.65)
 var dest=Rect2(Vector2(r.get_center().x-width*.5,r.end.y-width*REG_CARA.size.y/REG_CARA.size.x),Vector2(width,width*REG_CARA.size.y/REG_CARA.size.x))
 if dest.size.y<16.:return
 arte(g,dest,REG_CARA)
 var p=local(dest,REG_CARA,Vector2(891,830))
 var end=local(dest,REG_CARA,Vector2(1164,1100))
 cara_en(g,Rect2(p,end-p))
func ammo_text(g)->String:
 var p=g.weapon
 if not Arms.firearm(g.gun):return "∞"
 if g.gun==Arms.SIDEARM:return "%d / ∞"%Arms.loaded(p)
 if g.gun==Arms.SHOTGUN:return "%d / %d"%[p.tube,maxi(0,p.ammo-p.tube)]
 if g.gun==Arms.RIFLE:return "%d / %d"%[p.rifle,p.reserve]
 return "%d / %d"%[Arms.loaded(p),p.arcade_reserva[g.gun]]
func compass(g,c:Vector2,r:float):
 var src=Rect2(0,0,390,390)
 var dst=Rect2(c-Vector2(r*1.45,r*1.45),Vector2(r*2.9,r*2.9))
 arte(g,dst,src)
 # La aguja blanca original permanece; N refleja la orientación del mapa.
 var n=Vector2.from_angle(-PI*.5-g.yaw)
 texto_fino(g,"N",c.x+n.x*r*.67,c.y+n.y*r*.67+4.,24.,11)
func superior(g,d,w:float,h:float,mostrar_fps:bool)->float:
 var dw=clampf(w*.185,128.,290.)
 var dh=dw*191./430.
 var box=Rect2(w-dw-8.,3.,dw,dh)
 arte(g,box,REG_PUNTOS)
 dato(g,box,REG_PUNTOS,Vector2(1832,119),"%07d PTS · ×%d"%[d.puntuacion,d.combo],336,43)
 var t=int(g.sim.timer)
 dato(g,box,REG_PUNTOS,Vector2(1858,165),"%02d:%02d%s"%[t/60,t%60," · %d FPS"%Engine.get_frames_per_second() if mostrar_fps else ""],260,35)
 var r=clampf(h*.083,38.,66.)
 compass(g,Vector2(r*1.5,r*1.45),r)
 var x=r*2.9+10.;var bw=minf(w*.23,265.)
 var panel_r=Rect2(x,10.,bw,45.)
 arte(g,panel_r,REG_ARMA)
 texto_fino(g,"OLA %d%s · %d RESTAN"%[d.ronda," ∞" if d.victoria else "/%d"%d.FINAL_OLA,d.restantes(g.sim)],x+bw*.5,29.,bw-9.,17)
 texto_fino(g,"%d CR · %d BAJAS"%[d.zonas.creditos,g.killed],x+bw*.5,44.,bw-9.,13)
 return 48.
func sombrear_medidor(g,dst:Rect2,src:Rect2,value:float,hp:bool):
 var f=clampf(value,0.,1.)
 if f>=1.:return
 var a=Vector2(276,1039) if hp else Vector2(493,1076)
 var b=Vector2(443,1013) if hp else Vector2(737,1030)
 var c=Vector2(435,1046) if hp else Vector2(729,1059)
 var d=Vector2(268,1069) if hp else Vector2(487,1099)
 g.hud.draw_colored_polygon(PackedVector2Array([local(dst,src,a.lerp(b,f)),local(dst,src,b),local(dst,src,c),local(dst,src,d.lerp(c,f))]),Color("#211117db"))
func dibujar(g,d,w:float,h:float,y:float):
 # Se pinta literalmente la franja de referencia cromada, sin reconstruirla.
 var src=Rect2(0,825,2048,327)
 var dst=Rect2(0,h-h*.284,w,h*.284)
 arte(g,dst,src)
 dato(g,dst,src,Vector2(164,1078),str(g.hp),176,100)
 dato(g,dst,src,Vector2(553,1055),str(g.armour),134,78)
 dato(g,dst,src,Vector2(1765,1071),ammo_text(g),305,76)
 sombrear_medidor(g,dst,src,float(g.hp)/100.,true)
 sombrear_medidor(g,dst,src,float(g.armour)/100.,false)
 var p=local(dst,src,Vector2(889,826));var e=local(dst,src,Vector2(1166,1100))
 cara_en(g,Rect2(p,e-p))
 # Reutiliza los dos recortes de las placas lateral normal/activa de la imagen.
 var fw=minf(w*.178,250.);var rh=clampf(h*.062,29.,48.)
 rh=minf(rh,maxf(24.,(y-h*.19-35.)/float(Arms.ARCADE_ACTIVAS.size())))
 var start=maxf(h*.19,y-rh*Arms.ARCADE_ACTIVAS.size()-35.)
 for slot in Arms.ARCADE_ACTIVAS.size():
  var i:int=Arms.ARCADE_ACTIVAS[slot]
  var selected=i==g.gun
  var owned=bool(int(g.weapon.owned)&(1<<i))
  var rect=Rect2(w-fw-4.,start+slot*rh,fw,rh)
  if selected:
   arte(g,Rect2(rect.position-Vector2(fw*.18,rh*.12),Vector2(fw*1.18,rh*1.18)),REG_ACTIVA)
  else:arte(g,rect,REG_ARMA)
  var tex:Texture2D=icono(g,i)
  if tex:
   var dim=tex.get_size()
   dim*=minf((rh-8.)/dim.y,fw*.28/dim.x)
   g.hud.draw_texture_rect(tex,Rect2(Vector2(rect.end.x-dim.x-12.,rect.get_center().y-dim.y*.5),dim),false,Color.WHITE if owned else Color(.6,.6,.6,.55))
  texto_fino(g,"%d: %s"%[slot+1,Arms.ARCADE_NAMES[i]],rect.position.x+fw*.43,rect.get_center().y+4.,fw*.73,15,PAPER if owned else DIM)
func celda_tactil(g,r:Rect2,titulo_:String,valor:String,col:Color,icono:Texture2D=null,medida:float=-1.):
 var rect=r.grow(-2.)
 var region=REG_HP if titulo_ in ["VIDA","SALUD"] else REG_ARM if titulo_ in ["ARMADURA","BLINDAJE"] else REG_AMMO if titulo_.begins_with("MUNICIÓN") else REG_ARMA
 arte(g,rect,region)
 if region==REG_HP:
  dato(g,rect,region,Vector2(165,1078),valor,175,101)
  sombrear_medidor(g,rect,region,medida,true)
 elif region==REG_ARM:
  dato(g,rect,region,Vector2(555,1055),valor,140,87)
  sombrear_medidor(g,rect,region,medida,false)
 elif region==REG_AMMO:
  dato(g,rect,region,Vector2(1768,1075),valor,300,90)
 else:
  texto_fino(g,titulo_,rect.get_center().x,rect.position.y+rect.size.y*.32,rect.size.x-8.,13,PAPER)
  texto_fino(g,valor,rect.get_center().x,rect.position.y+rect.size.y*.73,rect.size.x-10.,clampi(int(rect.size.y*.34),14,23),col)

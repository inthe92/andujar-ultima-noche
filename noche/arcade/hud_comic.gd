extends RefCounted
# HUD de cómic original: tinta negra, papel crema, rojo y placas oblicuas.
# Mantiene los controles táctiles de la partida; no contiene números rasterizados.
const Arms=preload("res://noche/armas.gd")
const INK=Color("#101014")
const PAPER=Color("#fff0cf")
const RED=Color("#d92731")
const DIM=Color("#9c9190")
const GOLD=PAPER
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
 panel(g,Rect2(x+2.,y+2.,w-4.,h-4.))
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
 var size_=minf(r.size.x-12.,r.size.y+8.)
 if size_<18.:return
 var p=Vector2(r.get_center().x,r.end.y-size_*.49)
 burst(g,p,size_*.63)
 panel(g,Rect2(p-Vector2(size_*.49,size_*.49),Vector2(size_*.98,size_*.98)))
 # Las 12 expresiones originales se eligen por el estado real de la partida.
 var frame=indice_cara(g)
 var dim=Vector2(size_*.96,size_*.84)
 var dest=Rect2(Vector2(p.x-dim.x*.5,p.y+size_*.43-dim.y),dim)
 g.hud.draw_texture_rect_region(face,dest,Rect2(Vector2(frame%4,frame/4)*CARA_CELDA,CARA_CELDA),Color.WHITE)
func ammo_text(g)->String:
 var p=g.weapon
 if not Arms.firearm(g.gun):return "∞"
 if g.gun==Arms.SIDEARM:return "%d / ∞"%Arms.loaded(p)
 if g.gun==Arms.SHOTGUN:return "%d / %d"%[p.tube,maxi(0,p.ammo-p.tube)]
 if g.gun==Arms.RIFLE:return "%d / %d"%[p.rifle,p.reserve]
 return "%d / %d"%[Arms.loaded(p),p.arcade_reserva[g.gun]]
func compass(g,c:Vector2,r:float):
 # Brújula real, orientada con la cámara. No añade detección de enemigos.
 burst(g,c,r*1.21)
 g.hud.draw_circle(c,r,PAPER)
 g.hud.draw_circle(c,r-3.,INK)
 for i in 24:
  var angle=i*TAU/24.-g.yaw
  var v=Vector2.from_angle(angle)
  g.hud.draw_line(c+v*(r-5.),c+v*(r-(12. if i%6==0 else 8.)),RED,2. if i%6==0 else 1.)
 var n=Vector2.from_angle(-PI*.5-g.yaw)
 texto_fino(g,"N",c.x+n.x*(r*.63),c.y+n.y*(r*.63)+4.,25.,11)
 g.hud.draw_colored_polygon(PackedVector2Array([c+Vector2(0,-r*.30),c+Vector2(-r*.15,r*.15),c+Vector2(0,r*.075),c+Vector2(r*.15,r*.15)]),PAPER)
func superior(g,d,w:float,h:float,mostrar_fps:bool)->float:
 var r=clampf(h*.066,32.,53.)
 compass(g,Vector2(r+15.,r+13.),r)
 var x=2.*r+27.;var bw=minf(w*.22,248.)
 panel(g,Rect2(x,10.,bw,45.))
 var wave="OLA %d%s · %d RESTAN"%[d.ronda," ∞" if d.victoria else "/%d"%d.FINAL_OLA,d.restantes(g.sim)]
 texto_fino(g,wave,x+bw*.5,29.,bw,17)
 texto_fino(g,"%d CR · %d BAJAS"%[d.zonas.creditos,g.killed],x+bw*.5,45.,bw,13,DIM)
 var score_w=minf(w*.23,260.)
 panel(g,Rect2(w-score_w-12.,10.,score_w,55.))
 texto_fino(g,"%07d PTS · ×%d"%[d.puntuacion,d.combo],w-score_w*.5-12.,34.,score_w,23)
 var t=int(g.sim.timer)
 texto_fino(g,"%02d:%02d%s"%[t/60,t%60," · %d FPS"%Engine.get_frames_per_second() if mostrar_fps else ""],w-score_w*.5-12.,54.,score_w,16)
 return 48.
func dibujar(g,d,w:float,h:float,y:float):
 var hh=h-y
 # Base baja, inclinado como una viñeta; el centro de la imagen queda libre.
 shape(g,Rect2(0.,h-hh*.35,w,hh*.35+4.),RED,0.)
 shape(g,Rect2(0.,h-hh*.28,w,hh*.28),INK,0.)
 for i in 8:
  shape(g,Rect2(w*.59+i*w*.018,h-hh*.16,w*.011,hh*.085),RED,5.)
 plaque(g,Rect2(8.,y+12.,w*.205-8.,hh-17.),"VIDA",str(g.hp),PAPER,float(g.hp)/100.)
 plaque(g,Rect2(w*.209,y+20.,w*.157,hh-25.),"ARMADURA",str(g.armour),PAPER,float(g.armour)/100.)
 burst(g,Vector2(w*.19,y+10.),16.)
 retrato_tactil(g,Rect2(w*.40,y-5.,w*.20,hh+5.),12.)
 plaque(g,Rect2(w*.76,y+13.,w*.232,hh-18.),"MUNICIÓN",ammo_text(g))
 # Lista lateral: sólo el arsenal propio real, sin cartas ni armas inexistentes.
 var fw=minf(w*.18,215.);var rh=clampf(h*.051,26.,42.)
 var start=maxf(75.,y-rh*7.-30.)
 for slot in Arms.ARCADE_ACTIVAS.size():
  var i:int=Arms.ARCADE_ACTIVAS[slot]
  var selected=i==g.gun
  var owned=bool(int(g.weapon.owned)&(1<<i))
  var rect=Rect2(w-fw-8.,start+slot*rh,fw,rh-4.)
  panel(g,rect,selected)
  if selected:burst(g,rect.position+Vector2(4.,rect.size.y*.5),15.)
  var tex:Texture2D=icono(g,i)
  var col=PAPER if owned else DIM
  if tex:
   var dim=tex.get_size()
   dim*=minf((rect.size.y-4.)/dim.y,fw*.30/dim.x)
   g.hud.draw_texture_rect(tex,Rect2(Vector2(rect.end.x-dim.x-8.,rect.get_center().y-dim.y*.5),dim),false,Color.WHITE if owned else Color(.6,.6,.6,.55))
  texto_fino(g,"%d · %s"%[slot+1,Arms.ARCADE_NAMES[i]],rect.position.x+fw*.36,rect.get_center().y+5.,fw*.73,15,col)
func celda_tactil(g,r:Rect2,titulo_:String,valor:String,col:Color,icono:Texture2D=null,medida:float=-1.):
 plaque(g,r.grow(-3.),titulo_,valor,PAPER if medida>=0. else col,medida,icono,true)

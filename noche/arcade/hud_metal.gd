extends "res://noche/arcade/hud_comic.gd"
# Componentes originales de la nueva propuesta: bronce, hierro y medallones.
# Los marcos son independientes de las cifras y se adaptan al área segura.
const CARTELA=preload("res://noche/arcade/recursos_propios/hud_metal/cartela.png")
const RETRATO=preload("res://noche/arcade/recursos_propios/hud_metal/retrato.png")
const ROSTROS=preload("res://noche/arcade/recursos_propios/hud_metal/rostros.png")
const CORAZON=preload("res://noche/arcade/recursos_propios/hud_metal/corazon.png")
const ESCUDO=preload("res://noche/arcade/recursos_propios/hud_metal/escudo.png")
const CALAVERA=preload("res://noche/arcade/recursos_propios/hud_metal/calavera.png")
const ALA_I=preload("res://noche/arcade/recursos_propios/hud_metal/ala_izq.png")
const ALA_D=preload("res://noche/arcade/recursos_propios/hud_metal/ala_der.png")
const ROJO=preload("res://noche/arcade/recursos_propios/hud_metal/rojo.png")
const AMBAR=preload("res://noche/arcade/recursos_propios/hud_metal/ambar.png")
const TIPOGRAFIA=preload("res://noche/tipos/cormorantgaramond.ttf")
const ALMA=Color("#f4dbad")
const SANGRE=Color("#ff715b")
const ORO=Color("#ffd079")
func _init():
 super._init()
 font.base_font=TIPOGRAFIA
 font.variation_embolden=1.1
 font.opentype_features={1819178349:1} # lnum: cifras de altura uniforme
 font.variation_transform=Transform2D.IDENTITY
func altura(w:float,h:float)->float:
 return clampf(minf(w,h)*.135,60.,100.)
func panel(g,r:Rect2,active:bool=false):
 if r.size.x<10. or r.size.y<10.:return
 # Marco nueve cortes: los remaches y cantos no se estiran con la cartela.
 var t=CARTELA.get_size()
 var e=38.
 var b=clampf(minf(r.size.x,r.size.y)*.21,6.,13.)
 var xs=[0.,e,t.x-e,t.x];var ys=[0.,e,t.y-e,t.y]
 var dx=[r.position.x,r.position.x+b,r.end.x-b,r.end.x]
 var dy=[r.position.y,r.position.y+b,r.end.y-b,r.end.y]
 for j in 3:
  for i in 3:
   g.hud.draw_texture_rect_region(CARTELA,Rect2(dx[i],dy[j],dx[i+1]-dx[i],dy[j+1]-dy[j]),Rect2(xs[i],ys[j],xs[i+1]-xs[i],ys[j+1]-ys[j]),Color.WHITE)
 if active:g.hud.draw_line(r.position+Vector2(b,1.),Vector2(r.end.x-b,r.position.y+1.),ORO,1.)
func retrato_tactil(g,r:Rect2,_extra:float):
 var lado=minf(r.size.x,r.size.y)
 if lado<18.:return
 var c=r.get_center()+Vector2(0.,0.)
 var marco=Rect2(c-Vector2.ONE*lado*.5,Vector2.ONE*lado)
 var a=lado*.562
 var frame=indice_cara(g)
 g.hud.draw_texture_rect_region(ROSTROS,Rect2(c-Vector2.ONE*a*.5,Vector2.ONE*a),Rect2((frame%4)*256,(frame/4)*256,256,256))
 g.hud.draw_texture_rect(RETRATO,marco,false)
func medidor(g,x:float,y:float,w:float,h:float,f:float,col:Color):
 if w<10. or h<2.:return
 var pos=Vector2(x,y)
 g.hud.draw_rect(Rect2(pos-Vector2.ONE,Vector2(w+2.,h+2.)),Color("#87725a"))
 g.hud.draw_rect(Rect2(pos,Vector2(w,h)),Color("#151311"))
 var tex=ROJO if col==RED or col==SANGRE else AMBAR
 var t=clampf(f,0.,1.)
 if t>0.:g.hud.draw_texture_rect_region(tex,Rect2(pos,Vector2(w*t,h)),Rect2(Vector2.ZERO,tex.get_size()*Vector2(t,1.)))
 for i in range(1,5):
  g.hud.draw_line(pos+Vector2(w*i/5.,0.),pos+Vector2(w*i/5.,h),Color("#28201d"),1.)
func estado(g,rect:Rect2,hp:bool):
 var col=SANGRE if hp else ORO
 var v=g.hp if hp else g.armour
 panel(g,rect)
 var lado=rect.size.y*.71
 var center=Vector2(rect.position.x+lado*.62,rect.get_center().y)
 g.hud.draw_texture_rect(CORAZON if hp else ESCUDO,Rect2(center-Vector2.ONE*lado*.5,Vector2.ONE*lado),false)
 var x=rect.position.x+lado+6.
 var ancho=rect.end.x-x-8.
 var tag="VIDA" if hp else "ARMADURA"
 var nwidth=rect.size.y*.95
 texto_fino(g,str(v),x+nwidth*.5,rect.position.y+rect.size.y*.72,nwidth,clampi(int(rect.size.y*.69),15,31),col)
 if ancho-nwidth>33.:
  texto_fino(g,tag,x+nwidth+(ancho-nwidth)*.5,rect.position.y+rect.size.y*.38,ancho-nwidth,clampi(int(rect.size.y*.35),10,16),ALMA)
  medidor(g,x+nwidth,rect.position.y+rect.size.y*.50,ancho-nwidth,rect.size.y*.23,float(v)/100.,col)
func celda_tactil(g,r:Rect2,titulo_:String,valor:String,col:Color,icono:Texture2D=null,medida:float=-1.):
 var rect=r.grow(-2.)
 if rect.size.x<10.:return
 if titulo_=="VIDA" or titulo_=="ARMADURA":estado(g,rect,titulo_=="VIDA");return
 panel(g,rect,titulo_=="ARMA")
 var fs=clampi(int(rect.size.y*.25),12,18)
 texto_fino(g,titulo_,rect.get_center().x,rect.position.y+fs+3.,rect.size.x-8.,fs,ALMA)
 var margin=5.
 if icono and rect.size.x>85. and titulo_=="ARMA":
  var tam=icono.get_size()
  tam*=minf(rect.size.y*.42/tam.y,rect.size.x*.25/tam.x)
  g.hud.draw_texture_rect(icono,Rect2(rect.position+Vector2(7.,rect.size.y*.57-tam.y*.5),tam),false)
  margin+=tam.x+5.
 texto_fino(g,valor,rect.position.x+(rect.size.x+margin)*.5,rect.position.y+rect.size.y*.79,rect.size.x-margin-8.,clampi(int(rect.size.y*(.33 if titulo_=="ARMA" else .50)),16,34),ORO if titulo_=="MUNICIÓN" else ALMA)
func superior(g,d,w:float,h:float,mostrar_fps:bool)->float:
 var alto=clampf(h*.058,32.,43.)
 var centro=Rect2(w*.33,3.,w*.34,alto)
 var izquierda=Rect2(8.,3.,w*.32-8.,alto)
 var derecha=Rect2(w*.68,3.,w*.32-8.,alto)
 g.hud.draw_texture_rect(ALA_I,izquierda,false)
 g.hud.draw_texture_rect(ALA_D,derecha,false)
 panel(g,centro)
 var segundos=int(g.sim.timer)
 var f=clampi(int(alto*.50),13,20)
 var wave="OLEADA %02d%s"%[d.ronda," ∞" if d.victoria else "/%d"%d.FINAL_OLA]
 texto_fino(g,wave,centro.position.x+centro.size.x*.24,centro.position.y+alto*.67,centro.size.x*.45,f,SANGRE)
 var skull=minf(alto*1.14,36.)
 g.hud.draw_texture_rect(CALAVERA,Rect2(centro.get_center()-Vector2.ONE*skull*.5,Vector2.ONE*skull),false)
 texto_fino(g,"%d RESTAN"%d.restantes(g.sim),centro.position.x+centro.size.x*.76,centro.position.y+alto*.67,centro.size.x*.44,f,ORO)
 texto_fino(g,"%d CR · %07d PTS · ×%d"%[d.zonas.creditos,d.puntuacion,d.combo],izquierda.get_center().x,izquierda.position.y+alto*.55,izquierda.size.x*.83,f,ALMA)
 texto_fino(g,"%d BAJAS · %02d:%02d%s"%[g.killed,segundos/60,segundos%60," · %d FPS"%Engine.get_frames_per_second() if mostrar_fps else ""],derecha.get_center().x,derecha.position.y+alto*.55,derecha.size.x*.83,f,ALMA)
 return alto+3.
func dibujar(g,d,w:float,h:float,_y:float):
 # Dos islas en las esquinas. Ninguna franja cruza la zona central del arma.
 var a=altura(w,h);var ancho=minf(w*.34,330.)
 var r=Rect2(8.,h-a-6.,ancho,a)
 var cara=Rect2(r.position,Vector2(a,a))
 var rx=r.position.x+a*.88
 var estado_w=ancho-a*.88
 estado(g,Rect2(rx,r.position.y+a*.06,estado_w,a*.43),true)
 estado(g,Rect2(rx,r.position.y+a*.51,estado_w,a*.43),false)
 retrato_tactil(g,cara,0.)
 var arma_w=minf(w*.26,250.)
 var ar=Rect2(w-arma_w-8.,h-a-6.,arma_w,a)
 panel(g,ar)
 texto_fino(g,Arms.ARCADE_NAMES[g.gun],ar.get_center().x,ar.position.y+a*.25,arma_w-16.,clampi(int(a*.23),13,23),ALMA)
 var ico=icono(g,g.gun)
 var offset=0.
 if ico:
  var tam=ico.get_size();tam*=minf(a*.46/tam.y,arma_w*.28/tam.x)
  g.hud.draw_texture_rect(ico,Rect2(ar.position+Vector2(10.,a*.64-tam.y*.5),tam),false)
  offset=tam.x+8.
 texto_fino(g,ammo_text(g),ar.position.x+(arma_w+offset)*.5,ar.position.y+a*.71,arma_w-offset-14.,clampi(int(a*.46),22,42),ORO)
 texto_fino(g,"MUNICIÓN · %d PETARDOS"%g.weapon.get("arcade_granadas",0),ar.get_center().x,ar.end.y-7.,arma_w-12.,clampi(int(a*.14),10,14),ALMA)

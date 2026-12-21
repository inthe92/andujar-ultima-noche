extends RefCounted
# Lenguaje de Historia: marfil, latón, óxido y tinta.
const SERIF=preload("res://noche/tipos/cormorantgaramond.ttf")
const MONO=preload("res://noche/tipos/ibmplexmono.ttf")
const PAPER=Color("eee6d4")
const ASH=Color("b1b5ad")
const BRASS=Color("cfad79")
const RUST=Color("b54e40")
const INK=Color("0a1011ed")
const RULE=Color("c5b28a55")
const MOSS=Color("a7c7b2")
static var mando=false
static var fade:GradientTexture1D

static func entrada(e):
 if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value)>.48):mando=true
 elif e is InputEventMouseButton or (e is InputEventKey and not e.has_meta("mando")) or (e is InputEventMouseMotion and e.relative.length()>3.):mando=false

static func sombra(h,r,vertical=false):
 if not fade:
  fade=GradientTexture1D.new()
  fade.gradient=Gradient.new()
  fade.gradient.colors=PackedColorArray([Color("04060800"),Color("040608ea")])
 h.draw_texture_rect(fade,r,false,Color.WHITE,vertical)

static func texto(h,t,c,pt,color,font=MONO):
 var w=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x
 var pos=(c-Vector2(w*.5,0)).round()
 h.draw_string_outline(font,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,4,Color("020406ef"))
 h.draw_string(font,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,color)

static func rombo(h,c,r,color):
 h.draw_colored_polygon(PackedVector2Array([c+Vector2.UP*r,c+Vector2.RIGHT*r,c+Vector2.DOWN*r,c+Vector2.LEFT*r]),color)

static func regla(h,c,w):
 for s in [-1,1]:h.draw_line(c+Vector2(s*9,0),c+Vector2(s*w,0),RULE,1.)
 rombo(h,c,3,BRASS)

static func tecla(g):
 var h=g.hud
 var c=g.story_view.menu.action_rect(h.size).get_center()
 if not g.touch:
  var m=g.sim.rescue
  var point=Vector3.INF
  if m.step_id==m.VOCES and not g.arsenal:point=m.pistola
  elif g.cajas.near>=0:point=g.cajas.boxes[g.cajas.near].global_position
  if point.is_finite() and g.camera.is_position_in_frustum(point):
   c=g.camera.unproject_position(point)-Vector2(0,47)
   c=c.clamp(Vector2(36,49),h.size-Vector2(36,56))
 var sc=clampf(h.size.y/720.,.88,1.8)
 h.draw_set_transform(c,0.,Vector2.ONE*sc)
 var zero=Vector2.ZERO
 h.draw_circle(zero,19,INK)
 h.draw_arc(zero,17,0,TAU,48,PAPER,1.2,true)
 h.draw_colored_polygon(PackedVector2Array([Vector2(-5,25),Vector2(5,25),Vector2(0,31)]),PAPER)
 texto(h,"+" if g.touch else ("A" if mando else "E"),Vector2(0,7),20,PAPER)
 h.draw_set_transform(zero)

static func salud(hp):
 return MOSS if hp>=65 else (BRASS if hp>=30 else Color("f37a67"))

const PLATA=preload("res://noche/medalla/plata.png")
const MESA=preload("res://noche/medalla/mesa.png")
const PROPS=preload("res://noche/medalla/objetos.png")
const NOGAL=preload("res://noche/medalla/nogal.png")
const BALAS=preload("res://noche/medalla/Balas.png")
const CAJA=preload("res://noche/medalla/Cartuchos.png")
const PISTOLA=Rect2(453,49,1050,727)
const PINCEL=Rect2(543,809,990,141)

static func trazo(h,r):
 h.draw_texture_rect_region(PLATA,r,PINCEL)

static func pieza(h,id,r):
 var tex=PROPS
 var src=Rect2((id%3)*418,floori(id/3.)*418,418,418)
 match id:
  9:
   tex=PLATA
   src=PISTOLA
  10,11,12:
   tex=[NOGAL,BALAS,CAJA][id-10]
   src=Rect2(Vector2.ZERO,tex.get_size())
 var dims=src.size*minf(r.size.x/src.size.x,r.size.y/src.size.y)
 var at=r.get_center()-dims*.5
 # El codo inferior izquierdo de la pistola comparte atlas con la medalla.
 var slices=[Rect2(453,49,1050,390),Rect2(555,439,948,337)] if id==9 else [src]
 for part in slices:
  var dst=Rect2(at+(part.position-src.position)*dims/src.size,part.size*dims/src.size)
  h.draw_texture_rect_region(tex,Rect2(dst.position+Vector2(3,5),dst.size),part,Color("000000aa"))
  h.draw_texture_rect_region(tex,dst,part)

static func medalla(h,c,r,hp=-1,colgada=true):
 var k=r/260.
 h.draw_texture_rect_region(PLATA,Rect2(c+Vector2(-268,-266)*k,Vector2(539,551)*k),Rect2(7,452,539,551))
 if colgada:
  h.draw_texture_rect_region(PLATA,Rect2(c+Vector2(-145,-718)*k,Vector2(250,452)*k),Rect2(130,0,250,452))
 else:
  h.draw_texture_rect_region(PLATA,Rect2(c+Vector2(-145,-380)*k,Vector2(250,114)*k),Rect2(130,338,250,114))
 var damage=clampf((90.-hp)/70.,0.,1.) if hp>=0 else 0.
 if damage>0:
  for side in [1,-1]:
   var line=PackedVector2Array([c,c+Vector2(.23,.18*side)*r,c+Vector2(.34,.14*side)*r,c+Vector2(.68,.55*side)*r])
   h.draw_polyline(line,Color(.06,.018,.01,damage),maxf(1.,r*.029),true)
 if hp>=0:
  h.draw_arc(c,r+4,-PI*.5,PI*1.5,72,Color("090607aa"),3.,true)
  if hp>0:h.draw_arc(c,r+4,-PI*.5,-PI*.5+TAU*hp*.01,72,Color("cf463a"),2.6,true)

static func estado(g):
 var h=g.hud
 var sc=clampf(minf(h.size.x/960.,h.size.y/590.),.72,2.4)
 var w=h.size.x/sc
 var y=h.size.y/sc-45.
 if g.touch:y=105.
 h.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*sc)
 if not g.touch:
  # Banda que se desvanece hacia el centro, independiente de la resolución.
  var floor_rect=Rect2(0,y-62,w,110)
  sombra(h,floor_rect,true)
  for side in [0,w-180]:
   var points=PackedVector2Array([Vector2(side,y-62),Vector2(side+180,y-62),Vector2(side+180,y+48),Vector2(side,y+48)])
   var dark=Color("050608c9")
   var clear=Color("05060800")
   h.draw_polygon(points,PackedColorArray([clear,clear,dark if side else clear,clear if side else dark]))
 var c=Vector2(53,y)
 h.draw_set_transform(c*sc,-.42,Vector2.ONE*sc)
 medalla(h,Vector2.ZERO,23 if g.hp>=30 else 24+sin(g.clock*8.),g.hp,false)
 h.draw_set_transform(Vector2.ZERO,0,Vector2.ONE*sc)
 texto(h,str(g.hp),Vector2(112,y+9),29,PAPER if g.hp>=30 else salud(g.hp),SERIF)
 if g.arsenal!=0:
  var p=g.weapon
  var tubo=g.selected_weapon()==1
  var count=p.tube if tubo else p.mag
  var reserve=maxi(0,g.shells-p.tube) if tubo else p.balas
  var x=w-42
  for i in 2:
   var b=Vector2(x-11+i*10,y-10)
   h.draw_rect(Rect2(b,Vector2(7,19)),Color("692d23") if tubo else Color("896041"))
   h.draw_rect(Rect2(b+Vector2(2,0),Vector2(2,18)),Color("dd9271") if tubo else BRASS)
   if not tubo:h.draw_circle(b+Vector2(3.5,0),3.5,BRASS)
   h.draw_rect(Rect2(b+Vector2(-1,17),Vector2(9,3)),BRASS)
  texto(h,"%02d"%count,Vector2(x-103,y+10),37,PAPER if count else Color("ef7965"),SERIF)
  trazo(h,Rect2(x-129,y+14,52,5))
  h.draw_line(Vector2(x-77,y+10),Vector2(x-65,y-10),BRASS,1.3,true)
  texto(h,"%02d"%reserve,Vector2(x-44,y+8),24,PAPER,SERIF)
 h.draw_set_transform(Vector2.ZERO)

extends RefCounted
# Rows: cordobés, roja, capataz, caballo, policía, Protección Civil,
# peregrino del bastón, turquesa, mantón negro.
const HEIGHT=[1.94,1.78,2.2,2.46,1.95,1.93,1.9,1.8,1.84,1.92,1.98,1.92]
const SIZE=[.39,.35,.55,.63,.43,.42,.4,.36,.38,.44,.44,.4]
const HP=[48,35,102,88,74,56,48,38,45,64,72,57]
const SPEED=[2.04,4.2,1.85,4.3,2.55,3.55,2.24,2.67,3.01,2.36,2.18,2.67]
const BITE=[10,7,17,19,12,10,9,7,9,12,13,11]
const VOICE=[1.,1.43,.68,.54,.91,1.06,.81,1.33,1.57,.77,.84,.93]
const RAMO=0
const MEDALLA=1
const ICONS=preload("res://noche/ofrendas.png")
const FLAGS=preload("res://noche/cofrades.png")
const NEW=preload("res://noche/horda.png")
const ORIGINAL=preload("res://noche/romeros.png")

static func speed(e,dist):
 var v=SPEED[e.k]
 if e.k==3 and dist<10.:v=6.9
 return v*(.24 if e.flash>0 else 1.)

static func projectile(k):
 if k==3:return -1
 return RAMO if k in [1,7,8] else MEDALLA

static func launch(k,start,delta):
 var kind=projectile(k)
 var pace=7.6 if kind==RAMO else 10.1
 var t=delta.length()/pace
 var gravity=2.8 if kind==RAMO else 0.
 return {"kind":kind,"p":start+Vector3.UP*1.22,"v":delta.normalized()*pace+Vector3.UP*(gravity*t*.5),"g":gravity,"life":t+.7}

static func icon():
 var sp=Sprite3D.new()
 sp.texture=ICONS
 sp.region_enabled=true
 sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 sp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 sp.visible=false
 return sp

static func animate(sp,b,camera,clock):
 var w=ICONS.get_width()/2.
 sp.visible=true
 sp.position=b.p
 sp.region_rect=Rect2(b.kind*w,0,w,w)
 sp.pixel_size=(.84 if b.kind==RAMO else .56)/w
 sp.basis=camera.basis*Basis(Vector3.BACK,clock*(4. if b.kind==RAMO else -7.))
 sp.modulate=Color(1.38,1.24,1.21)

static func display_height(k):
 return HEIGHT[k]*(1.47 if k>=9 else 1.)

static func region(k,step):
 if k>=9:
  var bounds=[0,558,1104,1536]
  return Rect2(bounds[k-9],0,bounds[k-8]-bounds[k-9],1024)
 if k<3:return Rect2(k*512,512 if step else 0,512,512)
 return Rect2((k%3)*512,512 if k>=6 else 0,512,512)

static func dress(sp,k,step):
 sp.texture=FLAGS if k>=9 else (ORIGINAL if k<3 else NEW)
 sp.alpha_scissor_threshold=.91 if k>=3 and k<9 else .43
 sp.region_rect=region(k,step)
 sp.flip_h=k>=3 and k<9 and step
 sp.pixel_size=display_height(k)/sp.region_rect.size.y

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
const BALA=2
const DESCARGA=3
const BOLT_CAP=16
const HORSE=3
const POLICE=4
const RESCUE=5
const ATTACK=[MEDALLA,RAMO,MEDALLA,-1,BALA,DESCARGA,MEDALLA,RAMO,RAMO,MEDALLA,MEDALLA,MEDALLA]
const PROJECTILE_DAMAGE=[9,10,12,15]
const PROJECTILE_SPEED=[7.8,10.5,27.0,13.4]
const ICONS=preload("res://noche/ofrendas.png")
const ATTACK_ART=preload("res://noche/ataques.png")
const SANITARIO=preload("res://noche/sanitario.png")
# Normalized anchors on the 1024 × 1536 portrait. The electrodes are at
# (256, 500) and (768, 500). Both the charge and the shot use this height.
const PAD_HEIGHT=1.93*(1.-500./1536.)
const PAD_WIDTH=1.93*1024./1536.
const FLAGS=preload("res://noche/cofrades.png")
const NEW=preload("res://noche/horda.png")
const ORIGINAL=preload("res://noche/romeros.png")

static func speed(e):
 return SPEED[e.k]*(.24 if e.flash>0 else 1.)

static func projectile(k):
 return ATTACK[k]

static func launch(k,start,delta):
 var kind=projectile(k)
 var pace=PROJECTILE_SPEED[kind]
 var t=delta.length()/pace
 var gravity=2.8 if kind==RAMO else 0.
 var muzzle=start+Vector3.UP*muzzle_height(kind)
 var v=delta.normalized()*pace+Vector3.UP*(gravity*t*.5)
 return {"kind":kind,"p":muzzle,"v":v,"g":gravity,"life":minf(4.,t+.42)}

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
 sp.visible=true
 sp.position=b.p
 if b.kind>=BALA:
  sp.texture=ATTACK_ART
  var electric=b.kind==DESCARGA
  var frame=(4+int(clock*16.)%4) if electric else 2
  sp.region_rect=Rect2(frame*64,0,64,64)
  sp.pixel_size=(.86 if electric else .33)/64.
  sp.basis=camera.basis*Basis(Vector3.BACK,clock*2.7 if electric else .17)
  sp.modulate=Color(1.42,1.42,1.48)
 else:
  sp.texture=ICONS
  var w=ICONS.get_width()/2.
  sp.region_rect=Rect2(b.kind*w,0,w,w)
  sp.pixel_size=(.84 if b.kind==RAMO else .56)/w
  sp.basis=camera.basis*Basis(Vector3.BACK,clock*(4. if b.kind==RAMO else -7.))
  sp.modulate=Color(1.38,1.24,1.21)

static func equipment(sp,e,foot,camera,yaw,clock):
 var flash=e.release>0.
 var charge=e.charge>0.
 sp.visible=e.k==POLICE or (e.k==RESCUE and (charge or flash))
 if not sp.visible:return
 sp.texture=ATTACK_ART
 var right=Vector3(cos(yaw),0,sin(yaw))
 if e.k==RESCUE:
  # Same vertical billboard as the body. The coils stay fixed when looking up.
  var frame=(8 if flash else 4)+(int(clock*16.)+e.id)%4
  sp.region_rect=Rect2(frame*128,0,128,64)
  sp.pixel_size=PAD_WIDTH/128.
  sp.basis=Basis(Vector3.UP,-yaw)
  sp.position=foot+Vector3.UP*PAD_HEIGHT+sp.basis.z*.024
  sp.modulate=Color.WHITE
  return
 sp.region_rect=Rect2(64 if flash else 0,0,64,64)
 sp.pixel_size=(.68 if flash else .40)/64.
 var front=(camera.position-foot).normalized()
 sp.position=foot+Vector3.UP*1.10-right*.46+front*.12
 sp.basis=camera.basis
 sp.modulate=Color(1.35,1.35,1.44) if charge or flash else Color.WHITE

static func hit_radius(kind):
 return [.69,.48,.35,.55][kind]

static func muzzle_height(kind):
 return PAD_HEIGHT if kind==DESCARGA else (1.14 if kind==BALA else 1.22)

static func display_height(k):
 return HEIGHT[k]*(1.47 if k>=9 else 1.)

static func region(k,step):
 if k==RESCUE:return Rect2(Vector2.ZERO,SANITARIO.get_size())
 if k>=9:
  var bounds=[0,558,1104,1536]
  return Rect2(bounds[k-9],0,bounds[k-8]-bounds[k-9],1024)
 if k<3:return Rect2(k*512,512 if step else 0,512,512)
 return Rect2((k%3)*512,512 if k>=6 else 0,512,512)

static func dress(sp,k,step):
 sp.texture=SANITARIO if k==RESCUE else (FLAGS if k>=9 else (ORIGINAL if k<3 else NEW))
 sp.alpha_scissor_threshold=.91 if k>=3 and k<9 else .43
 sp.region_rect=region(k,step)
 sp.flip_h=k>=3 and k<9 and step
 sp.pixel_size=display_height(k)/sp.region_rect.size.y

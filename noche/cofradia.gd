extends RefCounted
# Rows: cordobés, roja, capataz, caballo, policía, Protección Civil,
# peregrino del bastón, turquesa, mantón negro.
const HEIGHT=[1.94,1.78,2.2,2.46,1.95,1.93,1.9,1.8,1.84,1.92,1.98,1.92,.60]
const SIZE=[.39,.35,.55,.63,.43,.42,.4,.36,.38,.44,.44,.4,.31]
const HP=[48,35,102,88,74,56,48,38,45,64,72,57,18]
const SPEED=[2.04,4.2,1.85,4.3,2.55,3.55,2.24,2.67,3.01,2.36,2.18,2.67,6.8]
const BITE=[10,7,17,19,12,10,9,7,9,12,13,11,5]
const VOICE=[1.,1.43,.68,.54,.91,1.06,.81,1.33,1.57,.77,.84,.93,1.95]
const RAMO=0
const MEDALLA=1
const BALA=2
const DESCARGA=3
const BOLT_CAP=16
const Fauna=preload("res://noche/fauna.gd")
const ArteRomero=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
const Ritual=preload("res://noche/arcade/proyectiles_rituales.gd")
const BIRD=Fauna.BIRD
const HORSE=3
const POLICE=4
const RESCUE=5

# Independent roll for each human zombie. 0 = health, 1 = shells.
static func loot_kind(kind,random):
 if kind in [BIRD,HORSE] or random.randi_range(1,3)!=1:return -1
 return random.randi_range(0,1)

const ATTACK=[MEDALLA,RAMO,MEDALLA,-1,BALA,DESCARGA,MEDALLA,RAMO,RAMO,MEDALLA,MEDALLA,MEDALLA,-1]
const PROJECTILE_DAMAGE=[9,10,12,15,12,16,20]
const PROJECTILE_SPEED=[7.8,10.5,27.0,13.4,9.,11.,13.]
static var ICONS:Texture2D:
 get:
  if ICONS==null:ICONS=load("res://noche/ofrendas.png")
  return ICONS
const ATTACK_ART=preload("res://noche/ataques.png")
const OFFICER=preload("res://noche/policia.png")
# Six poses with the pistol in the right hand. One 418 × 627 cell per pose.
enum Pose { DOWN, RAISE, AIM, FIRE, MAG_OUT, MAG_IN }
const GUN_HEIGHT=1.95*(1.-108./627.)
const GUN_SIDE=1.95*(209.-165.)/627.
static var SANITARIO:Texture2D:
 get:
  if SANITARIO==null:SANITARIO=load("res://noche/sanitario.png")
  return SANITARIO
# Normalized anchors on the 1024 × 1536 portrait. The electrodes are at
# (256, 500) and (768, 500). Both the charge and the shot use this height.
const PAD_HEIGHT=1.93*(1.-500./1536.)
const PAD_WIDTH=1.93*1024./1536.
static var FLAGS:Texture2D:
 get:
  if FLAGS==null:FLAGS=load("res://noche/cofrades.png")
  return FLAGS
static var NEW:Texture2D:
 get:
  if NEW==null:NEW=load("res://noche/horda.png")
  return NEW
static var ORIGINAL:Texture2D:
 get:
  if ORIGINAL==null:ORIGINAL=load("res://noche/romeros.png")
  return ORIGINAL

static func speed(e):
 return e.get("brutal_velocidad",SPEED[e.k])*(.24 if e.flash>0 else 1.)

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

static func aimed_shot(e,foot):
 var kind=projectile(e.k)
 var start=foot
 if kind==BALA:
  e.rounds-=1
  # Offset towards the shooter's right hand using the locked target.
  var right=(e.aim-foot).cross(Vector3.UP).normalized()
  start+=right*GUN_SIDE
 return launch(e.k,start,e.aim-start-Vector3.UP*muzzle_height(kind))

static func icon():
 var sp=Sprite3D.new()
 sp.region_enabled=true
 sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
 sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 sp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 sp.visible=false
 return sp

static var DEMON_ORBS:Dictionary={}
static func demon_orb(k:int)->Texture2D:
 if DEMON_ORBS.has(k):return DEMON_ORBS[k]
 var im=Image.create(24,24,false,Image.FORMAT_RGBA8)
 var color=Color("#ff712e") if k==4 else (Color("#77ff58") if k==5 else Color("#ffcf6a"))
 for y in 24:
  for x in 24:
   var r=Vector2(x-11.5,y-11.5).length()/11.5
   if r>1.:continue
   im.set_pixel(x,y,Color(color.lerp(Color("#fff4d1"),maxf(0.,1.-r*1.6)),1. if r<.86 else .65))
 DEMON_ORBS[k]=ImageTexture.create_from_image(im)
 return DEMON_ORBS[k]

static func animate(sp,b,camera,clock):
 if b.has("arte_proyectil") or sp.has_meta("ritual"):
  if Ritual.vuelo(sp,b,camera,clock):return
 sp.visible=true
 sp.position=b.p
 if b.kind>=4:
  sp.texture=demon_orb(b.kind);sp.region_rect=Rect2(0,0,24,24);sp.pixel_size=(.62 if b.kind==6 else .53)/24.
  sp.basis=camera.basis*Basis(Vector3.BACK,clock*5.)
  sp.modulate=Color.WHITE
 elif b.kind>=BALA:
  sp.texture=ATTACK_ART
  var electric=b.kind==DESCARGA
  var frame=(4+int(clock*16.)%4) if electric else 2
  sp.region_rect=Rect2(frame*64,0,64,64)
  sp.pixel_size=(.86 if electric else .33)/64.
  sp.basis=camera.basis*Basis(Vector3.BACK,clock*2.7 if electric else .17)
  sp.modulate=Color(1.42,1.42,1.48)
 elif b.kind==MEDALLA and b.has("owner") and ArteRomero.textura(ArteRomero.OBJETOS):
  sp.texture=ArteRomero.textura(ArteRomero.OBJETOS)
  sp.region_rect=ArteRomero.region(ArteRomero.MEDALLA+posmod(int(b.owner),3))
  sp.pixel_size=.58/float(ArteRomero.C)
  sp.basis=camera.basis*Basis(Vector3.BACK,-clock*7.)
  sp.modulate=Color(1.38,1.24,1.21)
 else:
  sp.texture=ICONS
  var w=ICONS.get_width()/2.
  sp.region_rect=Rect2(b.kind*w,0,w,w)
  sp.pixel_size=(.84 if b.kind==RAMO else .56)/w
  sp.basis=camera.basis*Basis(Vector3.BACK,clock*(4. if b.kind==RAMO else -7.))
  sp.modulate=Color(1.38,1.24,1.21)

static func equipment(sp,e,foot,yaw,clock,visual_scale):
 var flash=e.release>0.
 sp.visible=e.k==RESCUE and (e.charge>0. or flash)
 if not sp.visible:return
 sp.texture=ATTACK_ART
 # Same vertical billboard as the body. The coils stay fixed when looking up.
 var frame=(8 if flash else 4)+(int(clock*16.)+e.id)%4
 sp.region_rect=Rect2(frame*128,0,128,64)
 sp.pixel_size=PAD_WIDTH*visual_scale/128.
 sp.basis=Basis(Vector3.UP,-yaw)
 sp.position=foot+Vector3.UP*PAD_HEIGHT*visual_scale+sp.basis.z*.024
 sp.modulate=Color.WHITE

static func hit_radius(kind):
 return [.69,.48,.35,.55,.44,.49,.55][kind]

static func muzzle_height(kind):
 return PAD_HEIGHT if kind==DESCARGA else (GUN_HEIGHT if kind==BALA else 1.22)

static func display_height(k):
 return HEIGHT[k]*(1.47 if k>=9 and k<BIRD else 1.)

static func region(k,step,pose=Pose.DOWN):
 if k==BIRD:return Rect2(0,955,305,290)
 if k==POLICE:return Rect2((pose%3)*418,(pose/3)*627,418,627)
 if k==RESCUE:return Rect2(Vector2.ZERO,SANITARIO.get_size())
 if k>=9:
  var bounds=[0,558,1104,1536]
  return Rect2(bounds[k-9],0,bounds[k-8]-bounds[k-9],1024)
 if k<3:return Rect2(k*512,512 if step else 0,512,512)
 return Rect2((k%3)*512,512 if k>=6 else 0,512,512)

static func dress(sp,k,step,pose=Pose.DOWN,phase=0.,visual_scale=1.):
 if k==BIRD:
  var frame=int(phase)%4
  sp.texture=Fauna.ART
  sp.region_rect=Rect2([0,310,646,953][frame],955,[306,329,301,309][frame],290)
  sp.flip_h=false
  sp.alpha_scissor_threshold=.46
  sp.pixel_size=.00265*visual_scale
  return
 if k==POLICE:sp.texture=OFFICER
 elif k==RESCUE:sp.texture=SANITARIO
 elif k>=9:sp.texture=FLAGS
 else:sp.texture=ORIGINAL if k<3 else NEW
 sp.alpha_scissor_threshold=.91 if k>=3 and k<9 and k!=POLICE else .43
 sp.region_rect=region(k,step,pose)
 sp.flip_h=k>=3 and k<9 and k!=POLICE and step
 sp.pixel_size=display_height(k)*visual_scale/sp.region_rect.size.y

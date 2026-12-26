extends RefCounted
## Conducir la carreta: subido se ve desde atrás, se lleva con el movimiento y se
## apunta el cañón con la mirada. La carreta encaja los golpes. Se baja saltando.
const UP=Vector3.UP
const Suave=preload("res://noche/arcade/suavizado.gd")
const PUESTO=Vector2(.75,-.72) # dónde va de pie: (adelante, al lado)
const CORRE=3.4 # m/s cuesta arriba
const ATRAS=-2.4
const DE_LADO=3.6
const LADO_MAX=2.6 # más allá están las peñas y los muretes
const SOLTURA=7. # lo que puede pasar de la parada, para embestir
const CADENCIA=.5
const EMBESTIDA=6.2 # llega a un jefe caído en la cuneta
const BAJADA=.42
const CELDA=Vector2(256,288) # ocho_direcciones.png: ver remate_tercera.gd
const PIE=Vector2(108,278)
const PIXEL=1.86/250.
const PUNTOS=64
var c # la carreta
var activo:=false
var mando:=Vector2.ZERO
var gatillo:=false
var vel:=0.
var vel_lado:=0.
var lado:=0.
var lado_previo:=0.
var bajando:=0.
var hacia:=1.
var visto:=false
var remate:=false # hay un jefe esperando la embestida
var vista:=0. # 0, tus ojos; 1, desde atrás
var reloj_vista:=-1.
var giro:=0. # hacia dónde mira la cámara
var heroe:Sprite3D
var guia:MultiMeshInstance3D

func reiniciar():activo=false;mando=Vector2.ZERO;gatillo=false;vel=0.;vel_lado=0.;lado=0.;lado_previo=0.;bajando=0.;visto=false;remate=false;vista=0.;reloj_vista=-1.
func puesto()->Vector3:
 var q:Vector3=c.centro+c.dir*PUESTO.x+Vector3(-c.dir.z,0,c.dir.x)*PUESTO.y;q.y=c.l.cota(q.x,q.z)+c.ALTO;return q
# Se queda con los mandos mientras conduces; el resto del juego recibe a alguien quieto.
func entrada(p,input:Dictionary,dt:float)->Dictionary:
 if bajando>0.:
  bajando-=dt;var r:Vector3=Vector3(-c.dir.z,0,c.dir.x)*hacia;p.v=r*7.;input=input.duplicate()
  var a:float=input.dir.x;input.axes=Vector2(r.x*cos(a)+r.z*sin(a),-(r.x*sin(a)-r.z*cos(a)));input.jump=false;return input
 if not activo:return input
 mando=input.axes.limit_length(1.);gatillo=input.fire
 var limpio=input.duplicate();limpio.axes=Vector2.ZERO;limpio.fire=false
 for k in ["jump","reload"]:limpio[k]=false
 for k in ["kick","roll","esquive","shield","grenade","ads"]:limpio.erase(k)
 if input.jump:
  activo=false;gatillo=false;bajando=BAJADA;hacia=signf(mando.x) if absf(mando.x)>.3 else (1. if lado<=0. else -1.);p.vy=6.2;p.safe=maxf(p.safe,.5)
 return limpio
func actualizar(sim,d,p,dt:float):
 lado_previo=lado;remate=false
 var arriba:bool=c.montado(p.p)
 if activo and (c.rota or p.hp<=0 or not arriba):activo=false;gatillo=false
 elif not activo and arriba and bajando<=0. and p.vy<=0. and not c.rota and p.hp>0 and not d.toma():
  activo=true
  if not visto:visto=true;d.anuncio="CONDUCES LA CARRETA  ·  SALTA PARA BAJAR";d.aviso=3.
 if not activo:vel=0.;vel_lado=move_toward(vel_lado,0.,dt*12.);return
 vel_lado=move_toward(vel_lado,mando.x*DE_LADO,dt*14.)
 lado=clampf(lado+vel_lado*dt,-LADO_MAX,LADO_MAX)
 # Los demonios delante la frenan, no la clavan: se les pasa por encima.
 var quiere:float=-mando.y*(CORRE if mando.y<0. else -ATRAS)
 if quiere>0.:quiere*=maxf(.4,1.-.15*c.atasco)
 vel=move_toward(vel,quiere,dt*(9. if absf(quiere)<absf(vel) else 5.))
 if gatillo:c.canonazo(sim,p)
 # Embestir es el remate de la carreta: a un jefe aturdido se le pasa por encima.
 var jefe=d.jefe(sim)
 if jefe!=null and d.acciones.es_rematable(jefe) and mando.length()>.5 and Vector2(jefe.p.x-c.centro.x,jefe.p.z-c.centro.z).length()<EMBESTIDA:
  d.resaca.dano(sim,d,p,jefe,jefe.life+1.,-1,true)
  if jefe.life<=0.:d.acciones.remates+=1;d.anuncio="¡ARROLLADO!";d.aviso=1.8;c.sonidos.append(["descarga",-3.,.55])
# Un jefe aturdido abre paso hasta él: se le remata embistiendo.
func tope(sim,d)->float:
 var jefe=d.jefe(sim);remate=activo and jefe!=null and d.acciones.es_rematable(jefe)
 return minf(c.l.largo-5.,maxf(c.tope(d.ronda)+SOLTURA,c.l.de(jefe.p).x if remate else 0.))
# Después de mover la carreta: sigues en tu sitio.
func sujetar(p):
 if activo:p.p=puesto();p.v=Vector3.ZERO;p.vy=0.
# Conduciendo, los golpes se los lleva ella.
func encaja(p,dmg:int)->bool:
 if not activo or not is_same(p,c.guia):return false
 c.vida-=dmg*.8;c.golpe=1.;return true

# --- Vista ------------------------------------------------------------------------------
func camara(g):
 var paso=clampf(g.clock-reloj_vista,0.,.1) if reloj_vista>=0. else 0.;reloj_vista=g.clock
 vista=move_toward(vista,1. if activo else 0.,paso*2.6)
 if vista<=0. or g.state!="play" or g.map or g.sim.arcade.toma():return
 var t:Transform3D=c.caja_en(Suave.tramo);var k=smoothstep(0.,1.,vista);var alto:bool=g.hud.size.y>g.hud.size.x
 # Va detrás de la carreta y acompaña a medias al cañón: así no se mete en el monte.
 var recto:float=atan2(c.dir.x,-c.dir.z);var pide:float=recto+clampf(angle_difference(recto,g.yaw)*.45,-.55,.55)
 giro=pide if vista<.1 else lerp_angle(giro,pide,1.-exp(-paso*6.))
 var f=Vector3(sin(giro),0,-cos(giro));var eje=t.origin+UP*2.3
 var lejos=9.6 if alto else 8.4
 var ojo=eje-f*lejos+UP*(4.4-clampf(g.pitch,-.4,.5)*2.6)
 ojo.y=maxf(ojo.y,c.l.pisa(ojo.x,ojo.z,ojo.y+20.)+1.2)
 var mira=eje+f*(9.+clampf(g.pitch,-.4,.5)*10.)-UP*1.6
 var lejana=Transform3D(Basis.IDENTITY,ojo).looking_at(mira,UP);var base:Transform3D=g.camera.global_transform
 g.camera.global_transform=Transform3D(Basis(base.basis.get_rotation_quaternion().slerp(lejana.basis.get_rotation_quaternion(),k)),base.origin.lerp(ojo,k))
 g.camera.fov=lerpf(g.camera.fov,82. if alto else 66.,k)
func montar(raiz:Node3D):
 heroe=Sprite3D.new();heroe.name="Cochero";heroe.texture=load("res://noche/arcade/recursos_propios/remate_protagonista/ocho_direcciones.png")
 heroe.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y;heroe.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD;heroe.alpha_scissor_threshold=.4;heroe.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 heroe.modulate=Color(1.5,1.55,1.5);heroe.region_enabled=true;heroe.pixel_size=PIXEL;heroe.offset=Vector2(CELDA.x*.5-PIE.x,PIE.y-CELDA.y*.5);heroe.hide();raiz.add_child(heroe)
 var q=CylinderMesh.new();q.top_radius=.15;q.bottom_radius=.15;q.height=.02;q.radial_segments=12;q.rings=0;q.cap_bottom=false
 guia=c.multitud(q,true,PUNTOS);guia.name="Guia"
func render(g):
 var se_ve=vista>.35;heroe.visible=se_ve;guia.visible=activo and se_ve
 if not se_ve:return
 var t:Transform3D=c.caja_en(Suave.tramo)
 heroe.position=t*Vector3(PUESTO.x,c.ALTO,PUESTO.y) if activo else g.pos
 var v=g.camera.global_position-heroe.position;var ang=Vector2(sin(g.yaw),-cos(g.yaw)).angle_to(Vector2(v.x,v.z))
 var n=posmod(-roundi(ang/(TAU/8.)),8);heroe.region_rect=Rect2(Vector2(n%4,n/4)*CELDA,CELDA)
 if guia.visible:trazar(g)
# Por dónde irá la bola, con sus tres primeros rebotes.
func trazar(g):
 var f=Vector3(sin(g.yaw),0,-cos(g.yaw));var q:Vector3=c.boca(f);var mm=guia.multimesh;var i=0;var n=0;var andado=-2.4;var corre=fmod(g.clock*3.,.9)
 for k in 190:
  var r:Vector3=q+f*.26;r.y=c.l.pisa(r.x,r.z,q.y-.3)+.7
  var choca:Vector3=c.l.choque(r,.2)
  if choca!=Vector3.ZERO:
   if f.dot(choca)<0.:f=f.bounce(choca);n+=1
   q+=choca*.06
   if n>3:break
   continue
  q=r;andado+=.26
  if andado<.9:continue
  andado-=.9
  if i>=PUNTOS:break
  var e=(1. if n==0 else .8)*(1.-i/float(PUNTOS)*.5)
  mm.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*e),q+f*corre-UP*.42));mm.set_instance_color(i,Color(c.TIPOS[c.tipo][1],(.75-.16*n)*(1.-i/float(PUNTOS)*.6)));i+=1
 mm.visible_instance_count=i

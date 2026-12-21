extends Node3D
# Solo Historia. La simulación resuelve impactos incluso fuera de la vista.
const Clan=preload("res://noche/cofradia.gd")
const Ataque=preload("res://noche/infectados/mordisco.gd")
const Agente=preload("res://noche/infectados/agente_3d.gd")
const INES=-1
var modelo:Node3D
var huesos:Skeleton3D
var indices={}
var sombra:MeshInstance3D
var caido=false
var previo=-1
var vuelco=1.
var tipo
var destello:MeshInstance3D
var arco:Sprite3D
var ultimo=Vector3.ZERO
var marcha
var charla=0.
var transicion=[]
var ultimo_t=-1.

func preparar(k,g):
 tipo=k
 var nombre="Cofrade"
 match k:
  INES:nombre="Ines"
  Clan.BIRD:nombre="Paloma"
  Clan.RESCUE:nombre="Sanitario"
  Clan.POLICE:nombre="Policia"
 modelo=load("res://noche/infectados/reparto/"+nombre+".glb").instantiate()
 # De la suela a la coronilla en reposo, sin contar la campanilla.
 if nombre=="Cofrade":
  modelo.scale=Vector3.ONE*(Ataque.ALTURA_COFRADE/1.697)
  modelo.position.y=.007*modelo.scale.y
 add_child(modelo)
 huesos=modelo.get_node("Skeleton3D")
 for i in huesos.get_bone_count():indices[huesos.get_bone_name(i)]=i
 var mesh=huesos.get_child(0)
 Agente.iluminar(mesh,null,1.3)
 mesh.visibility_range_end=46.
 if k not in [Clan.BIRD,INES]:
  marcha=preload("res://noche/infectados/reparto/marcha.gd").new(huesos,indices)
 if k!=Clan.BIRD:
  sombra=MeshInstance3D.new()
  sombra.mesh=g.sprites[0][1].mesh
  sombra.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  sombra.position.y=.045
  sombra.scale=Vector3(.78,1.,.64)*modelo.scale.x
  add_child(sombra)
 if k==Clan.RESCUE:
  # La marca de carga viaja con la mano derecha incluso al girar.
  var mano=BoneAttachment3D.new()
  huesos.add_child(mano)
  mano.bone_name="AntebrazoD"
  destello=MeshInstance3D.new()
  mano.add_child(destello)
  destello.position=Vector3(-.09,-.205,.217)
  destello.mesh=SphereMesh.new()
  destello.mesh.radius=.059
  destello.mesh.height=.118
  destello.mesh.radial_segments=8
  destello.mesh.rings=4
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.albedo_color=Color(1.25,2.4,3.8)
  destello.material_override=mat
  destello.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  destello.hide()
  arco=Clan.icon()
  arco.billboard=BaseMaterial3D.BILLBOARD_ENABLED
  arco.position=destello.position
  arco.texture=Clan.ATTACK_ART
  arco.alpha_cut=SpriteBase3D.ALPHA_CUT_DISABLED
  arco.modulate=Color(1.6,2.,2.8)
  mano.add_child(arco)

func posar(nombre,x,y=0.,z=0.):
 huesos.set_bone_pose_rotation(indices[nombre],Quaternion.from_euler(Vector3(x,y,z)*(PI/180.)))

func hablar(g,dt,dialogo):
 var dir=g.pos-position
 if dir.length_squared()>.01:
  rotation.y=atan2(dir.x,dir.z)
 charla+=dt
 var gesto=sin(charla*7.1) if dialogo else 0.
 posar("Pecho",1.3*sin(2.4*charla)+gesto,1.7*sin(charla))
 posar("Cabeza",-4.+3.8*gesto+1.6*sin(charla*2.),5.*sin(charla*1.6),2.+gesto)

func volar(e):
 var d=e.p-ultimo
 if ultimo!=Vector3.ZERO and d.length_squared()>.000001:
  rotation.y=atan2(d.x,d.z)
  modelo.rotation.x=clampf(-atan2(d.y,Vector2(d.x,d.z).length()),-.44,.64)
 ultimo=e.p
 var ataque=e.awake and e.delay<=0.
 var fase=2.*e.phase
 for s in [-1,1]:
  var lado="D" if s<0 else "I"
  posar("Ala"+lado,0.,0.,s*((29. if ataque else 45.)*sin(fase)+8.))
  posar("Plumas"+lado,0.,0.,s*25.*sin(fase-.86))
 posar("Cabeza",20. if ataque else 3.*cos(fase))

func policia(g,e,paso):
 var a=e.mordisco
 var u=a.fraccion()
 var alzar=0.
 var morder=0.
 var dolor=0.
 if previo!=a.estado and not g.muted and not g.automatic:
  if a.estado==Ataque.MORDISCO:g.audio("impacto",-10.,.76)
 previo=a.estado
 match a.estado:
  Ataque.AVISO:alzar=smoothstep(.0,.85,u)
  Ataque.EMBESTIDA:alzar=1.
  Ataque.AGARRE:
   alzar=1.
   morder=smoothstep(.0,.9,u)
  Ataque.MORDISCO:
   alzar=1.
   morder=1.-u*.5
  Ataque.RECUPERAR:
   alzar=1.-smoothstep(.0,.62,u)
  Ataque.HERIDO:dolor=sin(PI*sqrt(u))
 var aviso=alzar if a.estado==Ataque.AVISO else 0.
 var reposo=1.-alzar
 var respiracion=sin(g.sim.timer*2.7+e.id)
 var correr=marcha.carrera*reposo
 posar("Pecho",10.*correr-9.*aviso+8.*morder-17.*dolor+2.*respiracion,12.*paso+15.*dolor,-6.*marcha.balanceo-3.*reposo)
 posar("Cabeza",-11.*correr-6.*alzar+14.*morder-18.*dolor+2.*respiracion,-7.*marcha.vaiven,11.*morder+7.*reposo+3.*marcha.balanceo)
 for s in [-1,1]:
  var lado="D" if s<0 else "I"
  var caida=31. if s<0 else 20.
  posar("Brazo"+lado,(s*(20.+18.*correr)*paso+respiracion*3.-10.*correr)*reposo-49.*alzar+12.*morder,-s*23.*alzar,-s*caida*reposo)
  posar("Antebrazo"+lado,-29.*correr-16.*alzar-17.*morder-8.*absf(paso),-s*14.*alzar,s*8.*reposo)
 modelo.position.z=-.18*alzar

func sanitario(e,paso,t):
 var a=e.mordisco
 var u=a.fraccion()
 var carga=smoothstep(.0,.8,u) if a.estado==Ataque.AVISO else 0.
 var salto=smoothstep(0.,.46,u) if a.estado==Ataque.EMBESTIDA else 0.
 if a.estado==Ataque.EMBESTIDA:carga=1.-salto
 var contacto=a.estado==Ataque.DESCARGA
 if contacto:salto=1.
 if a.estado==Ataque.RECUPERAR:salto=1.-smoothstep(.0,.46,u)
 var dolor=sin(PI*sqrt(u)) if a.estado==Ataque.HERIDO else 0.
 var libre=1.-carga-salto
 var pulso=sin(t*57.) if contacto else 0.
 posar("Pecho",2.-13.*carga+7.*salto-14.*dolor+pulso,10.*paso*libre-17.*carga+17.*salto,-4.*marcha.balanceo)
 posar("Cabeza",-4.-7.*salto+3.*pulso,13.*carga-11.*salto-6.*marcha.vaiven,-5.)
 posar("BrazoD",-15.*paso*libre-46.*carga-29.*salto,22.*salto,26.*libre-5.*carga)
 posar("AntebrazoD",-29.*carga-8.*salto,12.*carga+23.*salto)
 posar("BrazoI",8.*paso-6.*carga+8.*salto,0.,-13.-3.*carga)
 posar("AntebrazoI",-3.*marcha.vaiven)
 destello.visible=a.estado in [Ataque.AVISO,Ataque.EMBESTIDA,Ataque.DESCARGA]
 destello.scale=Vector3.ONE*(.36+.56*carga+.32*salto+.11*sin(26.*t))
 arco.visible=destello.visible
 arco.pixel_size=(.62 if contacto else .34)/128.
 arco.region_rect=Rect2(((8 if contacto else 4)+int(t*22.)%4)*128,0,128,64)

# El hombro y el codo alcanzan la muñeca sin estirar la malla.
# ManoI incluye tanto el puño cerrado como el asta y la campanilla.
func empunar(objetivo,inclinacion):
 var brazo=indices.BrazoI
 var codo=indices.AntebrazoI
 var mano=indices.ManoI
 var torso=huesos.get_bone_global_pose(indices.Pecho)
 var hombro=torso*huesos.get_bone_rest(brazo).origin
 var superior=huesos.get_bone_rest(codo).origin
 var inferior=huesos.get_bone_rest(mano).origin
 var delta=objetivo-hombro
 var eje=delta.normalized()
 var d=clampf(delta.length(),.13,superior.length()+inferior.length()-.001)
 var a=(superior.length_squared()-inferior.length_squared()+d*d)/(2.*d)
 var exterior=Vector3(.66,-1.,-.66).slide(eje).normalized()
 var medio=eje*a+exterior*sqrt(maxf(0.,superior.length_squared()-a*a))
 var q1=Quaternion(superior.normalized(),medio.normalized())
 var q2=Quaternion(inferior.normalized(),(eje*d-medio).normalized())
 huesos.set_bone_pose_rotation(brazo,torso.basis.get_rotation_quaternion().inverse()*q1)
 huesos.set_bone_pose_rotation(codo,q1.inverse()*q2)
 huesos.set_bone_pose_rotation(mano,q2.inverse()*inclinacion)

func cofrade(g,e,paso):
 var a=e.mordisco
 var u=a.fraccion()
 var listo=0.
 var extension=0.
 var dolor=0.
 match a.estado:
  Ataque.AVISO:listo=smoothstep(.04,.94,u)
  Ataque.ESTOCADA:
   listo=1.
   extension=smoothstep(.0,.34,u)*(1.-smoothstep(.48,1.,u))
  Ataque.RECUPERAR:listo=1.-smoothstep(0.,.48,u)
  Ataque.HERIDO:dolor=sin(PI*sqrt(u))
 if a.estado==Ataque.ESTOCADA and previo!=a.estado and not g.muted:g.audio("salto",-17.,.65)
 previo=a.estado
 var aire=sin(g.sim.timer*2.+e.id)
 posar("Pecho",3.+aire-9.*listo+20.*extension-18.*dolor,10.*paso+19.*listo-44.*extension,2.-4.*marcha.balanceo)
 posar("Cabeza",-4.-7.*extension,-6.*marcha.vaiven-14.*listo+28.*extension,-5.+3.*aire)
 posar("BrazoD",-17.*paso+23.*extension,9.*listo,31.-12.*listo)
 posar("AntebrazoD",-9.-8.*paso)
 var agarre=Vector3(.43+.024*paso,1.10+.024*marcha.balanceo,.23-.1*paso)
 agarre=agarre.lerp(Vector3(.46,1.23,.04),listo).lerp(Vector3(.14,1.23,.73),extension)
 var angulo=lerpf(.18+.05*paso,1.39,listo)+.26*extension
 var orientacion=Quaternion(Vector3.UP,-.14*listo)*Quaternion(Vector3.RIGHT,angulo)
 empunar(agarre,orientacion)

func actualizar(g,e):
 if caido:return
 position=e.p
 if e.life<=0:
  caer(e,g)
  return
 visible=position.distance_squared_to(g.pos)<46.*46.
 if not visible:return
 if tipo==Clan.BIRD:
  volar(e)
  return
 var cara=e.mordisco.rumbo
 rotation.y=atan2(cara.x,cara.z)
 var dt=g.sim.timer-ultimo_t
 ultimo_t=g.sim.timer
 var izquierda=marcha.ciclo>=.5
 var paso=marcha.avanzar(self,e,g.sim.timer)
 if izquierda!=(marcha.ciclo>=.5) and marcha.peso>.45 and dt>0. and dt<.15:
  g.story_view.voces.pisar(g,e,not izquierda)
 if tipo==Clan.POLICE:policia(g,e,paso)
 elif tipo==Clan.RESCUE:sanitario(e,paso,g.sim.timer)
 else:cofrade(g,e,paso)
 # Amortiguar cambios de pose, con respuesta rápida al impacto y sin retrasar la punta del bastón.
 var duracion=.028 if e.mordisco.estado in [Ataque.HERIDO,Ataque.EMBESTIDA,Ataque.MORDISCO] else .055
 var peso=1. if dt<0. or dt>.18 or tipo in [9,10,11] else 1.-exp(-dt/duracion)
 if transicion.is_empty():
  for parte in ["Pecho","Cabeza","BrazoI","BrazoD","AntebrazoI","AntebrazoD"]:
   var idx=indices[parte]
   transicion.append([idx,huesos.get_bone_pose_rotation(idx)])
 for par in transicion:
  var rot=huesos.get_bone_pose_rotation(par[0])
  if par[0]==indices.Cabeza:rot=Quaternion(Vector3.UP,deg_to_rad(marcha.giro_cabeza))*rot
  par[1]=par[1].slerp(rot,peso)
  huesos.set_bone_pose_rotation(par[0],par[1])

func caer(e,g,fin=false):
 if caido:return
 visible=true
 var u=1. if fin else clampf(1.-e.dead/.66,0.,1.)
 if previo!=-2:
  previo=-2
  huesos.reset_bone_poses()
  if destello:destello.hide()
  if arco:arco.hide()
  if g.district.blocked(e.p-global_basis.z*.85,.23):vuelco=-1.
 if tipo==Clan.BIRD:
  position.y=maxf(.028,e.p.y-4.1*u*u)
  modelo.rotation.x=-1.24*u
  modelo.position.y=.11*u
  posar("AlaD",0,0,-55.*u)
  posar("AlaI",0,0,55.*u)
 else:
  var t=smoothstep(.03,.94,u)
  modelo.rotation.x=-vuelco*t*PI*.5
  modelo.position=Vector3(0,.18*t+.08*sin(PI*t),.78*vuelco*t)*modelo.scale.x
  if tipo==Clan.POLICE and vuelco>0.:
   preload("res://noche/suministros/agente_caido.gd").aplicar(huesos,t)
   modelo.position.y+=.072*t
 caido=u>=1.

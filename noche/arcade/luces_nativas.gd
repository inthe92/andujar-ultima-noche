extends RefCounted
# Luces y acabado de la edición nativa (Forward+). Un solo pase sobre la imagen
# ya dibujada: ni luces del motor, ni sombras, ni materiales nuevos en la ciudad.
# Web, Android y Compatibility no cargan nada de esto.
const Suave=preload("res://noche/arcade/suavizado.gd")
const Llamas=preload("res://noche/arcade/lanzallamas.gd")
const Efectos=preload("res://noche/arcade/efectos_graficos.gd")
const Arms=preload("res://noche/armas.gd")
const Cielo=preload("res://noche/arcade/cielo_capas.gd")
const Rayos=preload("res://noche/arcade/rayos_pc.gd")
const Volumen=preload("res://noche/arcade/volumen_pc.gd")
const CAP=32
const SOMBRAS=[0,0,0,0,3,7] # cuántas luces la arrojan: las que más pesan
const LEJOS=44.
const FUEGO=Color(1.,.43,.13)
const FAROL=Color(1.,.60,.27)
const AZUL=Color(.20,.52,1.)
const ROJO=Color(1.,.12,.07)
const FOGONAZO=Color(1.,.72,.38)
# Color medio de cada fila de la hoja de proyectiles, medido en el propio arte.
const PROYECTIL=[Color(1,.62,.35),Color(1,.65,.37),Color(1,.54,.84),Color(.93,1,.45),Color(1,.64,.41),Color(1,.36,.33),Color(1,.63,.42),Color(1,.68,.47),Color(1,.56,.51),Color(1,.64,.43),Color(1,.65,.43),Color(1,.76,.36)]
var nivel=3 # 0 nada, 1 resplandor, 2 luces cercanas, 3 suelo mojado, bruma y ascuas, 4 sombras y reflejos, 5 ULTRA (PC)
var pase:MeshInstance3D
var mat:ShaderMaterial
var acabado:ColorRect
var final:ShaderMaterial
var fijas:Array=[]
var vistas:Array=[]
var luz:=PackedVector4Array()
var tono:=PackedVector4Array()
var foco:=PackedVector4Array()
var ascuas:GPUParticles3D
var bajo_techo=false
var n:=0
var reloj:=0.
var repaso:=0.
var tiros:=-1
var destello:=0.
var golpe:=0.
var prisa:=0.
var ambiente:Environment
var rayos:Rayos # trazado por hardware; null si no se ha pedido o no se puede
var resplandece:=2
var mueve:=true
var trazado:=0 # nivel elegido
var volumen:Volumen # niebla, humo y fuego con cuerpo
var vivas_n:=0
var ciudad

static func sirve()->bool:return RenderingServer.get_current_rendering_method()=="forward_plus"

func montar(g):
 if not sirve():return
 var q=QuadMesh.new();q.size=Vector2(2.,2.)
 mat=ShaderMaterial.new();mat.shader=preload("res://noche/arcade/luces_nativas.gdshader")
 # Antes que cualquier transparencia: el fuego y los haces se dibujan encima.
 mat.render_priority=-128;q.material=mat
 pase=MeshInstance3D.new();pase.name="LucesNativas";pase.mesh=q
 pase.extra_cull_margin=16384.;pase.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 g.add_child(pase)
 var capa=CanvasLayer.new();capa.name="AcabadoNativo";capa.layer=0;g.add_child(capa)
 final=ShaderMaterial.new();final.shader=preload("res://noche/arcade/acabado_nativo.gdshader")
 acabado=ColorRect.new();acabado.material=final;acabado.mouse_filter=Control.MOUSE_FILTER_IGNORE
 capa.add_child(acabado);acabado.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 luz.resize(CAP);tono.resize(CAP);foco.resize(CAP)
 encender_ascuas(g)
 poner(nivel)

# Pavesas que suben de los fuegos de la ciudad: cuadros, como todo lo demás.
func encender_ascuas(g):
 var m=ParticleProcessMaterial.new()
 m.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX;m.emission_box_extents=Vector3(13.,3.2,13.)
 m.direction=Vector3(.35,1.,.1);m.spread=28.;m.initial_velocity_min=.18;m.initial_velocity_max=.75
 m.gravity=Vector3(.10,.10,0.)
 m.turbulence_enabled=true;m.turbulence_noise_strength=.9;m.turbulence_noise_scale=2.6;m.turbulence_influence_min=.04;m.turbulence_influence_max=.12
 m.scale_min=.5;m.scale_max=1.35
 var c=Gradient.new();c.offsets=PackedFloat32Array([0.,.12,.55,1.]);c.colors=PackedColorArray([Color(1.,.5,.12,0.),Color(1.,.55,.16,1.),Color(1.,.25,.06,.8),Color(.35,.05,.03,0.)])
 var r=GradientTexture1D.new();r.gradient=c;m.color_ramp=r
 var q=QuadMesh.new();q.size=Vector2(.026,.026)
 var s=StandardMaterial3D.new();s.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;s.vertex_color_use_as_albedo=true
 s.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;s.blend_mode=BaseMaterial3D.BLEND_MODE_ADD;s.billboard_mode=BaseMaterial3D.BILLBOARD_PARTICLES;s.disable_fog=true
 s.albedo_color=Color(1.7,1.5,1.3)
 q.material=s
 ascuas=GPUParticles3D.new();ascuas.name="AscuasNativas";ascuas.process_material=m;ascuas.draw_pass_1=q
 ascuas.amount=320;ascuas.lifetime=5.5;ascuas.preprocess=5.;ascuas.local_coords=false;ascuas.fixed_fps=30
 ascuas.visibility_aabb=AABB(Vector3(-16.,-6.,-16.),Vector3(32.,16.,32.));ascuas.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 g.add_child(ascuas)

func poner(v:int):
 nivel=clampi(v,0,5)
 if ascuas:ascuas.visible=nivel>=3;ascuas.emitting=nivel>=3
 if pase:pase.visible=nivel>=2
 if acabado:acabado.visible=nivel>=1
 if mat:mat.set_shader_parameter("oclusion",1. if nivel>=3 else 0.)
 suelo()
 if final:final.set_shader_parameter("contraste",.34 if nivel>=5 else (.18 if nivel==4 else 0.))
 if ambiente:resplandor(ambiente)

# En la iglesia no llueve: losa apenas encerada y un hilo de humo.
func suelo():
 if mat==null:return
 mat.set_shader_parameter("mojado",0. if nivel<3 else (.45 if bajo_techo else 1.))
 mat.set_shader_parameter("espejo",0. if nivel<4 else (.55 if bajo_techo else 1.))
 mat.set_shader_parameter("finura",18 if nivel>=5 else 9);mat.set_shader_parameter("hondura",30 if nivel>=5 else 15);mat.set_shader_parameter("recodos",14 if nivel>=5 else 8)
 mat.set_shader_parameter("ambiente",.62 if nivel>=5 else (.74 if nivel==4 else .80));mat.set_shader_parameter("brio",1.22 if nivel>=5 else (1.1 if nivel==4 else 1.))
 mat.set_shader_parameter("perfil",1. if nivel>=5 else (.7 if nivel==4 else 0.))
 mat.set_shader_parameter("sombras",.80 if nivel>=5 else .72 if nivel>=4 else 0.)
 mat.set_shader_parameter("niebla",0. if nivel<3 or con_niebla() else (.35 if bajo_techo else 1.))
 if ascuas:ascuas.amount_ratio=(1. if nivel>=5 else .4)*(.35 if bajo_techo else 1.)

func resplandor(env:Environment):
 env.glow_enabled=nivel>=1 and resplandece>0
 env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
 env.glow_intensity=(.78 if nivel>=5 else .6)*(.55 if resplandece==1 else 1.);env.glow_strength=1.;env.glow_bloom=0.
 env.glow_hdr_threshold=.80;env.glow_hdr_scale=1.6;env.glow_hdr_luminance_cap=3.
 for k in 7:env.set_glow_level(k,[0.,.55,.8,.7,.35,0.,0.][k])

# Los emisores salen del mapa: los mismos nodos que usa el halo de Historia.
func recoger(g):
 ciudad=g.district;fijas.clear();vistas.clear()
 if rayos:rayos.recoger(g)
 var atm=g.get_node_or_null("Atmosfera")
 if atm==null:return
 # Los otros mapas apuntan sus focos; en la ciudad salen de sus propios nodos.
 var propias=g.district.get("luces")
 if propias!=null:
  for f in propias:
   if f.fuego:fijar(f.p,FUEGO,14.,2.5,.10,1.)
   # Los ojos de buey alumbran el suelo, no llenan de halo toda la calzada.
   elif f.has("r"):fijar(f.p,FAROL,f.r*1.3,1.5*float(f.get("k",1.)),0.,0.)
   else:fijar(f.p,FAROL,9.,1.7,.09,0.)
 for s in ([] if propias!=null else atm.sources):
  if not is_instance_valid(s) or not s is Node3D:continue
  if s.is_in_group("farola_ollerias") or s.is_in_group("aplique_ollerias") or s.is_in_group("farol_soportal"):
   if s.get("luz")!=null:fijar(s.luz.global_position,FAROL,10.5 if s.is_in_group("farola_ollerias") else 7.5,1.8,.10,0.)
  elif s.get("scene_file_path")==atm.WALL:fijar(s.to_global(Vector3(180.,12.,0.)*s.pixel_size),FAROL,8.,1.5,.085,0.)
  elif s.get("scene_file_path")==atm.FIRE:fijar(s.global_position+Vector3.UP*1.1,FUEGO,14.,2.5,.10,1.)
  elif s is OmniLight3D and s.light_energy>0.:fijar(s.global_position,s.light_color,minf(s.omni_range,8.),.8,.06,0.)
 for r in g.sim.impulsos.pads:fijar(r.p+Vector3.UP*.5,FUEGO,5.5,1.7,.09,.5)
 for r in g.sim.arcade.tejados.subidas:fijar(r.p+Vector3.UP*.9,AZUL,8.,2.2,.13,.3)

func fijar(p:Vector3,c:Color,r:float,k:float,aire:float,temblor:float):
 # Dos focos casi juntos gastan dos huecos y se ven como uno.
 for f in fijas:
  if f.p.distance_squared_to(p)<1.2:return
 fijas.append({"p":p,"c":c,"r":r,"k":k,"aire":aire,"tiembla":temblor,"v":0.,"s":fmod(p.x*3.7+p.z*1.9,TAU)})

func poner_luz(p:Vector3,r:float,c:Color,k:float,aire:float):
 if n>=CAP or k<=.004:return
 foco[n]=Vector4.ZERO
 if nivel>=5:aire*=1.15
 if con_niebla():aire*=.35 # el halo ya lo pone la niebla
 luz[n]=Vector4(p.x,p.y,p.z,r);tono[n]=Vector4(c.r*k,c.g*k,c.b*k,aire);n+=1

func elegir(cam:Camera3D):
 var ojo=cam.global_position;var frente=-cam.global_basis.z;var l=[]
 for f in fijas:
  var q:Vector3=f.p-ojo;var d=q.length()
  if d>(LEJOS*1.35 if nivel>=5 else LEJOS) or q.dot(frente)<-f.r:continue
  l.append([d-(4. if f.v>0. else 0.),f])
 l.sort_custom(func(a,b):return a[0]<b[0])
 var cabe=18 if nivel>=5 else (11 if nivel>=3 else 7)
 for f in vistas:f.quiere=false
 for i in mini(cabe,l.size()):
  l[i][1].quiere=true
  if not vistas.any(func(o):return is_same(o,l[i][1])):vistas.append(l[i][1])

func avanzar(g,dt:float):
 if pase==null:return
 reloj+=dt
 var cam:Camera3D=g.camera
 # La iglesia trae su propio ambiente: se ajusta la copia que use la cámara.
 var env=cam.environment if cam.environment else cam.get_world_3d().environment
 if env and env!=ambiente:ambiente=env;resplandor(env)
 if g.district!=ciudad:recoger(g)
 if ascuas:ascuas.global_position=cam.global_position+Vector3.UP*.6
 if bajo_techo!=g.sim.arcade.bajo_techo():bajo_techo=g.sim.arcade.bajo_techo();suelo()
 var p=g.sim.players[g.me]
 var vivo:bool=g.state=="play"
 var disparos=int(p.get("shots",0))
 if tiros>=0 and disparos>tiros and vivo and Arms.firearm(p.gun) and not Llamas.activo(p):destello=1.
 tiros=disparos
 destello=maxf(0.,destello-dt/.075)
 # Pantalla: lo que duele y lo que corre.
 golpe=maxf(golpe-dt*2.6,clampf(float(p.get("hurt",0.))*1.4,0.,1.) if vivo else 0.)
 var corre=0.
 if vivo:
  if float(p.get("arcade_roll",0.))>0.:corre=.75
  elif bool(p.get("impulso_aire",false)):corre=clampf(absf(float(p.get("vy",0.)))/16.,0.,.6)
 prisa=move_toward(prisa,corre,dt*(7. if corre>prisa else 3.))
 if nivel>=1:
  for f in g.sim.arcade.resaca.graficos.activos:
   if f.tipo==Efectos.EXPLOSION and f.t<.12:golpe=maxf(golpe,clampf(1.-f.p.distance_to(cam.global_position)/12.,0.,.8))
  final.set_shader_parameter("golpe",golpe if mueve else 0.);final.set_shader_parameter("prisa",prisa if mueve else 0.)
 if nivel<2:return
 repaso-=dt
 if repaso<=0.:repaso=.12;elegir(cam)
 n=0
 vivas(g,cam,p,vivo);vivas_n=n
 for i in range(vistas.size()-1,-1,-1):
  var f=vistas[i];f.v=move_toward(f.v,1. if f.quiere else 0.,dt*3.5)
  if f.v<=0. and not f.quiere:vistas.remove_at(i);continue
  var t=1.-f.tiembla*(.16+.13*sin(reloj*11.3+f.s)+.09*sin(reloj*23.7+f.s*2.3))
  var lejos=1.-smoothstep(LEJOS*.62,LEJOS*(1.35 if nivel>=5 else 1.),f.p.distance_to(cam.global_position))
  poner_luz(f.p,f.r,f.c,f.k*f.v*t*lejos,f.aire)
 arrojar(cam.global_position)
 if volumen:volumen.avanzar(g,dt,env)
 rayar(g)
 tormenta()
 mat.set_shader_parameter("relojes",fmod(reloj,4096.));mat.set_shader_parameter("foco",foco)
 mat.set_shader_parameter("cuantas",n);mat.set_shader_parameter("luz",luz);mat.set_shader_parameter("tono",tono)

func pelicula(si:bool,mueve_:bool):
 mueve=mueve_
 if final:final.set_shader_parameter("grano",.012 if si else 0.);final.set_shader_parameter("vineta",.20 if si else 0.)
func con_niebla()->bool:return volumen!=null and volumen.niebla>0 and nivel>=3
func dar_volumen(g,niebla_:int,fuego_:bool):
 if volumen==null and pase and (niebla_>0 or fuego_):volumen=Volumen.new();volumen.montar(g,self)
 if volumen:volumen.poner(niebla_,fuego_)
 suelo()
# Rayos: 0 no, 1 sombras, 2 y reflejos, 3 todo. Sólo con las luces encendidas.
func trazar(g,v:int):
 trazado=clampi(v,0,3) if Rayos.sirve() else 0
 if trazado>0 and rayos==null and pase:
  rayos=Rayos.new()
  var c=Compositor.new();var l:Array[CompositorEffect]=[rayos];c.compositor_effects=l;g.camera.compositor=c
  if g.district:rayos.recoger(g)
func con_rayos()->bool:return rayos!=null and trazado>0 and nivel>=4 and ciudad!=null
func rayar(g):
 var si:bool=con_rayos()
 if rayos:
  rayos.enabled=si;rayos.nivel=trazado if si else 0
  if si:rayos.mandar(self,g,0. if nivel<3 else (.45 if bajo_techo else 1.),.55,Color(.030,.012,.016) if bajo_techo else Color(.075,.026,.030))
 var va:bool=si and rayos.listo
 mat.set_shader_parameter("rayos",1. if va else 0.);mat.set_shader_parameter("rebota",(1.6 if va and trazado>=2 else 0.))
 if va:mat.set_shader_parameter("rayos_luz",rayos.luz);mat.set_shader_parameter("rayos_rebote",rayos.rebote);mat.set_shader_parameter("rayos_reflejo",rayos.reflejo)

# El relámpago es el del cielo: alumbra la calle desde donde cae el rayo.
func tormenta():
 var r:float=0. if nivel<3 or bajo_techo else Cielo.relampago
 mat.set_shader_parameter("relampago",r*(.62 if nivel>=5 else .42))
 if r>0.:mat.set_shader_parameter("rayo_de",Cielo.rayo_de)

# Sólo hacen sombra las luces que de verdad se notan desde donde miras. La del
# propio disparo no: sale del ojo y no se vería.
func arrojar(ojo:Vector3):
 if nivel<4:return
 var l=[]
 for i in n:
  var q=Vector3(luz[i].x,luz[i].y,luz[i].z);var d=q.distance_to(ojo)
  if d<2.2:continue
  l.append([maxf(tono[i].x,maxf(tono[i].y,tono[i].z))*luz[i].w/(d+4.),i])
 l.sort_custom(func(a,b):return a[0]>b[0])
 for i in (l.size() if con_rayos() else mini(SOMBRAS[nivel],l.size())):foco[l[i][1]].x=1.

# Lo que se mueve tiene sitio antes que las farolas.
func vivas(g,cam:Camera3D,p,vivo:bool):
 var ojo=cam.global_position;var frente=-cam.global_basis.z
 if destello>0.:
  var gordo=p.gun in [Arms.SHOTGUN,Arms.DOBLE,Arms.LANZACOHETES]
  poner_luz(ojo+frente*1.5-Vector3.UP*.15,15. if gordo else 10.,FOGONAZO,(2.6 if gordo else 1.6)*destello*destello,0.)
 if vivo and Llamas.activo(p) and float(p.get("arcade_chorro",0.))>0.:
  poner_luz(ojo+frente*4.2-Vector3.UP*.3,12.,FUEGO,2.8*(.86+.14*sin(reloj*37.)),.05)
 var d=g.sim.arcade
 for f in d.resaca.graficos.activos:
  if f.tipo==Efectos.EXPLOSION and n<5:poner_luz(f.p+Vector3.UP*.4,6.+f.tam*3.,FUEGO,2.9*pow(maxf(0.,1.-f.t/.62),1.6),.10)
 if d.carreta!=null:poner_luz(d.carreta.centro+Vector3.UP*.75,8.5,d.carreta.FRIO,.7*d.carreta.luz_viva,.08)
 if d.carreta!=null:
  for f in d.carreta.luces:poner_luz(f[0],6.5,FUEGO,f[1],.08)
 for b in d.cohetes.bolas:
  if n<6:poner_luz(Suave.punto(b),7.,FUEGO,2.1,.16)
 balas(d.infierno,ojo)
 for c in d.grietas.lista:
  var at:Vector3=c.pts[c.pts.size()/2]
  if n<CAP-9 and at.distance_squared_to(ojo)<900.:poner_luz(at+Vector3.UP*.35,6.,FUEGO,1.7*d.grietas.boca(c,d.grietas.reloj)*(.88+.12*sin(reloj*7.+c.id)),.08)
 var tiros_=g.sim.bolts
 if tiros_.size()>3:
  tiros_=tiros_.duplicate();tiros_.sort_custom(func(a,b):return a.p.distance_squared_to(ojo)<b.p.distance_squared_to(ojo))
 for i in mini(5 if nivel>=3 else 3,tiros_.size()):
  var b=tiros_[i];var a=int(b.get("arte_proyectil",-1))
  poner_luz(Suave.punto(b),5.5,PROYECTIL[posmod(a,PROYECTIL.size())] if a>=0 else FUEGO,1.8,.14)
 if d.pickups:
  for o in d.pickups.objetos:
   if n<CAP-7 and o.gun>=0 and o.espera<=0. and o.p.distance_to(ojo)<26.:poner_luz(o.p+Vector3.UP*.7,4.2,ROJO,1.2,.07)

# La lluvia de un jefe alumbra la plaza: se juntan las que van pegadas y cada
# grupo es un foco con el color de su clase.
func balas(f,ojo:Vector3):
 if f.n==0:return
 var grupos=[]
 for i in f.n:
  if f.espera[i]>0.:continue
  var at:Vector3=f.pos[i];var d=at.distance_squared_to(ojo)
  if d>900.:continue
  var puesto=false
  for o in grupos:
   if o.k==f.tipo[i] and o.p.distance_squared_to(at)<6.8:
    o.suma+=at;o.c+=1;o.d=minf(o.d,d);puesto=true;break
  if not puesto:grupos.append({"p":at,"suma":at,"c":1,"d":d,"k":f.tipo[i]})
 grupos.sort_custom(func(a,b):return a.d<b.d)
 for i in mini(12 if nivel>=5 else (8 if nivel>=3 else 4),grupos.size()):
  var o=grupos[i]
  poner_luz(o.suma/o.c,4.6+minf(2.,o.c*.4),f.TONOS[o.k],1.15+minf(.9,o.c*.18),.05)

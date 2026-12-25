extends RefCounted
# Luces y acabado de la edición nativa (Forward+). Un solo pase sobre la imagen
# ya dibujada: ni luces del motor, ni sombras, ni materiales nuevos en la ciudad.
# Web, Android y Compatibility no cargan nada de esto.
const Suave=preload("res://noche/arcade/suavizado.gd")
const Llamas=preload("res://noche/arcade/lanzallamas.gd")
const Efectos=preload("res://noche/arcade/efectos_graficos.gd")
const Arms=preload("res://noche/armas.gd")
const CAP=18
const LEJOS=44.
const FUEGO=Color(1.,.43,.13)
const FAROL=Color(1.,.60,.27)
const AZUL=Color(.20,.52,1.)
const ROJO=Color(1.,.12,.07)
const FOGONAZO=Color(1.,.72,.38)
# Color medio de cada fila de la hoja de proyectiles, medido en el propio arte.
const PROYECTIL=[Color(1,.62,.35),Color(1,.65,.37),Color(1,.54,.84),Color(.93,1,.45),Color(1,.64,.41),Color(1,.36,.33),Color(1,.63,.42),Color(1,.68,.47),Color(1,.56,.51),Color(1,.64,.43),Color(1,.65,.43),Color(1,.76,.36)]
var nivel=3 # 0 nada, 1 resplandor, 2 luces cercanas, 3 todo
var pase:MeshInstance3D
var mat:ShaderMaterial
var acabado:ColorRect
var final:ShaderMaterial
var fijas:Array=[]
var vistas:Array=[]
var luz:=PackedVector4Array()
var tono:=PackedVector4Array()
var n:=0
var reloj:=0.
var repaso:=0.
var tiros:=-1
var destello:=0.
var golpe:=0.
var prisa:=0.
var ambiente:Environment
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
 luz.resize(CAP);tono.resize(CAP)
 poner(nivel)

func poner(v:int):
 nivel=clampi(v,0,3)
 if pase:pase.visible=nivel>=2
 if acabado:acabado.visible=nivel>=1
 if mat:mat.set_shader_parameter("oclusion",1. if nivel>=3 else 0.)
 if ambiente:resplandor(ambiente)

func resplandor(env:Environment):
 env.glow_enabled=nivel>=1
 env.glow_blend_mode=Environment.GLOW_BLEND_MODE_SCREEN
 env.glow_intensity=.6;env.glow_strength=1.;env.glow_bloom=0.
 env.glow_hdr_threshold=.80;env.glow_hdr_scale=1.6;env.glow_hdr_luminance_cap=3.
 for k in 7:env.set_glow_level(k,[0.,.55,.8,.7,.35,0.,0.][k])

# Los emisores salen del mapa: los mismos nodos que usa el halo de Historia.
func recoger(g):
 ciudad=g.district;fijas.clear();vistas.clear()
 var atm=g.get_node_or_null("Atmosfera")
 if atm==null:return
 for s in atm.sources:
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
 luz[n]=Vector4(p.x,p.y,p.z,r);tono[n]=Vector4(c.r*k,c.g*k,c.b*k,aire);n+=1

func elegir(cam:Camera3D):
 var ojo=cam.global_position;var frente=-cam.global_basis.z;var l=[]
 for f in fijas:
  var q:Vector3=f.p-ojo;var d=q.length()
  if d>LEJOS or q.dot(frente)<-f.r:continue
  l.append([d-(4. if f.v>0. else 0.),f])
 l.sort_custom(func(a,b):return a[0]<b[0])
 var cabe=11 if nivel>=3 else 7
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
  final.set_shader_parameter("golpe",golpe);final.set_shader_parameter("prisa",prisa)
 if nivel<2:return
 repaso-=dt
 if repaso<=0.:repaso=.12;elegir(cam)
 n=0
 vivas(g,cam,p,vivo)
 for i in range(vistas.size()-1,-1,-1):
  var f=vistas[i];f.v=move_toward(f.v,1. if f.quiere else 0.,dt*3.5)
  if f.v<=0. and not f.quiere:vistas.remove_at(i);continue
  var t=1.-f.tiembla*(.16+.13*sin(reloj*11.3+f.s)+.09*sin(reloj*23.7+f.s*2.3))
  var lejos=1.-smoothstep(LEJOS*.62,LEJOS,f.p.distance_to(cam.global_position))
  poner_luz(f.p,f.r,f.c,f.k*f.v*t*lejos,f.aire)
 mat.set_shader_parameter("cuantas",n);mat.set_shader_parameter("luz",luz);mat.set_shader_parameter("tono",tono)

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
 for b in d.cohetes.bolas:
  if n<6:poner_luz(Suave.punto(b),7.,FUEGO,2.1,.16)
 var tiros_=g.sim.bolts
 if tiros_.size()>3:
  tiros_=tiros_.duplicate();tiros_.sort_custom(func(a,b):return a.p.distance_squared_to(ojo)<b.p.distance_squared_to(ojo))
 for i in mini(5 if nivel>=3 else 3,tiros_.size()):
  var b=tiros_[i];var a=int(b.get("arte_proyectil",-1))
  poner_luz(Suave.punto(b),5.5,PROYECTIL[posmod(a,PROYECTIL.size())] if a>=0 else FUEGO,1.8,.14)
 if d.pickups:
  for o in d.pickups.objetos:
   if n<CAP-7 and o.gun>=0 and o.espera<=0. and o.p.distance_to(ojo)<26.:poner_luz(o.p+Vector3.UP*.7,4.2,ROJO,1.2,.07)

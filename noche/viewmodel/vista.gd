extends Node3D
## Capa visual del arma de primera persona. No altera la simulación, los
## disparos, munición, recargas ni paquetes. La geometría está en modelos.gd.
const EscopetaAutor=preload("res://noche/viewmodel/brazos_escopeta.gd")
const Cinematico=preload("res://noche/viewmodel/brazos_cransh.gd")
const Brazos=preload("res://noche/viewmodel/brazos_wrad.gd")
const Model=preload("res://noche/viewmodel/modelos.gd")
const Arms=preload("res://noche/armas.gd")
const Walk=preload("res://noche/marcha.gd")
var juego:Node
var equipos:Array[Node3D]=[]
var manos_i:Array[Node3D]=[]
var piezas:Array[Node3D]=[]
var flashes:Array[Node3D]=[]
var actual:=-1
var ultimo:=Vector2.ZERO
var inercia:=Vector2.ZERO
var iniciado:=false
var iluminacion:OmniLight3D
var destello_luz:OmniLight3D
var espera_luz:=0.
var fuerza_rebote:=.32
var color_rebote:=Color(.50,.66,.85)
var lugar_rebote:=Vector3(-.13,.14,-.27)
var calor_local:=0.

# La imagen CPU de la iluminación de la calle ya existe. No hay lectura de GPU ni luces nuevas.
func leer_calor(im:Image,at:Vector3)->Color:
 var uv:=Vector2(at.x+60.,at.z+256.)
 var i:=Vector2i(floori(uv.x),floori(uv.y))
 if i.x<0 or i.y<0 or i.x>=im.get_width()-1 or i.y>=im.get_height()-1:return Color(0,0,0)
 var a=im.get_pixelv(i).lerp(im.get_pixelv(i+Vector2i(1,0)),uv.x-floorf(uv.x))
 var b=im.get_pixelv(i+Vector2i(0,1)).lerp(im.get_pixelv(i+Vector2i(1,1)),uv.x-floorf(uv.x))
 return a.lerp(b,uv.y-floorf(uv.y))

func muestrear_entorno()->void:
 var ambiente=juego.get_node_or_null("Atmosfera")
 if not is_instance_valid(ambiente) or ambiente.red==null or ambiente.red.mapa==null:
  # Los modos sin el mapa nocturno mantienen el relleno anterior.
  fuerza_rebote=1.35;color_rebote=Color(.93,.89,.83);lugar_rebote=Vector3(-.13,.14,-.27);return
 var red=ambiente.red
 var punto:Vector3=global_position+global_basis*Vector3(0,-.17,-.55)
 var muestra=leer_calor(red.mapa,punto)
 calor_local=muestra.r
 # Cerca de una fuente de luz se conserva su tonalidad y dirección; la ciudad
 # sigue aportando sus SpotLight3D reales al material StandardMaterial3D.
 var mejor:=0.
 var tono:=Color(.50,.66,.85)
 var objetivo:Vector3=punto+Vector3.UP
 for sello in red.sellos:
  var at:Vector3=sello[0]
  var distancia=Vector2(at.x-punto.x,at.z-punto.z).length()
  if distancia>12.:continue
  var tipo:String=sello[2]
  var radio:=4.2 if tipo=="farol" else (2.1 if tipo=="vehiculo" else (7.2 if tipo=="ambiente" else 3.))
  var potencial=red.fuerza(sello)*exp(-distancia*distancia/(radio*radio))*(.50 if tipo=="ambiente" else .65)
  if potencial<=mejor:continue
  mejor=potencial
  objetivo=at+Vector3.UP*2.2
  if tipo=="farol" and is_instance_valid(sello[1]):objetivo=sello[1].luz.global_position
  if tipo=="vehiculo":objetivo=at+Vector3.UP*.65
  tono=Color("ffdaa2") if tipo=="vehiculo" else Color("ffb36b")
 # Si domina la hoguera, reflejar su brasa y el parpadeo suave ya presente.
 if muestra.r>.025 and muestra.g<.96:
  for f in juego.city.fires:
   var p:Vector3=f[0]
   var d=Vector2(p.x-punto.x,p.z-punto.z).length()
   var radio=maxf(.7,float(f[1])*.94)
   var poder=exp(-d*d/(radio*radio))
   if poder>mejor:
    mejor=poder;objetivo=p+Vector3.UP*.75;tono=Color("ff8847")
 var vibracion=1.
 if muestra.g<.96:vibracion=.91+.075*sin(juego.clock*9.+muestra.g*12.)+.025*cos(juego.clock*21.)
 var calor=clampf(muestra.r*vibracion,0.,1.)
 fuerza_rebote=.32+calor*2.7
 color_rebote=Color(.50,.66,.85).lerp(tono,smoothstep(.025,.43,calor))
 var direccion=to_local(objetivo)-Vector3(0,-.17,-.55)
 lugar_rebote=Vector3(-.13,.14,-.27).lerp(Vector3(0,-.17,-.55)+direccion.normalized()*.58,smoothstep(.02,.40,calor)*.78)

func actualizar_luz_entorno(delta:float)->void:
 espera_luz-=delta
 if espera_luz<=0.:
  espera_luz=.10
  muestrear_entorno()
 var factor=1.-exp(-delta*9.)
 iluminacion.light_energy=lerpf(iluminacion.light_energy,fuerza_rebote,factor)
 iluminacion.light_color=iluminacion.light_color.lerp(color_rebote,factor)
 iluminacion.position=iluminacion.position.lerp(lugar_rebote,factor)

func preparar(g:Node)->void:
 juego=g
 name="VistaArmas3D"
 # Arcade usa las ilustraciones 2D; sólo se crea la iluminación cuando
 # el modelo 3D de respaldo de verdad entre en uso.
 if not juego.arcade_mode:preparar_luces()
 set_process(true)
 hide()

func preparar_luces()->void:
 if is_instance_valid(iluminacion):return
 # Pequeña luz de rebote para que se lean los volúmenes también lejos de
 # faroles; no ilumina la calle ni altera las luces cercanas ni el HDR.
 iluminacion=OmniLight3D.new()
 iluminacion.name="ReboteVistaArmas"
 iluminacion.light_color=Color(.50,.66,.85)
 iluminacion.light_energy=.32
 iluminacion.omni_range=1.5
 iluminacion.light_cull_mask=Model.LAYER
 iluminacion.shadow_enabled=false
 iluminacion.position=Vector3(-.13,.14,-.27)
 add_child(iluminacion)
 destello_luz=OmniLight3D.new()
 destello_luz.name="LuzLocalArma"
 destello_luz.light_color=Color(1.,.52,.23)
 destello_luz.light_energy=.0
 destello_luz.omni_range=1.4
 destello_luz.light_cull_mask=Model.LAYER
 destello_luz.shadow_enabled=false
 add_child(destello_luz)

func _crear(kind:int)->void:
 while equipos.size()<=kind:
  equipos.append(null);manos_i.append(null);piezas.append(null);flashes.append(null)
 if is_instance_valid(equipos[kind]):return
 var rig:=Node3D.new()
 rig.name="Equipo"+str(kind)
 add_child(rig)
 var arma:=Model.arma(kind)
 rig.add_child(arma)
 equipos[kind]=rig
 piezas[kind]=arma.get_node("ParteMovil") as Node3D
 var brazos:Node3D
 if kind==0:
  brazos=Cinematico.new()
  brazos.name="BrazosCransh"
  rig.add_child(brazos)
  brazos.preparar(arma,Model.LAYER,false)
 elif kind==1:
  brazos=EscopetaAutor.new()
  brazos.name="BrazosEscopetaAutor"
  rig.add_child(brazos)
  brazos.preparar(kind,Model.LAYER)
 else:
  brazos=Brazos.new()
  brazos.name="BrazosWRAD"
  rig.add_child(brazos)
  brazos.preparar(kind,Model.LAYER)
 manos_i[kind]=brazos
 var larga:=kind in [Arms.SHOTGUN,Arms.RIFLE]
 var punta:=Vector3(0,.049,-.224) if kind==0 else (Vector3(0,.055,-.66 if kind==1 else -.85) if larga else Vector3(0,.074,-.80))
 if kind==5:punta=Vector3(0,.084,0)
 flashes[kind]=Model.destello(arma,punta,.075 if kind==1 else (.047 if kind==0 else .058))
 rig.hide()

func corresponde()->bool:
 if juego==null or not is_instance_valid(juego) or juego.state!="play" or juego.tour or juego.map or juego.hp<=0:return false
 var portada=juego.get("portada")
 if is_instance_valid(portada) and portada.visible:return false
 var cajas=juego.get("cajas")
 if is_instance_valid(cajas) and cajas.showing>=0:return false
 var developer=juego.get("developer")
 if is_instance_valid(developer) and developer.opened:return false
 var story=juego.get("story_view")
 if is_instance_valid(story):
  var sim=juego.get("sim")
  if sim==null or sim.rescue==null:return false
  if juego.get("arsenal")==0 or sim.rescue.puzzle or sim.rescue.entrance>0.:return false
 return true

func _process(delta:float)->void:
 if not corresponde():
  hide()
  iniciado=false;inercia=Vector2.ZERO
  return
 var p:Dictionary=juego.weapon
 if juego.arcade_mode and juego.vista_brutal and not p.is_empty() and juego.vista_brutal.disponible(Arms.displayed(p,juego.gun)):
  hide();return
 if p.is_empty():
  hide()
  return
 var dt:=minf(delta,.05)
 preparar_luces()
 actualizar_luz_entorno(dt)
 var kind:int=5 if juego.pos.y<-.01 and juego.has_node("Centro") else int(Arms.displayed(p,juego.gun))
 if juego.arcade_mode and kind>=Arms.COUNT:kind=Arms.RIFLE # fallback sin arte local
 if kind<0 or kind>5:
  hide();return
 _crear(kind)
 show()
 if actual!=kind:
  if actual>=0 and actual<equipos.size() and is_instance_valid(equipos[actual]):equipos[actual].hide()
  actual=kind
  equipos[kind].show()
 var rig:Node3D=equipos[kind]
 var izquierda:Node3D=manos_i[kind]
 var movil:Node3D=piezas[kind]
 var chispa:Node3D=flashes[kind]
 var orientacion:=Vector2(juego.yaw,juego.pitch)
 var cambio:=Vector2.ZERO
 if iniciado:cambio=Vector2(angle_difference(ultimo.x,orientacion.x),orientacion.y-ultimo.y)
 ultimo=orientacion;iniciado=true
 inercia=inercia.lerp(cambio.limit_length(.18),1.-exp(-dt*12.))
 var caminar:=clampf(juego.speed.length()/Walk.FORWARD,0.,1.)
 var reloj:float=juego.clock
 var fase:float=juego.steps
 var largo:=kind in [Arms.SHOTGUN,Arms.RIFLE]
 var herramienta:=kind in [Arms.BRUSH,Arms.SHAKER]
 var vert:bool=juego.hud.size.y>juego.hud.size.x
 var base:=Vector3(.159,-.175,-.55) if kind==0 else (Vector3(.124,-.218,-.56) if kind==1 else (Vector3(.124,-.180,-.64) if largo else Vector3(.13,-.205,-.51)))
 if kind==5:base=Vector3(.15,-.17,-.44)
 if vert:
  base.x*=.67
  base.y-=.027
 # Respiración, movimiento en pasos y deriva al mirar. Todo es 3D real.
 var bob:=Vector3(cos(fase)*.013,absf(sin(fase))*.012-.004,sin(fase*2.)*.006)*caminar
 var idle:=Vector3(sin(reloj*1.25)*.003,sin(reloj*1.8)*.004,cos(reloj*.95)*.003)
 var sway:=Vector3(-inercia.x*.14,-inercia.y*.12,0.)
 var swap:=sin(PI*clampf(float(p.get("swap_time",0.))/.21,0.,1.))
 var r:int=int(p.get("stage_r",0))
 var progress:float=float(p.get("progress",0.))
 var recarga:=sin(PI*clampf(progress/float(Arms.TIMES[r]),0.,1.)) if r>0 and r<Arms.TIMES.size() else 0.
 var firing:float=float(p.get("shot",0.))
 var golpe:=pow(clampf(firing/.115,0.,1.),.75) if Arms.firearm(kind) else 0.
 var offset:=Vector3(golpe*.009,-swap*.25-recarga*.029,.055*golpe)
 var tilt:=.10 if largo else .085
 rig.position=base+bob+idle+sway+offset
 rig.rotation=Vector3(.025+golpe*(.23 if largo else .17)+recarga*.07-swap*.19-inercia.y*.35,tilt+inercia.x*.45+recarga*.13,-recarga*.11+sin(fase)*.033*caminar+(.09 if kind==0 else 0.))
 # La pose completa acompaña suavemente la deriva de Historia sin mover la cámara.
 var partida=juego.get("sim")
 if partida and partida.es_historia() and Arms.firearm(kind):
  var deriva:Vector2=partida.desvio_apuntado
  # Sin cruceta, la deriva se aprecia en la pose del arma completa.
  rig.rotation.x+=deriva.y
  rig.rotation.y-=deriva.x
 rig.scale=Vector3.ONE*(1.075 if vert else 1.)
 # Mano de apoyo y pieza visual durante recarga, tolerando estados recibidos
 # por red. El progreso es el de la simulación existente, nunca se sustituye.
 var mov_i:=Vector3.ZERO
 var giro_i:=Vector3.ZERO
 movil.position=Vector3.ZERO
 movil.rotation=Vector3.ZERO
 if kind==0 and r==Arms.MAG:
  mov_i=Vector3(-.065*recarga,-.14*recarga,.081*recarga)
  giro_i=Vector3(-.58*recarga,.29*recarga,-.36*recarga)
 elif largo and r in [Arms.OPEN,Arms.INSERT,Arms.CLOSE]:
  mov_i=Vector3(-.012*recarga,-.06*recarga,.11*recarga)
  giro_i=Vector3(-.38*recarga,.18*recarga,0.)
  movil.position.z=.044*recarga
 elif herramienta and r==Arms.HEAD_SWAP:
  mov_i=Vector3(-.09*recarga,-.12*recarga,.09*recarga)
  movil.rotation.y=recarga*.60
 if kind==0:
  izquierda.actualizar(caminar,r==Arms.MAG,progress/float(Arms.TIMES[r]) if r>0 and r<Arms.TIMES.size() else 0.,firing)
 else:izquierda.pose(mov_i,giro_i)
 if Arms.firearm(kind):
  movil.position.z=golpe*.035 if kind==0 else (maxf(movil.position.z,golpe*.032))
 if kind==Arms.BRUSH:
  movil.visible=int(p.get("brush_left",1))>0
 if herramienta and firing>0.:
  rig.position.x+=sin(reloj*79.)*.004;rig.position.y+=cos(reloj*91.)*.003
  movil.rotation.y+=firing*9.
 if kind==5:
  chispa.show();chispa.position.y=.095+sin(reloj*19.)*.004
  chispa.scale=Vector3(.39,.73+sin(reloj*22.)*.09,.39)
  destello_luz.position=rig.position+Vector3(0,.12,0.)
  destello_luz.light_energy=.75+sin(reloj*13.)*.08
 else:
  var fuego:bool=Arms.firearm(kind) and firing>.070
  chispa.visible=fuego
  chispa.scale=Vector3.ONE*(.75+.25*sin(reloj*118.)+golpe*.38)
  chispa.rotation.z=sin(reloj*85.)*.72
  destello_luz.position=rig.position+Vector3(.01,.07,-.20 if not largo else -.58)
  destello_luz.light_energy=1.8 if fuego else 0.

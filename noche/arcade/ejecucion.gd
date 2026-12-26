extends RefCounted
const Idioma=preload("res://noche/idioma/idioma.gd")
# El peso de un remate: la vista busca a la víctima y se le echa encima, el
# golpe se clava un instante y el demonio sale en pedazos de su propio dibujo.
# Sólo presentación. Daño, premio y fases ya los ha resuelto brutal_acciones.
const Acciones=preload("res://noche/arcade/brutal_acciones.gd")
const Suave=preload("res://noche/arcade/suavizado.gd")
const Haptica=preload("res://noche/arcade/haptica.gd")
const BORDE=preload("res://noche/borde_dano.png")
enum {REVENTADO,PARTIDO,VOLADO,JEFE}
const TITULOS=[["¡REVENTADO!","¡HECHO TRIZAS!","¡AL INFIERNO!"],["¡PARTIDO EN DOS!","¡POR LA MITAD!"],["¡A VOLAR!","¡FUERA DE AQUÍ!"],["¡EJECUTADO!"]]
const CLAVADO=.075 # segundos en los que el golpe casi se para
const COLUMNAS=3
const FILAS=4
const GRAVEDAD=11.
const VIDA_TROZO=1.7
const VUELO=.42 # lo que tarda en reventar quien sale volando
const ROTULO=.95
const CARNE=Color(.17,.003,.006,1.) # canto de los cortes
var malla:MeshInstance3D
var dibujo:ImmediateMesh
var material:ShaderMaterial
var trozos:Array=[]
var evento:Dictionary={}
var visto:=0
var tipo:=REVENTADO
var t:=0.
var golpeado:=false
var parada:=0.
var retraso:=0. # lo que la toma ha ido por detrás del reloj real
var alto:=2.
var victima:=Vector3.ZERO
var frente:=Vector3.FORWARD
var lado:=1.
var base:Transform3D
var fov:=68.
var caliente:=0
var azar:=RandomNumberGenerator.new()
func montar(parent:Node3D):
 if parent.has_node("DespieceArcade"):parent.get_node("DespieceArcade").free()
 dibujo=ImmediateMesh.new();material=ShaderMaterial.new();material.shader=preload("res://noche/arcade/ejecucion.gdshader")
 malla=MeshInstance3D.new();malla.name="DespieceArcade";malla.mesh=dibujo;malla.material_override=material
 malla.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;malla.custom_aabb=AABB(Vector3.ONE*-500.,Vector3.ONE*1000.)
 parent.add_child(malla);limpiar()
 # Un triángulo sin área compila el material antes del primer remate.
 dibujo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 3:dibujo.surface_set_color(CARNE);dibujo.surface_set_uv(Vector2.ZERO);dibujo.surface_add_vertex(Vector3.ZERO)
 dibujo.surface_end();malla.show();caliente=4
func limpiar():
 trozos.clear();evento={};visto=0;t=0.;golpeado=false;parada=0.
 if is_instance_valid(malla):malla.hide()
func activa()->bool:return not evento.is_empty()
# Desde el golpe; negativo mientras se prepara.
func tras_golpe()->float:return t-float(evento.get("contacto",0.))
func en_toma(g)->bool:return float(g.sim.players[1].get("arcade_remate_fx",0.))>0.
# El reloj de la toma casi se detiene justo al golpear.
func compas(dt:float)->float:
 if parada<=0.:return dt
 var q=minf(parada,dt);parada-=q;retraso+=q*.88
 return dt-q*.88
func entrada(g)->Variant:
 for m in g.sim.arcade.demonios.muertes:
  if m!=null and int(m.e.id)==int(evento.get("id",-1)):return m
 return null
func vigilar(g):
 var p:Dictionary=g.sim.players[1];var seq=int(p.get("arcade_remate_seq",0))
 if seq==visto:return
 visto=seq
 if seq<=0 or not en_toma(g):return
 evento=p.arcade_remate_evento;t=0.;golpeado=false;parada=0.;retraso=0.
 p.arcade_kick_fx=0. # la patada corriente no reaparece al terminar
 azar.seed=seq*7919+int(evento.id)
 victima=evento.victima;frente=victima-Vector3(evento.origen);frente.y=0.
 frente=frente.normalized() if frente.length_squared()>.01 else Vector3(sin(g.yaw),0,-cos(g.yaw))
 lado=1. if azar.randf()<.5 else -1.
 tipo=JEFE if evento.get("jefe",false) else (REVENTADO if evento.alias=="paloma" or float(p.get("arcade_berserk",0.))>0. else [PARTIDO,VOLADO,REVENTADO][(seq-1)%3])
 evento.arma="patada" if tipo==VOLADO else "machete"
 if evento.arma=="machete":lado=1. # el tajo cae siempre de derecha a izquierda
 var m=entrada(g);alto=float(m.e.get("brutal_altura",2.)) if m!=null else 2.
 g.audio("salto",-10.,.62)
func titulo()->String:
 var lista:Array=TITULOS[tipo]
 return Idioma.t(lista[int(visto/3.)%lista.size()])
# Se llama tras calcular la cámara normal: guarda la suya y se aparta de ella.
func camara(g):
 if g.sim==null or not g.sim.players.has(1):return
 vigilar(g)
 if not activa() or not en_toma(g):return
 base=g.camera.global_transform;fov=g.camera.fov
 aplicar(g)
func aplicar(g):
 var c:float=evento.contacto;var tau=t-c;var fin:float=Acciones.DURACION_REMATE
 var golpe=exp(-tau*8.) if tau>=0. else 0.
 var cam:Camera3D=g.camera
 if g.remate_tercera.activo():
  # La cámara externa se coloca sola en cada fotograma; aquí sólo tiembla.
  cam.global_position+=(cam.global_basis.x*sin(tau*83.)*.055+cam.global_basis.y*cos(tau*67.)*.05)*golpe
  cam.fov-=6.*golpe
  return
 var vuelta=1.-smoothstep(c+.24,fin,t)
 var atento=smoothstep(0.,c*.7,t)*vuelta
 var pecho=victima+Vector3.UP*alto*.56
 var ojo=base.origin
 var hueco=Vector2(pecho.x-ojo.x,pecho.z-ojo.z).length()
 var empuje=-.10*sin(PI*clampf(t/(c*.62),0.,1.))+clampf(hueco-1.35,0.,.55)*smoothstep(c*.55,c,t)*vuelta
 ojo+=frente*empuje+base.basis.x*sin(tau*83.)*.05*golpe+Vector3.UP*(cos(tau*67.)*.045*golpe-.07*atento)
 var giro=base.basis.orthonormalized()
 if ojo.distance_squared_to(pecho)>.09:giro=giro.slerp(Basis.looking_at(pecho-ojo,Vector3.UP),atento)
 giro=giro*Basis(Vector3.BACK,lado*(-.075*atento*(1. if tau<0. else 0.)+.13*golpe*cos(tau*21.)))
 cam.global_transform=Transform3D(giro,ojo)
 cam.fov=fov*(1.-.17*smoothstep(0.,c,t)*(1.-smoothstep(0.,.05,tau)))+fov*.15*golpe
func avanzar(g,dt:float):
 if caliente>0:
  caliente-=1
  if caliente==0 and trozos.is_empty():malla.hide()
 if g.state!="play" or g.sim==null or not g.sim.players.has(1):return
 vigilar(g)
 if activa():
  t+=dt
  if not golpeado and t>=float(evento.contacto):golpear(g)
  if en_toma(g):
   g.screen_damage.advance(dt);aplicar(g)
  if tras_golpe()>maxf(ROTULO,VIDA_TROZO+VUELO):evento={}
 mover(g,dt)
func golpear(g):
 golpeado=true;parada=CLAVADO
 g.audio("impacto",-2.,.60);g.audio("bomba",-13.,1.55)
 g.haptica_arcade.emitir(Haptica.REMATE,0,g.clock+t)
 salpicar(g)
 if tipo==JEFE:return # los jefes conservan entera su muerte dibujada
 var m=entrada(g)
 if m==null or not m.propio:return
 var f=g.sim.arcade.demonios.ficha(m.e,g.camera.global_position,g.clock)
 if f.is_empty():return
 m.despiezado=true
 trocear(f,float(m.e.brutal_altura)/f.ref,Suave.punto(m.e),g.sim.level.surface(victima.x,victima.z,victima.y))
# Gotas en el cristal, siempre por los bordes.
func salpicar(g):
 var lista:Array=g.screen_damage.stains
 for i in 6:
  if lista.size()>=g.screen_damage.STAIN_LIMIT:lista.pop_front()
  var a=TAU*(i+azar.randf_range(.1,.9))/6.
  var punto=Vector2(cos(a),sin(a));punto*=azar.randf_range(.42,.50)/maxf(absf(punto.x),absf(punto.y))
  lista.append({"point":Vector2(.5,.5)+punto,"width":azar.randf_range(.10,.24),"rotation":azar.randf_range(-PI,PI),"drift":azar.randf_range(.03,.10),"alpha":.9,"life":azar.randf_range(.7,1.1),"age":0.,"variant":azar.randi_range(0,3)})
func pieza(f:Dictionary,tam:Vector2,esquina:Vector2,poligono:Array)->Dictionary:
 # Puntos de 0 a 1 dentro del dibujo, con el origen arriba a la izquierda.
 var centro=Vector2.ZERO
 for q in poligono:centro+=q
 centro/=poligono.size()
 var pts=PackedVector2Array();var uvs=PackedVector2Array()
 var escala:Vector2=f.region.size/Vector2(f.tex.get_size())
 for q in poligono:
  pts.append((q-centro)*tam*Vector2(1,-1))
  uvs.append(Vector2(1.-q.x if f.flip else q.x,q.y)*escala)
 return {"pts":pts,"uvs":uvs,"en":esquina+centro*tam*Vector2(1,-1),"v":Vector3.ZERO,"a":0.,"w":0.,"vuelta":0.,"tumbo":0.,"t":0.,"botes":0,"modo":0,"radio":tam.y*.08}
func trocear(f:Dictionary,escala:float,pie:Vector3,suelo:float):
 trozos.clear();material.set_shader_parameter("skin",f.tex)
 var tam=Vector2(f.region.size)*escala
 # Esquina superior izquierda del dibujo respecto al pie, en el plano de la vista.
 var esquina=Vector2(f.offset.x*escala-tam.x*.5,f.pie*escala+tam.y*.5)
 if tipo==VOLADO:
  var cuerpo=pieza(f,tam,esquina,[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
  cuerpo.modo=1;cuerpo.v=frente*10.5+Vector3.UP*2.6;cuerpo.w=lado*8.5;cuerpo.ficha=f;cuerpo.tam=tam;cuerpo.esquina=esquina
  trozos.append(cuerpo)
 elif tipo==PARTIDO:
  var corte:Array=[]
  for i in 6:corte.append(Vector2(i/5.,.50+.03*(1. if i%2==0 else -1.)*azar.randf_range(.4,1.)-(i/5.-.5)*.26))
  var arriba:Array=[Vector2.RIGHT,Vector2.ZERO];arriba.append_array(corte)
  var abajo:Array=corte.duplicate();abajo.append_array([Vector2.ONE,Vector2.DOWN])
  var torso=pieza(f,tam,esquina,arriba);torso.v=frente*2.6+Vector3.UP*4.2;torso.abre=-2.4*lado;torso.w=lado*5.5;torso.radio=tam.y*.14
  var piernas=pieza(f,tam,esquina,abajo);piernas.modo=2;piernas.radio=tam.y*.05
  trozos.append(piernas);trozos.append(torso)
 else:trizas(f,tam,esquina,Vector3.ZERO,0.)
 for q in trozos:q.p=pie;q.suelo=suelo
 malla.show()
func trizas(f:Dictionary,tam:Vector2,esquina:Vector2,inercia:Vector3,giro:float):
 var nudos:Array=[]
 for y in FILAS+1:
  for x in COLUMNAS+1:
   var q=Vector2(x/float(COLUMNAS),y/float(FILAS))
   if x>0 and x<COLUMNAS:q.x+=azar.randf_range(-.10,.10)
   if y>0 and y<FILAS:q.y+=azar.randf_range(-.07,.07)
   nudos.append(q)
 for y in FILAS:
  for x in COLUMNAS:
   var n=y*(COLUMNAS+1)+x
   var z=pieza(f,tam,esquina,[nudos[n],nudos[n+1],nudos[n+COLUMNAS+2],nudos[n+COLUMNAS+1]])
   z.abre=(x-(COLUMNAS-1)*.5)*2.5+azar.randf_range(-.9,.9)
   z.v=inercia+frente*azar.randf_range(.8,4.6)+Vector3.UP*((FILAS*.5-y)*1.25+azar.randf_range(1.6,3.8))
   z.w=azar.randf_range(-10.,10.);z.vuelta=azar.randf_range(4.,13.);z.a=giro
   trozos.append(z)
func mover(g,dt:float):
 if trozos.is_empty():return
 var nivel=g.sim.level;var der:Vector3=g.camera.global_basis.x;der.y=0.;der=der.normalized()
 var nuevos:Array=[]
 for q in trozos:
  q.t+=dt
  if q.has("abre"):q.v+=der*q.abre;q.erase("abre")
  if q.modo==2:
   # Las piernas aguantan de pie, dudan y se vencen.
   q.a=lado*(.05*sin(q.t*26.)*(1.-smoothstep(.1,.4,q.t))+1.45*smoothstep(.42,.80,q.t))
   if q.t>.05 and q.t<.45 and int(q.t*18.)!=int((q.t-dt)*18.):
    g.carnage.sangre.salpicar(q.p+Vector3.UP*alto*.5,Vector3.UP*1.4,2,Vector2(.08,.2))
   continue
  if q.botes>=2:continue
  q.v.y-=GRAVEDAD*dt*(.35 if q.modo==1 else 1.)
  var sig:Vector3=q.p+q.v*dt
  var choca:bool=nivel.blocked(Vector3(sig.x,q.suelo,sig.z),.12)
  if choca:sig.x=q.p.x;sig.z=q.p.z;q.v.x*=-.25;q.v.z*=-.25
  q.p=sig;q.a+=q.w*dt;q.tumbo+=q.vuelta*dt
  if q.modo==1:
   if choca or q.t>=VUELO:nuevos.append(q)
   continue
  var bajo:float=q.p.y+q.en.y-q.radio
  if bajo<q.suelo and q.v.y<0.:
   q.p.y+=q.suelo-bajo;q.botes+=1;q.v*=.38;q.v.y=absf(q.v.y)*.75;q.w*=.4;q.vuelta=0.;q.tumbo=roundf(q.tumbo/PI)*PI
 for q in nuevos:
  # Contra la pared o al final del vuelo, el cuerpo también se deshace.
  trozos.erase(q);var desde=trozos.size()
  trizas(q.ficha,q.tam,q.esquina,q.v*.30,q.a)
  for i in range(desde,trozos.size()):trozos[i].p=q.p;trozos[i].suelo=q.suelo
  var centro:Vector3=q.p+Vector3.UP*q.en.y
  g.carnage.sangre.rociar(centro,frente,.8,5,Vector2(1.2,2.2),.6);g.carnage.sangre.salpicar(centro,frente*2.,14,Vector2(.1,.3));g.carnage.sangre.suelo(g,Vector3(q.p.x,q.suelo,q.p.z),2.1,8)
  g.audio("impacto",-6.,.78)
 trozos=trozos.filter(func(q):return q.t<VIDA_TROZO)
 pintar(der)
func pintar(der:Vector3):
 dibujo.clear_surfaces()
 if trozos.is_empty():malla.hide();return
 var atras=der.cross(Vector3.UP).normalized() # hacia el fondo de la escena
 if atras.dot(frente)<0.:atras=-atras
 dibujo.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 var capa=0.
 for q in trozos:
  var encoge=1.-smoothstep(VIDA_TROZO-.35,VIDA_TROZO,q.t)
  var ancho=cos(q.tumbo);ancho=signf(ancho)*maxf(.22,absf(ancho)) if ancho!=0. else .22
  var eje=Vector2(cos(q.a),sin(q.a))
  # Las piernas giran sobre los pies; lo demás, sobre su centro.
  var centro:Vector2=q.en
  if q.modo==2:centro=Vector2(q.en.x,0.)+Vector2(-eje.y,eje.x)*q.en.y;centro.y=maxf(centro.y,q.radio)
  for canto in [true,false]:
   capa+=.0015
   var pts:PackedVector2Array=q.pts;var crece=encoge*(1.09 if canto else 1.)
   for i in range(1,pts.size()-1):
    for n in [0,i,i+1]:
     var v=Vector2(pts[n].x*ancho,pts[n].y)*crece
     v=Vector2(v.x*eje.x-v.y*eje.y,v.x*eje.y+v.y*eje.x)+centro
     dibujo.surface_set_color(CARNE if canto else Color(1,1,1,0))
     dibujo.surface_set_uv(q.uvs[n])
     dibujo.surface_add_vertex(q.p+der*v.x+Vector3.UP*v.y+atras*((.02 if canto else 0.)-capa))
 dibujo.surface_end()
# Encima del arma: foco sobre la víctima, destello seco y rótulo que cae a plomo.
func dibujar(g,w:float,h:float,abajo:float):
 if not activa() or g.sim==null or not g.sim.players.has(1):return
 var c:float=evento.contacto;var tau=t-c
 if en_toma(g):
  var foco=smoothstep(0.,c,t)*(1.-smoothstep(c+.2,Acciones.DURACION_REMATE,t))
  if foco>.01:g.hud.draw_texture_rect(BORDE,Rect2(0,0,w,h),false,Color(.02,0.,.01,.85*foco))
 if tau<0.:return
 if tau<.03:g.hud.draw_rect(Rect2(0,0,w,h),Color(1.,.72,.60,.26*(1.-tau/.03)))
 # El rótulo va a tiempo real: entra de golpe aunque la toma esté clavada.
 tau+=retraso
 if tau>=ROTULO:return
 var cae=clampf(tau/.09,0.,1.);var alfa=smoothstep(0.,.5,cae)*(1.-smoothstep(ROTULO-.22,ROTULO,tau))
 var escala=lerpf(1.75,1.,1.-pow(1.-cae,3.))*(1.+.05*exp(-tau*9.)*sin(tau*60.))
 var decor=g.arcade_hud.decor;var vertical=h>w
 var medida:Vector2=decor.encajar(titulo(),w*.86,clampi(int(w*(.098 if vertical else .062)),26,64))
 var giro=Transform2D(lado*-.045,Vector2.ONE*escala,0.,Vector2(w*.5,abajo*(.27 if vertical else .30)))
 RenderingServer.canvas_item_add_set_transform(decor.capa,giro)
 var en=Vector2(roundf(-medida.y*.5),roundf(medida.x*.35));var tono:Color=decor.SANGRE.lerp(Color.WHITE,.75*exp(-tau*7.))
 decor.font.draw_string_outline(decor.capa,en,titulo(),HORIZONTAL_ALIGNMENT_LEFT,-1,int(medida.x),10,Color(decor.NOCHE,alfa))
 decor.font.draw_string(decor.capa,en,titulo(),HORIZONTAL_ALIGNMENT_LEFT,-1,int(medida.x),Color(tono,alfa))
 RenderingServer.canvas_item_add_set_transform(decor.capa,Transform2D.IDENTITY)

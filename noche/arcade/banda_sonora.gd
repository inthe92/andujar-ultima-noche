extends Node
# Música gratuita para jugar; nada de cinemática ni piano de Historia.
const PATH="res://noche/arcade/musica/"
const VOLUMEN=-4.5
const HIMNO=4 # el de la romería, en metal: grandes jefes e iglesia
const ORDEN=[2,3,1,HIMNO]
const COMIENZOS={2:3.2,3:9.0,1:11.0}
var canciones:Array[AudioStream]=[]
var indice_por_tema:Dictionary={}
var entradas:Array[float]=[]
var players:Array[AudioStreamPlayer]=[]
var actual:=-1
var canal:=0
var mezcla:=1.
var ronda_anterior:=0
func preparar():
 # Mezcla exclusivamente del proceso Arcade: los disparos no entierran el metal.
 var fx_bus=AudioServer.get_bus_index("ArcadeFX")
 if fx_bus<0:
  AudioServer.add_bus()
  fx_bus=AudioServer.bus_count-1
  AudioServer.set_bus_name(fx_bus,"ArcadeFX")
 AudioServer.set_bus_volume_db(fx_bus,-8.)
 # La música, en su propio carril: en el ordenador se ajusta aparte.
 if AudioServer.get_bus_index("ArcadeMusica")<0:AudioServer.add_bus();AudioServer.set_bus_name(AudioServer.bus_count-1,"ArcadeMusica")
 var hay_limitador=false
 for i in AudioServer.get_bus_effect_count(0):
  if AudioServer.get_bus_effect(0,i) is AudioEffectHardLimiter:hay_limitador=true
 if not hay_limitador:
  var lim=AudioEffectHardLimiter.new()
  lim.ceiling_db=-1.
  lim.release=.12
  AudioServer.add_bus_effect(0,lim)
 for i in ORDEN:
  var ruta=PATH+("himno.ogg" if i==HIMNO else "metal_%02d.ogg"%i)
  var s:AudioStream
  if ResourceLoader.exists(ruta):s=load(ruta)
  elif FileAccess.file_exists(ruta):s=AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(ruta))
  if s:
   if s is AudioStreamOggVorbis:s.loop=true
   indice_por_tema[i]=canciones.size()
   canciones.append(s)
   entradas.append(COMIENZOS.get(i,0.))
 for i in 2:
  var s=AudioStreamPlayer.new()
  s.name="Metal%d"%i
  s.volume_db=-48.;s.bus="ArcadeMusica"
  add_child(s)
  players.append(s)
func reiniciar():
 for f in players:f.stop()
 actual=-1
 canal=0
 mezcla=1.
 ronda_anterior=0
func cambiar(i:int):
 if canciones.is_empty() or i==actual:return
 var previo=players[canal]
 canal=1-canal
 var s=players[canal]
 s.stop()
 s.stream=canciones[i]
 s.volume_db=-48. if previo.playing else VOLUMEN
 s.play(entradas[i])
 mezcla=0. if previo.playing else 1.
 actual=i
func tema_para(ronda:int,iglesia:bool)->int:
 # Sólo las pistas ya disponibles en el juego. No se concatenan ni se
 # generan temas: se mantiene una pista por fase y se cruza al cambiar.
 var tema=2
 if iglesia or ronda>0 and ronda%5==0:tema=HIMNO
 elif ronda>=20:tema=1
 elif int(ronda/5)%2==1:tema=3
 return int(indice_por_tema.get(tema,0))
func avanzar(g,dt:float):
 if canciones.is_empty():return
 var activo:bool=g.state=="play" and not g.muted
 if not activo:
  if g.state=="dead" or g.state=="title":
   if actual>=0:reiniciar()
  else:
   for s in players:
    if s.playing:s.stream_paused=true
  return
 for s in players:
  if s.stream_paused:s.stream_paused=false
 var ronda:int=g.sim.arcade.ronda
 var deseado=tema_para(ronda,g.sim.arcade.iglesia)
 # No reiniciar durante cada cambio de oleada ni interrumpir un fundido
 # todavía en curso; al acabar se adopta el estado de juego vigente.
 if actual<0 or (deseado!=actual and mezcla>=1.):cambiar(deseado)
 ronda_anterior=ronda
 if mezcla<1.:
  mezcla=minf(1.,mezcla+minf(.1,dt)*1.25)
  players[canal].volume_db=VOLUMEN+linear_to_db(maxf(.003,sin(mezcla*PI*.5)))
  players[1-canal].volume_db=VOLUMEN+linear_to_db(maxf(.003,cos(mezcla*PI*.5)))
  if mezcla>=1.:players[1-canal].stop()

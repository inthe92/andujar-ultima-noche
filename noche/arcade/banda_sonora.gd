extends Node
# Música gratuita para jugar; nada de cinemática ni piano de Historia.
const PATH="res://noche/arcade/musica/"
const VOLUMEN=-14.
var canciones:Array[AudioStream]=[]
var players:Array[AudioStreamPlayer]=[]
var actual:=-1
var canal:=0
var mezcla:=1.
var ronda_anterior:=0
func preparar():
 for i in range(1,7):
  var ruta=PATH+"metal_%02d.ogg"%i
  var s:AudioStream
  if ResourceLoader.exists(ruta):s=load(ruta)
  elif FileAccess.file_exists(ruta):s=AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path(ruta))
  if s:
   if s is AudioStreamOggVorbis:s.loop=true
   canciones.append(s)
 for i in 2:
  var s=AudioStreamPlayer.new()
  s.name="Metal%d"%i
  s.volume_db=-48.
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
 s.play()
 mezcla=0. if previo.playing else 1.
 actual=i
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
 if actual<0:cambiar(0)
 elif ronda!=ronda_anterior and ronda>1 and (ronda-1)%2==0:
  cambiar(int((ronda-1)/2.)%canciones.size())
 ronda_anterior=ronda
 if mezcla<1.:
  mezcla=minf(1.,mezcla+minf(.1,dt)*1.25)
  players[canal].volume_db=lerpf(-48.,VOLUMEN,mezcla)
  players[1-canal].volume_db=lerpf(VOLUMEN,-48.,mezcla)
  if mezcla>=1.:players[1-canal].stop()

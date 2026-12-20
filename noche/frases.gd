extends RefCounted

const AUDIO={
 "inicio_1":preload("res://noche/voces/inicio_1.mp3"),
 "inicio_2":preload("res://noche/voces/inicio_2.mp3"),
 "ofrenda":preload("res://noche/voces/ofrenda.mp3"),
 "burla_1":preload("res://noche/voces/burla_1.mp3"),
 "burla_2":preload("res://noche/voces/burla_2.mp3"),
 "burla_3":preload("res://noche/voces/burla_3.mp3")
}
const INTRO=["inicio_1","inicio_2"]
const COMBAT=["burla_1","burla_2","burla_3"]
var player:AudioStreamPlayer
var random=RandomNumberGenerator.new()
const INTRO_DELAY=.45
var wait=INTRO_DELAY
var background:AudioStreamPlayer
var normal_db:float
var last=""
var started=false

func _init(parent,music=null):
 background=music
 if background:normal_db=background.volume_db
 player=AudioStreamPlayer.new()
 player.name="VozProtagonista"
 player.playback_type=AudioServer.PLAYBACK_TYPE_SAMPLE if OS.has_feature("web") else AudioServer.PLAYBACK_TYPE_STREAM
 player.volume_db=1.
 parent.add_child(player)
 random.randomize()

func reset():
 player.stop()
 if background:background.volume_db=normal_db
 wait=INTRO_DELAY
 started=false
 last=""

func advance(dt,active,alarm=false):
 if player.stream_paused==active:player.stream_paused=not active
 if not active:return
 wait=maxf(0.,wait-dt)
 if not started and wait<=0.:
  started=true
  play_one(INTRO)
 if background:
  var duck=player.playing or alarm
  var target=normal_db-10. if duck else normal_db
  background.volume_db=move_toward(background.volume_db,target,dt*(90. if duck else 15.))

func play_one(options):
 if wait>0. or player.playing:return false
 var choices=options.filter(func(x):return x!=last)
 if choices.is_empty():choices=options
 var name_=choices[random.randi_range(0,choices.size()-1)]
 player.stream=AUDIO[name_]
 player.play()
 last=name_
 wait=48.+random.randf_range(0.,18.)
 return true

func combat():
 if wait<=0. and random.randf()<.35:play_one(COMBAT)

func objective():
 if wait<=0. and random.randf()<.5:play_one(["ofrenda"])

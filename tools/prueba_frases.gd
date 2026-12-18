extends SceneTree
var errors=0
func check(ok,label):
 if not ok:errors+=1
 print("OK " if ok else "FALLO ",label)
func _initialize():run.call_deferred()
func run():
 var node=Node.new()
 root.add_child(node)
 var v=preload("res://noche/frases.gd").new(node)
 for key in v.AUDIO:check(v.AUDIO[key].get_length()>.3,"Audio "+key)
 v.advance(20.,false)
 check(v.wait==v.INTRO_DELAY and not v.player.playing,"No habla en pausa")
 v.advance(.5,true)
 check(v.player.playing and v.last in v.INTRO and v.wait>=48.,"Inicio espaciado")
 var first=v.last
 v.combat()
 check(v.last==first,"No interrumpe otra frase")
 v.player.stop()
 v.wait=0.
 check(v.play_one(v.COMBAT) and v.last in v.COMBAT,"Frase de combate")
 first=v.last
 v.player.stop()
 v.wait=0.
 v.play_one(v.COMBAT)
 check(v.last!=first,"Evita repetición consecutiva")
 v.player.stop()
 v.wait=0.
 v.play_one(["ofrenda"])
 check(v.last=="ofrenda","Frase de ofrenda")
 v.reset()
 check(not v.player.playing and v.wait==v.INTRO_DELAY,"Reinicio limpio")
 v.player.stream=null
 v=null
 node.queue_free()
 await create_timer(.3).timeout
 quit(1 if errors else 0)

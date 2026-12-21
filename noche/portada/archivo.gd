extends RefCounted
# Dos generaciones. Se guardan datos, nunca instancias, scripts ni nodos.
const BASE="user://historia_"
const CAMPOS=["tomados","kills","step_id","elapsed","elapsed_act","safe_at","ladder","powered","wires","found","held","launched","peak","entrance","boss","evacuation","secrets","retries","ripple","voice","text"]
var marca=[]

func clave(m):
 return [m.tomados,m.step_id,m.ladder,m.found]

func registrar(s,forzar=false):
 var m=s.rescue
 if not forzar and (m.reading or marca==clave(m) or s.finished or s.players[1].hp<=0):return
 var ficha={}
 for k in CAMPOS:ficha[k]=m.get(k)
 var patrulla=[]
 for e in s.enemies:
  if e.life>0:patrulla.append([e.k,e.p,e.life,e.has("mordisco") and e.mordisco.tamborilero])
 var bytes=var_to_bytes([1,ficha,s.players[1],patrulla,s.items.map(func(i):return i.wait)])
 var ruta=BASE+str(Time.get_unix_time_from_system())+".sav"
 var f=FileAccess.open(ruta+".tmp",FileAccess.WRITE)
 if not f:
  push_warning("No se pudo guardar la partida")
  return
 f.store_buffer(bytes)
 f.flush()
 if f.get_error()!=OK:return
 f.close()
 var dir=DirAccess.open("user://")
 if dir.rename(ruta+".tmp",ruta)!=OK:return
 marca=clave(m)
 var nombres=listar()
 for i in range(2,nombres.size()):dir.remove(nombres[i])

func listar():
 var files=Array(DirAccess.get_files_at("user://")).filter(func(n):return n.begins_with("historia_") and n.ends_with(".sav") and n.trim_prefix("historia_").trim_suffix(".sav").is_valid_float())
 files.sort()
 files.reverse()
 return files

func leer(s):
 var result=[]
 for n in listar():
  var f=FileAccess.open("user://"+n,FileAccess.READ)
  if not f or f.get_length()>524288:continue
  var data=bytes_to_var(f.get_buffer(f.get_length()))
  if not data is Array or data.size()!=5 or data[0]!=1:continue
  var m=data[1]
  var p=data[2]
  if not m is Dictionary or not p is Dictionary or not data[3] is Array or not data[4] is Array:continue
  if not CAMPOS.all(func(k):return m.has(k) and typeof(m[k])==typeof(s.rescue.get(k))):continue
  if not s.players[1].keys().all(func(k):return p.has(k) and (typeof(p[k])==typeof(s.players[1][k]) or (typeof(p[k]) in [TYPE_FLOAT,TYPE_INT] and typeof(s.players[1][k]) in [TYPE_FLOAT,TYPE_INT]))):continue
  if m.step_id<0 or m.step_id>s.rescue.SALIR or not p.p.is_finite() or p.hp<=0 or p.gun not in range(5):continue
  if data[4].size()!=s.items.size() or m.wires.size()!=9 or not m.boss.has_all(["life","p","flash","id"]):continue
  if not data[3].all(func(r):return r is Array and r.size()==4 and r[0] is int and r[0] in range(13) and r[1] is Vector3 and typeof(r[2]) in [TYPE_FLOAT,TYPE_INT] and r[3] is bool):continue
  result.append(data)
 return result

func restaurar(g,data):
 var s=g.sim
 var m=s.rescue
 for k in CAMPOS:m.set(k,data[1][k])
 m.change(m.step_id)
 m.elapsed_act=data[1].elapsed_act
 s.players[1]=data[2]
 for r in data[3]:
  m.infectado(s,r[1],r[0])
  var e=s.enemies.back()
  e.life=r[2]
  if r[3]:e.mordisco.preparar_tambor()
 for i in s.items.size():s.items[i].wait=data[4][i]
 g.story_view.reset_preview(g)
 g.facing=data[2].dir.x
 g.pitch=data[2].dir.y
 g.next_gun=data[2].gun
 g.local_stats=[data[2].shots,data[2].collect,data[2].leaps,data[2].kills]
 g.reflect()
 marca=clave(m)

extends RefCounted
# Dos generaciones. Se guardan datos, nunca instancias, scripts ni nodos.
var carpeta="user://"
var etiquetas=[]
const CAMPOS=["botiquines","rotos","abiertos","tomados","kills","step_id","elapsed","elapsed_act","safe_at","ladder","powered","wires","found","held","launched","peak","entrance","boss","evacuation","secrets","retries","ripple","voice","text","fallo_ollerias","foco_ollerias"]
var marca=[]

func clave(m,p):
 return [p.owned,m.botiquines,m.rotos,m.abiertos,m.tomados,m.step_id,m.ladder,m.found]

func registrar(s,forzar=false,manual=false):
 var m=s.rescue
 if not forzar and (m.reading or marca==clave(m,s.players[1]) or s.finished or s.players[1].hp<=0):return
 var ficha={}
 for k in CAMPOS:ficha[k]=m.get(k)
 var patrulla=[]
 for e in s.enemies:
  if e.life<=0:continue
  var fila=[e.get("puesto",e.k),e.p,e.life,e.has("mordisco") and e.mordisco.tamborilero]
  if e.get("puesto",-1)==m.PUESTO_CADAVER and e.mordisco.estado==e.mordisco.LEVANTAR:fila.append(e.mordisco.tiempo)
  if e.get("parasitos",false):
   if fila.size()==4:fila.append(-1.)
   fila.append(true)
  patrulla.append(fila)
 var bytes=var_to_bytes([1,ficha,s.players[1],patrulla,s.items.map(func(i):return i.wait)])
 var ruta=carpeta+("manual_" if manual else "historia_")+str(Time.get_unix_time_from_system())+".sav"
 var f=FileAccess.open(ruta+".tmp",FileAccess.WRITE)
 if not f:
  push_warning("No se pudo guardar la partida")
  return
 f.store_buffer(bytes)
 f.flush()
 if f.get_error()!=OK:return
 f.close()
 var dir=DirAccess.open(carpeta)
 if dir.rename(ruta+".tmp",ruta)!=OK:return
 marca=clave(m,s.players[1]).duplicate(true)
 var nombres=listar(manual)
 for i in range(1 if manual else 2,nombres.size()):dir.remove(nombres[i])

 return true

func listar(manual=false):
 var prefix="manual_" if manual else "historia_"
 var files=Array(DirAccess.get_files_at(carpeta)).filter(func(n):return n.begins_with(prefix) and n.ends_with(".sav") and n.trim_prefix(prefix).trim_suffix(".sav").is_valid_float())
 files.sort()
 files.reverse()
 return files

func leer(s):
 var result=[]
 etiquetas.clear()
 var files=listar()+listar(true)
 files.sort_custom(func(a,b):return a.get_slice("_",1).trim_suffix(".sav").to_float()>b.get_slice("_",1).trim_suffix(".sav").to_float())
 for n in files:
  var f=FileAccess.open(carpeta+n,FileAccess.READ)
  if not f or f.get_length()>524288:continue
  var data=bytes_to_var(f.get_buffer(f.get_length()))
  if not data is Array or data.size()!=5 or data[0]!=1:continue
  var m=data[1]
  var p=data[2]
  if not m is Dictionary or not p is Dictionary or not data[3] is Array or not data[4] is Array:continue
  if not m.has("fallo_ollerias"):m.fallo_ollerias=-1.
  if not m.has("foco_ollerias"):m.foco_ollerias=Vector3.ZERO
  for k in ["botiquines","rotos","abiertos"]:
   if not m.has(k):m[k]=0 if k=="botiquines" else {}
  if not CAMPOS.all(func(k):return m.has(k) and typeof(m[k])==typeof(s.rescue.get(k))):continue
  if not s.players[1].keys().all(func(k):return p.has(k) and (typeof(p[k])==typeof(s.players[1][k]) or (typeof(p[k]) in [TYPE_FLOAT,TYPE_INT] and typeof(s.players[1][k]) in [TYPE_FLOAT,TYPE_INT]))):continue
  if m.step_id<0 or m.step_id>s.rescue.SALIR or not p.p.is_finite() or p.hp<=0 or p.gun not in range(5):continue
  # Las partidas anteriores guardaban los diez cabezales al final de Suministros.
  if data[4].size()==17 and s.items.size()==7:
   data[4].resize(s.items.size())
  if data[4].size()!=s.items.size() or m.wires.size()!=9 or not m.boss.has_all(["life","p","flash","id"]):continue
  if not data[3].all(func(r):return r is Array and r.size() in [4,5,6] and r[0] is int and (r[0] in range(13) or r[0]==s.rescue.PUESTO_CADAVER) and r[1] is Vector3 and typeof(r[2]) in [TYPE_FLOAT,TYPE_INT] and r[3] is bool and (r.size()==4 or typeof(r[4]) in [TYPE_FLOAT,TYPE_INT]) and (r.size()<6 or r[5] is bool)):continue
  var stamp=Time.get_datetime_string_from_unix_time(int(n.get_slice("_",1).to_float())+Time.get_time_zone_from_system().bias*60,true)
  etiquetas.append(("Manual" if n.begins_with("manual_") else "Auto")+"   "+stamp.substr(5,11))
  result.append(data)
 return result

func restaurar(g,data):
 var s=g.sim
 var m=s.rescue
 data=data.duplicate(true)
 for k in CAMPOS:m.set(k,data[1][k])
 m.change(m.step_id)
 m.elapsed_act=data[1].elapsed_act
 s.players[1]=data[2]
 m.equipo_actual(s.players[1])
 if m.voice==m.ARCHIVOS[1][0] and m.text!="":m.text=m.ARCHIVOS[1][1]
 if m.step_id==m.FIESTA:m.desarmar(s.players[1])
 for r in data[3]:
  m.infectado(s,r[1],r[0],r[3])
  var e=s.enemies.back()
  e.life=r[2]
  if r.size()==6 and r[5]:e.parasitos=true
  if r[0]==m.PUESTO_CADAVER and r.size()>=5 and r[4]>=0. and r[4]<e.mordisco.TIEMPO_LEVANTAR:
   e.mordisco.cambiar(e.mordisco.LEVANTAR)
   e.mordisco.tiempo=r[4]
   e.mordisco.rumbo=m.cadaver_rumbo
   e.awake=true
 for i in s.items.size():s.items[i].wait=data[4][i]
 g.story_view.reset_preview(g)
 g.facing=data[2].dir.x
 g.yaw=g.facing
 g.pitch=data[2].dir.y
 g.next_gun=data[2].gun
 g.local_stats=[data[2].shots,data[2].collect,data[2].leaps,data[2].kills]
 g.reflect()
 marca=clave(m,s.players[1]).duplicate(true)

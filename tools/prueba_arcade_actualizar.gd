extends SceneTree
# Actualización automática contra un servidor propio: manifiesto, descarga por
# trozos con corte, comprobación del archivo y vuelta atrás. No toca Internet.
const Actualizador=preload("res://noche/actualizar/actualizador.gd")
const Carga=preload("res://noche/actualizar/carga.gd")
class Juego:
 var state="title"
 var net=false
class Prueba extends Actualizador:
 static func plataforma()->String:return "pc"
const TROZO=4*1024*1024
var fallos=0
var servidor:=TCPServer.new()
var datos:PackedByteArray
var pedidos:=0
var cortar:=-1
var clientes:=[]
func comprobar(vale:bool,que:String):
 if vale:print("OK · ",que)
 else:fallos+=1;printerr("FALLO · ",que)
func atender():
 while servidor.is_connection_available():clientes.append([servidor.take_connection(),""])
 for c in clientes.duplicate():
  var s:StreamPeerTCP=c[0];s.poll()
  if s.get_status()!=StreamPeerTCP.STATUS_CONNECTED:clientes.erase(c);continue
  if s.get_available_bytes()>0:c[1]+=s.get_utf8_string(s.get_available_bytes())
  if not c[1].contains("\r\n\r\n"):continue
  var r:=RegEx.create_from_string("GET /juego-(\\d)\\.bin ").search(c[1]);c[1]="";pedidos+=1
  if r==null or pedidos==cortar:s.put_data("HTTP/1.1 503 No\r\nContent-Length: 0\r\nConnection: close\r\n\r\n".to_utf8_buffer());s.disconnect_from_host();clientes.erase(c);continue
  var a:=int(r.get_string(1))*TROZO;var b:=mini(a+TROZO,datos.size())-1
  s.put_data(("HTTP/1.1 200 Bien\r\nContent-Length: %d\r\nConnection: close\r\n\r\n"%(b-a+1)).to_utf8_buffer());s.put_data(datos.slice(a,b+1))
func esperar(u,estado:int,s:=15.)->bool:
 var hasta=Time.get_ticks_msec()+s*1000.
 while Time.get_ticks_msec()<hasta and u.estado!=estado:
  atender();await process_frame
 return u.estado==estado
func _initialize():prueba.call_deferred()
func prueba():
 var dir:String=Carga.CARPETA
 comprobar(ProjectSettings.get_setting("andoomjar/numero",0)>=8 and str(ProjectSettings.get_setting("application/config/version",""))!="","la versión tiene número y nombre")
 comprobar(not Actualizador.sirve(),"no actúa al desarrollar ni en la web")
 # Partes de sobra de otra prueba.
 if DirAccess.dir_exists_absolute(dir):
  for a in DirAccess.get_files_at(dir):DirAccess.remove_absolute(dir+a)
 var puerto=24731
 while servidor.listen(puerto,"127.0.0.1")!=OK:puerto+=1
 datos=PackedByteArray();datos.resize(9*1024*1024+77)
 for i in range(0,datos.size(),4001):datos[i]=i%251
 var h:=HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(datos);var suma:=h.finish().hex_encode()
 var c=Carga.new();var g=Juego.new()
 var u=Prueba.new();root.add_child(u);u.preparar(g,c);u.sitio="http://127.0.0.1:%d/"%puerto;u.modo=1
 var web:String=u.sitio
 var ficha=func(cambios:={})->Dictionary:
  var p={"trozos":[["juego-0.bin",float(TROZO)],["juego-1.bin",float(TROZO)],["juego-2.bin",float(datos.size()-2*TROZO)]],"bytes":float(datos.size()),"sha256":suma}.merged(cambios.get("paquete",{}),true)
  return {"numero":999.,"nombre":"Beta 999","motor":Carga.motor(),"paquetes":{"pc":p}}.merged(cambios.get("raiz",{}),true)
 for malo in [null,[],{},ficha.call({"raiz":{"numero":float(c.base)}}),ficha.call({"raiz":{"paquetes":{}}}),ficha.call({"raiz":{"paquetes":3.}}),ficha.call({"paquete":{"trozos":[["https://otro.sitio/pc.pck",float(datos.size())]]}}),ficha.call({"paquete":{"trozos":[["../juego.bin",float(datos.size())]]}}),ficha.call({"paquete":{"trozos":[["juego-0.bin",7.]]}}),ficha.call({"paquete":{"trozos":"juego"}}),ficha.call({"paquete":{"sha256":"abc"}}),ficha.call({"paquete":{"bytes":-4.}})]:
  if u.aceptar(malo) or u.estado!=Actualizador.NADA:comprobar(false,"rechaza "+str(malo).left(90))
 comprobar(u.estado==Actualizador.NADA,"rechaza fichas viejas, rotas o de otro sitio")
 comprobar(u.aceptar(ficha.call({"raiz":{"motor":"9.9.9"}})) and u.estado==Actualizador.PAGINA,"si cambia el motor manda a la página")
 u.estado=Actualizador.NADA
 comprobar(u.aceptar(ficha.call()) and u.estado==Actualizador.HAY and u.texto().contains("BETA 999"),"avisa sin bajar nada si se pidió sólo avisar")
 cortar=2;u.pulsar();g.state="play"
 for i in 20:atender();await process_frame
 comprobar(pedidos==0 and u.estado==Actualizador.BAJANDO,"en combate no baja nada")
 g.state="title"
 while u.bajado<TROZO:atender();await process_frame
 # Se cierra a medias y otro arranque sigue por donde iba.
 u.free();await process_frame
 u=Prueba.new();root.add_child(u);u.preparar(g,c);u.sitio=web;u.modo=0
 u.aceptar(ficha.call());comprobar(u.estado==Actualizador.BAJANDO and u.bajado==TROZO,"sigue por donde se cortó")
 comprobar(await esperar(u,Actualizador.LISTA),"termina aunque el servidor falle una vez")
 comprobar(FileAccess.get_sha256(dir+"999.pck")==suma and int(c.leer().numero)==999,"el archivo es exacto y queda apuntado")
 comprobar(u.texto().contains("REINICIAR"),"ofrece reiniciar")
 u.estado=Actualizador.NADA;u.aceptar(ficha.call());comprobar(u.estado==Actualizador.LISTA,"no lo baja dos veces")
 # Un archivo que no coincide se tira.
 c.escribir({});DirAccess.remove_absolute(dir+"999.pck");u.estado=Actualizador.NADA;u.modo=1
 u.aceptar(ficha.call({"paquete":{"sha256":"0".repeat(64)}}));u.pulsar()
 comprobar(await esperar(u,Actualizador.HAY) and not FileAccess.file_exists(dir+"999.pck") and c.leer().is_empty(),"un archivo alterado no se instala")
 # Una versión que no llegó a la portada no se ofrece otra vez.
 c.escribir({"mala":999});u.estado=Actualizador.NADA
 comprobar(not u.aceptar(ficha.call()) and u.estado==Actualizador.NADA,"no insiste con una versión que falló")
 for a in DirAccess.get_files_at(dir):DirAccess.remove_absolute(dir+a)
 u.free();c.free()
 print("ARCADE ACTUALIZAR · %d fallos"%fallos);quit(1 if fallos else 0)

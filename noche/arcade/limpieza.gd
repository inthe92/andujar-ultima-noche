extends RefCounted
# Sólo se retira atrezo de ambiente del survival al arrancar Arcade,
# antes de construir colisiones, posiciones de enemigos y navegación.
# Se conserva la escena editable y las vallas arquitectónicas de San Miguel.
const RETIRAR=[
 "VallaJardin","VallaPolicia","VallaObras","Bolardo","Cono",
 "CharcoSangre","RastroSangre","MontonBasura","BolsaBasura","PajaSuelta",
 "MesaTerraza","SillaTerraza","MesaMisa3D","SillaMisa3D",
 "Sombrilla","SombrillaMisa3D","VasoCerveza","TercioAmbar","CajaTercios","MacetaGeranios"
]
static func recoger(n:Node,lista:Array):
 for hijo in n.get_children():
  if hijo.scene_file_path.get_file().get_basename() in RETIRAR:
   lista.append(hijo)
  else:recoger(hijo,lista)
static func aplicar(raiz:Node):
 var lista:Array=[]
 recoger(raiz,lista)
 # Free antes de indexar: ni malla ni colisión ni referencias fantasma.
 var recuento:Dictionary={}
 for item in lista:
  var tipo=item.scene_file_path.get_file().get_basename()
  recuento[tipo]=int(recuento.get(tipo,0))+1
  item.free()
 raiz.set_meta("arcade_limpieza",recuento)
 print("ARCADE CALLES DESPEJADAS · ",lista.size()," elementos; ",recuento)

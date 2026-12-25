extends RefCounted
# Sólo se retira atrezo de ambiente del survival al arrancar Arcade,
# antes de construir colisiones, posiciones de enemigos y navegación.
# Se conserva la escena editable y las vallas arquitectónicas de San Miguel.
const RETIRAR=[
 "VallaJardin","VallaPolicia","VallaObras","Bolardo","Cono",
 "CharcoSangre","RastroSangre","MontonBasura","BolsaBasura","PajaSuelta",
 # Botellas, latas, vasos y papeles tirados: dos lotes con todo el suelo.
 "residuos","restos_plaza",
 "MesaTerraza","SillaTerraza","MesaMisa3D","SillaMisa3D",
 "Sombrilla","SombrillaMisa3D","VasoCerveza","TercioAmbar","CajaTercios","MacetaGeranios"
]
# Decisiones sobre instancias concretas de la copia Arcade del mapa, antes
# del índice de colisiones. No se toca la escena compartida de Historia.
const VEHICULOS_RETIRAR=[
 "Ambulancia114","Furgoneta2","CocheRojo",
 "AmbulanciaSiniestrada2","CochePolicia5",
 "Furgoneta5","AmbulanciaSiniestrada3",
 "Centro/PlazaEspana/ChoqueSanMiguel/CocheRojoPlaza01",
 "CocheRojo2","Centro/Arbolado/CocheRojo"
]
const VEHICULOS_MOVER={"CochePolicia2":Vector3(-2,0,-88)}
static func organizar_vehiculos(raiz:Node):
 var retirados=0
 var movidos=0
 for ruta in VEHICULOS_RETIRAR:
  var veh=raiz.get_node_or_null(ruta)
  if veh and veh.is_in_group("vehiculo_centro"):veh.free();retirados+=1
 for ruta in VEHICULOS_MOVER:
  var veh=raiz.get_node_or_null(ruta)
  if not veh or not veh.is_in_group("vehiculo_centro"):continue
  var sitio:Vector3=VEHICULOS_MOVER[ruta]
  sitio.y=veh.global_position.y
  veh.global_position=sitio
  movidos+=1
 raiz.set_meta("arcade_vehiculos_reordenados",{"retirados":retirados,"movidos":movidos})
 print("ARCADE VEHÍCULOS REORDENADOS · ",retirados," retirados, ",movidos," movidos")
static func recoger(n:Node,lista:Array):
 for hijo in n.get_children():
  # Sólo los caballos de ambiente marcados en el mapa (no el enemigo
  # Corcel). Se libera el nodo completo antes de indexar colisiones.
  if hijo.is_in_group("caballo_3d") or hijo.is_in_group("banco_3d") or hijo.scene_file_path.get_file().get_basename() in RETIRAR:
   lista.append(hijo)
  else:recoger(hijo,lista)
static func aplicar(raiz:Node):
 organizar_vehiculos(raiz)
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

extends RefCounted
# Traslada del navegador sólo los deltas de giro, nunca la orientación raw.
var puente
var estado=""
var disponible=false

func configurar():
 if not OS.has_feature("web"):return
 puente=JavaScriptBridge.get_interface("arcadeGyro")
 disponible=puente!=null

func recenter():
 if disponible:puente.recenter()

func procesar(modo:String,activo:bool)->Vector2:
 if not disponible:return Vector2.ZERO
 var siguiente=modo if activo else "off"
 if siguiente!=estado:
  estado=siguiente
  puente.setState(estado)
 if not activo or modo!="play":return Vector2.ZERO
 var dato=puente.consume()
 return procesar_muestra(dato)

func procesar_muestra(dato)->Vector2:
 if not dato is String:return Vector2.ZERO
 var valores=dato.split(",")
 if valores.size()!=2 or not valores[0].is_valid_float() or not valores[1].is_valid_float():return Vector2.ZERO
 var d=Vector2(valores[0].to_float(),valores[1].to_float())
 if not d.is_finite():return Vector2.ZERO
 return d.clamp(Vector2(-.14,-.14),Vector2(.14,.14))

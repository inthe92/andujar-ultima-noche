extends RefCounted
# La simulación va a 60 pasos por segundo y la pantalla, a lo que dé. Aquí se
# recuerda dónde estaba cada cosa un paso atrás para dibujarla entre los dos.
# Sólo dibujo: ni puntería, ni choques, ni daño leen estas posiciones.
const SALTO=2.5
static var tramo:=1.
static func recordar(lista:Array):
 for o in lista:o.previa=o.p
static func punto(o)->Vector3:
 if tramo>=1. or not o.has("previa"):return o.p
 return entre(o.previa,o.p)
static func entre(antes:Vector3,ahora:Vector3)->Vector3:
 # Una reaparición o un traslado no se recorre volando.
 return antes.lerp(ahora,tramo) if antes.distance_squared_to(ahora)<SALTO*SALTO else ahora

extends RefCounted
## Lo que se ve de «La Subida»: mismas piezas y láminas que el Santuario y el puente.
const B=preload("res://noche/arcade/santuario_obra.gd")
const DIR="res://noche/arcade/santuario/"
const PTE="res://noche/arcade/puente/"
static func montar(l)->Node3D:
 var raiz=Node3D.new();raiz.name="Subida"
 var calor=B.mapa_calor(l);raiz.set_meta("calor",calor)
 B.poner(raiz,"Relieve",B.relieve(l),B.material(preload("res://noche/arcade/santuario_suelo.gdshader"),calor,{"losas":load(DIR+"losas.png"),"hierba":load(DIR+"hierba.png"),"tierra":load(DIR+"tierra.png"),"granito":load(DIR+"granito.png"),"orilla":load(B.ORILLA),"lava":l.LAVA}))
 var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cal=B.tinta(Color("efe4d6"),B.CAL);var piedra=B.tinta(Color(1.02,.97,.92),B.GRANITO)
 # Muretes de cal con su albardilla y la piedra vista en medio.
 for m in l.MURETES:
  var y=l.en(m[0]).y;var u=Vector2.from_angle(m[1]);var a:float=m[2]
  B.bloque(st,m[0],Vector2(a,.25),m[1],y-1.6,y+.90,cal);B.bloque(st,m[0],Vector2(a+.05,.31),m[1],y+.90,y+1.02,B.tinta(Color("d9cbb8"),B.CAL))
  B.bloque(st,m[0],Vector2(a*.52,.29),m[1],y-1.,y+.62,piedra)
 B.penas(st,l)
 B.poner(raiz,"Obra",st.commit(),B.material(preload("res://noche/arcade/santuario_obra.gdshader"),calor,{"lamina":preload("res://andujar/materiales/tejas.png"),"tablones":preload("res://andujar/materiales/tablones.png"),"sillares":load(DIR+"sillares.webp"),"granito":load(DIR+"granito.png"),"lava":l.LAVA}))
 raiz.add_child(B.monte(l,calor,{"monte":load(DIR+"arboles.webp"),"carretas":load(DIR+"carretas.webp"),"objetos":load(DIR+"objetos.webp")},B.MEDIDAS,false))
 return raiz

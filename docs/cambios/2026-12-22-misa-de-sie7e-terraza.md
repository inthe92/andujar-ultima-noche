# Misa de Sie7e: terraza y fachada
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Se identifica el bar en el vano izquierdo de Capitán Cortés según la referencia de Sebastián. Se crean juntas las dos puertas acristaladas con los interiores aparentes del Centro y se coloca encima el rótulo original de la foto, muestreado mediante coordenadas UV para rectificar la perspectiva. Cinco pequeñas luminarias negras con brazos curvos reproducen el detalle de la foto; no añaden focos reales. El acceso sigue cerrado por el muro posterior (no es un interior transitable).

Se recoloca la terraza existente (cuatro mesas, ocho sillas, dos sombrillas, bebidas, macetas y caja) enfrente del bar y se renombra el grupo a Centro/PlazaEspana/TerrazaMisaDeSiete conservando los IDs de edición. Las mesas, sillas oscuras y sombrillas son ahora mallas low-poly con una superficie por pieza, colisiones y material nocturno. No se modifican las terrazas restantes ni se ocupa el paso bajo el soportal.

## Dónde está

Archivos: noche/centro.tscn, noche/centro.gd, noche/soportales.gd, noche/rotulo_misa.gdshader, noche/atrezzo/Calle/RotuloMisaDeSie7e.jpg (referencia original), noche/atrezzo/Terraza/{MesaMisa3D,SillaMisa3D,SombrillaMisa3D}.tscn, misa_mobiliario.gd, misa_mobiliario.gdshader, noche/objetos.gd, noche/ambiente/luces_cercanas.gd, tools/prueba_misa_de_siete.gd.

## Cómo comprobarlo

Pruebas: Godot 4.7.2, headless y gráfico Metal Forward+: 4 mesas, 8 sillas, posición frente al bar, colisiones y acceso comprobados, 0 fallos. Soportales 15 pilares, 14 vanos, ruta 29 puntos, 0 fallos. Puestos de Historia 0 fallos, Inés y ruta 39 puntos intactos. Capturas del bar y terraza reales. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

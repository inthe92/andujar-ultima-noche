# Terraza de El Dulce Aroma despejada y mobiliario 3D

**Fecha** · 2026-12-23
**Rama** · `codex/mountains-escritorio` (local)

## Qué cambia y por qué

Se retira exclusivamente la barraca de dulces que Historia instanciaba frente a la cafetería. El letrero de El Dulce Aroma, los cristales, las mesas y las sillas permanecen; la barraca de churros de la otra fachada sigue existiendo. Se sustituyen los recursos compartidos de mesa redonda de acero cepillado y silla monobloc blanca por dos mallas 3D reutilizables, con patas reales, brazos y respaldo ranurado. Son instancias editables, sin imágenes que roten con la cámara. Al compartir recursos el cambio alcanza las 59 mesas y 61 sillas genéricas del Centro y las tres sillas flotantes de Historia; no modifica el mobiliario negro de Misa de Sie7e. Se conservan las posiciones y IDs, girando las sillas hacia su mesa más próxima y ajustando siete bebidas a la altura de tablero (0,775 m).

## Dónde está

- `noche/relato.gd`: se retira la instancia narrativa de DULCES y su luz.
- `noche/atrezzo/Terraza/{MesaTerraza,SillaTerraza}.tscn`, `MesaRedonda3D.res`, `SillaMonobloc3D.res`, `terraza_redonda.gdshader`.
- `tools/modelar_terraza_redonda.gd`: generador reproducible de dos ArrayMesh (784 y 990 triángulos respectivamente).
- `noche/centro.tscn`: rotación de las sillas y altura de bebidas.
- `noche/objetos.gd`, `noche/ambiente/luces_cercanas.gd`: rebote y casters próximos existentes, sin focos nuevos.
- `tools/prueba_terraza_aroma.gd`: comprueba las instancias reales y captura la terraza.

## Cómo comprobarlo

Godot 4.7.2 macOS headless y Metal Forward+: 59 mesas, 61 sillas, 0 fallos; rótulo y única barraca de churros conservados. Dos capturas reales en Historia, frontal y oblicua, confirman el puesto retirado y los modelos con volumen. Ruta de Historia: 39 puntos, 0 fallos. Las mallas son compartidas por tipo y los muebles conservan su colisión anterior (decoración sin bloqueo adicional). No se ha medido rendimiento en Steam Deck.

## Al integrar

Conservar la ubicación de los marcadores y cambios previos de luces, audio y fachada. No publicar automáticamente; DNS remoto no disponible al inicio.

## Qué cambia y por qué

Se han reextraído desde las hojas privadas originales de Sebastián los 253 fotogramas de Romero, Romera, Cofrade, Caballo y Paloma. No se agrandan los PNG anteriores: se aprovecha detalle de la fuente de resolución superior. Se conservan las mismas poses de marcha/vuelo, ocho direcciones, ataque, dolor y destrucción hasta cenizas, transparencia, eje corporal y suelo/patas. No cambia el tamaño de las criaturas dentro del juego (la referencia de escala se ajusta junto con las texturas), ni su vida, colisión, IA ni aparición.

| Especie | Referencia anterior (px) | Nueva (px) |
| --- | ---: | ---: |
| Romero | 112 | 202 |
| Romera | 117 | 211 |
| Cofrade | 117 | 211 |
| Caballo | 116 | 158 |
| Paloma | 112 | 140 |
| Cofrade de maza | 244 | 244 |

La resolución de la hoja de marcha limita al caballo y a la paloma: ambos utilizan ya el recorte nativo al 100 %. Incrementarlos artificialmente no añadiría detalle. El cofrade de maza no necesita cambio.

## Dónde está

- `noche/arcade/recursos_propios/{romero,romera,cofrade,caballo,paloma}`: sprites y manifiestos correspondientes.
- `tools/extraer_romero_propio.gd`, `tools/extraer_paloma_propia.gd`, `tools/importar_{romera,cofrade,caballo}_infernal.py`: factores de recorte desde las fuentes originales, sin ampliación.
- `tools/prueba_arcade_demonios.gd`: comprueba resolución importada real, precarga, presupuesto, dirección, todas las animaciones y escena de juego.
- Las hojas originales siguen privadas e ignoradas por Git/PCK.

## Cómo comprobarlo

```sh
godot --headless --path . --editor --import
godot --headless --path . --script tools/prueba_arcade_demonios.gd -- --centro --arcade --solo
godot --path . --script tools/prueba_arcade_demonios.gd -- --centro --arcade --solo
```

Godot 4.7.2, Mac M3: pruebas headless y Metal sin fallos, captura de la plaza con los cinco monstruos. La resta de memoria teórica RGBA sin mipmaps para los 279 cuadros de las seis especies es aproximadamente 16,6 MiB (14,85 a 31,45 MiB). La prueba fija un tope de 33 MiB. No equivale por sí sola a memoria total de Safari; falta probar el dispositivo físico.

## Al integrar

Reimportar los PNG tras incorporar el cambio y regenerar PCK. No añadir las fuentes privadas. El pesado permanece sin cambios y se reutilizan exactamente los mismos nodos, materiales, efectos y límites de entidades; no hay nuevos pasos de render ni draw calls.

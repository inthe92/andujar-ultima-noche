# Huellas de uso y mobiliario de pavimento en el centro

**Fecha** · 2026-12-22
**Rama de origen** · `codex/mountains-escritorio` (local)

## Qué cambia y por qué

Añade a la ciudad nocturna tapas de fundición con relieves y óxido, sumideros con ranuras oscuras, pasos peatonales blancos erosionados, marcas laterales amarillas desvaídas y seis puntos con bordillos agrietados y pequeñas esquirlas de volumen. Son detalles discretos que rompen la uniformidad a pie de calle. Se conserva la lectura del adoquín y el mármol y se concentra la señalización pintada en las calzadas asfaltadas.

## Dónde está

- `noche/detalles_pavimento.gd`: distribuye el detalle según los nombres y los ejes existentes de las calles, consulta el índice de obstáculos y evita fuentes, hogueras y otros detalles. Usa la cota existente del pavimento y un desplazamiento vertical de 8 mm. La API es `preparar(ciudad,nivel)` + `construir()`.
- `noche/detalles_pavimento.gdshader`: cuatro variantes de material procedural con desgaste texturizado y la iluminación existente. Sin texturas nuevas, luces adicionales ni sombras por objeto.

## Cómo comprobarlo

1. Abrir la escena Centro y recorrer Ollerías, Hoyo, Valenciana, Truco, Arco de Correos y las plazas.
2. Prueba real en macOS, Godot 4.7.2: análisis del script mediante `--check-only`; instanciación del Centro en modo visita headless, invocación de la API y construcción de todos los lotes. Resultado: 20 alcantarillas, 12 rejillas, 6 roturas de bordillo, 3 pasos peatonales y 5 marcas laterales; 36 lotes y 260 triángulos. La compilación visual del shader y el contraste desde cámara quedan para la revisión gráfica integrada. El motor mostró el aviso del almacén de certificados de macOS, sin impedir la prueba.

## Al integrar

Llamar a la API después del pavimento y antes de cerrar los lotes del escenario. Las esquirlas no llevan colisión, así que no alteran rutas, objetivos ni guardados. No se modifican escenas ni posiciones de los objetos existentes.

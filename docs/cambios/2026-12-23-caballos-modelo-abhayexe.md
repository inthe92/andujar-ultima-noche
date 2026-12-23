# Caballos caídos: modelo de abhayexe

**Rama:** codex/mountains-escritorio

## Qué cambia y por qué
El usuario eligió Horse Rigged(Game Ready) de abhayexe en sustitución de la geometría artesanal. Se hornea la pose de caída de su propia animación (40,5 s), conservando el detalle anatómico y textura del artista. Se generan dos pelajes y mantas de romería adaptadas a la superficie. Ocho instancias, sin nuevos obstáculos. Se ajustan los giros y dos posiciones se desplazan 35 cm.

## Dónde está
- `noche/atrezzo/Restos/Caballo{Castano,Tordo}.tscn` y `Caballo{Castano,Tordo}Artista.res`, `caballo.gdshader`.
- Textura 1024 y licencia: `noche/atrezzo/Restos/externos/abhayexe/`. Fuente y atribución CC BY 4.0 en `docs/creditos.md`.
- `tools/horneado_caballo_artista.gd` (recibe scene.gltf y salida.res), `tools/arreos_caballo_artista.gd` (recibe la malla horneada). La fuente original se conserva aparte.
- `noche/centro.tscn`, `tools/prueba_caballos_3d.gd`.

## Cómo comprobarlo
Godot 4.7.2 Metal, ocho mallas de 3626 triángulos por instancia (2914 del animal), dos pelajes, escala aprox. 2,92 m de longitud y pose apoyada en suelo. Prueba de vértices frente a obstáculos: cero fallos. Capturas del motor. Pendiente valoración del usuario y prueba física Steam Deck.

## Al integrar
No se publica ni se exporta en este cambio. Mantener el crédito del autor y no sobrescribir los recursos artísticos con el generador artesanal anterior.

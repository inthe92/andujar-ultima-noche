# Postprocesado cinematográfico y opción PS1

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Se conserva la corrección, niebla, humedad, bloom y luces previas. Sobre la imagen 3D se añade un tratamiento de contraste moderado, separación de sombras frías y luces cálidas, viñeta discreta y grano fino. El modo PS1 añade cuantización de color de 5 bits por canal con dithering Bayer; Cine es el predeterminado, y No restaura la imagen anterior. No hay desenfoque ni aberración cromática. El HUD, textos, menús y mapa se dibujan en una capa superior, sin procesar. La oclusión ambiental nativa SSAO se activa en Forward+ con radio corto e intensidad moderada; se desactiva en el perfil Ahorro y renderizadores sin soporte para evitar sobrecoste. No se toca la resolución ni la geometría.

## Dónde está

- noche/ambiente/post_cine.gdshader: acabado de pantalla, una sola lectura.
- noche/ambiente/dispersion.gd: CanvasLayer 0 y parámetros editables, SSAO.
- noche/portada/ajustes.gd, noche/portada/menu.gd: Ajustes → Postprocesado (No / Cine / PS1), preferencias anteriores compatibles.
- tools/prueba_post_cine.gd: cuatro vistas de comparación y comprobaciones.

## Cómo comprobarlo

Godot 4.7.2 Forward+ Metal Mac M3: 0 fallos; prueba de modos, capa HUD, modo ahorro, SSAO y nueve capturas antes/después/PS1. Comparación de tiempo de fotograma en Ollerías (960×540, vsync desactivado, escena fija, 70 fotogramas por estado): sin filtro medianas 16,439 y 16,553 ms; con Cine 17,176 y 16,734 ms. Diferencia pequeña en esta escena, no es una medida de FPS Steam Deck ni garantía de rendimiento. Las superficies sin iluminación física pueden mostrar menos efecto del SSAO. Falta prueba física Steam Deck, HDR y valoración artística manual.

## Al integrar

El filtro no altera los materiales, la campaña ni las luces ya ajustadas; opción de desactivación persistente. No publicado/exportado.

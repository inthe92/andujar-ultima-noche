# Escopeta con una sola mano

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Sebastián pidió retirar las manos hacia la parte posterior y dejar una sola mano correctamente cuadrada. Se retira la malla de la izquierda mediante los pesos de huesos del recurso de artista, conservando la anatomía, dedos y guante de la derecha. Quedan 7426 de los 14852 triángulos originales del atrezzo de brazos. Se ajusta el tamaño y el anclaje del agarre posterior y el encuadre del equipo para que la mano sea visible sin tapar de más la pantalla. Se conserva la escopeta visual de Dexter, iluminación, inercia, interfaz, disparo y recarga existentes; no se modifica la simulación.

## Dónde está

noche/viewmodel/brazos_escopeta.gd, noche/viewmodel/vista.gd y tools/prueba_vista_armas_3d.gd.

## Cómo comprobarlo

Godot 4.7.2 Forward+ Metal: prueba de vista de armas sin fallos (pistola, disparo, recarga, cambio a escopeta, filtrado de mano única, mapa y formato vertical). Captura real de la escopeta en Ollerías bajo la iluminación existente. Pendiente valoración de Sebastián y prueba Steam Deck.

## Al integrar

Conservar el modelo y las atribuciones artísticas existentes. No publicado/exportado.

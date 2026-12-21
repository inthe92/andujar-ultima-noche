# Apoyos y transiciones del reparto

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

La longitud de zancada, el tiempo de apoyo y el levantamiento de los pies siguen la distancia y velocidad reales. El cuerpo anticipa la acometida, se encoge al recibir daño y gira la cabeza en patrulla. Se suavizan las poses del policía y el sanitario. La vara mantiene su propia cinemática.

## Dónde está

noche/infectados/reparto/marcha.gd y personaje.gd.

## Cómo comprobarlo

Se observó la carrera del policía en Ollerías y se probaron mordisco, descarga y estocada en Godot. El primer agente avanzó 5,2 m en un segundo.

## Al integrar

Mantener los tiempos de daño en la simulación. Las transiciones son visuales. Pendiente valorar en Steam Deck.

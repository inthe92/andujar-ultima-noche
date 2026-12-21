# Sombras de contacto y proyección de farolas

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Una superficie compartida por los humanoides de Historia sustituye los discos fijos. El shader aproxima cada miembro con segmentos y sigue las botas. El foco más cercano con línea libre determina la proyección. La contribución del poste responde al parpadeo.

## Dónde está

noche/infectados/pisada.gd y pisada.gdshader, relato.gd, agente_3d.gd y reparto/personaje.gd.

## Cómo comprobarlo

En Ollerías se verificó la proyección frente a Farola_09 desde un lateral y la prueba de relevos comprobó fuente, dirección y visibilidad.

## Al integrar

La proyección plana en el suelo no cubre paredes ni reproduce accesorios finos. La distancia máxima es de 12 m en sombras bajas y 20 m en los demás perfiles.

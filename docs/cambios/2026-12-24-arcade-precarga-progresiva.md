# Precarga progresiva del elenco
## Qué cambia y por qué
El arranque solicitaba todas las texturas de las 16 criaturas aunque la primera oleada sólo usa al Romero. Ahora precarga la primera oleada y ordena las futuras por introducción. Durante la portada o los intervalos se cargan hasta dos texturas por cuadro, próximas oleadas; durante acción sólo una cuando hay margen de 60 FPS. Las imágenes ya cargadas se reutilizan y siempre hay carga puntual segura si se solicita antes de tiempo.
## Dónde está
`noche/arcade/demonios.gd` y la actualización de Arcade en `noche/arena.gd`.
## Cómo comprobarlo
`tools/prueba_arcade_demonios.gd` verifica el número de texturas de inicio, cap por cuadro, todas las dimensiones tras la auditoría y el elenco completo. No se altera la calidad del sprite, los ángulos ni la lógica de aparición.
## Al integrar
Solo Arcade. Verificar en dispositivo real tiempos de carga y fluidez de las primeras oleadas; la referencia headless mide CPU y lecturas, no GPU.

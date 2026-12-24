# Hordas junto al jugador
## Qué cambia y por qué
El director selecciona nodos cercanos al jugador actual, mediante caminos cortos de la red de calles; ya no sortea nodos a escala de toda la ciudad ni usa una reserva a 55 metros. Corona preferida 6,5–18 m y secundaria 4,5–24 m; en San Miguel se reduce. Busca sitios libres y prioriza salir tras una esquina o fuera del campo de visión. En ausencia de sitio cercano reintenta, no aparece en contacto con el jugador. Vigila cada 0,65 s y aproxima hasta tres rezagados sin visibilidad frontal después de 2,5 s lejos (27 m), conservando vida, id, bajas y puntuación. Un jefe aturdido no se mueve.
## Dónde está
Director de Arcade en `noche/arcade/director.gd`; nuevo test `tools/prueba_arcade_hordas_cercanas.gd`.
## Cómo comprobarlo
El test recorre puntos extremos y muestras de todos los barrios, mide la distancia al jugador, prueba desde altura, simula una horda que queda atrás y verifica id, salud, puntuación y cercanía; comprueba el interior de San Miguel. Los tests previos de oleadas, ritmo y atascos siguen aplicando.
## Al integrar
Sólo rama Arcade. Sin aumentar número de enemigos simultáneos ni cambiar dificultad, cap de proyectiles o ritmo de oleadas. Vecindad cacheada por nodo con exploración local y rayos acotados; comparar en móvil el rendimiento y la sensación de presión real.

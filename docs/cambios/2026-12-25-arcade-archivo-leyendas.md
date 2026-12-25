# Archivo de leyendas en la portada

## Qué cambia y por qué

- La portada tiene un botón **Leyendas** con ocho páginas: dibujo del personaje, su historia y un apartado **¿Qué hay de cierto?**
- La propia portada enseña a uno de ellos. Cambia cada diez segundos y empieza por uno al azar.
- Se maneja con ratón, dedo, teclado y mando, en horizontal y en vertical.

## Dónde está

- `noche/arcade/archivo_leyendas.gd`: textos y dibujo. `menu_principal.gd`: botones y páginas.
- `noche/arcade/recursos_propios/leyendas.webp`: fondo de 1280x720, en memoria sólo mientras se ve.
- Las fuentes están en [docs/leyendas.md](../leyendas.md).

## Cómo comprobarlo

`tools/prueba_arcade_leyendas.gd` comprueba que las ocho historias caben sin cortarse en cinco tamaños de pantalla, de 360x640 a 1280x720, y que se pasa de página.

## Al integrar

La Taberna y Ajustes cambian de sitio en la portada; hacen lo mismo que antes.

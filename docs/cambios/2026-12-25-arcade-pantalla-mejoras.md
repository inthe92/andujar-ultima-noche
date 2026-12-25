# Arcade: elegir mejora con la partida parada

Pedido por Seba: las mejoras ya no son objetos 3D en el suelo. Al caer el jefe
se abre una pantalla para leerlas con calma, elegir una y seguir.

- Se abre 0,9 s después de caer el jefe, cuando ya se le ha visto morir. Nunca
  en mitad de la cinemática de la bomba, de un remate ni volando.
- La partida se para entera: ni reloj, ni contador de oleada, ni racha.
- Cada carta enseña icono, clase, niveles que tienes y que ganas, qué hace, qué
  hace ahora si ya la llevas y con cuál encaja para evolucionar.
- Se elige con clic, toque, flechas e Intro, teclas 1 a 4 o mando. El primer
  medio segundo no elige: el dedo que venía disparando no gasta la mejora.
- «Cambiar todas» sigue ahí con su precio. Si faltan créditos, dice cuántos.
- Escape enseña la pausa de siempre. La mejora pendiente no se pierde: vuelve al
  continuar y también viaja en el guardado.
- Con dos mejoras seguidas sale una detrás de otra, sin volver a la calle.
- En los textos del juego, «reliquia» y «premio» pasan a llamarse «mejora».

Se retira `noche/arcade/reliquias.gd`, con sus nodos y rótulos 3D. El formato
de guardado no cambia.

La cámara de presentación de los jefes evita ahora encuadrar con un naranjo por
medio cuando hay otro lado libre.

Comprobado con las 95 pruebas del proyecto y con capturas del motor en apaisado
y vertical. Sin medir en teléfonos reales.

# Cooperativo en el Arcade, de dos a cuatro

- Fecha: 2026-12-25
- Rama: `arcade/ultima-resaca`

## Qué cambia y por qué

Seba pide multijugador. Sustituye al aplazamiento anterior del cooperativo. En la portada de las versiones de escritorio y Android hay una entrada COOPERATIVO: crear partida, ver las de la misma red o entrar por dirección. En la web no aparece, porque el navegador no permite este tipo de conexión.

- El anfitrión lleva la simulación entera. Los invitados reciben veinte copias por segundo con sólo lo que ha cambiado y adelantan su propio paso, así que la cámara no espera a la red.
- La ciudad, los cofres y los objetos se levantan igual en todas las pantallas a partir de una semilla compartida.
- Horda ×1,55 y jefes ×1,7 con dos; otro tanto por cada uno más.
- Quien cae queda en el suelo. Un compañero al lado lo levanta en unos tres segundos con 60 de vida; si no, vuelve solo a los catorce. Si caen todos, se acaba.
- Las mejoras son del equipo: la primera carta que elija cualquiera vale para todos. La oleada espera como mucho treinta segundos.
- Se puede entrar a mitad de partida, con las armas que ya tenga el equipo.
- El guardado, los récords y la taberna del modo individual no se tocan mientras se juega en red. Con un jugador, las reglas y los números son los de antes.

## Dónde está

- `noche/arcade/coop.gd`: reglas, mandos, adelanto del invitado y búsqueda en la red local (UDP 24588; partida en 24589).
- `noche/arcade/espejo.gd`: qué se copia y cómo.
- `noche/arena.gd`, `noche/partida.gd`, `noche/arcade/director.gd`: puntos de enganche.
- `noche/arcade/menu_principal.gd`, `hud.gd`: menús y rótulos de los compañeros.

## Cómo comprobarlo

1. `Godot --headless --path . --script tools/prueba_arcade_coop.gd`: abre dos procesos de verdad que juegan entre sí por 127.0.0.1.
2. En esa prueba, 20 KB/s de bajada con ocho demonios.
3. Pendiente: jugarlo en dos equipos reales. Por Internet hace falta abrir el puerto UDP 24589 del anfitrión o usar una red privada (VPN).

## Al integrar

Si se añade estado a un módulo del director, viaja solo. Lo que cada pantalla deba decidir por su cuenta se apunta en `FUERA` de `espejo.gd`. Subir `VERSION` en `coop.gd` cuando cambie lo que viaja.

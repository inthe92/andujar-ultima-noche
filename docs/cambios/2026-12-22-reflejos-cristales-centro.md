# Reflejos discretos en los cristales del Centro
Fecha: 2026-12-22 · Rama: codex/mountains-escritorio

## Qué cambia y por qué

Se añaden máscaras específicas de paños acristalados en los atlas de Centro, Arco de Correos y Capilla. Los marcos, postigos de madera, muros y arcos abiertos no adquieren la nueva reflexión. Los escaparates y las ventanas reflejan una aproximación del cielo nocturno, el color indirecto de la calle y hasta seis farolas/apliques reales próximos (incluidas las fuentes fuera del encuadre). La intensidad depende del ángulo y la suciedad de la superficie. No es SSR ni reflejo de geometría/actores; no se añade otro render de la ciudad ni nuevas luces.

Control en Atmosfera → Cristales → Reflejo cristales (0–1, inicial 0.68). Afecta exclusivamente al Centro. Se mantienen los materiales y lotes compartidos, la oscuridad de las fachadas, las posiciones, las ventanas iluminadas y la niebla.

## Dónde está

Archivos: tools/mascaras_cristales.py, andujar/materiales/*_cristales.png y sus importaciones, andujar/ciudad.gd, noche/fachada.gdshader, noche/ambiente/{luces_cercanas,dispersion}.gd, tools/prueba_cristales.gd.

## Cómo comprobarlo

Pruebas: Godot 4.7.2, 3 materiales con máscara y cero fallos headless y gráfico Metal/Forward+. Capturas de comparación en Valenciana, Ollerías y Correos, y primer plano de escaparate con reflejo de una farola del mapa. Pendiente comprobar rendimiento en Steam Deck. Cambios locales al redactar esta nota.

## Al integrar

Integrar junto con los recursos y scripts indicados; revisar coincidencias con las ediciones del otro equipo. La comprobación de rendimiento en Steam Deck sigue pendiente.

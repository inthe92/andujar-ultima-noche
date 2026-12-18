# Animación del policía

El [atlas del agente](../noche/policia.png) se generó con la herramienta integrada ImageGen usando como referencia el policía de la fila superior de [horda.png](../noche/horda.png). Son tres columnas por dos filas de 418 × 627 píxeles. La primera fila muestra la pistola baja, la subida del brazo y el apuntado. La segunda incluye el fogonazo con casquillo, el cargador separado y la inserción. La imagen completa del personaje mantiene los dedos en la empuñadura. Se desactiva el reflejo horizontal del paso para impedir que el arma cambie de mano.

La simulación de `conducta.gd` fija el objetivo al empezar a apuntar. El ataque tarda 0,66 segundos y el fogonazo unos 100 ms. El policía vuelve a apuntar al recuperar el brazo. Una herida puede interrumpir el apuntado. Solo se consume munición al lanzar la bala. Después de tres tiros, la recarga bloquea el movimiento y el disparo durante 1,65 segundos. La cámara no interviene en la trayectoria. El origen se calcula con el desplazamiento del cañón en el fotograma y el rumbo hacia el objetivo. La pose se replica en los bits altos del byte de estado del enemigo.

Para comprobar el ciclo y grabar el encuentro en Godot ejecuta estos comandos desde el proyecto.

```sh
./Jugar.command --headless --script res://tools/prueba_policia.gd
./Jugar.command --write-movie revision/encuentro.avi --fixed-fps 60 --script res://tools/revision_policia.gd -- --policia
```

La captura publicada se codificó en H.264 y AAC. Se ajustó el inicio de la pista de sonido adelantándola 300 ms para compensar el retardo del grabador. Si existe `revision/policia.mp4`, el exportador lo copia al sitio junto al juego.

## Instrucción enviada a ImageGen

```text
Edit target is ONLY the top middle zombie policeman in the reference sprite sheet. Make a new PRODUCTION GAME ANIMATION SPRITE SHEET showing SIX full-body frames of this SAME character. Square canvas divided into a strict grid of 3 equal columns by 2 equal rows, one full figure in each cell. Transparent background. All 6 poses full head to toe, exactly matching scale, same baseline, no clipping, clear transparent padding between figures. NO other characters, ground, borders, panel lines, words, labels or numbers. Late 90s horror shooter hand pixel art, strong dark contours, crisp clusters of pixels, gold and icy blue edge lights and rich contrast matching the reference sheet.
Keep his Spanish police peaked cap with checked band, snarling undead face with glowing orange eyes, torn navy uniform with conspicuous neon lime yellow checkerboard across chest, Spanish flag patch, shoulder radio, duty belt, dark pants and boots. All six face directly forward toward camera. SAME standing stance in all six cells, boots planted shoulder-width apart, SAME LEGS, same head position. Animate his arms with an especially prominent, chunky, dark pistol with bright silver steel slide, black grip. He always grips the pistol in his RIGHT hand (viewer LEFT), fingers clearly curled around grip. Left hand free until reload. Clearly different arm position in each frame.
TOP row left to right:
1: gun down in right hand beside right thigh, diagonally pointing down, other arm hanging free.
2: raising gun in right hand alone to mid torso, barrel angled forward, silver slide visible in three quarter view, left arm still down.
3: LEVEL AIM one arm straight out pointing pistol directly at camera, prominent black hole of the barrel next to face, clear pistol outline, left arm down.
BOTTOM row left to right:
4: SHOOT! Same aim, pistol recoils upward with a brilliant yellow orange star-shaped muzzle flash out of barrel and flying brass casing. Do not obscure his face.
5: RELOAD. Right hand holds pistol sideways across chest barrel pointing diagonally up. Looking down, left hand holding a long separate rectangular black magazine at belt level below the pistol. Show clear gap between magazine and pistol.
6: FINISH RELOAD. Same gun across chest, now left hand pushing magazine up into base of gun grip, both hands close together around grip. No muzzle flash except in pose 4. Keep poses centered and fully isolated.
```

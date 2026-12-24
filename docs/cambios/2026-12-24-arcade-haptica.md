# Respuesta háptica diferenciada
## Qué cambia y por qué
Pulsos breves al disparar, acertar, eliminar, recoger, saltar o recibir daño. Prioridad al daño, límites para ráfagas y cancelación al pausar.
## Dónde está
`noche/arcade/haptica.gd` y presentación local de Arcade; no cambia simulación ni campaña.
## Cómo comprobarlo
`godot --headless --path . --script tools/prueba_arcade_haptica.gd`; los perfiles y eventos se prueban sin vibrar un dispositivo. Verificar físicamente Android compatible y mando con dos motores. Safari de iPhone no dispone de Vibration API: no se simula ni promete Core Haptics HD en web. Android/web compatible usa pulsos; duración e intensidad efectiva dependen de hardware y navegador.
## Al integrar
Opción de desactivar: `?vibracion=0` en la URL o argumento nativo `--sin-vibracion`. No añade rastreo ni recursos gráficos.

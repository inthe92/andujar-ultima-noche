# Revisión visual de la ballesta
## Qué cambia y por qué
Se usan las seis poses originales de la nueva hoja de Sebastián. La representación vacía ya no muestra un cráneo; fogonazo breve, recuperación, giro de manivela, inserción y reposo cargado sincronizados con la reserva real.
## Dónde está
Importador reproducible, manifiesto y vista de primera persona de Arcade; seis PNG extraídos de la hoja. Sin cambios en daño, cadencia, física ni modo de historia.
## Cómo comprobarlo
`godot --headless --path . --script tools/prueba_arcade_berserk_ballesta.gd -- --centro --arcade` comprueba la recogida, secuencia de disparo/recarga y el estado sin munición.
## Al integrar
No publicar la hoja fuente JPEG; solamente los PNG procesados y el código. Conservar los cambios de las hordas cercanas.

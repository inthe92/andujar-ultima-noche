# Lanzallamas: un premio temporal muy roto

## Qué cambia y por qué
Una antorcha en el suelo da un lanzallamas durante 14 segundos. Es un subidón raro, no un arma más del arsenal.

- Cae a las 45 bajas y luego cada 150, donde muere el enemigo, y se avisa en pantalla.
- Mantener fuego quema **a todos** los que estén delante, hasta 12 metros. No gasta munición.
- Quien se quema sigue ardiendo tres segundos y, si cae ardiendo, **prende a los que tenga cerca**.
- Revienta barriles, abre cofres y prende naranjos.
- Los jefes reciben menos y conservan sus fases.
- Al acabar se sigue con el arma que se llevaba. Si había Berserk, los puños se guardan.

## Dónde está
`noche/arcade/lanzallamas.gd`; el premio, en `brutal_acciones.gd`; la llamada, en `noche/partida.gd`. El fuego y la antorcha son recursos que ya estaban en el juego.

## Cómo comprobarlo
`tools/prueba_arcade_lanzallamas.gd`.

## Al integrar
Tiene su propia lámina de ocho poses (`armas/lanzallamas`): sacarlo, reposo con llama piloto, encendido, dos llamaradas y apagado. Se dibuja sobre el hueco del lanzacohetes: `Arms.displayed` y `alias_para` en `vista_brutal.gd`. La llamarada venía cortada por el borde de la lámina y se funde hacia arriba, donde sigue el fuego de la calle. El tiempo restante no se guarda en el punto de control.

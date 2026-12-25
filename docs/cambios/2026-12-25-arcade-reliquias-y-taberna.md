# Reliquias tras el jefe y La Taberna

## Qué cambia y por qué

El Arcade pasa a ser una partida que se rompe a tu favor y que da motivos para volver.

- **Al caer el jefe salen reliquias en el suelo.** Pisas una y las otras desaparecen. No hay menú ni pausa, y la oleada siguiente no espera. Si te alejas, te siguen.
- Se elige una por jefe, otra por cada nivel (regla sustituida: ver `2026-12-25-arcade-una-reliquia-por-jefe.md`) subido con las bajas de la oleada y otra más cada cinco oleadas. Durante la oleada no sale ninguna.
- **Armas rotas, que se acumulan:** balas perseguidoras, explosivas, que rebotan, en abanico, de brasa, dedo suelto, muerte en racimo y cargador sin fin.
- **Cuatro evoluciones** (Santa Compaña, Tormenta de Campanas, Tracatrá e Infierno Andante). Salen seguro al tener una mejora al máximo y su pareja. El cartel avisa de lo que encaja.
- Quince bendiciones y tres pactos, muy fuertes y con castigo.
- La calle responde: más demonios por oleada y jefes con más vida según lo rota que esté el arma. Si la calle se vacía, el grupo siguiente se adelanta.
- **La Taberna** vende doce mejoras permanentes con los créditos ganados jugando. Tienen tope bajo y se pueden devolver enteras. No hay dinero real.
- **Morir acaba la partida.** Los guardados anteriores a este cambio conservan su punto de control.

## Dónde está

- `noche/arcade/bendiciones.gd`: catálogo, sorteo, niveles y guardado.
- `noche/arcade/balas_rotas.gd`: ánimas, rebotes, brasas y sus topes (48 ánimas, 24 rayos, 24 explosiones en cola).
- `noche/arcade/reliquias.gd`: colocación en el suelo, recogida y dibujo.
- `noche/arcade/taberna.gd` y `pantallas_roge.gd`: cartera en `user://arcade-taberna.json` y pantallas.
- `noche/partida.gd`: `shoot` se separa en `descarga`, que se repite por cada bala del abanico.

Los iconos son los del atlas que ya tenía el juego.

## Cómo comprobarlo

- `tools/prueba_arcade_reliquias.gd` y `tools/prueba_arcade_taberna.gd`, incluidas en `tools/equipo.py`.
- Jugar hasta el primer jefe, coger una reliquia, morir y abrir la Taberna desde la pantalla final.

Falta el equilibrio con personas: precios, bajas por nivel, vida de los jefes y cuánto se rompe el arma.

## Al integrar

- El punto de control lleva una clave opcional, `bendiciones`; sin ella sigue siendo válido.
- `cohetes.MAX_COHETES` sube de 4 a 21 por el abanico.
- Una partida que no pasa por `iniciar_arcade` no tiene reliquias y se comporta como antes.

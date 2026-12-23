# Ollerías: retirar el primer infectado del prólogo

**Fecha** · 2026-12-23
**Rama** · `codex/mountains-escritorio` (local)

## Qué cambia y por qué

Se deshabilita `Centro/Enemigos/Prologo/PrimerAgenteOllerias` y su modelo de previsualización, para que recoger la pistola no genere al agente infectado. Se conserva el cuerpo del hallazgo, la recogida de pistola con siete balas, el primer testimonio, los demás marcadores y los ecos de infectados. El antiguo marcador deshabilitado es recuperable desde el inspector y ahora sirve de referencia para iniciar el parpadeo narrativo de Ollerías cuando el jugador se aleja del arma y se aproxima a ese punto. No depende de ver a un zombi. Si se reactiva el marcador, se conserva la condición anterior de contacto visual con el enemigo.

## Dónde está

- `noche/centro.tscn`: puesto del prólogo deshabilitado.
- `noche/historia.gd`: aviso lumínico independiente del infectado.
- `tools/prueba_historia.gd`, `tools/prueba_marcadores.gd`, `tools/prueba_parpadeo.gd`, `tools/prueba_tamborilero.gd`; `prueba_romeros.gd` y `prueba_voces.gd` habilitan el puesto sólo como fixture temporal cuando necesitan probar un infectado vivo.

## Cómo comprobarlo

Empezar Historia desde el principio. En el cruce coger la pistola y avanzar hacia Inés: no se genera el primer zombi, el aviso de las farolas se conserva y el testimonio activa los demás puestos. Godot 4.7.2: marcadores (30 puestos activos de testimonio en el mapa actual), parpadeo (tres postes), puestos de Historia y tamborilero, 0 fallos. Recorrido completo `prueba_historia --otro-orden` llega al embarque y confirma ausencia de infectados del prólogo y recogida única; permanecen dos aserciones anteriores sobre aparición ambiental y recuento de guardias sanitarios. No se han alterado las posiciones de los demás enemigos.

## Al integrar

Conservar la edición reciente de los marcadores y del ambiente del mapa. Sin cambios de guardados anteriores ni publicación automática.

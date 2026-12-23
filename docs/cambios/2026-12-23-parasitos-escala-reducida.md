# Parásitos de menor tamaño

**Fecha:** 2026-12-23 · **Rama:** codex/mountains-escritorio

## Qué cambia y por qué

Sebastián pidió reducir los gusanos de los cadáveres después de aprobar el ragdoll. La longitud de la cadena pasa de 93,6 a 35,2 cm, el diámetro de unos 9–13 a 3,4–4,8 cm. Se ajustan el radio de colisión, la cuadrícula, la dispersión inicial y la ondulación visual a la nueva escala. Conserva seis gusanos por cadáver, sus objetivos, daño, límite de grupos y duración. No afecta al laboratorio de enjambre ni a la serpiente del juego.

## Dónde está

noche/infectados/enjambre/parasitos.gd; piel_historia.gd; tools/prueba_parasitos.gd.

## Cómo comprobarlo

Tras matar a un infectado con Liberar Parásitos activo, los gusanos tienen aproximadamente el largo de una botella grande. Prueba real de Historia Godot 4.7.2 Mac M3: 0 fallos; longitud, persecución, colisión, mordida y retirada comprobadas. Tiempo de simulación aislada de un grupo sobre mapa: 0,66 ms/tick. Steam Deck sin validar.

## Al integrar

Reemplaza las dimensiones anteriores, conserva el comportamiento del sistema y la muerte por gravedad. No publicado/exportado.

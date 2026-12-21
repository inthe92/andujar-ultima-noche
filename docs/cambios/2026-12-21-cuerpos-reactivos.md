# Contacto con cadáveres en Historia

**Fecha** · 2026-12-21 · **Rama de origen** · `codex/mountains-escritorio`

## Qué cambia y por qué

Al caminar contra un cuerpo se aplica impulso en el lugar del contacto. Las articulaciones giran con límites, gravedad angular y amortiguación. Al quedar quieto se suspende la integración. Los vivos y las palomas conservan sus animaciones.

## Dónde está

`noche/infectados/cuerpo_caido.gd` simula a 60 Hz los huesos del torso, cabeza y extremidades. `noche/relato.gd` lo conecta al agente y a los humanoides una vez acabada su caída. `tools/prueba_cuerpos.gd` reproduce los contactos.

## Cómo comprobarlo

Ejecutar Godot con `--headless --script tools/prueba_cuerpos.gd -- --centro --solo --historia`. En Mac M3 el paso de prueba movió el agente 0,48 m y la pistola permaneció fija. Se verificaron mapa, reposo, reinicio y respuesta de romero, policía, sanitario y cofrade. Ambas rutas de Historia terminaron sin errores. Se generaron los tres paquetes de escritorio. Windows y Linux pendientes de prueba física.

## Al integrar

La simulación se limita al plano de apoyo, con comprobación de obstáculos para el desplazamiento del cuerpo. No hay caída libre por escaleras ni colisión entre cadáveres. Las posturas se mantienen durante la sesión y no se serializan. No afecta al progreso ni al movimiento del jugador.

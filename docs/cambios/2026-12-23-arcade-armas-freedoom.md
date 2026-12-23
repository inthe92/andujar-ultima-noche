# Arsenal libre para Andújar Arcade

**Rama:** `arcade/ultima-resaca`

## Qué cambia y por qué
Se conservan las diez armas, sus desbloqueos y las mecánicas arcade. La versión web usa sprites y sonidos de Freedoom 0.13.0 (BSD-3-Clause): pistola, escopeta, motosierra, doble cañón, minigun y armas de energía, con fusil, revólver, hacha y acciones especiales adaptados para completar el repertorio. Cada arma tiene fotogramas de reposo, ataque y transición/recarga; las variantes duales combinan los sprites libres. No se publica ningún recurso del PK3 privado; el juego nativo lo puede seguir usando si existe. El usuario puede elegir los sprites libres en local con `--freedoom`. Los recursos están en PNG y WAV importados por Godot y los originales íntegros no se incluyen en el repositorio.

## Dónde está
`tools/importar_armas_freedoom.py`, `noche/arcade/vista_brutal.gd`, `noche/arcade/recursos_freedoom/`, `tools/prueba_vista_brutal.gd`. Fuente: [Freedoom 0.13.0](https://github.com/freedoom/freedoom/releases/tag/v0.13.0); ZIP SHA256 `3f9b264f3e3ce503b4fb7f6bdcb1f419d93c7b546f4df3e874dd878db9688f59`. Incluye COPYING y créditos del proyecto, sin afiliación oficial.

## Cómo comprobarlo
Ejecutar `godot --path . -- --centro --arcade --freedoom` y comprobar armas en HUD; prueba dedicada `tools/prueba_vista_brutal.gd -- --freedoom`. Prueba forzada con cero fallos, los diez conjuntos cargados, animaciones de ataque/recarga y 14 sonidos. Las trece pruebas del Arcade también pasaron. La versión nativa con recursos locales conserva el arte anterior.

## Al integrar
Cambios de presentación y audio exclusivamente en Arcade. Los recursos libres quedan separados de los originales de Brutal Doom, que siguen ignorados en Git.

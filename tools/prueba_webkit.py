"""Prueba la exportación web en WebKit con el perfil táctil de iPhone 15."""
import sys
import time

from playwright.sync_api import sync_playwright


# Acotar el coste de reproducir una regresión. Una copia estéreo de la
# canción ocupa 26 MiB y antes se creaba otra en cada fotograma.
PROBE = """
window.copiasLargas = 0
window.buferes = 0
const crear = AudioContext.prototype.createBuffer
AudioContext.prototype.createBuffer = function(canales, muestras, frecuencia) {
    window.buferes++
    if (muestras > 30 * frecuencia && ++window.copiasLargas > 3)
        throw Error('Se está copiando una pista larga en cada fotograma')
    return crear.call(this, canales, muestras, frecuencia)
}
window.perdidaGL = false
addEventListener('webglcontextlost', () => window.perdidaGL = true, true)
"""


def probar(pw, url):
    perfil = dict(pw.devices["iPhone 15"])
    perfil.pop("default_browser_type", None)
    navegador = pw.webkit.launch()
    pagina = navegador.new_page(**perfil)
    errores, visitas = [], []
    pagina.add_init_script(PROBE)
    pagina.on("pageerror", lambda e: errores.append(str(e)))
    pagina.on("crash", lambda _: errores.append("Cierre del proceso"))
    pagina.on("console", lambda m: errores.append(m.text) if "SCRIPT ERROR" in m.text else None)
    pagina.on("framenavigated", lambda f: visitas.append(f.url) if f == pagina.main_frame else None)
    pagina.goto(url)
    pagina.select_option("#mission", "historia")
    pagina.locator("#solo").tap()
    pagina.locator("#status").wait_for(state="hidden", timeout=120000)
    inicio = time.monotonic()
    pagina.wait_for_timeout(2000)
    pagina.evaluate('window.dispatchEvent(new PageTransitionEvent("pageshow", {persisted:true}))')

    def comprobar():
        assert not errores, errores
        assert len(visitas) == 1, visitas
        assert pagina.evaluate("window.storyMode && !window.perdidaGL && !window.copiasLargas")

    for ancho, alto, x in [(852, 393, 111), (393, 852, 90)]:
        pagina.set_viewport_size({"width": ancho, "height": alto})
        pagina.wait_for_timeout(1000)
        comprobar()
        w, h = pagina.locator("#canvas").evaluate("c => [c.width, c.height]")
        assert (w > h) == (ancho > alto) and min(w, h) <= 540 and max(w, h) <= 1152, (w, h)
        pagina.touchscreen.tap(x, 26)
        pagina.wait_for_function("() => window.andujarMenu")
        pagina.keyboard.press("Escape")
        pagina.wait_for_function("() => !window.andujarMenu")
        pagina.keyboard.down("w")
        pagina.wait_for_timeout(3500)
        pagina.keyboard.up("w")
        print(f"Controles correctos en {w} × {h}", flush=True)

    # Mantener la sesión más allá del antiguo cierre de WebKit y comprobar
    # que la partida sigue recibiendo entradas al terminar la espera.
    while time.monotonic() - inicio < 80:
        pagina.wait_for_timeout(1000)
        comprobar()
    pagina.touchscreen.tap(36, 26)
    pagina.wait_for_function("() => window.andujarMenu")
    pagina.keyboard.press("Escape")
    pagina.wait_for_function("() => !window.andujarMenu")
    comprobar()
    print("Historia estable durante 80 s, sin recargas ni copias largas de audio")
    # El retumbo de la quinta misión comparte reproductor con los temblores.
    # Antes se volvía a disparar en cada fotograma durante 5,5 segundos.
    pagina.keyboard.press("F8")
    pagina.wait_for_function("() => window.andujarMenu")
    for _ in range(4):
        pagina.keyboard.press("Tab")
    antes = pagina.evaluate("window.buferes")
    pagina.keyboard.press("Enter")
    pagina.wait_for_function("() => !window.andujarMenu")
    pagina.wait_for_timeout(6000)
    comprobar()
    nuevos = pagina.evaluate("window.buferes") - antes
    assert 0 < nuevos < 12, f"Se crearon {nuevos} búferes durante el temblor"
    print(f"Misión 5 sin repetición por fotograma, {nuevos} búferes en 6 s")
    navegador.close()


if __name__ == "__main__":
    with sync_playwright() as playwright:
        probar(playwright, sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8833/")

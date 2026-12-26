#!/usr/bin/env python3
"""Taller de pruebas de Arcade en Linux sin pantalla ni gráfica.

  taller.py preparar                      baja Godot, copia el proyecto y lo importa
  taller.py pruebas [suite …]             pasa las suites de tools/equipo.py (todas, o las que digas)
  taller.py captura SCRIPT [ANCHO ALTO]   ejecuta tools/taller/SCRIPT.gd con ventana virtual
  taller.py web                           exporta la web y entra en La Subida con un navegador

Trabaja siempre sobre una copia, en la carpeta TALLER (por defecto, /tmp/taller-andoomjar):
ni el proyecto ni las partidas guardadas se tocan. Las capturas quedan en TALLER/capturas.
Para captura: MET=gl_compatibility imita la web; MODO=deck usa el perfil de Steam Deck; T=segundos.
"""
import os, re, shutil, subprocess, sys, time, urllib.request, zipfile
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
T = Path(os.environ.get("TALLER", "/tmp/taller-andoomjar"))
COPIA, GODOT = T / "copia", T / "godot" / "Godot_v4.7.2-stable_linux.x86_64"
BASE = "https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable"
SUMA = "cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4"
# Suites que arrancan con otros argumentos.
GIRO = {"arcade_vertical", "arcade_asistencia", "arcade_gyro"}
TACTIL = {"arcade_tactil", "arcade_sierra_encuadre", "arcade_feedback", "arcade_checkpoint", "arcade_menu", "arcade_clasico"}


def copiar():
    r = subprocess.run(["git", "ls-files", "-coz", "--exclude-standard"], cwd=RAIZ, stdout=subprocess.PIPE, check=True)
    lista = {n for n in r.stdout.decode().split("\0") if n and (RAIZ / n).is_file()}
    apunte = T / "copiados.txt"
    for n in set(apunte.read_text().split("\n") if apunte.exists() else []) - lista - {""}:
        (COPIA / n).unlink(missing_ok=True)
    for n in lista:
        a, b = RAIZ / n, COPIA / n
        x = a.stat()
        if b.exists() and (b.stat().st_size, int(b.stat().st_mtime)) == (x.st_size, int(x.st_mtime)):
            continue
        b.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(a, b)
    apunte.write_text("\n".join(sorted(lista)))


def casa(n):
    h = T / "casas" / n
    shutil.rmtree(h, ignore_errors=True)
    h.mkdir(parents=True)
    return dict(os.environ, HOME=str(h), XDG_DATA_HOME=str(h / "d"), XDG_CONFIG_HOME=str(h / "c"), XDG_CACHE_HOME=str(h / "k"), CAPTURAS=str(T / "capturas"))


def preparar():
    for d in (COPIA, GODOT.parent, T / "capturas", T / "registros"):
        d.mkdir(parents=True, exist_ok=True)
    if not GODOT.exists():
        z = T / "godot.zip"
        urllib.request.urlretrieve(BASE + "_linux.x86_64.zip", z)
        assert sha256(z.read_bytes()).hexdigest() == SUMA, "El Godot descargado no es el esperado"
        zipfile.ZipFile(z).extractall(GODOT.parent)
        GODOT.chmod(0o755)
        z.unlink()
    copiar()
    s = time.time()
    with open(T / "registros" / "importar.log", "w") as f:
        r = subprocess.run([GODOT, "--headless", "--path", COPIA, "--import"], env=casa("importar"), stdout=f, stderr=subprocess.STDOUT)
    print("importado en", round(time.time() - s), "s, salida", r.returncode)
    return r.returncode


def pruebas(solo):
    copiar()
    src = (COPIA / "tools/equipo.py").read_text()
    src = src[src.index("for test, marker in ["):]
    pares = re.findall(r'\("(\w+)",\s*"([^"]+)"\)', src[:src.index("]:")])
    assert not set(solo) - {t for t, _ in pares}, "Suite desconocida"
    mal = []

    def una(par):
        t, marca = par
        if t in GIRO:
            a = ["--tactil"]
        elif t == "arcade_records_integracion":
            a = ["--centro", "--arcade", "--tactil", "--solo"]
        else:
            a = ["--centro", "--visita" if t == "arbolado_y_contenedores_3d" else "--arcade"]
            a += [] if t in ("arcade_audio", "arbolado_y_contenedores_3d") else ["--solo"]
            a += ["--tactil"] if t in TACTIL else []
            a += ["--deck"] if t == "arcade_deck" else []
        s = time.time()
        try:
            r = subprocess.run([GODOT, "--headless", "--path", COPIA, "--script", f"res://tools/prueba_{t}.gd", "--", *a],
                               env=casa(t), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=170)
            o, c = r.stdout.decode(errors="replace"), r.returncode
        except subprocess.TimeoutExpired as x:
            o, c = (x.stdout or b"").decode(errors="replace"), "TIEMPO"
        (T / "registros" / f"{t}.log").write_text(o)
        bien = marca in o and c == 0
        print("OK  " if bien else "MAL ", t, c, round(time.time() - s), "s", flush=True)
        if not bien:
            mal.append(t)
            print("\n".join("     " + l for l in o.split("\n") if re.match(r"FALLO|SCRIPT ERROR|.*Parse Error|ERROR", l))[:1500], flush=True)

    with ThreadPoolExecutor(3) as x:
        list(x.map(una, [p for p in pares if not solo or p[0] in solo]))
    print("FIN ·", "todo bien" if not mal else "fallan: " + " ".join(mal))
    return bool(mal)


def captura(guion, ancho="960", alto="540"):
    copiar()
    e = casa("captura-" + guion)
    icd = "/usr/share/vulkan/icd.d/lvp_icd.json"
    if os.path.exists(icd):
        e["VK_ICD_FILENAMES"] = icd
    deck = ["--deck", "--deck-ventana"] if os.environ.get("MODO") == "deck" else []
    r = subprocess.run(["timeout", os.environ.get("T", "110"), "xvfb-run", "-a", "-s", f"-screen 0 {ancho}x{alto}x24", GODOT,
                        "--rendering-method", os.environ.get("MET", "forward_plus"), "--path", COPIA, "--resolution", f"{ancho}x{alto}",
                        "--script", f"res://tools/taller/{guion}.gd", "--", "--centro", "--arcade", "--solo", *deck], env=e)
    print("salida", r.returncode, "·", T / "capturas")
    return r.returncode


def web():
    plantillas = T / "casa-web/.local/share/godot/export_templates/4.7.2.stable"
    if not (plantillas / "web_nothreads_release.zip").exists():
        print("Falta web_nothreads_release.zip (de", BASE + "_export_templates.tpz) en", plantillas)
        return 1
    e = dict(os.environ, HOME=str(T / "casa-web"))
    r = subprocess.run([sys.executable, RAIZ / "tools/arcade_web/exportar.py", "--godot", GODOT], env=e, cwd=RAIZ, stdout=subprocess.DEVNULL)
    if r.returncode:
        return r.returncode
    e = dict(os.environ, SOFTWARE_GL="1", DIST=str(RAIZ / "sitio/dist"), CAPTURAS=str(T / "capturas"))
    return subprocess.run(["timeout", "300", "node", RAIZ / "tools/taller/web_subida.cjs"], env=e).returncode


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or a[0] not in ("preparar", "pruebas", "captura", "web"):
        sys.exit(__doc__)
    sys.exit({"preparar": lambda: preparar(), "pruebas": lambda: pruebas(a[1:]), "captura": lambda: captura(*a[1:]), "web": lambda: web()}[a[0]]())

"""Informe compartido y pruebas locales. Python 3.9+, sin paquetes externos."""
import argparse
from itertools import combinations
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
TASKS = "docs/memoria/tareas"
NOTES = "docs/cambios"


def run(*args, check=True):
    return subprocess.run(args, cwd=ROOT, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, encoding="utf-8",
                          errors="replace", check=check)


def git(*args):
    return run("git", *args).stdout.strip()


def paths(*args):
    return set(filter(None, git(*args).split("\0")))


def overlap(a, b):
    return {x for x in a for y in b if x == y or x.startswith(y + "/") or y.startswith(x + "/")}


def tasks(refs, planned):
    versions = {}
    local = {p.relative_to(ROOT).as_posix(): p.read_text(encoding="utf-8")
             for p in (ROOT / TASKS).glob("*.md")}
    for file, body in local.items():
        versions.setdefault((file, body.strip()), []).append("local")
    for ref in refs:
        for file in paths("ls-tree", "-r", "--name-only", "-z", ref, "--", TASKS):
            if file.endswith(".md"):
                versions.setdefault((file, git("show", ref + ":" + file)), []).append(ref)
    active = []
    seen = set()
    for (file, body), sources in versions.items():
        if file in seen:
            print("Revisar versiones diferentes de", file, sources)
        seen.add(file)
        fields = dict(re.findall(r"^(\w+):[ \t]*(.*)$", body, re.M))
        state = fields.get("Estado", "Sin estado")
        if state == "Hecha":
            continue
        label = f"{file} · {state} · {fields.get('Responsable', '?')} · {', '.join(sources)}"
        print(label)
        if state == "Pendiente":
            continue
        files = {f.strip(" \x60/") for f in fields.get("Archivos", "").split(",")} - {""}
        active.append((file, files))
        if overlap(files, planned):
            print("  Coincide con tu trabajo", sorted(overlap(files, planned)))
    for (a, files), (b, other) in combinations(active, 2):
        if a != b and overlap(files, other):
            print("Tareas con rutas compartidas", a, b, sorted(overlap(files, other)))


def inicio(rutas):
    fetch = run("git", "fetch", "--prune", "origin", check=False)
    if fetch.returncode:
        print("SIN SINCRONIZAR. Se muestran las últimas referencias locales.", fetch.stdout)
    print(git("status", "-sb"))
    print(git("log", "-4", "--oneline"))
    print("Notas recientes\n" + git("log", "-3", "--format=%h %s", "--name-only", "--", NOTES))
    planned = {Path(p).as_posix().rstrip("/") for p in rutas}
    planned |= paths("diff", "--name-only", "-z", "HEAD")
    planned |= paths("ls-files", "-zo", "--exclude-standard")
    refs = git("for-each-ref", "--format=%(refname:short)", "refs/remotes/origin").splitlines()
    remote_tasks = []
    for ref in refs:
        if ref in ("origin", "origin/HEAD", "origin/gh-pages"):
            continue
        print(ref, git("log", "-1", "--oneline", ref))
        if run("git", "merge-base", "HEAD", ref, check=False).returncode:
            print("  Sin base común disponible")
            continue
        ahead, behind = map(int, git("rev-list", "--left-right", "--count", "HEAD..." + ref).split())
        if not behind:
            continue
        remote_tasks.append(ref)
        print(f"  {behind} commits remotos pendientes", git("log", "-3", "--oneline", "HEAD.." + ref))
        incoming = paths("diff", "-z", "--name-only", "--no-renames", "HEAD..." + ref)
        own = paths("diff", "-z", "--name-only", "--no-renames", ref + "...HEAD")
        matches = overlap(incoming, planned | own)
        if matches:
            print("  Revisar rutas comunes", sorted(matches))
        if ahead:
            test = run("git", "merge-tree", "--write-tree", "HEAD", ref, check=False)
            if test.returncode == 1:
                print("  Conflictos al simular la integración\n", test.stdout)
            elif test.returncode:
                print("  Git no pudo simular la integración, revisar manualmente")
    tasks(remote_tasks, planned)
    return int(bool(fetch.returncode))


def pruebas():
    godot = os.environ.get("GODOT") or shutil.which("godot") or shutil.which("godot4")
    if not godot:
        sys.exit("Indica en GODOT la ruta del ejecutable de Godot.")
    if git("branch", "--show-current").strip().startswith("arcade/"):
        failed = False
        for test, marker in [("arcade_olas", "ARCADE · 0 fallos"),
                             ("arcade_ritmo", "ARCADE RITMO · 0 fallos"),
                             ("arcade_jefes_direccionales", "ARCADE JEFES DIRECCIONALES · 0 fallos"),
                             ("arcade_balance_armas", "ARCADE BALANCE ARMAS · 0 fallos"),
                             ("arcade_ciclo_disparo", "ARCADE CICLO DISPARO · 0 fallos"),
                             ("arcade_ritmo_animacion", "ARCADE RITMO ANIMACION · 0 fallos"),
                             ("arcade_supervivencia", "ARCADE SUPERVIVENCIA · 0 fallos"),
                             ("arcade_atascos", "ARCADE ATASCOS · 0 fallos"),
                             ("arcade_hordas_cercanas", "ARCADE HORDAS CERCANAS · 0 fallos"),
                             ("arcade_seleccion_rapida", "ARCADE SELECCION RAPIDA · 0 fallos"),
                             ("arcade_horda_equivalente", "ARCADE HORDA EQUIVALENTE · 0 fallos"),
                             ("arcade_reglas_auditoria", "ARCADE REGLAS AUDITORIA · 0 fallos"),
                             ("arcade_equilibrio", "ARCADE EQUILIBRIO · 0 fallos"),
                             ("arcade_gestos", "ARCADE GESTOS · 0 fallos"),
                             ("arcade_armas_fluidas", "ARCADE ARMAS FLUIDAS · 0 fallos"),
                             ("arcade_fluidez", "ARCADE FLUIDEZ · 0 fallos"),
                             ("arcade_debilidades", "ARCADE DEBILIDADES · 0 fallos"),
                             ("arcade_recarga_gesto", "ARCADE RECARGA GESTO · 0 fallos"),
                             ("arcade_sellos", "ARCADE SELLOS · 0 fallos"),
                             ("arcade_reliquias", "ARCADE RELIQUIAS · 0 fallos"),
                             ("arcade_fuego_polvora", "ARCADE FUEGO Y PÓLVORA · 0 fallos"),
                             ("arcade_sesenta", "ARCADE SESENTA · 0 fallos"),
                             ("arcade_taberna", "ARCADE TABERNA · 0 fallos"),
                             ("arcade_builds", "ARCADE BUILDS · 0 fallos"),
                             ("arcade_leyendas", "ARCADE LEYENDAS · 0 fallos"),
                             ("arcade_cofres", "ARCADE COFRES · 0 fallos"),
                             ("arcade_lanzallamas", "ARCADE LANZALLAMAS · 0 fallos"),
                             ("arcade_marcos", "ARCADE MARCOS · 0 fallos"),
                             ("arcade_sangre", "ARCADE SANGRE · 0 fallos"),
                             ("arcade_ejecucion", "ARCADE EJECUCION · 0 fallos"),
                             ("arcade_horda_reliquias", "ARCADE HORDA RELIQUIAS · 0 fallos"),
                             ("arcade_rafaga", "ARCADE RAFAGA · 0 fallos"),
                             ("arcade_remate_sincronia", "ARCADE REMATE SINCRONIA · 0 fallos"),
                             ("arcade_feedback", "ARCADE FEEDBACK · 0 fallos"),
                             ("arcade_haptica", "ARCADE HAPTICA · 0 fallos"),
                             ("arcade_deck", "ARCADE STEAM DECK · 0 fallos"),
                             ("arcade_coop", "ARCADE COOPERATIVO · 0 fallos"),
                             ("arcade_actualizar", "ARCADE ACTUALIZAR · 0 fallos"),
                             ("arcade_records", "ARCADE RECORDS · 0 fallos"),
                             ("arcade_records_integracion", "ARCADE RECORDS INTEGRACION · 0 fallos"),
                             ("arcade_checkpoint", "ARCADE CHECKPOINT · 0 fallos"),
                             ("arcade_checkpoint_compatible", "ARCADE CHECKPOINT COMPATIBLE · 0 fallos"),
                             ("arcade_menu", "ARCADE MENU · 0 fallos"),
                             ("arcade_idioma", "ARCADE IDIOMA · 0 fallos"),
                             ("arcade_video", "ARCADE VIDEO · 0 fallos"),
                             ("arcade_port_pc", "ARCADE PORT PC · 0 fallos"),
                             ("arcade_clasico", "ARCADE CLASICO · 0 fallos"),
                             ("vista_brutal", "VISTA BRUTAL · 0 fallos"),
                             ("arcade_fpp_borde", "ARCADE FPP BORDE · 0 fallos"),
                             ("arcade_fpp_hd", "ARCADE FPP HD · 0 fallos"),
                             ("arcade_hud_armas", "ARCADE HUD ARMAS · 0 fallos"),
                             ("arcade_zonas", "ARCADE ZONAS · 0 fallos"),
                             ("arcade_arena_inicio", "ARCADE ARENA INICIO · 0 fallos"),
                             ("arcade_resaca", "ARCADE RESACA · 0 fallos"),
                             ("arcade_arsenal", "ARCADE ARSENAL · 0 fallos"),
                             ("arcade_pickups", "ARCADE PICKUPS · 0 fallos"),
                             ("arcade_pistola_video", "ARCADE PISTOLA VÍDEO · 0 fallos"),
                             ("arcade_sierra_encuadre", "ARCADE SIERRA ENCUADRE · 0 fallos"),
                             ("arcade_desbrozadora", "ARCADE DESBROZADORA · 0 fallos"),
                             ("arcade_lanzacohetes", "ARCADE LANZACOHETES · 0 fallos"),
                             ("arcade_lanzacohetes_arte", "ARCADE LANZACOHETES ARTE · 0 fallos"),
                             ("arcade_desbrozadora_arte", "ARCADE DESBROZADORA ARTE · 0 fallos"),
                             ("arcade_iglesia", "ARCADE IGLESIA · 0 fallos"),
                             ("arcade_puente", "ARCADE PUENTE · 0 fallos"),
                             ("arcade_subida", "ARCADE SUBIDA · 0 fallos"),
                             ("arcade_fogonero", "ARCADE FOGONERO · 0 fallos"),
                             ("arcade_piedras", "ARCADE PIEDRAS · 0 fallos"),
                             ("arcade_carga", "ARCADE CARGA PANTALLA · 0 fallos"),
                             ("arcade_santuario", "ARCADE SANTUARIO · 0 fallos"),
                             ("arcade_visita", "ARCADE VISITA · 0 fallos"),
                             ("arcade_municion", "ARCADE MUNICION · 0 fallos"),
                             ("arcade_demonios", "ARCADE DEMONIOS · 0 fallos"),
                             ("arcade_elenco_ritual", "ARCADE ELENCO RITUAL · 0 fallos"),
                             ("arcade_area_ritual", "ARCADE ÁREA RITUAL · 0 fallos"),
                             ("proyectiles_rituales_arte", "PROYECTILES RITUALES ARTE · 0 fallos"),
                             ("arcade_berserk_ballesta", "ARCADE BERSERK BALLESTA · 0 fallos"),
                             ("arcade_pentagrama", "ARCADE PENTAGRAMAS · 0 fallos"),
                             ("arcade_efectos", "ARCADE EFECTOS · 0 fallos"),
                             ("arcade_bordes", "ARCADE BORDES · 0 fallos"),
                             ("arcade_paleta", "ARCADE PALETA · 0 fallos"),
                             ("arcade_retrato", "ARCADE RETRATO · 0 fallos"),
                             ("arcade_cofrade_maza", "ARCADE COFRADE MAZA · 0 fallos"),
                             ("arcade_muertes", "ARCADE MUERTES · 0 fallos"),
                             ("arcade_caida", "ARCADE CAIDA · 0 fallos"),
                             ("arcade_tejados", "ARCADE TEJADOS · 0 fallos"),
                             ("arcade_decorado", "ARCADE DECORADO · 0 fallos"),
                             ("arcade_infierno", "ARCADE INFIERNO · 0 fallos"),
                             ("arcade_grietas", "ARCADE GRIETAS · 0 fallos"),
                             ("paredes_solidas", "· 0 fallos"),
                             ("arcade_bomba", "ARCADE BOMBA · 0 fallos"),
                             ("arcade_bomba_niveles", "ARCADE BOMBA NIVELES · 0 fallos"),
                             ("arcade_presentacion", "ARCADE PRESENTACION · 0 fallos"),
                             ("arcade_acciones", "ARCADE ACCIONES · 0 fallos"),
                             ("arcade_acciones_fpp", "ARCADE ACCIONES FPP HD · 0 fallos"),
                             ("fragmentos_demonios", "ARCADE FRAGMENTOS · 0 fallos"),
                             ("remate_tercera", "REMATE TERCERA · 0 fallos"),
                             ("arcade_congelacion_remate", "ARCADE CONGELACION REMATE · 0 fallos"),
                             ("remate_input_real", "REMATE ENTRADA REAL · 0 fallos"),
                             ("arcade_noche_arboles", "ARCADE NOCHE ARBOLADO · 0 fallos"),
                             ("arcade_granada_proyectil", "ARCADE GRANADA PROYECTIL · 0 fallos"),
                             ("cielo_infernal", "ARCADE CIELO ·"),
                             ("arcade_objetos", "ARCADE OBJETOS · 0 fallos"),
                             ("arcade_naranjos", "ARCADE ARBOLADO HD · 0 fallos"),
                             ("arcade_tactil", "ARCADE TÁCTIL · 0 fallos"),
                             ("arcade_vertical", "ARCADE VERTICAL · 0 fallos"),
                             ("arcade_asistencia", "ARCADE ASISTENCIA · 0 fallos"),
                             ("arcade_gyro", "ARCADE GIROSCOPIO · 0 fallos"),
                             ("arcade_audio", "ARCADE AUDIO · 0 fallos"),
                             ("impulsos_arcade", "IMPULSOS · 0 fallos"),
                             ("arcade_vehiculos", "ARCADE VEHÍCULOS · 0 fallos"),
                             ("arbolado_y_contenedores_3d", "MODELOS 3D · árboles 67 · contenedores 4 · fallos 0"),
                             ("decoracion_2d", "DECOR QA · 0 fallos"),
                             ("arcade_rendimiento", "ARCADE RENDIMIENTO · 0 fallos")]:
            args = ["--tactil"] if test in ("arcade_vertical", "arcade_asistencia", "arcade_gyro", "arcade_records_integracion") else [
                "--centro",
                *(["--visita"] if test == "arbolado_y_contenedores_3d" else ["--arcade"]),
                *([] if test in ("arcade_audio", "arbolado_y_contenedores_3d") else ["--solo"]),
                *(["--tactil"] if test in ("arcade_tactil", "arcade_sierra_encuadre", "arcade_feedback", "arcade_checkpoint", "arcade_menu", "arcade_clasico") else []),
                *(["--deck"] if test == "arcade_deck" else []),
            ]
            result = run(godot, "--headless", "--script",
                         f"tools/prueba_{test}.gd", "--", *args, check=False)
            success = (result.returncode == 0 and marker in result.stdout
                       and "SCRIPT ERROR:" not in result.stdout
                       and (test != "cielo_infernal" or re.search(r"ARCADE CIELO · .* · 0 fallos", result.stdout) is not None))
            print(test, "OK" if success else "FALLO", flush=True)
            if not success:
                print(result.stdout)
                failed = True
        return int(failed)
    cases = [("historia", ["--otro-orden"]), ("historia", ["--tactil"])]
    if (ROOT / "tools/prueba_cuerpos.gd").exists():
        cases.append(("cuerpos", []))
    failed = False
    for test, options in cases:
        result = run(godot, "--headless", "--quit-after", "650", "--script",
                     f"tools/prueba_{test}.gd", "--", "--centro", "--solo", "--historia",
                     *options, check=False)
        success = (result.returncode == 0 and test.upper() + " · fallos 0" in result.stdout
                   and "ERROR:" not in result.stdout)
        print(test, *options, "OK" if success else "FALLO", flush=True)
        if not success:
            print(result.stdout)
            failed = True
    return int(failed)


def comprobar():
    changed = paths("diff", "--cached", "--name-only", "--no-renames", "-z")
    if not changed:
        sys.exit("No hay archivos preparados.")
    added = paths("diff", "--cached", "--name-only", "--diff-filter=A", "-z")
    notes = [p for p in added if re.fullmatch(NOTES + r"/\d{4}-\d\d-\d\d-.+\.md", p)]
    if not notes:
        sys.exit("Prepara la nota nueva de docs/cambios junto con la implementación.")
    for note in notes:
        body = git("show", ":" + note)
        for part in ("Qué cambia y por qué", "Dónde está", "Cómo comprobarlo", "Al integrar"):
            if "## " + part not in body.splitlines():
                sys.exit(f"Falta {part} en {note}")
    print(git("diff", "--cached", "--name-status"))
    git("diff", "--cached", "--check")
    if any(p.startswith(("noche/", "andujar/", "tools/prueba_", "project.godot")) for p in changed):
        print("Pruebas sobre la copia de trabajo. Revisa cambios sin preparar.")
        return pruebas()
    return 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    sub.add_parser("inicio").add_argument("rutas", nargs="*")
    sub.add_parser("comprobar")
    sub.add_parser("pruebas")
    args = parser.parse_args()
    try:
        sys.exit(inicio(args.rutas) if args.action == "inicio" else
                 comprobar() if args.action == "comprobar" else pruebas())
    except subprocess.CalledProcessError as err:
        sys.exit(err.stdout or str(err))
    except OSError as err:
        sys.exit(str(err))

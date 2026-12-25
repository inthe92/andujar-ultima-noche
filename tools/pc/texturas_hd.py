#!/usr/bin/env python3
"""Reescala las texturas de la ciudad para la edición de PC.

uso: texturas_hd.py REALESRGAN SALIDA [filtro]

REALESRGAN es la carpeta de realesrgan-ncnn-vulkan (con `models/`). Los originales
no se tocan: lo nuevo va a SALIDA con la misma ruta. Lo que ya está hecho se salta.
Hasta 700 px de lado crece por cuatro; lo mayor, por dos (hasta 4096).
"""
import subprocess, sys, tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

RAIZ = Path(__file__).resolve().parents[2]
# Fuera quedan las tablas de datos y los relieves, que se leen texel a texel, y
# los demonios y armas: su animación y contorno dependen del píxel original.
LISTA = [f"andujar/atlas/{n}.png" for n in """adoquin asfalto baldosa granito marmol cesped
    capilla casas centro correos palacio san_miguel fleming tiendas ventana_iglesia hitos parque
    arboles arbolado_centro coches objetos_centro publico""".split()]
LISTA += [f"andujar/materiales/{n}.png" for n in
          "caliza ladrillo_viejo sillar soportal_caliza soportal_estuco tablones tejas".split()]
LISTA += [f"noche/atrezzo/atlas/{n}.png" for n in "calle frentes siniestro verbena".split()]
REPITE = {"adoquin", "asfalto", "baldosa", "granito", "marmol", "cesped", "caliza", "ladrillo_viejo",
          "sillar", "soportal_caliza", "soportal_estuco", "tablones", "tejas"}


def rellenar(im):
    """Lleva el color a lo transparente para que el borde no arrastre un halo."""
    a = np.asarray(im.getchannel("A"))
    if a.min() == 255:
        return im.convert("RGB")
    rgb = np.asarray(im.convert("RGB")).astype(np.float32)
    m = (a > 8).astype(np.float32)[..., None]
    base = Image.fromarray((rgb * m).astype(np.uint8)), Image.fromarray((m[..., 0] * 255).astype(np.uint8))
    out = rgb * m
    hecho = m.copy()
    for r in (2, 5, 12):
        c = np.asarray(base[0].filter(ImageFilter.BoxBlur(r))).astype(np.float32)
        p = np.asarray(base[1].filter(ImageFilter.BoxBlur(r))).astype(np.float32)[..., None] / 255
        v = (p > .01) & (hecho < .5)
        out = np.where(v, c / np.maximum(p, .01), out)
        hecho = np.where(v, 1, hecho)
    return Image.fromarray(out.clip(0, 255).astype(np.uint8))


def hacer(esr, rel, salida):
    im = Image.open(RAIZ / rel).convert("RGBA")
    w, h = im.size
    k = 4 if max(w, h) <= 700 else 2
    margen = 16 if Path(rel).stem in REPITE else 0
    rgb = rellenar(im)
    if margen:  # Con su propia vuelta alrededor, la junta sigue casando.
        t = np.asarray(rgb)
        rgb = Image.fromarray(np.pad(t, ((margen, margen), (margen, margen), (0, 0)), mode="wrap"))
    with tempfile.TemporaryDirectory() as d:
        a, b = Path(d) / "a.png", Path(d) / "b.png"
        rgb.save(a)
        subprocess.run([str(esr / "realesrgan-ncnn-vulkan"), "-i", str(a), "-o", str(b), "-n",
                        "realesr-animevideov3", "-s", str(k), "-m", str(esr / "models"), "-t", "160",
                        "-j", "1:1:1"], check=True, stderr=subprocess.DEVNULL)
        big = Image.open(b).convert("RGB")
    if margen:
        big = big.crop((margen * k, margen * k, margen * k + w * k, margen * k + h * k))
    # La red alisa: se devuelve la textura fina del original y un grano propio.
    ref = np.asarray(rellenar(im).resize((w * k, h * k), Image.NEAREST)).astype(np.float32)
    n = np.asarray(big).astype(np.float32)
    fino = ref - np.asarray(Image.fromarray(ref.astype(np.uint8)).filter(ImageFilter.GaussianBlur(k))).astype(np.float32)
    fino = np.asarray(Image.fromarray((fino * .5 + 128).clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(.6 * k / 2))).astype(np.float32) - 128
    azar = np.random.default_rng(w * h).normal(0, 1, n.shape[:2] + (1,))
    lum = n.mean(axis=2, keepdims=True) / 255
    n = n + fino * .55 + azar * 3.2 * (.35 + lum)
    out = Image.fromarray(n.clip(0, 255).astype(np.uint8))
    alfa = im.getchannel("A")
    if alfa.getextrema()[0] < 255:
        # Borde redondeado y firme, no un degradado que deje velo.
        g = np.asarray(alfa.resize((w * k, h * k), Image.BICUBIC).filter(ImageFilter.GaussianBlur(k * .45))).astype(np.float32)
        out = out.convert("RGBA")
        out.putalpha(Image.fromarray(((g - 128) * 2.6 + 128).clip(0, 255).astype(np.uint8)))
    destino = salida / rel
    destino.parent.mkdir(parents=True, exist_ok=True)
    out.save(destino)
    print(rel, (w, h), "->", out.size, flush=True)


if __name__ == "__main__":
    esr, salida = Path(sys.argv[1]), Path(sys.argv[2])
    for rel in LISTA:
        if len(sys.argv) > 3 and sys.argv[3] not in rel:
            continue
        if not (salida / rel).exists():
            hacer(esr, rel, salida)

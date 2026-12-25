#!/usr/bin/env python3
"""Estuco de los soportales a partir del arte ya pintado de la fachada blanca.

uso: genera_estuco_soportal.py ATLAS_CENTRO [SALIDA]

Cose retales de `andujar/atlas/centro.png` (vale el original o el reescalado de
texturas_hd.py) por la línea donde menos se nota, dando la vuelta por los bordes:
el resultado se repite sin costuras. No inventa trazo: todo sale del dibujo.
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

RAIZ = Path(__file__).resolve().parents[1]
LADO, TROZO, SOLAPE = 512, 64, 16
# Paño liso de la fachada, en píxeles del atlas original (1536 de ancho).
PANOS = [(480, 560, 532, 640), (616, 560, 674, 640), (393, 704, 460, 818), (692, 704, 762, 818)]


def corte(err):
    """Camino de arriba abajo con menos diferencia; True a su izquierda."""
    c = err.copy()
    for y in range(1, len(c)):
        a = np.pad(c[y - 1], 1, constant_values=np.inf)
        c[y] += np.minimum(np.minimum(a[:-2], a[1:-1]), a[2:])
    x = int(c[-1].argmin())
    m = np.zeros(err.shape, bool)
    for y in range(len(c) - 1, -1, -1):
        m[y, :x] = True
        if y:
            b = range(max(0, x - 1), min(c.shape[1], x + 2))
            x = min(b, key=lambda i: c[y - 1, i])
    return m


def main():
    im = Image.open(sys.argv[1]).convert("RGB")
    k = im.width / 1536
    src = np.asarray(im).astype(np.float32)
    zonas = [src[int(b * k):int(d * k), int(a * k):int(c * k)] for a, b, c, d in PANOS]
    media = np.mean([z.mean((0, 1)) for z in zonas], 0)
    # Todos los paños con la misma luz de fondo: así no se ven parches.
    for i, z in enumerate(zonas):
        t = Image.fromarray(z.clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(26))
        zonas[i] = z - (np.asarray(t).astype(np.float32) - media) * .7
    paso = TROZO - SOLAPE
    n = LADO // paso + (LADO % paso > 0)
    sitios = [round(i * LADO / n) for i in range(n)]
    azar = np.random.default_rng(7)
    out = np.zeros((LADO, LADO, 3), np.float32)
    lleno = np.zeros((LADO, LADO), bool)
    cand = [z[y:y + TROZO, x:x + TROZO] for z in zonas for y in range(0, z.shape[0] - TROZO, 4) for x in range(0, z.shape[1] - TROZO, 4)]
    pila = np.stack(cand)
    uso = np.zeros(len(pila))
    for y in sitios:
        for x in sitios:
            fy = (np.arange(TROZO) + y) % LADO
            fx = (np.arange(TROZO) + x) % LADO
            hay = lleno[np.ix_(fy, fx)]
            v = out[np.ix_(fy, fx)]
            e = ((pila - v) ** 2).sum(3)[:, hay].mean(1) if hay.any() else azar.random(len(pila))
            e = e * (1 + uso * .5)
            i = azar.choice(np.argsort(e)[:6])
            uso[max(0, i - 40):i + 40] += 1.5
            p = pila[i]
            d = ((p - v) ** 2).sum(2)
            deja = np.zeros((TROZO, TROZO), bool)
            s = SOLAPE
            if hay[s:-s, 0].all():
                deja[:, :s] |= corte(d[:, :s])
            if hay[s:-s, -1].all():
                deja[:, -s:] |= corte(d[:, -s:][:, ::-1])[:, ::-1]
            if hay[0, s:-s].all():
                deja[:s] |= corte(d[:s].T).T
            if hay[-1, s:-s].all():
                deja[-s:] |= corte(d[-s:][::-1].T).T[::-1]
            deja &= hay
            out[np.ix_(fy, fx)] = np.where(deja[..., None], v, p)
            lleno[np.ix_(fy, fx)] = True
    salida = Path(sys.argv[2]) if len(sys.argv) > 2 else RAIZ / "andujar/materiales/soportal_estuco.png"
    Image.fromarray(out.clip(0, 255).astype(np.uint8)).save(salida, optimize=True)


main()

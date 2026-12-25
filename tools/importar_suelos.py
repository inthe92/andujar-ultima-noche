"""Pasa a atlas la lámina de seis suelos dibujada para el juego.

Uso: importar_suelos.py LÁMINA

Tres columnas y dos filas sobre magenta: losa en damero, adoquín, baldosa / asfalto,
césped, granito. Cada celda se recorta de junta a junta para que case al repetirse
y se guarda a 256 px. El tamaño real de cada dibujo lo pone ciudad.gd (SUELOS).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ATLAS = Path(__file__).resolve().parents[1] / "andujar/atlas"
ORDEN = [["marmol", "adoquin", "baldosa"], ["asfalto", "cesped", "granito"]]
# Brillo medio con el que entra cada suelo: el de la noche ya estaba afinado así.
BRILLO = {"marmol": 172, "adoquin": 134, "baldosa": 172, "asfalto": 92, "cesped": 88, "granito": 158}
LADO = 256


def tramos(fuera):
    cortes = np.flatnonzero(np.diff(np.concatenate([[False], fuera, [False]]).astype(int)))
    return [(a, b) for a, b in cortes.reshape(-1, 2) if b - a > 200]


def coser(im, margen):
    """Asfalto y césped no tienen juntas: funde el borde con el lado opuesto."""
    for eje in (0, 1):
        im = np.moveaxis(im, eje, 0)
        n = len(im) - margen
        velo = np.linspace(0, 1, margen)[:, None, None]
        # Umbral por píxel en vez de fundido: no emborrona la gravilla ni las briznas.
        azar = np.random.default_rng(7).random(im[:margen].shape[:2])[..., None]
        im = np.concatenate([np.where(azar * 0.35 + 0.325 < velo, im[:margen], im[n:]), im[margen:n]])
        im = np.moveaxis(im, 0, eje)
    return im


def main():
    rgb = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
    magenta = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1] > 60
    columnas, filas = tramos(magenta.mean(0) < 0.5), tramos(magenta.mean(1) < 0.5)
    assert len(columnas) == 3 and len(filas) == 2, (columnas, filas)
    for j, fila in enumerate(ORDEN):
        for i, nombre in enumerate(fila):
            (x0, x1), (y0, y1) = columnas[i], filas[j]
            borde = 6 if nombre in ("asfalto", "cesped") else 2
            celda = rgb[y0 + borde:y1 - borde, x0 + borde:x1 - borde]
            if borde == 6:
                celda = coser(celda, 48)
            celda = celda * BRILLO[nombre] / celda.mean()
            capas = [Image.fromarray(celda[..., k]).resize((LADO, LADO), Image.Resampling.BOX) for k in range(3)]
            salida = np.clip(np.dstack([np.asarray(c) for c in capas]), 0, 255).round().astype(np.uint8)
            Image.fromarray(salida).save(ATLAS / f"{nombre}.png", optimize=True)
            print(nombre, salida.shape, salida.mean((0, 1)).round())


main()

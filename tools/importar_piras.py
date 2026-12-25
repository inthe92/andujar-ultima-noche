"""Pasa a atlas las láminas de piras, llamas y ajusticiados dibujadas para el juego.

Uso: importar_piras.py [--pilas F] [--llamas F] [--ajusticiados F]

Llegan sobre magenta. Las sombras y el humo vienen mezclados con el fondo: se separa
el color propio de la mezcla y se deja el borde duro de píxel. Cada dibujo se apoya
en la base de su casilla; los tres últimos colgados se apoyan en el techo.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image

SALIDA = Path(__file__).resolve().parents[1] / "noche/arcade/recursos_propios"
ESCALA = 0.4
# nombre: columnas, filas, ancho y alto de casilla, casillas que cuelgan
LAMINAS = {
    "pilas": ("piras.png", 3, 3, 288, 208, ()),
    "llamas": ("piras_llamas.png", 4, 3, 224, 184, ()),
    "ajusticiados": ("ajusticiados.png", 4, 2, 240, 320, (4, 5, 6)),
}


def separar(imagen):
    rgb = np.asarray(imagen.convert("RGB")).astype(np.float32)
    exceso = np.clip(np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1], 0, 255)
    alfa = 1 - exceso / 255
    propio = (rgb - (1 - alfa[..., None]) * np.array([255, 0, 255])) / np.maximum(alfa, 0.05)[..., None]
    return np.clip(propio, 0, 255), alfa


def main():
    p = argparse.ArgumentParser()
    for nombre in LAMINAS:
        p.add_argument("--" + nombre)
    args = vars(p.parse_args())
    for nombre, (fichero, cols, filas, ancho, alto, colgados) in LAMINAS.items():
        if not args[nombre]:
            continue
        color, alfa = separar(Image.open(args[nombre]))
        h, w = alfa.shape
        hoja = np.zeros((filas * alto, cols * ancho, 4), np.uint8)
        for k in range(cols * filas):
            i, j = k % cols, k // cols
            y0, y1, x0, x1 = j * h // filas, (j + 1) * h // filas, i * w // cols, (i + 1) * w // cols
            c, a = color[y0:y1, x0:x1], alfa[y0:y1, x0:x1]
            visible = a > 0.62
            ys = np.flatnonzero(visible.mean(1) > 0.004)
            xs = np.flatnonzero(visible.mean(0) > 0.004)
            # Las llamas conservan el centro de su casilla: si no, bailarían al animarse.
            if nombre == "llamas":
                xs = np.array([0, a.shape[1] - 1])
            c, a = c[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1], visible[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1].astype(np.float32)
            tam = (min(ancho, round(a.shape[1] * ESCALA)), min(alto, round(a.shape[0] * ESCALA)))
            # El color se reduce con el peso de lo visible: el borde no coge fondo.
            peso = np.asarray(Image.fromarray(a).resize(tam, Image.Resampling.BOX))
            capas = [np.asarray(Image.fromarray(c[..., q] * a).resize(tam, Image.Resampling.BOX)) / np.maximum(peso, 1e-3) for q in range(3)]
            pieza = np.dstack([np.clip(np.dstack(capas), 0, 255), (peso > 0.5) * 255.0]).round().astype(np.uint8)
            pieza[pieza[..., 3] == 0] = 0
            x = i * ancho + (ancho - tam[0]) // 2
            y = j * alto if k in colgados else (j + 1) * alto - tam[1]
            hoja[y:y + tam[1], x:x + tam[0]] = pieza
            print(nombre, k, "ancho %.3f alto %.3f" % (tam[0] / ancho, tam[1] / alto))
        Image.fromarray(hoja, "RGBA").save(SALIDA / fichero, optimize=True)
        print(fichero, hoja.shape, (SALIDA / fichero).stat().st_size)


main()

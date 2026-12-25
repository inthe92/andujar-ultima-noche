"""Pasa a atlas las láminas de monumentos y de tejas dibujadas para el juego.

Uso: importar_monumentos.py [--palacio F] [--san-miguel F] [--correos F] [--capilla F] [--tejas F]

Los monumentos llegan sobre magenta: se recorta el fondo, se limpia el cerco y se
reduce sin suavizar más de lo que ya trae la lámina. La de tejas trae cuatro
cuadrantes (teja roja, teja vieja, rasilla, cal con ladrillo) y se guarda como
cuatro capas que casan por los bordes. Después: preparar_fachadas.py con los
nombres tocados, catalogo_huecos.py y mascaras_cristales.py.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import binary_dilation, distance_transform_edt

ROOT = Path(__file__).resolve().parents[1]
ATLAS = ROOT / "andujar/atlas"
# Ancho y alto del atlas; la lámina de Correos pierde el cielo que le sobra.
MEDIDAS = {"palacio": (1288, 552), "san_miguel": (896, 1120), "correos": (1288, 444), "capilla": (768, 960)}
CAPA = 256


def recortar(imagen):
    rgb = np.asarray(imagen.convert("RGB"), dtype=np.float32)
    exceso = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
    fondo = exceso > 95
    # El cerco mezcla piedra y magenta: su color sale del píxel limpio más próximo.
    cerco = binary_dilation(fondo, iterations=3) & (exceso > 14)
    limpio = ~(fondo | cerco)
    cerca = distance_transform_edt(~limpio, return_distances=False, return_indices=True)
    rgb = rgb[tuple(cerca)]
    # En una cruz de dos píxeles no queda ninguno limpio: se le quita el tinte.
    orilla = binary_dilation(fondo, iterations=5)
    verde = rgb[..., 1]
    rgb[..., 0] = np.where(orilla, np.minimum(rgb[..., 0], verde * 1.55 + 8), rgb[..., 0])
    rgb[..., 2] = np.where(orilla, np.minimum(rgb[..., 2], verde), rgb[..., 2])
    return rgb, np.where(exceso > 55, 0.0, 1.0)


def monumento(nombre, origen):
    imagen = Image.open(origen).convert("RGB")
    ancho, alto = MEDIDAS[nombre]
    if nombre == "correos":
        sobra = imagen.height - round(imagen.width * alto / ancho)
        imagen = imagen.crop((0, sobra, imagen.width, imagen.height))
    rgb, alfa = recortar(imagen)
    capas = [Image.fromarray(np.float32(rgb[..., i])).resize((ancho, alto), Image.Resampling.BOX if imagen.width > ancho else Image.Resampling.NEAREST) for i in range(3)]
    velo = Image.fromarray(np.float32(alfa)).resize((ancho, alto), Image.Resampling.BOX)
    color = np.dstack([np.asarray(c) for c in capas])
    alfa = np.where(np.asarray(velo) > 0.5, 255, 0)
    salida = np.dstack([np.clip(color, 0, 255), alfa]).round().astype(np.uint8)
    Image.fromarray(salida, "RGBA").save(ATLAS / f"{nombre}.png", optimize=True)
    print(nombre, salida.shape, "opaco %.2f" % (alfa > 0).mean())


def periodo(gris, bajo, alto):
    """Separación entre hiladas: la que mejor superpone la lámina consigo misma."""
    perfil = gris - gris.mean()
    return max(range(bajo, alto), key=lambda k: (perfil[:-k] * perfil[k:]).mean())


def casar(rgb, banda=40):
    """Funde el borde con el opuesto para las piezas que no son una cuadrícula."""
    for eje in (0, 1):
        rgb = np.moveaxis(rgb, eje, 0)
        n = rgb.shape[0] - banda
        t = np.linspace(0, 1, banda)[:, None, None]
        # A saltos, no en degradado: la mezcla también es pixel art.
        t = (t > np.random.default_rng(7).random((banda, rgb.shape[1], 1))).astype(np.float32)
        cuerpo = rgb[:n].copy()
        cuerpo[:banda] = rgb[:banda] * t + rgb[n:] * (1 - t)
        rgb = np.moveaxis(cuerpo, 0, eje)
    return rgb


def tejas(origen):
    imagen = np.asarray(Image.open(origen).convert("RGB"), dtype=np.float32)
    m = imagen.shape[0] // 2
    hoja = Image.new("RGB", (CAPA * 2, CAPA * 2))
    for i, (x, y) in enumerate([(0, 0), (m, 0), (0, m), (m, m)]):
        rgb = imagen[y:y + m, x:x + m]
        gris = rgb.mean(axis=2)
        if i < 3:
            # Nueve hiladas justas, sin la fila de caballete ni el marco de arriba.
            paso = periodo(gris, 80, 120)
            filas = round(paso * 9)
            rgb = rgb[m - filas - 6:m - 6]
            print("hilada", paso, "px")
        else:
            rgb = casar(rgb)
        capa = Image.fromarray(np.uint8(rgb)).resize((CAPA, CAPA), Image.Resampling.BOX)
        hoja.paste(capa, (CAPA * (i % 2), CAPA * (i // 2)))
    hoja.save(ROOT / "andujar/materiales/tejas.png", optimize=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    for nombre in (*MEDIDAS, "tejas"):
        parser.add_argument("--" + nombre.replace("_", "-"), type=Path)
    args = vars(parser.parse_args())
    for nombre in MEDIDAS:
        if args[nombre]:
            monumento(nombre, args[nombre])
    if args["tejas"]:
        tejas(args["tejas"])


if __name__ == "__main__":
    main()

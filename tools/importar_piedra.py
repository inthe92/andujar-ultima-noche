"""Piedra de la trasera de San Miguel, ladrillo de la valla de su jardín y estatua del fraile.

Uso: importar_piedra.py LÁMINA_PIEDRA LÁMINA_ESTATUA

La lámina de piedra trae seis casillas sobre magenta; se usan sillares, caliza y ventana.
El murete real es de ladrillo viejo: se talla con el grano de esa misma piedra y los
colores de la foto. La estatua son ocho vistas cada 45 grados.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[1] / "andujar"


def guardar(im, medida, nombre):
    capas = [np.asarray(Image.fromarray(im[..., k].astype(np.float32)).resize(medida, Image.Resampling.BOX))
             for k in range(im.shape[2])]
    salida = np.dstack(capas)
    if salida.shape[2] == 4:  # color premultiplicado: el recorte no arrastra magenta
        a = salida[..., 3:]
        salida = np.dstack([salida[..., :3] / np.maximum(a, 1e-3), np.where(a > 0.5, 255, 0)])
        salida[salida[..., 3] == 0] = 0
    Image.fromarray(np.clip(salida, 0, 255).round().astype(np.uint8)).save(RAIZ / nombre, optimize=True)
    print(nombre, medida)


def main():
    rgb = np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(np.float32)
    fondo = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1] > 45
    alto, ancho = fondo.shape
    for k, nombre in enumerate(["sillar", "mamposteria", "caliza", "pilar", "albardilla", "ventana"]):
        x0, y0 = ancho * (k % 3) // 3, alto * (k // 3) // 2
        zona = ~fondo[y0:y0 + alto // 2, x0:x0 + ancho // 3]
        # Solo cuentan filas y columnas con dibujo de verdad, no el ruido del JPG.
        ys, xs = np.flatnonzero(zona.sum(1) > 12), np.flatnonzero(zona.sum(0) > 12)
        c = np.s_[y0 + ys[0]:y0 + ys[-1] + 1, x0 + xs[0]:x0 + xs[-1] + 1]
        im, dentro = rgb[c], ~fondo[c]
        if nombre in ("sillar", "caliza"):
            guardar(im[2:-2, 2:-2], (256, 256), f"materiales/{nombre}.png")
        elif nombre == "ventana":
            a = dentro.astype(np.float32)[..., None]
            guardar(np.dstack([im * a, a]), (150, 282), "atlas/ventana_iglesia.png")
    ladrillo()
    estatua(sys.argv[2])


def ladrillo():
    """Dieciséis hiladas finas de ladrillo de tejar, cada pieza con su tono y sus mellas."""
    azar = np.random.default_rng(23)
    grano = np.asarray(Image.open(RAIZ / "materiales/caliza.png")).astype(np.float32).mean(2)
    tonos = np.array([[204, 178, 134], [190, 158, 112], [214, 194, 154], [176, 138, 98],
                      [174, 126, 94], [150, 122, 92], [196, 168, 128], [132, 108, 84]], np.float32)
    im = np.empty((256, 256, 3), np.float32)
    im[:] = (104, 86, 64)  # mortero hundido
    im *= (0.80 + 0.4 * azar.random((256, 256, 1)))
    for fila in range(16):
        y, x = fila * 16, (fila % 2) * 26 + int(azar.integers(-4, 5))
        anchos = [52, 50, 54, 48, 52]
        for ancho in anchos:
            w, h = ancho - int(azar.integers(2, 4)), 16 - int(azar.integers(2, 4))
            oy, ox = azar.integers(6, 40), azar.integers(8, 60)
            pieza = grano[oy:oy + h, ox:ox + w] / 180.0
            pieza = 1 + (pieza - pieza.mean()) * 1.7
            color = tonos[azar.integers(len(tonos))] * azar.uniform(0.88, 1.08)
            luz = np.ones((h, w))
            luz[0], luz[:, 0], luz[-1], luz[:, -1], luz[-2] = 1.16, 1.07, 0.62, 0.76, 0.84
            comido = np.zeros((h, w), bool)
            for cy, cx in ((0, 0), (0, w - 1), (h - 1, 0), (h - 1, w - 1)):
                r = azar.uniform(0, 4.2)
                yy, xx = np.ogrid[:h, :w]
                comido |= abs(yy - cy) + abs(xx - cx) < r
            for j in range(h):
                for i in range(w):
                    if not comido[j, i]:
                        im[y + 1 + j, (x + i) % 256] = color * pieza[j, i] * luz[j, i]
            x += ancho
    guardar(im, (256, 256), "materiales/ladrillo_viejo.png")


def estatua(ruta):
    rgb = np.asarray(Image.open(ruta).convert("RGB")).astype(np.float32)
    fondo = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1] > 30
    alto, ancho = fondo.shape
    w, h = 76, 200
    hoja = np.zeros((h * 2, w * 4, 4), np.uint8)
    for k in range(8):
        x0, y0 = ancho * (k % 4) // 4, alto * (k // 4) // 2
        zona = ~fondo[y0:y0 + alto // 2, x0:x0 + ancho // 4]
        ys, xs = np.flatnonzero(zona.sum(1) > 12), np.flatnonzero(zona.sum(0) > 12)
        # La peana centra cada vista: es lo único que no cambia al girar.
        pie = np.flatnonzero(zona[ys[-1] - 12])
        cx, base = x0 + (pie[0] + pie[-1]) / 2, y0 + ys[-1] + 1
        lado = (ys[-1] + 1 - ys[0]) / (h - 2)
        x1 = round(cx - w * lado / 2)
        c = np.s_[round(base - h * lado):base, x1:x1 + round(w * lado)]
        a = (~fondo[c]).astype(np.float32)[..., None]
        im = np.dstack([rgb[c] * a, a])
        im = np.dstack([np.asarray(Image.fromarray(im[..., i]).resize((w, h), Image.Resampling.BOX)) for i in range(4)])
        opaco = im[..., 3] > 0.5
        v = np.zeros((h, w, 4), np.uint8)
        v[..., :3] = np.clip(im[..., :3] / np.maximum(im[..., 3:], 1e-3), 0, 255)
        v[..., 3] = 255
        v[~opaco] = 0
        hoja[k // 4 * h:(k // 4 + 1) * h, k % 4 * w:(k % 4 + 1) * w] = v
    Image.fromarray(hoja).save(RAIZ.parent / "noche/objetos/fraile_san_miguel.png", optimize=True)
    print("estatua", hoja.shape)


main()

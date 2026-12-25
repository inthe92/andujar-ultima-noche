#!/usr/bin/env python3
"""Recorta la hoja de la pistola (12 poses sobre magenta, 4x3) y la coloca donde
estaba la anterior. El fogonazo y el casquillo salen del arte de las otras armas.

  python3 tools/importar_pistola_propia.py HOJA.jpg
"""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[1] / 'noche/arcade/recursos_propios'
DEST = ROOT / 'armas/pistola'
DENSIDAD = 2
# Borde derecho de cada pose (la muñeca que sujeta el arma) sobre la lona de 320x168,
# el de la hoja anterior: así la pistola no salta de un dibujo al siguiente.
POSES = [('reposo', 207.), ('retroceso1', 214.), ('retroceso2', 215.), ('recarga01', 226.), ('recarga02', 238.), ('recarga03', 238.),
         ('recarga04', 238.), ('recarga05', 237.), ('recarga06', 234.), ('recarga07', 230.), ('recarga08', 223.), ('recarga09', 213.)]
# La hoja dibuja las poses algo más grandes que las antiguas: mismo tamaño en pantalla.
ESCALA = 480 / 1.3636 / 1.6 / 1.115


def limpiar(ruta):
    a = np.asarray(Image.open(ruta).convert('RGB')).astype(np.float32)
    fondo = np.median(a.reshape(-1, 3), axis=0)
    m = np.minimum(a[..., 0], a[..., 2]) - a[..., 1]
    alfa = 1 - np.clip((m - 60) / 110, 0, 1)
    k = np.clip(alfa, .02, 1)[..., None]
    c = np.clip((a - (1 - k) * fondo) / k, 0, 255)
    sobra = np.clip(np.minimum(c[..., 0], c[..., 2]) - c[..., 1] - 6, 0, None)
    c[..., 0] -= sobra; c[..., 2] -= sobra
    # Un dedo llegó teñido por el fondo: vuelve al tono de piel del resto de la hoja.
    r, g, b = c[..., 0], c[..., 1], c[..., 2]
    rosa = (r > 150) & (r - g > 70) & (b > g * .92)
    c[rosa] = (r[rosa] * .94)[:, None] * np.array([1., .66, .47])
    return np.dstack([c, alfa * 255]).clip(0, 255)


def reducir(q, tam):
    q = q.astype(np.float32).copy(); q[..., :3] *= q[..., 3:] / 255
    q = np.dstack([np.asarray(Image.fromarray(q[..., j]).resize(tam, Image.LANCZOS)) for j in range(4)])
    al = np.clip(q[..., 3:], 1, 255)
    q[..., :3] = np.where(q[..., 3:] > 1, q[..., :3] * 255 / al, 0)
    q[..., 3] = np.where(q[..., 3] > 236, 255, np.where(q[..., 3] < 20, 0, q[..., 3]))
    return Image.fromarray(q.clip(0, 255).astype(np.uint8))


def fogonazo():
    """El de la escopeta, con el trozo que tapaba el cañón repuesto desde el lado opuesto."""
    im = np.asarray(Image.open(ROOT / 'armas/escopeta/destello.png').convert('RGBA')).astype(np.float32)
    e = im.shape[1] / 290; cx, cy = round(108 * e), round(132 * e); r = min(cx, cy)
    f = im[cy - r:cy + r + 1, cx - r:cx + r + 1].copy()
    yy, xx = np.mgrid[-r:r + 1, -r:r + 1]
    ang = np.degrees(np.arctan2(yy, xx))
    tapa = (ang > 8) & (ang < 150)
    f[tapa] = f[::-1, ::-1][tapa]
    borde = np.clip((1 - np.hypot(xx, yy) / r) / .12, 0, 1)
    f[..., 3] *= borde
    return Image.fromarray(f.clip(0, 255).astype(np.uint8))


def casquillo():
    im = np.asarray(Image.open(ROOT / 'armas/fusil/destello1.png').convert('RGBA')).copy()
    l, n = nd.label(im[..., 3] > 200); H, W = im.shape[:2]
    for j in range(1, n + 1):
        ys, xs = np.nonzero(l == j)
        if len(ys) > 60 and xs.min() > W * .6 and ys.max() < H * .5:
            z = im[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy(); z[l[ys.min():ys.max() + 1, xs.min():xs.max() + 1] != j] = 0
            z = Image.fromarray(z); return z.resize((round(z.width * .78), round(z.height * .78)), Image.LANCZOS)
    raise SystemExit('No encuentro el casquillo')


def main():
    q = limpiar(sys.argv[1]); H, W = q.shape[:2]; f = ESCALA / (W / 4) * DENSIDAD
    lonas = {}
    for i, (nombre, derecha) in enumerate(POSES):
        x0, x1, y0, y1 = W * (i % 4) // 4, W * (i % 4 + 1) // 4, H * (i // 4) // 3, H * (i // 4 + 1) // 3
        z = q[y0:y1, x0:x1].copy()
        l, n = nd.label(z[..., 3] > 90)
        t = nd.sum(np.ones_like(l), l, range(1, n + 1))
        z[~nd.binary_dilation(np.isin(l, [j + 1 for j in range(n) if t[j] > 400]), iterations=2)] = 0
        ys, xs = np.nonzero(z[..., 3] > 90); z = z[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        p = reducir(z, (round(z.shape[1] * f), round(z.shape[0] * f)))
        lona = Image.new('RGBA', (320 * DENSIDAD, 168 * DENSIDAD))
        lona.paste(p, (round(derecha * DENSIDAD) - p.width, 168 * DENSIDAD - p.height)); lonas[nombre] = lona
    def boca_de(nombre, baja):
        ys, xs = np.nonzero(np.asarray(lonas[nombre])[..., 3] > 128)
        return int(xs[ys < ys.min() + 8].mean()), int(ys.min()) + baja
    # El fogonazo va con el arma aún en su sitio; el siguiente dibujo ya es la patada.
    # Así tampoco sube hasta la mira ni obliga a hundir el arma.
    boca = boca_de('reposo', 10)
    luz = fogonazo(); luz = luz.resize((round(luz.width * 1.12), round(luz.height * 1.12)), Image.LANCZOS)
    d = Image.new('RGBA', lonas['reposo'].size); d.paste(luz, (boca[0] - luz.width // 2, boca[1] - luz.height // 2))
    lonas['destello'] = Image.alpha_composite(d, lonas['reposo'])
    c = casquillo(); boca = boca_de('retroceso1', 6)
    for nombre, at in (('retroceso1', (66, 34)), ('retroceso2', (112, 2))):
        capa = Image.new('RGBA', d.size); capa.paste(c.rotate(-25 if nombre == 'retroceso2' else 0, expand=True, resample=Image.BICUBIC), (boca[0] + at[0], boca[1] + at[1]))
        lonas[nombre] = Image.alpha_composite(capa, lonas[nombre])
    DEST.mkdir(parents=True, exist_ok=True)
    marcos = {}
    for nombre in ['reposo', 'destello', 'retroceso1', 'retroceso2'] + ['recarga%02d' % i for i in range(1, 10)]:
        lona = lonas[nombre]; b = lona.getbbox(); b = (b[0] & ~1, b[1] & ~1, b[2] + (b[2] & 1), b[3])
        im = lona.crop(b); im.save(DEST / (nombre + '.png'), optimize=True)
        marcos[nombre] = {'file': 'armas/pistola/%s.png' % nombre, 'x': b[0] // 2, 'y': b[1] // 2, 'density': DENSIDAD}
        print(nombre, im.size, marcos[nombre]['x'], marcos[nombre]['y'])
    ruta = ROOT / 'armas_propias.json'; datos = json.loads(ruta.read_text())
    datos['sets']['pistola'] = {'frames': marcos, 'states': {'idle': ['reposo'], 'fire': ['destello', 'retroceso1', 'retroceso2', 'reposo'],
                                'reload': ['recarga%02d' % i for i in range(1, 10)] + ['reposo'], 'select': ['recarga09', 'reposo']}}
    ruta.write_text(json.dumps(datos, ensure_ascii=False, separators=(',', ':')) + ('\n' if ruta.read_text().endswith('\n') else ''))


if __name__ == '__main__':
    main()

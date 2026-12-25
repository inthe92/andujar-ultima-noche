"""Bake bevels, contact shadows and material masks from the Andújar facade atlases.

Run with Python, Pillow, NumPy and SciPy. The optional source sheet has four
equal quadrants in this order: lime plaster, fired clay, limestone, painted iron.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter, maximum_filter

ROOT = Path(__file__).resolve().parents[1]
ATLAS = ROOT / "andujar/atlas"
MATERIALS = ROOT / "andujar/materiales"
FACADES = ("fleming", "casas", "tiendas", "palacio", "capilla", "correos", "san_miguel", "centro")


def smooth(low, high, values):
    t = np.clip((values - low) / (high - low), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def window_interiors(name, rgb, luminance):
    r, g, b = np.moveaxis(rgb, -1, 0)
    blue_gray = (b - r > 0.025) & (b - r < 0.26) & (b - g < 0.16) & (luminance < 0.64)
    dark_opening = (luminance < 0.30) & (np.max(rgb, axis=-1) - np.min(rgb, axis=-1) < 0.22)
    inside = blue_gray | dark_opening
    painted_sign = np.zeros(inside.shape, dtype=bool)
    if name == "fleming":
        y = np.arange(inside.shape[0])[:, None]
        row_height = inside.shape[0] // 6
        painted_sign = np.broadcast_to(
            ((y >= 2 * row_height) & (y < 4 * row_height) & ((y % row_height) < 60))
            | (y >= row_height * 4),
            inside.shape,
        )
        inside &= ~painted_sign
    return inside, painted_sign


def bake_relief(name):
    rgba = np.asarray(Image.open(ATLAS / f"{name}.png").convert("RGBA"), dtype=np.float32) / 255.0
    valid = rgba[..., 3] > 0.5
    rgb = rgba[..., :3].copy()
    # Extend colors past transparent silhouettes before differentiating.
    if not valid.all():
        nearest = distance_transform_edt(~valid, return_distances=False, return_indices=True)
        rgb = rgb[tuple(nearest)]
    luminance = rgb @ np.array([0.24, 0.68, 0.08], dtype=np.float32)
    interior, painted = window_interiors(name, rgb, luminance)
    inside = smooth(0.33, 0.71, gaussian_filter(interior.astype(np.float32), 1.5))
    # A softer contact shadow around recesses, plus a bevel at the edge.
    cavity = gaussian_filter(inside, 3.6 if name == "fleming" else 2.8)
    fine = luminance - gaussian_filter(luminance, 3.6)
    broad = gaussian_filter(luminance, 1.2) - gaussian_filter(luminance, 8.0)
    height = gaussian_filter(0.29 * luminance + 0.48 * broad + 0.14 * fine - 0.58 * inside, 0.65)
    height = np.where(painted, gaussian_filter(height, 6), height)
    dy, dx = np.gradient(height)
    slope = np.clip(-np.dstack((dx, dy)) * 8.1, -0.94, 0.94)
    # Stronger ambient occlusion in the deepest part of an opening.
    ambient = np.clip(1.0 - 0.23 * cavity - 0.11 * inside, 0.50, 1.0)
    construction = np.where(painted, 0.31, 1.0 - 0.91 * gaussian_filter(inside, 0.65))
    normals_ao = np.dstack((slope * 0.50 + 0.50, ambient, construction))
    normal_map = Image.fromarray(np.uint8(np.rint(normals_ao * 255)))
    if max(normal_map.size) > 1024:
        normal_map = normal_map.resize(tuple(n // 2 for n in normal_map.size), Image.Resampling.BOX)
    normal_map.save(MATERIALS / f"{name}_relieve.png")


def periodic_detail(gray):
    """Match opposite edges while keeping chips and pitting across the tile."""
    width = gray.shape[0]
    t = (np.arange(width, dtype=np.float32) + 0.5) / width
    ramp = smooth(0.0, 0.22, t) * smooth(0.0, 0.22, 1.0 - t)
    shifted = np.roll(gray, width // 2, axis=1)
    gray = gray * ramp[None, :] + shifted * (1.0 - ramp[None, :])
    shifted = np.roll(gray, width // 2, axis=0)
    return gray * ramp[:, None] + shifted * (1.0 - ramp[:, None])


def pack_surface_samples(source):
    image = Image.open(source).convert("L")
    wide, tall = image.size
    channels = []
    for row in range(2):
        for column in range(2):
            bounds = (column * wide // 2, row * tall // 2, (column + 1) * wide // 2, (row + 1) * tall // 2)
            tile = image.crop(bounds).resize((256, 256), Image.Resampling.LANCZOS)
            gray = periodic_detail(np.asarray(tile, dtype=np.float32) / 255.0)
            mean = np.median(gray)
            contrast = max(0.06, np.percentile(gray, 85) - np.percentile(gray, 15))
            channels.append(np.clip((gray - mean) / (contrast * 2.6) + 0.50, 0.04, 0.96))
    Image.fromarray(np.uint8(np.rint(np.dstack(channels) * 255))).save(MATERIALS / "superficies.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("atlas", nargs="*", help="Sólo estas fachadas; todas si se omite")
    parser.add_argument("--muestras", type=Path, help="Four-quadrant material-source image")
    args = parser.parse_args()
    MATERIALS.mkdir(exist_ok=True)
    for name in args.atlas or FACADES:
        bake_relief(name)
    if args.muestras:
        pack_surface_samples(args.muestras)


if __name__ == "__main__":
    main()

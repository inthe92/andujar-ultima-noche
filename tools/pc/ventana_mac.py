#!/usr/bin/env python3
"""Rehace el fondo y la colocación de iconos de la imagen de Mac (tools/pc/mac).

Sólo hace falta al cambiar el dibujo. Necesita Pillow, ds_store y mac_alias.
"""
import datetime
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from ds_store import DSStore
from mac_alias import Alias, VolumeInfo, TargetInfo
from mac_alias.alias import ALIAS_KIND_FILE, ALIAS_FIXED_DISK

RAIZ = Path(__file__).resolve().parents[2]
AQUI = Path(__file__).resolve().parent / "mac"
ANCHO, ALTO, E = 660, 440, 2  # medidas de la ventana; el dibujo va al doble
SITIOS = {"Andoomjar.app": (170, 200), "Applications": (490, 200), "LEEME.txt": (250, 365), "Licencias": (410, 365)}
ICONO = 96


def fondo():
    s = Image.open(RAIZ / "tools/arcade_deck/steam/heroe.jpg").convert("RGB")
    f = s.crop((1008, 0, 1920, 608)).resize((ANCHO * E, ALTO * E), Image.LANCZOS)
    f = Image.blend(f, Image.new("RGB", f.size, (14, 4, 4)), .48).convert("RGBA")
    capa = Image.new("RGBA", f.size)
    d = ImageDraw.Draw(capa)
    letra = ImageFont.truetype(str(RAIZ / "noche/tipos/ibmplexmono.ttf"), 14 * E)
    # Placas de tono medio: el nombre se lee tanto en negro como en blanco.
    for n, (x, y) in SITIOS.items():
        y += ICONO // 2 + 14
        d.rounded_rectangle([(x - 62) * E, (y - 11) * E, (x + 62) * E, (y + 11) * E], 6 * E, fill=(214, 122, 52, 255))
    y = SITIOS["Applications"][1]
    d.polygon([(a * E, b * E) for a, b in ((268, y - 9), (354, y - 9), (354, y - 26), (396, y), (354, y + 26), (354, y + 9), (268, y + 9))], fill=(255, 196, 92, 255))
    brillo = capa.filter(ImageFilter.GaussianBlur(9 * E))
    f = Image.alpha_composite(Image.alpha_composite(f, brillo), capa)
    logo = Image.open(RAIZ / "tools/arcade_deck/steam/logo.png").convert("RGBA")
    logo.thumbnail((210 * E, 105 * E), Image.LANCZOS)
    f.alpha_composite(logo, ((ANCHO * E - logo.width) // 2, 8 * E))
    d = ImageDraw.Draw(f)
    for i, t in enumerate(("Arrastra el juego a Aplicaciones", "Drag the game to Applications")):
        d.text((ANCHO * E // 2, (290 + i * 18) * E), t, font=letra, anchor="mm", fill=(255, 226, 180) if i == 0 else (222, 176, 140), stroke_width=2 * E, stroke_fill=(20, 5, 4))
    f.convert("RGB").quantize(256, dither=Image.Dither.FLOYDSTEINBERG).save(AQUI / "fondo.png", dpi=(144, 144), optimize=True)


def ventana():
    cuando = datetime.datetime(2026, 12, 25, 12, tzinfo=datetime.timezone.utc)
    v = VolumeInfo("Andoomjar", cuando, b"H+", ALIAS_FIXED_DISK, 0, b"\0\0")
    t = TargetInfo(ALIAS_KIND_FILE, "fondo.png", 0, 0, cuando, b"\0\0\0\0", b"\0\0\0\0")
    v.posix_path, t.posix_path = "/Volumes/Andoomjar", "/.fondo/fondo.png"
    t.folder_name, t.carbon_path = ".fondo", "Andoomjar:.fondo:fondo.png"
    ruta = AQUI / "ventana.dsstore"
    ruta.unlink(missing_ok=True)
    with DSStore.open(str(ruta), "w+") as d:
        d["."]["bwsp"] = {"ShowStatusBar": False, "ShowToolbar": False, "ShowSidebar": False, "ShowTabView": False, "ShowPathbar": False,
                          "ContainerShowSidebar": False, "PreviewPaneVisibility": False, "SidebarWidth": 0,
                          "WindowBounds": "{{200, 160}, {%d, %d}}" % (ANCHO, ALTO + 28)}
        d["."]["icvp"] = {"viewOptionsVersion": 1, "backgroundType": 2, "backgroundImageAlias": Alias(volume=v, target=t).to_bytes(),
                          "backgroundColorRed": 1.0, "backgroundColorGreen": 1.0, "backgroundColorBlue": 1.0, "gridOffsetX": 0.0,
                          "gridOffsetY": 0.0, "gridSpacing": 100.0, "arrangeBy": "none", "showIconPreview": False, "showItemInfo": False,
                          "labelOnBottom": True, "textSize": 13.0, "iconSize": float(ICONO), "scrollPositionX": 0.0, "scrollPositionY": 0.0}
        d["."]["vSrn"] = ("long", 1)
        for n, p in SITIOS.items():
            d[n]["Iloc"] = p


fondo()
ventana()

"""Erzeugt geglaettete Schieber-Masken fuer LiveLabels (schraege Wege, z. B. Boegen).

Ethos glaettet Lua-Zeichnungen nicht; ein schraeg gezeichnetes Rechteck wirkt treppig.
Deshalb liegt der Schieber fuer jede Linienstaerke w (1..3) in 36 Winkeln (0..175 Grad,
5-Grad-Schritte) als Maske vor. Mitte der Maske = Mitte des Schiebers (Pixelgrenze 6/6).
Masken-Kodierung wie bei den Vorlagen: dunkel = wird eingefaerbt (Form schwarz, Alpha 0).

Aufruf: python3 ethos/tools/gen_slider_masks.py
"""
import math, os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(__file__), '..', 'scripts', 'LiveLabels', 'img')
SIZE, SS = 12, 8          # Maske 12x12, 8-fach ueberabgetastet

def mask(w, deg):
    L, T = w + 2, w        # wie drawMarker im Widget: halbe Laenge quer, halbe Dicke laengs
    big = Image.new('L', (SIZE * SS, SIZE * SS), 0)
    d = ImageDraw.Draw(big)
    a = math.radians(deg); ca, sa = math.cos(a), math.sin(a)
    c = SIZE / 2
    pts = []
    for u, v in ((-T, -L), (T, -L), (T, L), (-T, L)):
        pts.append(((c + u * ca - v * sa) * SS, (c + u * sa + v * ca) * SS))
    d.polygon(pts, fill=255)
    cov = big.resize((SIZE, SIZE), Image.BOX)
    inv = cov.point(lambda v: 255 - v)
    return Image.merge('RGBA', (inv, inv, inv, inv))

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for w in (1, 2, 3):
        for k in range(36):
            mask(w, k * 5).save(os.path.join(OUT, f'sl{w}_{k}.png'))
    print('ok', len(os.listdir(OUT)))

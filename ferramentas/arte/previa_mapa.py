"""Monta a sala com a disposição de content/mapas/postinho.json (para conferir
com o mockup do Gemini sem abrir o jogo).
    python3 ferramentas/arte/previa_mapa.py saida.png [--pes]
"""
import json
import sys

from PIL import Image, ImageDraw

import hd

MAPA = hd.RAIZ / "content" / "mapas" / "postinho.json"


def pe_poligono(x, y, pe):
    cx, cy, a, b = pe
    c = (x + cx, y + cy)
    return [(c[0] + a - b, c[1] + (a + b) / 2), (c[0] + a + b, c[1] + (a - b) / 2 - b + b),
            (c[0] - a + b, c[1] - (a + b) / 2), (c[0] - a - b, c[1] - (a - b) / 2)]


def diamante(x, y, pe):
    cx, cy, a, b = pe
    cxx, cyy = x + cx, y + cy
    u = (1.0, 0.5)
    v = (-1.0, 0.5)
    pts = []
    for su, sv in [(1, 1), (1, -1), (-1, -1), (-1, 1)]:
        pts.append((cxx + su * a * u[0] + sv * b * v[0], cyy + su * a * u[1] + sv * b * v[1]))
    return pts


def montar(extra=None, pes=False):
    m = json.loads(MAPA.read_text())
    sala = Image.open(hd.SAIDA / "mundo/sala.jpg").convert("RGBA")
    itens = []
    for mv in m["moveis"]:
        img = Image.open(hd.SAIDA / f"mundo/{mv['nome']}.png")
        img = hd.escalar(img, mv.get("escala", 1.0))
        if mv.get("espelhar"):
            img = img.transpose(Image.FLIP_LEFT_RIGHT)
        ordem = -1 if mv.get("parede") else mv["y"]
        itens.append((ordem, img, (round(mv["x"] - img.width / 2), round(mv["y"] - img.height))))
    for e in extra or []:
        itens.append(e)
    for _, img, pos in sorted(itens, key=lambda t: t[0]):
        sala.alpha_composite(img, pos)
    if pes:
        d = ImageDraw.Draw(sala)
        d.polygon([tuple(p) for p in m["andavel"]], outline=(0, 200, 0), width=4)
        for mv in m["moveis"]:
            if "pe" in mv:
                d.polygon(diamante(mv["x"], mv["y"], mv["pe"]), outline=(255, 0, 0), width=3)
        for nome, (x, y) in m["pontos"].items():
            d.ellipse((x - 8, y - 8, x + 8, y + 8), fill=(0, 120, 255))
            d.text((x + 10, y - 6), nome, fill=(0, 0, 0))
    return sala


if __name__ == "__main__":
    montar(pes="--pes" in sys.argv).save(sys.argv[1])

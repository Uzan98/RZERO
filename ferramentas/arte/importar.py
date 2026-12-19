"""Converte as referências do Gemini (ferramentas/arte/referencias) em pixel art de verdade.

As imagens do Gemini parecem pixel art, mas cada "pixel" é um bloco borrado de ~8 px,
com cores de JPEG espalhadas. Aqui:
  1. recortamos a peça;
  2. descobrimos a grade de pixels (tamanho e deslocamento do bloco);
  3. pegamos a cor do miolo de cada bloco;
  4. apagamos o fundo (magenta/rosa) e reduzimos as cores.

Uso:  python3 ferramentas/arte/importar.py [--previa caminho.png]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

from PIL import Image, ImageFilter

RAIZ = Path(__file__).resolve().parents[2]
REF = RAIZ / "ferramentas" / "arte" / "referencias"
SAIDA = RAIZ / "arte" / "importado"

_cache: dict[str, Image.Image] = {}


def ref(nome: str) -> Image.Image:
    if nome not in _cache:
        _cache[nome] = Image.open(REF / f"{nome}.jpg").convert("RGB")
    return _cache[nome]


# ---------------------------------------------------------------- grade

def _perfil(img: Image.Image, eixo: int) -> list[float]:
    """Soma das diferenças de cor entre colunas (eixo 0) ou linhas (eixo 1) vizinhas."""
    w, h = img.size
    px = img.load()
    if eixo == 0:
        out = [0.0] * w
        for x in range(1, w):
            s = 0
            for y in range(0, h, 2):
                a, b = px[x, y], px[x - 1, y]
                s += abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])
            out[x] = s
    else:
        out = [0.0] * h
        for y in range(1, h):
            s = 0
            for x in range(0, w, 2):
                a, b = px[x, y], px[x, y - 1]
                s += abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])
            out[y] = s
    return out


def _melhor_periodo(perfil: list[float], pmin: float, pmax: float) -> tuple[float, float]:
    n = len(perfil)
    media = sum(perfil) / max(1, n)
    melhor = (-1e18, 8.0, 0.0)
    p = pmin
    while p <= pmax + 1e-9:
        passos = 24
        for f in range(passos):
            fase = p * f / passos
            s = 0.0
            k = 0
            pos = fase
            while pos < n - 1:
                i = int(round(pos))
                if 0 < i < n:
                    s += perfil[i]
                k += 1
                pos += p
            if k:
                pontos = s / k - media
                if pontos > melhor[0]:
                    melhor = (pontos, p, fase)
        p += 0.02
    return melhor[1], melhor[2]


def detectar_grade(img: Image.Image, pmin=6.0, pmax=11.0, pixel=None):
    """Devolve (px, fx, py, fy): tamanho e fase do bloco em x e y."""
    if pixel is not None:
        px = py = pixel
        fx = _melhor_fase(_perfil(img, 0), px)
        fy = _melhor_fase(_perfil(img, 1), py)
        return px, fx, py, fy
    px, fx = _melhor_periodo(_perfil(img, 0), pmin, pmax)
    py, fy = _melhor_periodo(_perfil(img, 1), pmin, pmax)
    # blocos são quadrados: usa a média se as duas medidas forem próximas
    if abs(px - py) < 0.6:
        m = (px + py) / 2
        fx = _melhor_fase(_perfil(img, 0), m)
        fy = _melhor_fase(_perfil(img, 1), m)
        px = py = m
    return px, fx, py, fy


def _melhor_fase(perfil, p):
    n = len(perfil)
    melhor = (-1, 0.0)
    for f in range(32):
        fase = p * f / 32
        s, pos = 0.0, fase
        while pos < n:
            i = int(round(pos))
            if 0 <= i < n:
                s += perfil[i]
            pos += p
        if s > melhor[0]:
            melhor = (s, fase)
    return melhor[1]


# ---------------------------------------------------------------- amostragem

def _dist(a, b):
    return math.sqrt((a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2 + (a[2] - b[2]) ** 2)


def eh_fundo(c, fundo, tol=70, estrito=False) -> bool:
    if _dist(c, fundo) < tol:
        return True
    if estrito:
        return False
    r, g, b = c[:3]
    # magenta/rosa saturado (o Gemini varia o tom do fundo)
    if r > 150 and b > 70 and g < 70 and r - g > 120:
        return True
    # franja arroxeada (mistura do fundo com o contorno, típica do JPEG)
    return r > 110 and b > 90 and g < min(r, b) - 45


def amostrar(img: Image.Image, caixa, pixel=None, fundo=None, tol=70, estrito=False) -> Image.Image:
    """Recorta `caixa` (x0,y0,x1,y1) e devolve a imagem em resolução nativa (RGBA)."""
    rec = img.crop(caixa)
    px, fx, py, fy = detectar_grade(rec, pixel=pixel)
    if fundo is None:
        fundo = rec.getpixel((1, 1))
    w = int((rec.width - fx) // px)
    h = int((rec.height - fy) // py)
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    src = rec.load()
    for j in range(h):
        for i in range(w):
            # miolo do bloco (evita a borda borrada do JPEG)
            x0 = fx + i * px + px * 0.3
            y0 = fy + j * py + py * 0.3
            cores = []
            for dy in (0.0, 0.2, 0.4):
                for dx in (0.0, 0.2, 0.4):
                    xx = min(rec.width - 1, int(x0 + dx * px))
                    yy = min(rec.height - 1, int(y0 + dy * py))
                    cores.append(src[xx, yy])
            cores.sort(key=lambda c: c[0] + c[1] + c[2])
            c = cores[len(cores) // 2]
            if eh_fundo(c, fundo, tol, estrito):
                continue
            out.putpixel((i, j), (*c, 255))
    return aparar(out)


def aparar(img: Image.Image) -> Image.Image:
    caixa = img.getbbox()
    return img.crop(caixa) if caixa else img


def limpar_orfaos(img: Image.Image) -> Image.Image:
    """Remove pixels opacos isolados (resto de fundo)."""
    out = img.copy()
    w, h = img.size
    a = img.load()
    for y in range(h):
        for x in range(w):
            if a[x, y][3] == 0:
                continue
            viz = 0
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and a[xx, yy][3]:
                    viz += 1
            if viz == 0:
                out.putpixel((x, y), (0, 0, 0, 0))
    return out


def reduzir(img: Image.Image, cores=24) -> Image.Image:
    """Reduz a paleta da peça (mantém transparência)."""
    alfa = img.getchannel("A")
    rgb = img.convert("RGB").quantize(colors=cores, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    out = rgb.convert("RGBA")
    out.putalpha(alfa.point(lambda v: 255 if v > 0 else 0))
    return out


def contorno_quente(img: Image.Image) -> Image.Image:
    """Troca quase-pretos por #231c22 (o contorno do RZERO)."""
    out = img.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a and r + g + b < 120:
                px[x, y] = (35, 28, 34, 255)
    return out


def maior_componente(img: Image.Image) -> Image.Image:
    """Mantém só a maior parte conectada (descarta pedaços de peças vizinhas)."""
    w, h = img.size
    a = img.load()
    visto = set()
    melhor = []
    for y in range(h):
        for x in range(w):
            if a[x, y][3] and (x, y) not in visto:
                comp, pilha = [], [(x, y)]
                visto.add((x, y))
                while pilha:
                    cx, cy = pilha.pop()
                    comp.append((cx, cy))
                    for dx in (-1, 0, 1):
                        for dy in (-1, 0, 1):
                            nx, ny = cx + dx, cy + dy
                            if 0 <= nx < w and 0 <= ny < h and a[nx, ny][3] and (nx, ny) not in visto:
                                visto.add((nx, ny))
                                pilha.append((nx, ny))
                if len(comp) > len(melhor):
                    melhor = comp
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    for x, y in melhor:
        out.putpixel((x, y), a[x, y])
    return aparar(out)


def peca(nome_ref, caixa, cores=20, pixel=None, tol=70, fundo=None, uma_parte=True, estrito=False) -> Image.Image:
    img = amostrar(ref(nome_ref), caixa, pixel=pixel, tol=tol, fundo=fundo, estrito=estrito)
    img = limpar_orfaos(img)
    if uma_parte:
        img = maior_componente(img)
    img = reduzir(img, cores)
    return contorno_quente(img)


def encaixar(img: Image.Image, w: int, h: int, alinhar="base") -> Image.Image:
    """Centraliza `img` num quadro w×h, apoiando os pés na base. Reduz se não couber."""
    if img.width > w or img.height > h:
        f = min(w / img.width, h / img.height)
        img = img.resize((max(1, round(img.width * f)), max(1, round(img.height * f))), Image.NEAREST)
    q = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    x = (w - img.width) // 2
    y = h - img.height if alinhar == "base" else (h - img.height) // 2
    q.alpha_composite(img, (x, y))
    return q


def salvar(img: Image.Image, nome: str) -> None:
    SAIDA.mkdir(parents=True, exist_ok=True)
    img.save(SAIDA / f"{nome}.png")
    print(f"  {nome}.png {img.width}x{img.height}")


def manchas(img: Image.Image, escala=4, min_area=40, junta=2):
    """Caixas das peças sobre fundo liso (em coordenadas da imagem original), em ordem de leitura."""
    pequeno = img.resize((img.width // escala, img.height // escala), Image.BOX)
    fundo = pequeno.getpixel((0, 0))
    w, h = pequeno.size
    px = pequeno.load()
    mask = [[not eh_fundo(px[x, y], fundo, 60) for x in range(w)] for y in range(h)]
    # dilata para unir partes da mesma peça
    if junta:
        dil = [[False] * w for _ in range(h)]
        for y in range(h):
            for x in range(w):
                if mask[y][x]:
                    for yy in range(max(0, y - junta), min(h, y + junta + 1)):
                        for xx in range(max(0, x - junta), min(w, x + junta + 1)):
                            dil[yy][xx] = True
        mask = dil
    vistos = [[False] * w for _ in range(h)]
    caixas = []
    for y in range(h):
        for x in range(w):
            if mask[y][x] and not vistos[y][x]:
                pilha = [(x, y)]
                vistos[y][x] = True
                x0 = x1 = x
                y0 = y1 = y
                n = 0
                while pilha:
                    cx, cy = pilha.pop()
                    n += 1
                    x0, x1, y0, y1 = min(x0, cx), max(x1, cx), min(y0, cy), max(y1, cy)
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < w and 0 <= ny < h and mask[ny][nx] and not vistos[ny][nx]:
                            vistos[ny][nx] = True
                            pilha.append((nx, ny))
                if n >= min_area:
                    caixas.append(((x0 - 1) * escala, (y0 - 1) * escala, (x1 + 2) * escala, (y1 + 2) * escala))
    caixas = [(max(0, a), max(0, b), min(img.width, c), min(img.height, d)) for a, b, c, d in caixas]
    # ordem de leitura: agrupa por linha
    caixas.sort(key=lambda c: (c[1] + c[3]) / 2)
    linhas, atual = [], []
    for c in caixas:
        if atual and (c[1] + c[3]) / 2 - (atual[-1][1] + atual[-1][3]) / 2 > (c[3] - c[1]) * 0.5:
            linhas.append(sorted(atual, key=lambda k: k[0]))
            atual = []
        atual.append(c)
    if atual:
        linhas.append(sorted(atual, key=lambda k: k[0]))
    return linhas

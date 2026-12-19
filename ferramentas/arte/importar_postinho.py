"""Gera a arte do postinho a partir das referências do Gemini.

    python3 ferramentas/arte/importar_postinho.py

Saída em arte/importado/. Cada bloco abaixo diz de qual imagem a peça vem.
"""
from __future__ import annotations

from PIL import Image

import importar as I

QW, QH = 20, 34  # quadro dos personagens (pés na base)
GRADE_PERSONAGEM = 7.81


# ---------------------------------------------------------------- personagens

def folha_jogador() -> Image.Image:
    """06-caminhada-b: 4 linhas (baixo, cima, esquerda, direita) × 5 colunas (parado + 4 passos)."""
    nome = "06-caminhada-b"
    linhas = I.manchas(I.ref(nome))
    folha = Image.new("RGBA", (5 * QW, 4 * QH), (0, 0, 0, 0))
    for j, linha in enumerate(linhas[:4]):
        for i, caixa in enumerate(linha[:5]):
            q = I.limpar_orfaos(I.amostrar(I.ref(nome), caixa, pixel=GRADE_PERSONAGEM))
            if q.height > QH:
                q = q.crop((0, q.height - QH, q.width, q.height))
            folha.alpha_composite(I.encaixar(q, QW, QH), (i * QW, j * QH))
    # uma paleta só para a folha inteira (evita cor piscando entre quadros)
    return I.contorno_quente(I.reduzir(folha, 28))


# Classes de cor da folha da jogadora (depois da redução de paleta).
def _classe(c) -> str:
    r, g, b = c
    if (r, g, b) == (35, 28, 34):
        return "contorno"
    if r > 225 and g > 225 and b > 225:
        return "jaleco"
    if r > 170 and g > 185 and b > 195:
        return "jaleco_sombra"
    if r > 215 and 120 < g < 200 and b < 165:
        return "pele" if g > 165 else "pele_sombra"
    if 60 < r < 110 and 30 < g < 65 and b < 60:
        return "cabelo"
    if 120 < r < 140 and 70 < g < 90:
        return "pele_escura"
    if b >= r - 5 and r < 115:
        return "calca"
    return "outro"


SEU_ANTONIO = {
    "jaleco": (238, 192, 74),
    "jaleco_sombra": (196, 146, 50),
    "pele": (178, 114, 80),
    "pele_sombra": (142, 86, 62),
    "pele_escura": (120, 72, 52),
    "cabelo": (196, 196, 202),
    "calca": (112, 80, 52),
    "outro": (150, 112, 74),
}


def derivar_paciente(folha: Image.Image, cores: dict, cabelo_curto=True, bigode=True) -> Image.Image:
    """Faz um paciente a partir do corpo da jogadora: troca cores, encurta o cabelo, põe bigode."""
    out = folha.copy()
    px = out.load()
    for linha in range(4):
        for col in range(5):
            x0, y0 = col * QW, linha * QH
            # topo da cabeça neste quadro
            topo = next(y for y in range(QH) if any(px[x0 + x, y0 + y][3] for x in range(QW)))
            for y in range(QH):
                for x in range(QW):
                    p = px[x0 + x, y0 + y]
                    if not p[3]:
                        continue
                    k = _classe(p[:3])
                    na_cabeca = y - topo < 16
                    if k == "cabelo" and not na_cabeca:
                        k = "outro"  # sapato
                    if k == "jaleco" and na_cabeca:
                        continue  # branco do olho
                    if k == "pele_escura" and y - topo < 8:
                        k = "cabelo"  # reflexo do cabelo
                    if k == "calca" and 16 <= y - topo < 25:
                        k = "jaleco_sombra"  # camisa por baixo do jaleco vira a camisa polo
                    if k == "cabelo" and cabelo_curto and y - topo >= 9:
                        # cabelo comprido vira nuca (costas) ou some (frente/lado)
                        if linha == 1 and 5 <= x <= 14 and y - topo >= 11:
                            px[x0 + x, y0 + y] = (*cores["pele_sombra"], 255)
                        elif linha == 1 and y - topo < 11:
                            px[x0 + x, y0 + y] = (*cores["cabelo"], 255)
                        else:
                            px[x0 + x, y0 + y] = (0, 0, 0, 0)
                        continue
                    if k in cores:
                        r, g, b = cores[k]
                        # mantém a variação de luz da peça original
                        if k == "cabelo":
                            d = (sum(p[:3]) - 250) // 6
                            r, g, b = (max(0, min(255, v + d)) for v in (r, g, b))
                        px[x0 + x, y0 + y] = (r, g, b, 255)
            if bigode and linha != 1:
                boca = [(x, y) for y in range(topo + 12, topo + 15) for x in range(5, 15)
                        if px[x0 + x, y0 + y][3] and _eh_boca(px[x0 + x, y0 + y])]
                if boca:
                    by = max(y for _, y in boca)
                    xs = [x for x, y in boca if y == by]
                    for x in range(min(xs) - 2, max(xs) + 3):
                        if 0 <= x < QW and px[x0 + x, y0 + by][3]:
                            px[x0 + x, y0 + by] = (232, 232, 236, 255)
    return _recontornar(_sem_contorno_solto(out))


def _sem_contorno_solto(img: Image.Image) -> Image.Image:
    """Apaga contornos que ficaram soltos depois de cortar o cabelo."""
    out = img.copy()
    src = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if src[x, y][:3] != (35, 28, 34) or not src[x, y][3]:
                continue
            perto = False
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < w and 0 <= yy < h and src[xx, yy][3] and src[xx, yy][:3] != (35, 28, 34):
                        perto = True
            if not perto:
                out.putpixel((x, y), (0, 0, 0, 0))
    return out


def _eh_boca(p) -> bool:
    r, g, b, _ = p
    return (r, g, b) == SEU_ANTONIO["pele_sombra"]


def _recontornar(img: Image.Image) -> Image.Image:
    """Põe contorno onde um pixel colorido ficou encostado no vazio."""
    out = img.copy()
    src = img.load()
    w, h = img.size
    for y in range(h):
        for x in range(w):
            if src[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and src[xx, yy][3] and src[xx, yy][:3] != (35, 28, 34):
                    if (xx // QW) == (x // QW) and (yy // QH) == (y // QH):
                        out.putpixel((x, y), (35, 28, 34, 255))
                        break
    return out


# ---------------------------------------------------------------- blocos (16×16)

CREME = (243, 229, 202)
CREME_SOMBRA = (229, 210, 180)
CREME_CLARO = (249, 239, 218)
VERDE = (89, 157, 143)
VERDE_ESC = (68, 124, 113)
VERDE_CLARO = (122, 182, 167)
MADEIRA = (154, 104, 66)
MADEIRA_ESC = (106, 68, 44)
MADEIRA_CLARA = (201, 148, 99)
VIDRO = (246, 214, 150)
VIDRO_CLARO = (253, 238, 196)
CAIXILHO = (236, 236, 230)
CAIXILHO_SOMBRA = (150, 156, 152)
CONTORNO = (35, 28, 34)


def _bloco() -> Image.Image:
    return Image.new("RGBA", (16, 16), (0, 0, 0, 0))


def _pintar(img, cor, caixa):
    x0, y0, x1, y1 = caixa
    for y in range(y0, y1):
        for x in range(x0, x1):
            img.putpixel((x, y), (*cor, 255))


def _parede_creme(img, y0=0, y1=16):
    _pintar(img, CREME, (0, y0, 16, y1))
    for x, y in ((3, y0 + 4), (11, y0 + 2), (7, y0 + 9), (14, y0 + 11), (1, y0 + 12)):
        if y0 <= y < y1:
            img.putpixel((x, y), (*CREME_SOMBRA, 255))


def bloco_parede_alta():
    b = _bloco()
    _parede_creme(b)
    _pintar(b, MADEIRA_ESC, (0, 0, 16, 1))
    _pintar(b, MADEIRA_CLARA, (0, 1, 16, 2))
    _pintar(b, MADEIRA, (0, 2, 16, 3))
    _pintar(b, CREME_SOMBRA, (0, 3, 16, 4))
    return b


def bloco_parede_baixa():
    b = _bloco()
    _parede_creme(b, 0, 6)
    _pintar(b, VERDE_ESC, (0, 6, 16, 7))
    for y in range(7, 14):
        for x in range(16):
            cor = VERDE
            if x % 4 == 3 or y == 10:
                cor = VERDE_ESC
            elif (x % 4 == 0 and y in (7, 11)):
                cor = VERDE_CLARO
            b.putpixel((x, y), (*cor, 255))
    _pintar(b, MADEIRA_CLARA, (0, 14, 16, 15))
    _pintar(b, MADEIRA_ESC, (0, 15, 16, 16))
    return b


def _janela(b, y0, y1, com_topo, com_base):
    """Caixilho branco com vidro iluminado pelo sol do fim de tarde."""
    for y in range(y0, y1):
        for x in range(2, 14):
            borda = x in (2, 13) or (com_topo and y == y0) or (com_base and y == y1 - 1)
            if borda:
                cor = CAIXILHO_SOMBRA
            elif x in (3, 12) or x in (7, 8) or (com_topo and y == y0 + 1) or (com_base and y == y1 - 2):
                cor = CAIXILHO
            else:
                cor = VIDRO
                if (x + y) % 7 in (0, 1) and x < 7:
                    cor = VIDRO_CLARO
            b.putpixel((x, y), (*cor, 255))


def bloco_janela_alta():
    b = bloco_parede_alta()
    _janela(b, 6, 16, True, False)
    return b


def bloco_janela_baixa():
    b = bloco_parede_baixa()
    _parede_creme(b, 0, 6)
    _janela(b, 0, 5, False, True)
    _pintar(b, MADEIRA_CLARA, (1, 5, 15, 6))
    _pintar(b, MADEIRA_ESC, (1, 6, 15, 7))
    return b


def bloco_muro():
    b = _bloco()
    _pintar(b, (92, 64, 50), (0, 0, 16, 16))
    _pintar(b, (118, 82, 60), (0, 0, 16, 1))
    for y in range(16):
        b.putpixel((0, y), (70, 48, 40, 255))
        b.putpixel((15, y), (70, 48, 40, 255))
    return b


def blocos_piso():
    """03-tileset-b, primeira linha: lajota clara (lisa e manchada)."""
    nome = "03-tileset-b"
    linha = I.manchas(I.ref(nome))[0]
    lisa = I.amostrar(I.ref(nome), linha[0], pixel=13.4)
    manchada = I.amostrar(I.ref(nome), linha[1], pixel=13.4)
    return [_suavizar(I.encaixar(lisa, 16, 16, "meio")), _suavizar(I.encaixar(manchada, 16, 16, "meio"))]


def _suavizar(b: Image.Image, forca=0.5) -> Image.Image:
    """Aproxima as cores da média: as lajotas claras/escuras viravam um xadrez forte."""
    px = [p for p in b.getdata() if p[3]]
    m = [sum(p[i] for p in px) / len(px) for i in range(3)]
    out = b.copy()
    for y in range(b.height):
        for x in range(b.width):
            r, g, bb, a = b.getpixel((x, y))
            # o rejunte (mais escuro) fica, para as lajotas continuarem visíveis
            if r + g + bb < sum(m) - 30:
                continue
            out.putpixel((x, y), tuple(int(v + (mm - v) * forca) for v, mm in zip((r, g, bb), m)) + (a,))
    return out


def bloco_piso_sombra(piso):
    b = piso.copy()
    for y in range(5):
        f = 0.78 + 0.044 * y
        for x in range(16):
            r, g, bb, a = b.getpixel((x, y))
            b.putpixel((x, y), (int(r * f), int(g * f), int(bb * f), a))
    return b


def bloco_capacho(piso):
    b = piso.copy()
    for y in range(3, 13):
        for x in range(1, 15):
            borda = y in (3, 12) or x in (1, 14)
            cor = (128, 86, 52) if borda else ((196, 142, 86) if (x + y) % 2 else (176, 122, 72))
            b.putpixel((x, y), (*cor, 255))
    return b


def tileset() -> Image.Image:
    """Mesma ordem do postinho.gd: piso, piso_b, piso_sombra, parede_alta, parede_baixa,
    janela_alta, janela_baixa, muro, capacho."""
    piso, piso_b = blocos_piso()
    blocos = [piso, piso_b, bloco_piso_sombra(piso), bloco_parede_alta(), bloco_parede_baixa(),
              bloco_janela_alta(), bloco_janela_baixa(), bloco_muro(), bloco_capacho(piso)]
    out = Image.new("RGBA", (16 * len(blocos), 16), (0, 0, 0, 0))
    for i, b in enumerate(blocos):
        out.alpha_composite(b, (i * 16, 0))
    return out


# ---------------------------------------------------------------- objetos

GRADE_OBJETOS = 9.6
# 04-objetos-b, em ordem de leitura (ver docs/arte)
OBJETOS = {
    "mesa": 0, "cadeira": 1, "cadeira_azul": 2, "maca": 3, "biombo": 4, "armario": 5,
    "pia": 6, "lixeira": 7, "lixeira_infectante": 8, "quadro_avisos": 14,
    "eletrocardiografo": 15, "bebedouro": 17, "banco": 18, "cilindro_o2": 20, "soro": 21,
    "planta": 23, "geladeira": 22, "filtro": 25, "caixa_prontuarios": 26, "relogio": 27,
}


def objetos() -> dict[str, Image.Image]:
    nome = "04-objetos-b"
    caixas = [c for linha in I.manchas(I.ref(nome)) for c in linha]
    return {k: I.peca(nome, caixas[i], cores=20, pixel=GRADE_OBJETOS) for k, i in OBJETOS.items()}


# ---------------------------------------------------------------- tudo

def main() -> None:
    saida = I.RAIZ / "arte" / "gerado"
    print("importando do Gemini ->", saida)
    jogadora = folha_jogador()
    feitos = {
        "personagem_jogador": jogadora,
        "personagem_seu_antonio": derivar_paciente(jogadora, SEU_ANTONIO),
        "tileset_postinho": tileset(),
    }
    for k, img in objetos().items():
        feitos[f"obj_{k}"] = img
    for k, img in feitos.items():
        img.save(saida / f"{k}.png")
        print(f"  {k}.png {img.width}x{img.height}")


if __name__ == "__main__":
    main()

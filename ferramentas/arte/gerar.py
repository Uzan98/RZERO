"""Gera toda a pixel art do RZERO em arte/gerado/.

    python3 ferramentas/arte/gerar.py            # gera os PNGs
    python3 ferramentas/arte/gerar.py --previa   # também salva uma prévia ampliada

Tudo é desenhado por código, com a paleta de paleta.py.
"""

from __future__ import annotations

import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from paleta import rgba  # noqa: E402
import personagens as P  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
SAIDA = RAIZ / "arte" / "gerado"
T = 16  # tamanho do bloco


# ---------------------------------------------------------------- utilitários

class Tela:
    def __init__(self, w: int, h: int):
        self.img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        self.px = self.img.load()
        self.w, self.h = w, h

    def p(self, x: int, y: int, cor: str, alfa: int = 255):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[x, y] = rgba(cor, alfa)

    def ret(self, x: int, y: int, w: int, h: int, cor: str, alfa: int = 255):
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.p(xx, yy, cor, alfa)

    def borda(self, x: int, y: int, w: int, h: int, cor: str = "contorno"):
        for xx in range(x, x + w):
            self.p(xx, y, cor)
            self.p(xx, y + h - 1, cor)
        for yy in range(y, y + h):
            self.p(x, yy, cor)
            self.p(x + w - 1, yy, cor)

    def caixa(self, x, y, w, h, cor, sombra=None, luz=None, contorno="contorno"):
        """Retângulo com contorno, luz em cima/esquerda e sombra embaixo/direita."""
        self.ret(x, y, w, h, cor)
        if luz:
            self.ret(x + 1, y + 1, w - 2, 1, luz)
        if sombra:
            self.ret(x + 1, y + h - 2, w - 2, 1, sombra)
            self.ret(x + w - 2, y + 1, 1, h - 2, sombra)
        self.borda(x, y, w, h, contorno)

    def ascii(self, x: int, y: int, linhas: list[str], cores: dict[str, str]):
        for j, linha in enumerate(linhas):
            for i, ch in enumerate(linha):
                if ch != "." and ch in cores:
                    self.p(x + i, y + j, cores[ch])

    def colar(self, outra: "Tela", x: int, y: int):
        self.img.alpha_composite(outra.img, (x, y))

    def salvar(self, nome: str):
        SAIDA.mkdir(parents=True, exist_ok=True)
        self.img.save(SAIDA / nome)


# ---------------------------------------------------------------- personagens

def desenhar_personagem(nome: str) -> Tela:
    """Folha 4 colunas (quadros) x 3 linhas (baixo, cima, lado) de 16x32."""
    pal = P.PERSONAGENS[nome]
    cores = {k: v for k, v in pal.items() if not k.startswith("_")}
    folha = Tela(16 * 4, 32 * 3)
    for linha, direcao in enumerate(["baixo", "cima", "lado"]):
        corpo, pernas, bigode = P.DIRECOES[direcao]
        for col, quadro in enumerate(P.CICLO):
            linhas = list(corpo)
            if pal.get("_bigode"):
                for idx, txt in bigode.items():
                    linhas[idx] = txt
            linhas += pernas[quadro]
            assert len(linhas) == 32, (nome, direcao, quadro, len(linhas))
            for i, l in enumerate(linhas):
                assert len(l) == 16, (nome, direcao, quadro, i, l)
            folha.ascii(col * 16, linha * 32, linhas, cores)
    return folha


# ---------------------------------------------------------------- blocos (tileset)

def bloco_piso(t: Tela, ox: int, oy: int, variante: int = 0):
    t.ret(ox, oy, T, T, "piso")
    # lajota 8x8 com rejunte
    for i in range(T):
        t.p(ox + i, oy + 7, "piso_rejunte")
        t.p(ox + i, oy + 15, "piso_rejunte")
        t.p(ox + 7, oy + i, "piso_rejunte")
        t.p(ox + 15, oy + i, "piso_rejunte")
    # brilho e textura
    pontos = [(2, 2), (10, 3), (4, 11), (12, 10)] if variante == 0 else [(3, 4), (11, 2), (2, 12), (9, 9), (13, 13)]
    for x, y in pontos:
        t.p(ox + x, oy + y, "piso_meio")
    t.p(ox + 1, oy + 1, "branco", 140)
    t.p(ox + 9, oy + 9, "branco", 140)


def bloco_piso_sombra(t: Tela, ox: int, oy: int):
    """Piso logo abaixo da parede de cima: sombra de contato."""
    bloco_piso(t, ox, oy)
    for y, a in enumerate([120, 80, 45, 20]):
        t.ret(ox, oy + y, T, 1, "contorno", a)


def bloco_parede_alta(t: Tela, ox: int, oy: int):
    t.ret(ox, oy, T, T, "creme")
    t.ret(ox, oy, T, 3, "muro")  # topo da parede visto de cima
    t.ret(ox, oy + 3, T, 1, "contorno_suave")
    t.ret(ox, oy + 4, T, 1, "creme_sombra")
    for x in (3, 11):
        t.p(ox + x, oy + 9, "creme_sombra")


def bloco_parede_baixa(t: Tela, ox: int, oy: int):
    t.ret(ox, oy, T, 5, "creme")
    t.ret(ox, oy + 5, T, 1, "branco")  # friso
    t.ret(ox, oy + 6, T, 1, "barrado_claro")
    t.ret(ox, oy + 7, T, 7, "barrado")
    for x in range(0, T, 4):  # azulejos do barrado
        t.ret(ox + x, oy + 7, 1, 7, "barrado_escuro")
    t.ret(ox, oy + 10, T, 1, "barrado_escuro")
    t.ret(ox, oy + 14, T, 2, "barrado_escuro")  # rodapé


def bloco_janela_alta(t: Tela, ox: int, oy: int):
    bloco_parede_alta(t, ox, oy)
    t.caixa(ox + 2, oy + 5, 12, 11, "vidro", contorno="madeira_escura")
    t.ret(ox + 3, oy + 6, 10, 9, "vidro")
    t.ret(ox + 3, oy + 6, 10, 3, "vidro_claro")
    t.ret(ox + 7, oy + 6, 2, 10, "madeira")  # caixilho
    t.p(ox + 4, oy + 10, "branco")
    t.p(ox + 5, oy + 9, "branco")
    t.p(ox + 10, oy + 11, "vidro_claro")


def bloco_janela_baixa(t: Tela, ox: int, oy: int):
    bloco_parede_baixa(t, ox, oy)
    t.ret(ox + 2, oy, 12, 3, "vidro")
    t.ret(ox + 3, oy, 10, 3, "vidro_escuro")
    t.ret(ox + 7, oy, 2, 3, "madeira")
    t.ret(ox + 2, oy, 1, 3, "madeira_escura")
    t.ret(ox + 13, oy, 1, 3, "madeira_escura")
    t.ret(ox + 1, oy + 3, 14, 2, "branco")  # peitoril
    t.ret(ox + 1, oy + 4, 14, 1, "cinza_claro")


def bloco_muro(t: Tela, ox: int, oy: int):
    t.ret(ox, oy, T, T, "muro")
    for x in range(0, T, 8):
        t.ret(ox + x, oy, 1, T, "muro_claro")
    t.ret(ox, oy, T, 1, "muro_claro")


def bloco_capacho(t: Tela, ox: int, oy: int):
    bloco_piso(t, ox, oy)
    t.caixa(ox + 1, oy + 3, 14, 10, "barrado_escuro", contorno="contorno_suave")
    for x in range(3, 13, 2):
        t.ret(ox + x, oy + 5, 1, 6, "barrado")


def gerar_tileset() -> Tela:
    """Atlas de blocos. A ordem importa: o Godot usa as coordenadas (coluna, linha)."""
    desenhos = [
        bloco_piso,  # (0,0)
        lambda t, x, y: bloco_piso(t, x, y, 1),  # (1,0)
        bloco_piso_sombra,  # (2,0)
        bloco_parede_alta,  # (3,0)
        bloco_parede_baixa,  # (4,0)
        bloco_janela_alta,  # (5,0)
        bloco_janela_baixa,  # (6,0)
        bloco_muro,  # (7,0)
        bloco_capacho,  # (8,0)
    ]
    t = Tela(T * len(desenhos), T)
    for i, f in enumerate(desenhos):
        f(t, i * T, 0)
    return t


# ---------------------------------------------------------------- objetos

def obj_maca() -> Tela:
    t = Tela(32, 20)
    t.caixa(1, 1, 30, 9, "barrado", luz="barrado_claro")  # colchão (topo)
    t.ret(8, 2, 21, 6, "branco")  # lençol de papel
    t.ret(8, 7, 21, 1, "cinza_claro")
    t.caixa(2, 2, 6, 6, "branco", sombra="cinza_claro")  # travesseiro
    t.caixa(1, 9, 30, 4, "barrado_escuro")  # frente do colchão
    t.caixa(1, 12, 30, 3, "cinza_claro", sombra="cinza")  # estrutura cromada
    for x in (3, 26):  # pés
        t.caixa(x, 14, 3, 5, "cinza", contorno="contorno")
    return t


def obj_mesa() -> Tela:
    t = Tela(32, 26)
    # monitor
    t.caixa(11, 0, 12, 9, "tela", contorno="contorno")
    t.ret(12, 1, 10, 7, "azul_escuro")
    t.ret(13, 2, 6, 1, "vidro_claro")
    t.ret(13, 4, 8, 1, "vidro")
    t.ret(13, 6, 5, 1, "vidro")
    t.ret(16, 9, 2, 2, "cinza_escuro")
    # tampo
    t.caixa(0, 10, 32, 8, "madeira_clara", luz="branco")
    t.ret(1, 11, 30, 1, "madeira_clara")
    # papéis e caneta
    t.caixa(3, 11, 7, 5, "branco", contorno="cinza")
    t.ret(4, 12, 4, 1, "cinza_claro")
    t.ret(4, 14, 5, 1, "cinza_claro")
    t.ret(24, 13, 5, 1, "azul")
    # teclado
    t.caixa(12, 12, 10, 4, "cinza_claro", contorno="cinza_escuro")
    # frente da mesa
    t.caixa(0, 17, 32, 9, "madeira", sombra="madeira_escura")
    t.caixa(3, 19, 10, 5, "madeira", contorno="madeira_escura")
    t.ret(7, 21, 2, 1, "amarelo")
    t.caixa(19, 19, 10, 5, "madeira", contorno="madeira_escura")
    t.ret(23, 21, 2, 1, "amarelo")
    return t


def obj_cadeira() -> Tela:
    t = Tela(16, 18)
    t.caixa(3, 0, 10, 8, "azul_escuro", luz="azul")  # encosto
    t.caixa(2, 7, 12, 5, "azul", sombra="azul_escuro")  # assento
    t.ret(7, 12, 2, 3, "cinza_escuro")
    t.ret(3, 15, 10, 1, "contorno_suave")
    t.p(3, 16, "contorno")
    t.p(12, 16, "contorno")
    return t


def obj_armario() -> Tela:
    t = Tela(16, 32)
    t.caixa(0, 0, 16, 32, "branco", sombra="cinza_claro")
    # portas de vidro com frascos
    t.caixa(2, 2, 12, 13, "vidro_claro", contorno="cinza")
    t.ret(3, 8, 10, 1, "cinza")
    frascos = [(4, 4, "amarelo"), (6, 5, "vermelho"), (9, 4, "barrado"), (11, 5, "amarelo"),
               (4, 10, "branco"), (6, 10, "azul"), (8, 11, "branco"), (11, 10, "vermelho")]
    for x, y, cor in frascos:
        t.ret(x, y, 2, 3, cor)
        t.p(x, y, "branco")
    t.ret(7, 2, 1, 13, "cinza")
    # gavetas
    for y in (17, 24):
        t.caixa(2, y, 12, 6, "branco", sombra="cinza_claro", contorno="cinza")
        t.ret(6, y + 2, 4, 1, "cinza_escuro")
    return t


def obj_pia() -> Tela:
    t = Tela(16, 16)
    t.caixa(1, 6, 14, 7, "branco", sombra="cinza_claro")
    t.ret(3, 7, 10, 4, "cinza_claro")
    t.ret(4, 8, 8, 2, "vidro_claro")
    t.ret(7, 2, 2, 5, "cinza")  # torneira
    t.ret(7, 2, 4, 1, "cinza")
    t.p(10, 3, "cinza_escuro")
    t.ret(6, 13, 4, 2, "cinza_escuro")
    # saboneteira
    t.caixa(12, 1, 4, 5, "barrado_claro", contorno="cinza_escuro")
    return t


def obj_planta() -> Tela:
    t = Tela(16, 24)
    folhas = [
        ".......kk.......",
        "......kpPk......",
        "..kk..kpPk..kk..",
        ".kppk.kpPk.kppk.",
        ".kpPpkkpPkkpPpk.",
        "..kpPppPPppPpk..",
        "kk.kpPpPPpPpk.kk",
        "kpk.kpPPPPpk.kpk",
        "kpPkkppPPppkkPpk",
        ".kpPppPPPPppPpk.",
        "..kkpPPPPPPpkk..",
        "....kkkkkkkk....",
    ]
    t.ascii(0, 0, folhas, {"k": "contorno", "p": "planta", "P": "planta_escura"})
    t.caixa(3, 11, 10, 3, "terracota", luz="amarelo")  # borda do vaso
    t.caixa(4, 13, 8, 10, "terracota", sombra="terracota_escura")
    t.ret(5, 15, 6, 1, "terracota_escura")
    return t


def obj_banco() -> Tela:
    """Três cadeiras de espera emendadas."""
    t = Tela(48, 20)
    t.ret(1, 14, 46, 2, "cinza_escuro")  # longarina
    for i in range(3):
        x = 1 + i * 16
        t.caixa(x + 1, 0, 13, 9, "azul", luz="vidro", sombra="azul_escuro")
        t.caixa(x, 8, 15, 6, "azul", sombra="azul_escuro")
    for x in (3, 23, 43):
        t.ret(x, 15, 2, 5, "cinza_escuro")
    return t


def obj_bebedouro() -> Tela:
    t = Tela(16, 28)
    t.caixa(4, 0, 8, 10, "vidro", luz="vidro_claro")  # galão
    t.ret(6, 2, 2, 6, "vidro_claro")
    t.caixa(2, 9, 12, 18, "branco", sombra="cinza_claro")
    t.ret(4, 12, 8, 3, "cinza_escuro")
    t.p(6, 13, "azul")
    t.p(9, 13, "vermelho")
    t.ret(5, 17, 6, 1, "cinza")
    return t


def obj_cartaz_coracao() -> Tela:
    t = Tela(14, 16)
    t.caixa(0, 0, 14, 16, "branco", contorno="contorno_suave")
    coracao = [
        ".kk.kk.",
        "krrkrrk",
        "krrrrrk",
        ".krrrk.",
        "..krk..",
        "...k...",
    ]
    t.ascii(3, 2, coracao, {"k": "vermelho_escuro", "r": "vermelho"})
    t.ret(2, 10, 10, 1, "cinza")
    t.ret(2, 12, 7, 1, "cinza_claro")
    return t


def obj_relogio() -> Tela:
    t = Tela(12, 12)
    circulo = [
        "...kkkkkk...",
        "..kwwwwwwk..",
        ".kwwwwkwwwk.",
        "kwwwwwkwwwwk",
        "kwwwwwkwwwwk",
        "kwwwwwkkkwwk",
        "kwwwwwwwwwwk",
        "kwwwwwwwwwwk",
        ".kwwwwwwwwk.",
        "..kwwwwwwk..",
        "...kkkkkk...",
        "............",
    ]
    t.ascii(0, 0, circulo, {"k": "contorno", "w": "branco"})
    t.p(6, 9, "vermelho")
    return t


def obj_eletrocardiografo() -> Tela:
    t = Tela(16, 26)
    t.caixa(1, 0, 14, 10, "cinza_claro", sombra="cinza")
    t.caixa(2, 1, 12, 7, "tela")
    traco = [(3, 5), (4, 5), (5, 5), (6, 2), (7, 6), (8, 4), (9, 4), (10, 5), (11, 5), (12, 5)]
    for x, y in traco:
        t.p(x, y, "tela_verde")
    t.ret(3, 8, 2, 1, "vermelho")
    t.ret(6, 8, 2, 1, "tela_verde")
    t.caixa(2, 10, 12, 4, "branco", sombra="cinza_claro")  # papel saindo
    t.ret(3, 11, 10, 1, "vermelho")
    t.ret(7, 14, 2, 8, "cinza")  # carrinho
    t.ret(3, 21, 10, 2, "cinza_escuro")
    for x in (3, 11):
        t.caixa(x, 22, 3, 3, "contorno_suave")
    # cabos
    t.p(14, 9, "contorno_suave")
    t.p(15, 10, "contorno_suave")
    t.p(15, 11, "contorno_suave")
    return t


def obj_balao_alerta() -> Tela:
    """Balão de fala com exclamação, acima do paciente."""
    t = Tela(12, 13)
    balao = [
        ".kkkkkkkkkk.",
        "kwwwwwwwwwwk",
        "kwwwwrrwwwwk",
        "kwwwwrrwwwwk",
        "kwwwwrrwwwwk",
        "kwwwwrrwwwwk",
        "kwwwwwwwwwwk",
        "kwwwwrrwwwwk",
        "kwwwwwwwwwwk",
        ".kkkkwwkkkk.",
        ".....kwk....",
        "......k.....",
        "............",
    ]
    t.ascii(0, 0, balao, {"k": "contorno", "w": "branco", "r": "vermelho"})
    return t


def obj_sombra_personagem() -> Tela:
    t = Tela(14, 5)
    linhas = [".....kkkk.....", "..kkkkkkkkkk..", "kkkkkkkkkkkkkk", "..kkkkkkkkkk..", ".....kkkk....."]
    for j, l in enumerate(linhas):
        for i, ch in enumerate(l):
            if ch == "k":
                t.p(i, j, "contorno", 70)
    return t


def obj_brilho_sol() -> Tela:
    """Mancha de luz da janela no piso (usada com blend aditivo)."""
    t = Tela(24, 32)
    for y in range(32):
        for x in range(24):
            # paralelogramo inclinado
            if 0 <= x - (y // 4) < 14:
                a = 60 - y * 1.6
                if a > 0:
                    t.p(x, y, "amarelo", int(a))
    return t


OBJETOS = {
    "maca": obj_maca,
    "mesa": obj_mesa,
    "cadeira": obj_cadeira,
    "armario": obj_armario,
    "pia": obj_pia,
    "planta": obj_planta,
    "banco": obj_banco,
    "bebedouro": obj_bebedouro,
    "relogio": obj_relogio,
    "eletrocardiografo": obj_eletrocardiografo,
    "balao_alerta": obj_balao_alerta,
    "sombra": obj_sombra_personagem,
    "brilho_sol": obj_brilho_sol,
}


# ---------------------------------------------------------------- prévia

def previa(arquivos: list[Path], escala: int = 5) -> Image.Image:
    imgs = [Image.open(a) for a in arquivos]
    margem = 8
    largura = 900
    x = y = margem
    linha_h = 0
    pos = []
    for im in imgs:
        w, h = im.width * escala, im.height * escala
        if x + w > largura:
            x = margem
            y += linha_h + margem
            linha_h = 0
        pos.append((x, y))
        x += w + margem
        linha_h = max(linha_h, h)
    folha = Image.new("RGBA", (largura, y + linha_h + margem), rgba("piso_rejunte"))
    for im, (px, py) in zip(imgs, pos):
        folha.alpha_composite(im.resize((im.width * escala, im.height * escala), Image.NEAREST), (px, py))
    return folha


def main():
    gerados = []
    tileset = gerar_tileset()
    tileset.salvar("tileset_postinho.png")
    gerados.append(SAIDA / "tileset_postinho.png")
    for nome in P.PERSONAGENS:
        desenhar_personagem(nome).salvar(f"personagem_{nome}.png")
        gerados.append(SAIDA / f"personagem_{nome}.png")
    for nome, f in OBJETOS.items():
        f().salvar(f"obj_{nome}.png")
        gerados.append(SAIDA / f"obj_{nome}.png")
    print(f"{len(gerados)} imagens em {SAIDA}")
    # A arte convertida das referências do Gemini substitui a desenhada aqui
    # (mesmos nomes de arquivo). Ficam deste script: sombra, brilho do sol e balão.
    import importar_postinho
    importar_postinho.main()
    if "--previa" in sys.argv:
        destino = Path(sys.argv[sys.argv.index("--previa") + 1]) if len(sys.argv) > sys.argv.index("--previa") + 1 else SAIDA / "_previa.png"
        previa(gerados).save(destino)
        print("prévia:", destino)


if __name__ == "__main__":
    main()

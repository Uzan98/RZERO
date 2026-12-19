"""Interface do RZERO a partir das referências do Gemini.

    python3 ferramentas/arte/importar_interface.py

Saída em arte/interface/: peças 9-slice (kit 13-b), ícones (12-b) e retratos (08-b),
todas já ampliadas 2x (a interface do jogo trabalha em 360x640).
"""
from __future__ import annotations

from PIL import Image

import importar as I

SAIDA = I.RAIZ / "arte" / "interface"
ESCALA = 2


def _ampliar(img: Image.Image, f=ESCALA) -> Image.Image:
    return img.resize((img.width * f, img.height * f), Image.NEAREST)


def _franja_vira_contorno(img: Image.Image) -> Image.Image:
    """Pixels escuros tingidos de rosa (borda do fundo no JPEG) viram contorno."""
    out = img.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a and r + g + b < 330 and r > g + 35 and b > g + 15:
                px[x, y] = (35, 28, 34, 255)
    return out


# ---------------------------------------------------------------- kit 9-slice

KIT = ["madeira", "papel", "dialogo", "botao", "botao_apertado", "botao_desativado",
       "botao_creme", "abas", "barra_vazia", "barra_cheia", "selo", "balao"]


def kit() -> dict[str, Image.Image]:
    nome = "13-ui-kit-b"
    caixas = [c for linha in I.manchas(I.ref(nome)) for c in linha]
    out = {}
    for k, c in zip(KIT, caixas):
        img = I.amostrar(I.ref(nome), c, pixel=7.82, tol=60)
        out[k] = I.contorno_quente(img)
    # a caixa de diálogo tem a moldura do retrato à esquerda: separa as duas
    d = out.pop("dialogo")
    out["moldura_retrato"] = d.crop((0, 0, 23, d.height))
    return out


# ---------------------------------------------------------------- ícones

ICONES = [
    ["moeda", "coracao", "estrela", "energia", "relogio", "calendario", "mochila", "loja",
     "engrenagem", "livro", "prancheta", "estetoscopio", "termometro", "seringa", "comprimido", "soro"],
    ["monitor", "oximetro", "glicosimetro", "esfigmo", "ambulancia", "telefone", "casa", "hospital",
     "cadeado", "certo", "errado", "alerta", "duvida", "setas", "lupa"],
]


def icones() -> dict[str, Image.Image]:
    nome = "12-icones-b"
    linhas = I.manchas(I.ref(nome), junta=1)
    fundo = I.ref(nome).getpixel((5, 5))
    out = {}
    for nomes, linha in zip(ICONES, (linhas[1], linhas[3])):
        for k, c in zip(nomes, linha):
            img = I.peca(nome, c, cores=12, pixel=7.8, tol=48, fundo=fundo, estrito=True)
            out[k] = _franja_vira_contorno(img)
    return out


# ---------------------------------------------------------------- retratos

PESSOAS = ["seu_antonio", "dona_cida", "julia", "rose", "ze", "estudante"]
HUMORES = ["neutro", "dor", "preocupado", "aliviado"]


def retratos() -> dict[str, Image.Image]:
    img = I.ref("08-retratos-b")
    fundo = img.getpixel((670, 65))
    out = {}
    for j, pessoa in enumerate(PESSOAS):
        for i, humor in enumerate(HUMORES):
            x0 = round(663 + 173.4 * i) + 3
            y0 = round(57 + 172.2 * j) + 3
            r = I.amostrar(img, (x0, y0, x0 + 148, y0 + 148), pixel=148 / 46, tol=80, fundo=fundo, estrito=True)
            r = _franja_vira_contorno(I.contorno_quente(I.reduzir(I.limpar_orfaos(r), 32)))
            out[f"{pessoa}_{humor}"] = r
    return out


def main() -> None:
    SAIDA.mkdir(parents=True, exist_ok=True)
    todos = {}
    todos.update({f"ui_{k}": v for k, v in kit().items()})
    todos.update({f"icone_{k}": v for k, v in icones().items()})
    todos.update({f"retrato_{k}": v for k, v in retratos().items()})
    for k, v in todos.items():
        _ampliar(v).save(SAIDA / f"{k}.png")
    print(f"{len(todos)} imagens em {SAIDA}")


if __name__ == "__main__":
    main()

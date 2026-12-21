"""Recorta folhas de personagens (PNG com fundo transparente) em um arquivo por pessoa.

Uso:
  python3 ferramentas/recortar_arte.py folha.png COLUNAS LINHAS pasta/nome1 pasta/nome2 ...
  (nomes da esquerda para a direita, de cima para baixo; "-" pula a célula)
  python3 ferramentas/recortar_arte.py --cenario imagem.jpg nome

Remove a poeira de alfa que o gerador deixa no fundo: só fica a maior mancha de cada
célula e o que encosta nela. Saída em WebP dentro de arte/.
"""
import pathlib, sys
import numpy as np
from PIL import Image
from scipy import ndimage

ARTE = pathlib.Path(__file__).resolve().parent.parent / "arte"
ALTURA = 900  # px: cobre a figura em telas 3x


def recortar(celula: Image.Image) -> Image.Image:
    px = np.array(celula.convert("RGBA"))
    alfa = px[..., 3]
    manchas, n = ndimage.label(alfa > 60)
    tamanhos = ndimage.sum(np.ones_like(manchas), manchas, range(1, n + 1))
    corpo = manchas == (1 + int(np.argmax(tamanhos)))
    corpo = ndimage.binary_dilation(corpo, iterations=3)
    px[..., 3] = np.where(corpo, alfa, 0)
    ys, xs = np.where(px[..., 3] > 60)
    img = Image.fromarray(px).crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
    if img.height > ALTURA:
        img = img.resize((round(img.width * ALTURA / img.height), ALTURA), Image.LANCZOS)
    return img


def main(args):
    if args[0] == "--cenario":
        img = Image.open(args[1]).convert("RGB")
        img.thumbnail((1080, 1920), Image.LANCZOS)
        img.save(ARTE / "cenarios" / f"{args[2]}.jpg", quality=86)
        return
    folha = Image.open(args[0]).convert("RGBA")
    colunas, linhas, nomes = int(args[1]), int(args[2]), args[3:]
    w, h = folha.width / colunas, folha.height / linhas
    for i, nome in enumerate(nomes):
        if nome == "-":
            continue
        c, l = i % colunas, i // colunas
        img = recortar(folha.crop((round(c * w), round(l * h), round((c + 1) * w), round((l + 1) * h))))
        destino = ARTE / f"{nome}.webp"
        destino.parent.mkdir(parents=True, exist_ok=True)
        img.save(destino, quality=88, method=6)
        print(destino.name, img.size, destino.stat().st_size // 1024, "KB")


main(sys.argv[1:])

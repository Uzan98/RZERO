"""Recorte das imagens do Gemini em resolução original (sem redesenhar).

Cada folha do Gemini tem as peças sobre um fundo liso (magenta). Aqui o fundo
vira transparência com borda suave, a franja rosada da compressão JPG é limpa e
cada peça sai como um PNG separado, na ordem de leitura (linhas de cima para
baixo, da esquerda para a direita).
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
REF = RAIZ / "ferramentas" / "arte" / "referencias"
SAIDA = RAIZ / "arte" / "hd"


def ref(nome: str) -> Image.Image:
    return Image.open(REF / f"{nome}.jpg").convert("RGB")


def cor_de_fundo(arr: np.ndarray) -> np.ndarray:
    borda = np.concatenate([arr[:6].reshape(-1, 3), arr[-6:].reshape(-1, 3),
                            arr[:, :6].reshape(-1, 3), arr[:, -6:].reshape(-1, 3)])
    return np.median(borda, 0)


def fundo_local(arr: np.ndarray, base: np.ndarray, tol=70.0) -> np.ndarray:
    """Fundo pixel a pixel: acompanha degradês suaves do Gemini."""
    d = np.sqrt(((arr - base) ** 2).sum(2))
    eh = d < tol
    peq = 16
    h, w = arr.shape[:2]
    hh, ww = (h + peq - 1) // peq, (w + peq - 1) // peq
    soma = np.zeros((hh, ww, 3))
    cont = np.zeros((hh, ww))
    ys, xs = np.nonzero(eh)
    np.add.at(soma, (ys // peq, xs // peq), arr[ys, xs])
    np.add.at(cont, (ys // peq, xs // peq), 1)
    media = np.where(cont[..., None] > 0, soma / np.maximum(cont, 1)[..., None], np.nan)
    # preenche blocos sem fundo com o vizinho mais próximo
    vazio = np.isnan(media[..., 0])
    if vazio.any():
        idx = ndimage.distance_transform_edt(vazio, return_distances=False, return_indices=True)
        media = media[idx[0], idx[1]]
    media = ndimage.uniform_filter(media, size=(5, 5, 1))
    grande = np.repeat(np.repeat(media, peq, 0), peq, 1)[:h, :w]
    return grande


def so_por_fora(d: np.ndarray, t1: float, buraco=24.0) -> np.ndarray:
    """Fundo = só o que encosta na borda da imagem (o contorno escuro das peças
    protege o miolo), mais os buracos internos da cor exata do fundo."""
    perto = d < t1
    rot, _ = ndimage.label(perto)
    borda = np.unique(np.concatenate([rot[0], rot[-1], rot[:, 0], rot[:, -1]]))
    fora = np.isin(rot, borda[borda > 0])
    buracos, n = ndimage.label(perto & ~fora & (d < buraco))
    if n:
        tam = ndimage.sum(np.ones_like(d), buracos, range(1, n + 1))
        grandes = np.nonzero(tam > 40)[0] + 1
        fora |= np.isin(buracos, grandes)
    return ndimage.binary_dilation(fora, iterations=1)


def alfa_e_cor(arr: np.ndarray, fundo: np.ndarray, t0=38.0, t1=90.0, por_fora=False):
    d = np.sqrt(((arr - fundo) ** 2).sum(2))
    a = np.clip((d - t0) / (t1 - t0), 0, 1)
    if por_fora:
        a = np.where(so_por_fora(d, t1), a, 1.0)
    ae = np.maximum(a, 1e-3)[..., None]
    cor = np.clip((arr - (1 - ae) * fundo) / ae, 0, 255)
    cor = np.where(a[..., None] > 0.97, arr, cor)
    return a, cor


def _limpar_franja(rgba: np.ndarray) -> np.ndarray:
    """Tira o rosado que o JPG deixa na borda das peças."""
    img = Image.fromarray(rgba, "RGBA")
    a = img.getchannel("A").filter(ImageFilter.MinFilter(3))
    perto_da_borda = np.asarray(a.filter(ImageFilter.MinFilter(7))) < 250
    arr = rgba.astype(int).copy()
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    excesso = np.clip(np.minimum(r, b) - g - 12, 0, None) * perto_da_borda
    arr[..., 0] = r - excesso
    arr[..., 2] = b - excesso
    arr[..., 3] = np.asarray(a)
    return np.clip(arr, 0, 255).astype(np.uint8)


def pecas(nome: str, min_area=900, junta=4, t0=38.0, t1=90.0, faixa=200, local=True,
          por_fora=False, arr=None):
    """Devolve [(x, y, Image RGBA)] na ordem de leitura."""
    if arr is None:
        arr = np.asarray(ref(nome)).astype(float)
    base = cor_de_fundo(arr)
    fundo = fundo_local(arr, base) if local else np.broadcast_to(base, arr.shape)
    a, cor = alfa_e_cor(arr, fundo, t0, t1, por_fora)
    mascara = ndimage.binary_opening(a > 0.5, iterations=1)
    rotulos, _ = ndimage.label(ndimage.binary_dilation(mascara, iterations=junta))
    saida = []
    for i, sl in enumerate(ndimage.find_objects(rotulos)):
        h = sl[0].stop - sl[0].start
        w = sl[1].stop - sl[1].start
        if h * w < min_area or (a[sl] > 0.5).sum() < min_area * 0.3:
            continue
        dentro = rotulos[sl] == i + 1
        rgba = np.dstack([cor[sl], (a[sl] * dentro) * 255]).astype(np.uint8)
        rgba = _limpar_franja(rgba)
        img = Image.fromarray(rgba, "RGBA")
        caixa = img.getbbox()
        if caixa is None:
            continue
        img = img.crop(caixa)
        saida.append((sl[1].start + caixa[0], sl[0].start + caixa[1], img))
    # ordem de leitura: agrupa em linhas pela posição vertical do centro
    saida.sort(key=lambda p: p[1] + p[2].height / 2)
    linhas, atual, topo = [], [], None
    for p in saida:
        centro = p[1] + p[2].height / 2
        if topo is not None and centro - topo > faixa:
            linhas.append(atual)
            atual = []
        if not atual:
            topo = centro
        atual.append(p)
    if atual:
        linhas.append(atual)
    return [p for linha in linhas for p in sorted(linha, key=lambda q: q[0])]


def escalar(img: Image.Image, fator: float) -> Image.Image:
    if abs(fator - 1) < 1e-3:
        return img
    w, h = max(1, round(img.width * fator)), max(1, round(img.height * fator))
    # alfa pré-multiplicado para não escurecer a borda ao reduzir
    arr = np.asarray(img).astype(float)
    a = arr[..., 3:4] / 255
    pre = np.dstack([arr[..., :3] * a, arr[..., 3:4]]).astype(np.uint8)
    red = np.asarray(Image.fromarray(pre, "RGBA").resize((w, h), Image.LANCZOS)).astype(float)
    a2 = np.maximum(red[..., 3:4] / 255, 1e-3)
    cor = np.clip(red[..., :3] / a2, 0, 255)
    return Image.fromarray(np.dstack([cor, red[..., 3:4]]).astype(np.uint8), "RGBA")


def salvar(img: Image.Image, caminho: str) -> None:
    destino = SAIDA / caminho
    destino.parent.mkdir(parents=True, exist_ok=True)
    img.save(destino, optimize=True)


def folha_de_contato(lista, destino, altura=120, largura=1800):
    from PIL import ImageDraw
    fotos = []
    for i, (_, _, img) in enumerate(lista):
        f = altura / max(img.height, 1)
        if img.width * f > 360:
            f = 360 / img.width
        fotos.append((i, img.resize((max(1, int(img.width * f)), max(1, int(img.height * f))))))
    x = y = 0
    folha = Image.new("RGBA", (largura, 4000), (40, 40, 48, 255))
    d = ImageDraw.Draw(folha)
    for i, img in fotos:
        if x + img.width > largura:
            x, y = 0, y + altura + 18
        folha.alpha_composite(img, (x, y))
        d.text((x + 2, y + altura + 2), str(i), fill="white")
        x += img.width + 12
    folha.crop((0, 0, largura, y + altura + 18)).save(destino)

"""Gera arte/hd/ a partir das imagens do Gemini, em resolução original.

    python3 ferramentas/arte/importar_hd.py

Saída:
  mundo/sala.jpg                 sala vazia do postinho (fundo, 1125x2000)
  mundo/<movel>.png              móveis isométricos recortados
  personagens/<nome>.png         folha de caminhada: 5 colunas x 4 linhas
                                 (frente, costas, esquerda, direita; coluna 0 = parado)
  personagens/<nome>.json        tamanho do quadro e posição dos pés
  personagens/antonio_<pose>.png poses do atendimento
  ui/<peca>.png                  peças de interface (molduras, abas, botões)
  icones/<nome>.png
  retratos/<pessoa>_<humor>.png
  ilustracoes/<nome>.jpg
"""
import json

import numpy as np
from PIL import Image

import hd

ALTURA_PERSONAGEM = 250  # px, em pé, na escala da sala

MOVEIS = {
    0: "mesa", 1: "cadeira_escritorio", 2: "cadeira_azul", 3: "maca", 4: "biombo",
    5: "armario", 6: "pia", 7: "espelho", 8: "lixeira", 9: "lixeira_infectante",
    10: "descarpack", 11: "esfigmo_parede", 12: "balanca", 13: "oximetro",
    14: "glicosimetro", 15: "eletrocardiografo", 16: "estetoscopio", 17: "termometro",
    18: "cilindro_o2", 19: "suporte_soro", 20: "geladeira", 21: "ventilador",
    22: "relogio", 23: "quadro_avisos", 24: "bebedouro", 25: "longarina", 26: "planta",
    27: "filtro", 28: "caixa_prontuarios",
}

KIT_HUD = {  # 23-kit-hud-b
    0: "barra_topo", 1: "pilula", 2: "caixa_dupla", 3: "botao_quadrado",
    4: "botao_quadrado_apertado", 5: "caixa_dialogo", 6: "botao_verde",
    7: "botao_verde_apertado", 8: "botao_dourado", 9: "botao_dourado_apertado",
    10: "botao_cinza",
}
KIT_PRANCHETA = {  # 24-kit-prancheta-a
    0: "aba_azul", 1: "aba_azul_off", 2: "aba_verde", 3: "aba_verde_off",
    4: "aba_laranja", 5: "aba_laranja_off", 6: "aba_vermelha", 7: "aba_vermelha_off",
    8: "prancheta", 9: "linha_azul", 10: "polaroid", 11: "balao", 12: "linha_verde",
    13: "linha_laranja", 14: "fita", 15: "placa_madeira", 16: "linha_vermelha",
    17: "papel_ecg",
}
KIT_RESULTADO = {  # 25-kit-resultado-b
    0: "estrela", 1: "estrela_vazia", 2: "faixa_titulo", 3: "quadro_recompensa",
    4: "caixa_aconteceu", 5: "painel_resultado", 6: "faixa_verde", 7: "faixa_vermelha",
    8: "botao_laranja", 15: "faixa_amarela", 16: "botao_laranja_apertado",
}
ICONES = {  # 12-icones-b, escolhendo a versão mais limpa de cada um
    "moeda": 16, "coracao": 1, "estrela": 18, "energia": 19, "relogio": 20,
    "calendario": 21, "mochila": 22, "loja": 7, "engrenagem": 8, "livro": 25,
    "prancheta": 26, "estetoscopio": 27, "termometro": 28, "seringa": 29,
    "comprimido": 30, "soro": 31, "monitor": 47, "oximetro": 48, "glicosimetro": 49,
    "esfigmo": 50, "ambulancia": 36, "telefone": 37, "casa": 53, "hospital": 54,
    "cadeado": 55, "certo": 56, "errado": 42, "alerta": 58, "duvida": 59, "lupa": 61,
}
PESSOAS = ["seu_antonio", "dona_cida", "julia", "rose", "ze", "estudante"]
HUMORES = ["neutro", "dor", "preocupado", "aliviado"]
CAMINHADAS = {
    "medica": "06-caminhada-b",
    "seu_antonio": "20-antonio-caminhada-a",
    "dona_cida": "22-cida-caminhada-a",
}
POSES_ANTONIO = ["sentado", "sentado_dor", "em_pe_dor", "aliviado"]


def _salvar_mapa(nome_ref, mapa, pasta, **kw):
    pecas = hd.pecas(nome_ref, **kw)
    for i, nome in mapa.items():
        hd.salvar(pecas[i][2], f"{pasta}/{nome}.png")
    return pecas


def _centro_da_cabeca(img: Image.Image) -> float:
    a = np.asarray(img)[..., 3] > 128
    topo = a[: max(1, int(a.shape[0] * 0.3))]
    xs = np.nonzero(topo)[1]
    return float(xs.mean()) if len(xs) else img.width / 2


def folha_caminhada(nome: str, nome_ref: str) -> None:
    pecas = hd.pecas(nome_ref, faixa=120)
    assert len(pecas) == 20, f"{nome_ref}: {len(pecas)} quadros"
    fator = ALTURA_PERSONAGEM / pecas[0][2].height
    quadros = [hd.escalar(p[2], fator) for p in pecas]
    ancoras = [_centro_da_cabeca(q) for q in quadros]
    meia = max(max(a, q.width - a) for q, a in zip(quadros, ancoras))
    qw = int(np.ceil(meia * 2)) + 4
    qh = max(q.height for q in quadros) + 4
    folha = Image.new("RGBA", (qw * 5, qh * 4), (0, 0, 0, 0))
    for i, (q, a) in enumerate(zip(quadros, ancoras)):
        lin, col = divmod(i, 5)
        x = col * qw + round(qw / 2 - a)
        y = lin * qh + qh - 2 - q.height
        folha.alpha_composite(q, (x, y))
    hd.salvar(folha, f"personagens/{nome}.png")
    info = {"quadro": [qw, qh], "pes": [qw / 2, qh - 2]}
    (hd.SAIDA / f"personagens/{nome}.json").write_text(json.dumps(info))
    print(f"  {nome}: quadro {qw}x{qh}")


def poses_antonio() -> None:
    pecas = hd.pecas("21-antonio-poses-b", faixa=300)
    assert len(pecas) == 4, len(pecas)
    fator = ALTURA_PERSONAGEM / pecas[3][2].height
    for (_, _, img), nome in zip(pecas, POSES_ANTONIO):
        hd.salvar(hd.escalar(img, fator), f"personagens/antonio_{nome}.png")


def retratos() -> None:
    arr = np.asarray(hd.ref("08-retratos-b")).astype(float)
    for j, pessoa in enumerate(PESSOAS):
        for i, humor in enumerate(HUMORES):
            x0 = round(663 + 173.4 * i + 3)
            y0 = round(57 + 172.2 * j + 3)
            recorte = arr[y0:y0 + 148, x0:x0 + 148]
            fundo = np.median(np.concatenate([recorte[:4].reshape(-1, 3), recorte[:, :4].reshape(-1, 3)]), 0)
            a, cor = hd.alfa_e_cor(recorte, np.broadcast_to(fundo, recorte.shape), 30, 70, por_fora=True)
            rgba = hd._limpar_franja(np.dstack([cor, a * 255]).astype(np.uint8))
            hd.salvar(Image.fromarray(rgba, "RGBA"), f"retratos/{pessoa}_{humor}.png")


def ilustracoes() -> None:
    for nome, arq in [("desfecho_a_pe", "26-desfecho-a-pe"), ("desfecho_ambulancia", "27-desfecho-ambulancia")]:
        img = hd.ref(arq).resize((960, 540), Image.LANCZOS)
        destino = hd.SAIDA / f"ilustracoes/{nome}.jpg"
        destino.parent.mkdir(parents=True, exist_ok=True)
        img.save(destino, quality=90)


def main() -> None:
    print("sala")
    (hd.SAIDA / "mundo").mkdir(parents=True, exist_ok=True)
    hd.ref("19-sala-vazia").save(hd.SAIDA / "mundo/sala.jpg", quality=94)
    print("móveis")
    _salvar_mapa("04-objetos-a", MOVEIS, "mundo")
    print("personagens")
    for nome, arq in CAMINHADAS.items():
        folha_caminhada(nome, arq)
    poses_antonio()
    print("interface")
    _salvar_mapa("23-kit-hud-b", KIT_HUD, "ui")
    _salvar_mapa("24-kit-prancheta-a", KIT_PRANCHETA, "ui")
    _salvar_mapa("25-kit-resultado-b", KIT_RESULTADO, "ui")
    icones = hd.pecas("12-icones-b", faixa=120, por_fora=True, t0=30, t1=70)
    for nome, i in ICONES.items():
        hd.salvar(icones[i][2], f"icones/{nome}.png")
    print("retratos")
    retratos()
    print("ilustrações")
    ilustracoes()


if __name__ == "__main__":
    main()

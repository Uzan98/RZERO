"""Paleta fixa do Plantão. Toda a arte usa só estas cores.

Para mudar o clima do jogo, mude aqui e rode `python3 ferramentas/arte/gerar.py`.
"""

PALETA = {
    # contornos e neutros
    "contorno": "#231c22",
    "contorno_suave": "#3a3138",
    "branco": "#f6f2e9",
    "cinza_claro": "#d3cdc0",
    "cinza": "#9a9488",
    "cinza_escuro": "#625d58",
    # piso (lajota clara de posto de saúde)
    "piso": "#dfe7de",
    "piso_meio": "#cbd8cd",
    "piso_rejunte": "#aebfb3",
    # paredes: creme em cima, barrado verde-água embaixo
    "creme": "#f1e6cc",
    "creme_sombra": "#ddcda8",
    "barrado": "#4f9e93",
    "barrado_escuro": "#36786f",
    "barrado_claro": "#77c0b2",
    "muro": "#3f4a52",
    "muro_claro": "#56636c",
    # madeira
    "madeira_clara": "#c99463",
    "madeira": "#9a6842",
    "madeira_escura": "#66432c",
    # vidro e telas
    "vidro_claro": "#bfe4ee",
    "vidro": "#7fb9d1",
    "vidro_escuro": "#4f88a6",
    "tela": "#1f3b3a",
    "tela_verde": "#6fe0a0",
    # acentos
    "vermelho": "#d4564a",
    "vermelho_escuro": "#9c3a34",
    "amarelo": "#efc35a",
    "amarelo_escuro": "#bf8f34",
    "azul": "#4f78b0",
    "azul_escuro": "#36557f",
    "planta": "#71b25e",
    "planta_escura": "#46803f",
    "terracota": "#c46a44",
    "terracota_escura": "#8f4730",
    # peles e cabelos (personagens trocam por paleta)
    "pele_clara": "#f3cba2",
    "pele_clara_sombra": "#dba476",
    "pele_media": "#c68b5e",
    "pele_media_sombra": "#9c6a45",
    "pele_escura": "#8a5a3c",
    "pele_escura_sombra": "#6a422b",
    "cabelo_escuro": "#3b2a22",
    "cabelo_escuro_sombra": "#24180f",
    "cabelo_grisalho": "#bdb8ad",
    "cabelo_grisalho_sombra": "#8d887e",
}


def rgba(nome: str, alfa: int = 255) -> tuple[int, int, int, int]:
    h = PALETA[nome].lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), alfa)

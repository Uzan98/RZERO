"""Personagens 16x32 desenhados pixel a pixel.

Letras do molde (cada personagem troca as cores por uma paleta própria):
  k contorno   h cabelo   H cabelo sombra   s pele   S pele sombra   e olho
  c roupa      C roupa sombra   u camisa de baixo   x acessório (estetoscópio)
  p calça      P calça sombra   f sapato   . transparente
"""

# ---------- frente (andando para baixo) ----------
FRENTE_CORPO = [
    "................",
    "................",
    "................",
    "....kkkkkkkk....",
    "...khhhhhhhhk...",
    "..khhhhhhhhhhk..",
    "..khhhhhhhhhhk..",
    "..khhhhhhhhhhk..",
    "..khhsssssshhk..",
    "..khsssssssshk..",
    "..kssessssessk..",
    "..kSssssssssSk..",
    "...ksssSSsssk...",
    "....kksssskk....",
    ".....kSssSk.....",
    "...kkcuuuuckk...",
    "..kcccuuuuccck..",
    "..kccxcuucxcck..",
    ".kcccxcuucxccck.",
    ".kcCcxcuucxcCck.",
    ".kcCccxxxxccCck.",
    ".kcCccccxcccCck.",
    ".kcCccccccccCck.",
    ".ksCccccccccCsk.",
    ".kskccccccccksk.",
    "..kkCccccccCkk..",
]
FRENTE_PERNAS = {
    "parado": [
        "...kpppkkpppk...",
        "...kpPpkkpPpk...",
        "...kpPpkkpPpk...",
        "...kpPpkkpPpk...",
        "..kffffkkffffk..",
        "...kkkk..kkkk...",
    ],
    "passo_a": [
        "...kpppkkpppk...",
        "...kpPpkkpPpk...",
        "..kffffkkpPpk...",
        "...kkkk.kpPpk...",
        "........kffffk..",
        ".........kkkk...",
    ],
    "passo_b": [
        "...kpppkkpppk...",
        "...kpPpkkpPpk...",
        "...kpPpkkffffk..",
        "...kpPpk.kkkk...",
        "..kffffk........",
        "...kkkk.........",
    ],
}

# ---------- costas (andando para cima) ----------
COSTAS_CORPO = [
    "................",
    "................",
    "................",
    "....kkkkkkkk....",
    "...khhhhhhhhk...",
    "..khhhhhhhhhhk..",
    "..khhhhhhhhhhk..",
    "..khhhhHhhhhhk..",
    "..khhhhHhhhhhk..",
    "..khhhhhhhhhhk..",
    "..kHhhhhhhhhHk..",
    "..kHHhhhhhhHHk..",
    "...kHHhhhhHHk...",
    "....kksssskk....",
    ".....kSssSk.....",
    "...kkcccccckk...",
    "..kcccccccccck..",
    "..kcccccccccck..",
    ".kcccccccccccck.",
    ".kcCccccccccCck.",
    ".kcCccccccccCck.",
    ".kcCccccCcccCck.",
    ".kcCccccCcccCck.",
    ".ksCccccccccCsk.",
    ".kskccccccccksk.",
    "..kkCccccccCkk..",
]
COSTAS_PERNAS = FRENTE_PERNAS

# ---------- lado (andando para a direita; esquerda = espelhado) ----------
LADO_CORPO = [
    "................",
    "................",
    "................",
    "....kkkkkkk.....",
    "...khhhhhhhk....",
    "..khhhhhhhhhk...",
    "..khhhhhhhhhhk..",
    "..khhhhhhhhhhk..",
    "..khhhhhhssshk..",
    "..khhhhhsssssk..",
    "..khhhhssssesk..",
    "..khhhSsssssssk.",
    "...khhkssssSk...",
    "....kksssskk....",
    ".....kSssSk.....",
    "....kkccuckk....",
    "...kcccccuck....",
    "...kcccccuck....",
    "...kcCCcccck....",
    "...kcCCcccck....",
    "...kcCCcccck....",
    "...kcCCcccck....",
    "...kcCCcccck....",
    "...kcsscccck....",
    "...kcsscccck....",
    "...kkCcccCkk....",
]
LADO_PERNAS = {
    "parado": [
        "....kpppppk.....",
        "....kpPppPk.....",
        "....kpPppPk.....",
        "....kpPppPk.....",
        "....kffffffk....",
        ".....kkkkkk.....",
    ],
    "passo_a": [
        "....kpppppk.....",
        "...kpPk.kpPk....",
        "..kpPk...kpPk...",
        "..kpPk...kpPk...",
        ".kfffk...kffffk.",
        "..kkk.....kkkk..",
    ],
}
LADO_PERNAS["passo_b"] = LADO_PERNAS["passo_a"]

# Bigode (só para quem tem): sobrepõe a linha da boca.
BIGODE_FRENTE = {12: "...ksshhhhssk..."}
BIGODE_LADO = {12: "...khhkssshhk..."}

# ---------- paletas ----------
PERSONAGENS = {
    "jogador": {
        "k": "contorno", "h": "cabelo_escuro", "H": "cabelo_escuro_sombra",
        "s": "pele_clara", "S": "pele_clara_sombra", "e": "contorno",
        "c": "branco", "C": "cinza_claro", "u": "barrado", "x": "contorno_suave",
        "p": "barrado", "P": "barrado_escuro", "f": "contorno_suave",
    },
    "seu_antonio": {
        "k": "contorno", "h": "cabelo_grisalho", "H": "cabelo_grisalho_sombra",
        "s": "pele_media", "S": "pele_media_sombra", "e": "contorno",
        "c": "amarelo", "C": "amarelo_escuro", "u": "amarelo", "x": "amarelo",
        "p": "azul_escuro", "P": "contorno_suave", "f": "madeira_escura",
        "_bigode": True,
    },
}

DIRECOES = {
    "baixo": (FRENTE_CORPO, FRENTE_PERNAS, BIGODE_FRENTE),
    "cima": (COSTAS_CORPO, COSTAS_PERNAS, {}),
    "lado": (LADO_CORPO, LADO_PERNAS, BIGODE_LADO),
}
# Ciclo de caminhada: parado, passo A, parado, passo B.
CICLO = ["parado", "passo_a", "parado", "passo_b"]

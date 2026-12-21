"""Simula a economia da casa do RZERO por 60 dias.

Pontos, fôlegos, intervalos, XP e montagem do plantão são lidos do código do jogo.
O que é invenção deste modelo: o quanto cada perfil acerta, aprende e esquece.
Uso: python3 ferramentas/economia.py
"""
import glob, json, math, pathlib, random, re, statistics as st, sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
fonte = lambda a: (RAIZ / a).read_text()
AT, PL, CA, PR = (fonte(f) for f in ("nucleo/atendimento.gd", "nucleo/plantao.gd", "nucleo/caderno.gd", "autoload/progresso.gd"))
num = lambda t, n: float(re.search(rf"const {n} := ([\d.]+)", t)[1])
def mapa(t, n):
    corpo = re.search(rf"const {n} := \{{(.*?)\}}", t)[1]
    return [int(x) for x in re.findall(r": (\d+)", corpo)]
PTS = dict(zip((1, 2, 3), mapa(AT, "PONTOS_CERTEZA")))
FOL = dict(zip((1, 2, 3), mapa(AT, "FOLEGOS_CERTEZA")))
P_COND = dict(zip(("ideal", "aceitavel", "perigosa"), mapa(AT, "PONTOS_CONDUTA")))
P_LEIT, COMBO_MAX, P_SOBRA = (int(num(AT, n)) for n in ("PONTOS_LEITURA", "COMBO_MAXIMO", "PONTOS_SOBRA"))
FOLEGOS, PACIENTES = int(num(PL, "FOLEGOS")), int(num(PL, "PACIENTES"))
XP = num(PR, "XP_POR_PONTO")
INTERV = [int(x) for x in re.search(r"INTERVALOS := \[(.*?)\]", CA)[1].split(",")]
REAIS = [json.load(open(f)) for f in sorted(glob.glob(str(RAIZ / "content/casos/*.json")))]
REAIS = [dict(id=c["id"], dif=c["dificuldade"], chefe=c["chefe"], acoes=c["acoes"]) for c in REAIS]

# ---------------------------------------------------------------- proposta
ESCALA = 1.0                                   # RECALIBRE AQUI: multiplica o pagamento todo; os preços ficam parados
CERTO = 4                                      # por diagnóstico certo (nada por só comparecer)
CALIB = {1: (6, 0), 2: (12, -12), 3: (15, -24)}  # (acertou, errou); a soma do plantão nunca fica abaixo de 0
CONDUTA = {"ideal": 3, "aceitavel": 1, "perigosa": 0}
NIVEL = [0, 8, 10, 12, 16, 34]                # vale uma vez por doença e por nível de domínio
MANTEVE = 20                                   # domínio 5, venceu e acertou de novo
CHEFE = 10
FORA = 0.5                                     # caso que ainda não venceu
TETO_PACIENTES = 15
ADIANTAMENTO = 40
TITULOS = [("Interno perdido", 0), ("Interno", 250), ("Interno de confiança", 2000), ("Doutorando", 7000), ("Formado", 15000)]

CATALOGO = [  # id, preço, plantão a partir do qual aparece, cômodo (0 vestiário, 1 quarto, 2 cozinha, 3 sala)
    ("espada-de-sao-jorge", 35, 1, 0), ("luminaria-pilha", 45, 1, 0), ("cartaz-serra", 55, 1, 0),
    ("cadeira-palha", 40, 4, 1), ("tapete-croche", 65, 4, 1), ("caixa-ferramentas", 70, 4, 1), ("mesa-estudo", 80, 5, 1),
    ("prateleira", 95, 4, 1), ("cama-solteiro", 130, 4, 1), ("violao", 150, 5, 1),
    ("COZINHA", 250, 6, 1),
    ("cortina", 90, 6, 2), ("fogareiro", 110, 6, 2), ("samambaia", 110, 6, 2), ("cadeira-vime", 120, 6, 2),
    ("quadro-branco", 130, 6, 2), ("tapete-listrado", 150, 6, 2), ("armario-cozinha", 160, 6, 2), ("cama-palete", 190, 6, 2),
    ("SALA", 500, 7, 2),
    ("persiana", 170, 7, 3), ("cafeteira", 180, 7, 3), ("gravura", 190, 7, 3), ("poltrona", 220, 7, 3),
    ("luminaria-pe", 230, 7, 3), ("fogao", 260, 7, 3), ("estante-livros", 280, 7, 3), ("sofa", 300, 7, 3),
    ("cama-casal", 330, 7, 3), ("vitrola", 360, 7, 3), ("mesa-grande", 380, 7, 3), ("escrivaninha", 400, 7, 3),
]

PERFIS = {  # base de acerto em caso novo, teto com a doença fresca, estabilidade inicial (dias), viés de confiança, ruído
    "fraco":         dict(base=.38, teto=.80, est=3.0, vies=+.08, ruido=.15),
    "médio":         dict(base=.55, teto=.90, est=4.0, vies=+.04, ruido=.12),
    "bom":           dict(base=.74, teto=.96, est=6.0, vies=0.0, ruido=.08),
    "chuta certeza": dict(base=.55, teto=.90, est=4.0, vies=0.0, ruido=0.0, sempre=3),
    "médio calibrado": dict(base=.55, teto=.90, est=4.0, vies=0.0, ruido=.05),
    "só palpite":    dict(base=.55, teto=.90, est=4.0, vies=0.0, ruido=0.0, sempre=1),
    "repete fácil":  dict(base=.55, teto=.90, est=4.0, vies=+.04, ruido=.12, repete=True),
    "erra de propósito": dict(base=.74, teto=.96, est=6.0, vies=0.0, ruido=.08, alterna=True),
}
LACOS = {  # laço do código e laço combinado (2 ações a menos, acerto menor, sobra mais cara)
    "atual": dict(acoes=0, sobra=P_SOBRA, queda=0.0),
    "novo":  dict(acoes=-2, sobra=40, queda=.09),
}
LACO = LACOS["novo"]
lim = lambda x, a=.02, b=.99: max(a, min(b, x))


def elenco_de_casos(n):
    casos = [dict(c) for c in REAIS]
    while len(casos) < n:                      # casos futuros: mesma proporção de dificuldade e chefes
        m = REAIS[len(casos) % len(REAIS)]
        casos.append(dict(m, id=f"futuro{len(casos)}"))
    return casos


class Jogador:
    def __init__(s, perfil, casos, rng, regras):
        s.p, s.casos, s.rng, s.r = PERFIS[perfil], casos, rng, regras
        s.f, s.mem, s.xp, s.vales, s.ganho = {}, {}, 0.0, 0, 0
        s.tem, s.casa, s.hoje_vistos, s.hoje_pac = [], 0, set(), 0
        s.extrato, s.dia_fim, s.compras = [], None, []
        s.usos = {1: [0, 0], 2: [0, 0], 3: [0, 0]}

    def chance(s, c, dia):
        novo = lim(s.p["base"] - .08 * (c["dif"] - 1))
        if c["id"] not in s.mem: return novo
        quando, est = s.mem[c["id"]]
        return lim(novo + (s.p["teto"] - novo) * math.exp(-(dia - quando) / est))

    def montar(s, dia):
        def fila(l):
            l = l[:]; s.rng.shuffle(l)
            faixa = lambda c: 1 if c["id"] not in s.f else (0 if s.f[c["id"]]["prox"] <= dia else 2)
            return sorted(l, key=faixa)
        if s.p.get("repete"):                  # refaz sempre a mesma lista fácil (treino ou código de amigo)
            return sorted((c for c in s.casos if not c["chefe"]), key=lambda c: (c["dif"], c["id"]))[:5]
        comuns = sorted(fila([c for c in s.casos if not c["chefe"]])[:PACIENTES], key=lambda c: c["dif"])
        return comuns + fila([c for c in s.casos if c["chefe"]])[:1]

    def plantao(s, dia):
        fol, pts, combo, calib, resto = FOLEGOS, 0, 0, 0.0, 0.0
        for c in s.montar(dia):
            if fol <= 0: break
            p = lim(s.chance(c, dia) - LACO["queda"] + s.rng.gauss(0, .08))
            # pistas e leituras
            sobra = 1 if p > .7 else 0
            leit = lim(.45 + .5 * p)
            for _ in range(c["acoes"] + LACO["acoes"] - sobra):
                if s.rng.random() < leit: combo = min(combo + 1, COMBO_MAX); pts += P_LEIT * combo
                else: combo = 0
            q = p + s.p["vies"] + s.rng.gauss(0, s.p["ruido"])
            nivel = s.p.get("sempre") or (3 if q >= .8 else 2 if q >= 2 / 3 else 1)
            certo = s.rng.random() < p
            f = s.f.setdefault(c["id"], dict(dom=0, prox=0, pago=0, n=0))
            if s.p.get("alterna") and f["n"] % 2 == 1: certo, nivel = False, 1
            f["n"] += 1
            s.usos[nivel][0] += certo; s.usos[nivel][1] += 1
            if certo: pts += PTS[nivel] + sobra * LACO["sobra"]
            else: fol -= FOL[nivel]; combo = 0
            x = s.rng.random()
            cond = ("ideal" if x < .55 + .4 * p else "aceitavel" if x < .93 else "perigosa") if certo else \
                   ("ideal" if x < .3 else "aceitavel" if x < .6 else "perigosa")
            pts += P_COND[cond]; fol -= cond == "perigosa"
            # caderno: só conta para o domínio o que é inédito ou venceu
            devida = f["prox"] <= dia
            antes, bonus = f["dom"], 0
            if certo and devida:
                f["dom"] = min(antes + (2 if nivel == 3 else 1), 5); f["prox"] = dia + INTERV[f["dom"]]
                bonus = sum(NIVEL[f["pago"] + 1:f["dom"] + 1]) + (MANTEVE if antes == 5 else 0)
                f["pago"] = max(f["pago"], f["dom"])
            elif not certo:
                f["dom"] = max(antes - 2, 0); f["prox"] = dia + 1
            _, est = s.mem.get(c["id"], (dia, s.p["est"]))
            s.mem[c["id"]] = (dia, min(120, est * (2.0 if certo and devida else 1.25 if not certo else 1.05)))
            # holerite
            repetido = c["id"] in s.hoje_vistos; s.hoje_vistos.add(c["id"]); s.hoje_pac += 1
            if s.r["travas"]:
                escolheu = s.p.get("repete")
                fator = 1 if devida else (0 if repetido or escolheu else FORA)
                if s.hoje_pac > TETO_PACIENTES or (escolheu and not devida): continue
            else: fator = 1
            calib += CALIB[nivel][0 if certo else 1] * fator
            resto += (CERTO * fator if certo else 0) + CONDUTA[cond] * fator + bonus + (CHEFE * fator if c["chefe"] and certo else 0)
        total = round((max(0, calib) + resto) * ESCALA)
        s.xp += pts * XP
        if not s.extrato: s.vales += ADIANTAMENTO
        s.vales += total; s.extrato.append((dia, total, pts))
        s.comprar(dia)

    def comprar(s, dia):
        ep = dia if s.r.get("um_por_dia") else len(s.extrato)     # episódio da história em que o jogador está
        if ep >= 4: s.casa = max(s.casa, 1)   # E4: Dona Iracema entrega a chave
        while True:
            livres = [i for i in CATALOGO if i[0] not in s.tem and ep >= i[2] and s.casa >= i[3]]
            mud = [i for i in livres if i[0].isupper()]
            alvo = min(livres, key=lambda i: i[1], default=None)
            if s.r.get("guarda") and mud: alvo = mud[0]   # quem junta para mudar logo
            if not alvo or alvo[1] > s.vales: break
            s.vales -= alvo[1]; s.tem.append(alvo[0]); s.compras.append((len(s.extrato), dia, alvo[0]))
            if alvo[0].isupper(): s.casa += 1
        if len(s.tem) == len(CATALOGO) and s.dia_fim is None: s.dia_fim = dia


def rodar(perfil, n_casos, regras=None, dias=60, vezes=300, folga=False, por_dia=None):
    js = []
    for v in range(vezes):
        rng = random.Random(f"{perfil}{n_casos}{v}")
        j = Jogador(perfil, elenco_de_casos(n_casos), rng, {"travas": True, **(regras or {})})
        for d in range(1, dias + 1):
            j.hoje_vistos, j.hoje_pac = set(), 0
            if folga and d % 7 in (6, 0): continue
            for _ in range(por_dia or 1 + d % 2): j.plantao(d)
        js.append(j)
    return js


def resumo(js):
    med = lambda f: st.mean(f(j) for j in js)
    fins = [j.dia_fim or 99 for j in js]
    def maior_seca(j, ate):                    # maior sequência de plantões sem compra, na 1ª semana
        com = sorted({0} | {c[0] for c in j.compras if c[1] <= ate})
        ult = sum(e[0] <= ate for e in j.extrato)
        return max(b - a for a, b in zip(com, com[1:] + [ult + 1])) - 1
    q = lambda x, p: sorted(x)[int(len(x) * p)]
    dom = lambda j, n: sum(f["pago"] >= n for f in j.f.values())
    return dict(
        v1=med(lambda j: j.extrato[0][1]), min1=min(j.extrato[0][1] for j in js),
        sem1=med(lambda j: st.mean(e[1] for e in j.extrato if e[0] <= 7)),
        sem28=med(lambda j: st.mean(e[1] for e in j.extrato if 8 <= e[0] <= 28)),
        fim=med(lambda j: st.mean(e[1] for e in j.extrato if e[0] > 28)),
        total=med(lambda j: sum(e[1] for e in j.extrato)),
        prim=sum(any(c[0] == 1 for c in j.compras) for j in js) / len(js),
        comp7=med(lambda j: sum(c[1] <= 7 for c in j.compras)), seca7=q([maior_seca(j, 7) for j in js], .9),
        itens60=med(lambda j: len(j.tem)), fim_med=q(fins, .5), acabou=sum(f < 99 for f in fins) / len(fins),
        kit=q([next((c[1] for c in j.compras if c[2] == "COZINHA"), 99) for j in js], .5),
        ape=q([next((c[1] for c in j.compras if c[2] == "SALA"), 99) for j in js], .5),
        dom=med(lambda j: dom(j, 5)), bil=med(lambda j: dom(j, 3)), pts=med(lambda j: st.mean(e[2] for e in j.extrato)),
        xp=[med(lambda j: sum(e[2] * XP for e in j.extrato if e[0] <= d)) for d in (7, 21, 42, 60)],
        acerto=med(lambda j: sum(u[0] for u in j.usos.values()) / sum(u[1] for u in j.usos.values())),
    )


def tabela(titulo, linhas):
    print(f"\n## {titulo}")
    print("perfil                | 1ºpl  min | vales/plantão s1  s2-4  s5+ | total | 1ª compra | compras s1 seca | coz sal fim(%acab) itens | bilh dom | pts  acerto | XP 7/21/42/60")
    for nome, r in linhas:
        print(f"{nome:21} | {r['v1']:4.0f} {r['min1']:4} | {r['sem1']:15.0f} {r['sem28']:5.0f} {r['fim']:5.0f} | {r['total']:5.0f} | {r['prim']:8.0%} | "
              f"{r['comp7']:9.1f} {r['seca7']:5} | {r['kit']:3} {r['ape']:3} {r['fim_med']:3} ({r['acabou']:4.0%}) {r['itens60']:4.1f} | {r['bil']:4.1f} {r['dom']:4.1f} | {r['pts']:4.0f} {r['acerto']:5.0%} | "
              + "/".join(f"{x:.0f}" for x in r["xp"]))


def testes():
    vale = lambda p, n: p * CALIB[n][0] + (1 - p) * CALIB[n][1]
    jogo = lambda p, n: p * PTS[n] - (1 - p) * FOL[n] * 200          # mesma conta de testes/rodar_testes.gd
    for p in (i / 1000 for i in range(1000)):
        if min(abs(p - 2 / 3), abs(p - .8)) > .002:
            assert max(CALIB, key=lambda n: vale(p, n)) == max(PTS, key=lambda n: jogo(p, n)), p
    assert ADIANTAMENTO >= CATALOGO[0][1]                 # o pior plantão possível ainda compra a planta
    assert len({i[0] for i in CATALOGO}) == len(CATALOGO)


def primeiro_dia(js, xp):
    dias = []
    for j in js:
        soma = 0
        for n, e in enumerate(j.extrato, 1):
            soma += e[2] * XP
            if soma >= xp: dias.append((n, e[0])); break
    return tuple(round(st.median(d[i] for d in dias)) for i in (0, 1))


if __name__ == "__main__":
    testes()
    print("do código:", PTS, FOL, P_COND, INTERV, "XP", XP, "| casos reais", len(REAIS), "| catálogo", len(CATALOGO), "itens,", sum(i[1] for i in CATALOGO), "vales")
    for LACO_NOME, LACO in LACOS.items():
        for n in (10, 30):
            tabela(f"laço {LACO_NOME}, {n} casos, 1 a 2 plantões por dia", [(p, resumo(rodar(p, n))) for p in PERFIS])
    tabela("30 casos, variações", [
        ("médio, 5 dias/sem", resumo(rodar("médio", 30, folga=True))),
        ("médio, 1/dia", resumo(rodar("médio", 30, por_dia=1))),
        ("médio, 3/dia", resumo(rodar("médio", 30, por_dia=3))),
        ("médio, junta p/ casa", resumo(rodar("médio", 30, dict(guarda=True)))),
        ("médio, 1 episódio/dia", resumo(rodar("médio", 30, dict(um_por_dia=True)))),
        ("repete, SEM travas", resumo(rodar("repete fácil", 30, dict(travas=False)))),
        ("médio, SEM travas", resumo(rodar("médio", 30, dict(travas=False)))),
    ])
    js = rodar("médio", 10)
    print("\nmédio, 10 casos: R1 com a tabela atual (3200 XP) em (plantão, dia):", primeiro_dia(js, 3200))
    for t, x in TITULOS[1:]: print("  proposta:", t, x, primeiro_dia(js, x))
    for n in (10, 30):
        for p in ("fraco", "médio", "bom"):
            f = sorted(j.dia_fim or 99 for j in rodar(p, n, dias=90))
            print(f"dia em que o catálogo acaba, {n} casos, {p}: p10={f[30]} mediana={f[150]} p90={f[270]}")
    base = dict(PERFIS["médio"])
    for nome, m in (("aprende rápido", dict(est=8.0)), ("esquece rápido", dict(est=2.0)), ("base 0,45", dict(base=.45)), ("base 0,65", dict(base=.65))):
        PERFIS["médio"] = {**base, **m}
        r = resumo(rodar("médio", 30, dias=90)); print("sensibilidade, 30 casos:", nome, "fim", r["fim_med"], "s1", round(r["sem1"]))
    r = [j for j in rodar("médio", 30)]
    print("\npreço médio de compra por semana (médio, 30 casos), e plantões por compra:")
    for a, b in ((1, 7), (8, 14), (15, 28), (29, 45)):
        cs = [dict((i[0], i[1]) for i in CATALOGO)[c[2]] for j in r for c in j.compras if a <= c[1] <= b]
        pl = sum(sum(a <= e[0] <= min(b, j.dia_fim or 99) for e in j.extrato) for j in r)
        print(f"  dias {a}-{b}: {st.mean(cs):.0f} de bolsa, {pl / len(cs):.1f} plantões por compra")

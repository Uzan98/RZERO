"""Gera os sons de ambiente do RZERO por síntese (sem amostras de terceiros).

Uso: python3 ferramentas/sons.py   -> audio/ambiente/*.wav
"""
import numpy as np, wave, pathlib

SR = 32000
SAIDA = pathlib.Path(__file__).resolve().parent.parent / "audio" / "ambiente"
rng = np.random.default_rng(7)


def salvar(nome, x, pico):
    x = x / np.max(np.abs(x)) * pico
    SAIDA.mkdir(parents=True, exist_ok=True)
    with wave.open(str(SAIDA / f"{nome}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def ruido(segundos, baixo, alto):
    """Ruído filtrado no espectro; é periódico, então repete sem emenda."""
    n = int(SR * segundos)
    f = np.fft.rfftfreq(n, 1 / SR)
    esp = np.fft.rfft(rng.standard_normal(n))
    ganho = 1 / (1 + (baixo / np.maximum(f, 1)) ** 4) / (1 + (f / alto) ** 3)
    return np.fft.irfft(esp * ganho, n)


def env(n, ataque, queda):
    t = np.arange(n) / SR
    return np.minimum(1, t / ataque) * np.exp(-t / queda)


def chuva():
    x = ruido(8, 300, 5200)
    n = len(x)
    for _ in range(90):  # pingos no vidro
        i, m = rng.integers(0, n), int(SR * 0.03)
        t = np.arange(m) / SR
        gota = np.sin(2 * np.pi * rng.uniform(1400, 3600) * t) * np.exp(-t / 0.006) * rng.uniform(0.5, 2.2)
        x[(i + np.arange(m)) % n] += gota * np.std(x)
    return x + ruido(8, 40, 160) * 0.9


def coracao():
    n = int(SR * 0.5); t = np.arange(n) / SR; x = np.zeros(n)
    for ini, f0, g in ((0.0, 62, 1.0), (0.17, 74, 0.65)):
        k = np.maximum(t - ini, 0)
        x += g * np.sin(2 * np.pi * (f0 * k - 40 * k ** 2)) * np.exp(-k / 0.055) * (t >= ini)
    return x


def suspense():
    n = int(SR * 1.3); t = np.arange(n) / SR
    fase = 2 * np.pi * np.cumsum(70 + 150 * (t / 1.3) ** 2) / SR
    return (np.sin(fase) + 0.4 * np.sin(2.01 * fase) + 0.25 * ruido(1.3, 500, 3500)) * (t / 1.3) ** 1.7


def bipe():
    n = int(SR * 0.09); t = np.arange(n) / SR
    return np.sin(2 * np.pi * 940 * t) * env(n, 0.004, 0.03)


def nota(f, segundos, queda, harmonicos=(1, 0.35, 0.12)):
    """Nota de metal macio: harmônicos que somem mais rápido quanto mais agudos."""
    n = int(SR * segundos); t = np.arange(n) / SR
    x = sum(g * np.sin(2 * np.pi * f * (i + 1) * t) * np.exp(-t * (i + 1) / queda) for i, g in enumerate(harmonicos))
    return x * np.minimum(1, t / 0.005)


def juntar(partes, segundos):
    """Soma [(início em s, onda)] numa faixa só."""
    x = np.zeros(int(SR * segundos))
    for ini, onda in partes:
        i = int(ini * SR); m = min(len(onda), len(x) - i)
        x[i:i + m] += onda[:m]
    return x


def quebra():
    """Um fôlego partindo: estalo de vidro e uma nota que cai."""
    n = int(SR * 0.42); t = np.arange(n) / SR
    cacos = juntar([(rng.uniform(0, 0.1), nota(rng.uniform(1900, 5200), 0.2, 0.03) * rng.uniform(0.2, 0.7)) for _ in range(9)], 0.42)
    cai = np.sin(2 * np.pi * np.cumsum(210 * np.exp(-t / 0.18) + 55) / SR) * np.exp(-t / 0.12)
    return cai + 0.6 * cacos + ruido(0.42, 1500, 7000) * np.exp(-t / 0.018) * 0.4


def virada():
    """A hipótese líder mudou: sopro que sobe e duas notas."""
    n = int(SR * 0.55); t = np.arange(n) / SR
    sopro = ruido(0.55, 700, 4200) * np.sin(np.pi * np.minimum(t / 0.3, 1)) ** 2 * 0.35
    return sopro + juntar([(0.14, nota(587, 0.4, 0.13)), (0.23, nota(880, 0.32, 0.16))], 0.55)


def combo_cheio():
    return juntar([(i * 0.065, nota(f, 0.7, 0.2)) for i, f in enumerate((587, 740, 880, 1175, 1480))], 1.0)


def combo_perdido():
    return juntar([(0, nota(440, 0.4, 0.1)), (0.09, nota(370, 0.4, 0.1)), (0.18, nota(277, 0.45, 0.14))], 0.65)


def alarme():
    """Monitor avisando: três bipes, o último mais longo."""
    return juntar([(0, nota(880, 0.12, 0.09)), (0.15, nota(880, 0.12, 0.09)), (0.3, nota(1109, 0.4, 0.16))], 0.7)


def exame():
    """Máquina trabalhando: zumbido que sobe e um pulso que acelera."""
    n = int(SR * 1.3); t = np.arange(n) / SR
    zumbido = np.sin(2 * np.pi * np.cumsum(120 + 60 * t / 1.3) / SR) * 0.4 + ruido(1.3, 200, 900) * 0.25
    pulsos = juntar([(1.2 * (1 - (1 - i / 7) ** 1.5), nota(1319, 0.08, 0.02) * 0.4) for i in range(7)], 1.3)
    return (zumbido * np.sin(np.pi * t / 1.3) ** 0.6) + pulsos


def trovao():
    """Entrada do chefe: raio perto, ronco longo e um acorde grave."""
    n = int(SR * 2.4); t = np.arange(n) / SR
    estalo = ruido(2.4, 300, 5000) * np.exp(-t / 0.05)
    ronco = ruido(2.4, 25, 190) * np.exp(-t / 0.75) * (1 + 0.6 * np.sin(2 * np.pi * 5.3 * t + 1))
    acorde = sum(np.sin(2 * np.pi * f * t) for f in (73.4, 110, 116.5)) * np.minimum(1, t / 0.25) * np.exp(-t / 0.8)
    return 0.5 * estalo + 1.6 * ronco + 0.5 * acorde


def alivio():
    """O paciente melhora: acorde maior que abre devagar."""
    n = int(SR * 2.0); t = np.arange(n) / SR
    abre = np.minimum(1, t / 0.35) * np.minimum(1, (2.0 - t) / 1.2)
    acorde = sum(np.sin(2 * np.pi * f * t + 0.25 * np.sin(2 * np.pi * 4.5 * t)) * g for f, g in ((294, 1), (370, 0.7), (440, 0.8), (587, 0.35)))
    return acorde * abre + 0.5 * juntar([(0.35, nota(1175, 1.2, 0.35)), (0.6, nota(1480, 1.2, 0.35))], 2.0)


def carimbo():
    """Batida de borracha na mesa."""
    n = int(SR * 0.22); t = np.arange(n) / SR
    return np.sin(2 * np.pi * np.cumsum(150 * np.exp(-t / 0.03) + 70) / SR) * np.exp(-t / 0.045) + ruido(0.22, 300, 2600) * np.exp(-t / 0.012) * 0.5


salvar("chuva", chuva(), 0.5)
salvar("coracao", coracao(), 0.9)
salvar("suspense", suspense(), 0.6)
salvar("bipe", bipe(), 0.5)
for nome, onda in (("quebra", quebra), ("virada", virada), ("combo-cheio", combo_cheio), ("combo-perdido", combo_perdido),
                   ("alarme", alarme), ("exame", exame), ("trovao", trovao), ("alivio", alivio), ("carimbo", carimbo)):
    salvar(nome, onda(), 0.7)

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


salvar("chuva", chuva(), 0.5)
salvar("coracao", coracao(), 0.9)
salvar("suspense", suspense(), 0.6)
salvar("bipe", bipe(), 0.5)

"""Compõe a música do plantão por síntese (sem amostras de terceiros).

Três camadas com o mesmo tamanho e a mesma harmonia, para tocarem juntas e em sincronia:
calma (sempre), tensa (entra quando o paciente piora) e chefe (caso-chefe).
Tudo é somado em círculo, então o fim emenda no começo.

Uso: python3 ferramentas/musica.py   -> audio/musica/*.ogg (precisa do ffmpeg)
"""
import numpy as np, pathlib, subprocess

SR = 32000
BPM = 72
COMPASSOS = 8
TEMPO = 60 / BPM
N = int(SR * TEMPO * 4 * COMPASSOS)
SAIDA = pathlib.Path(__file__).resolve().parent.parent / "audio" / "musica"
rng = np.random.default_rng(11)

RE, FA, SOL, LA, SIB, DO, MI, DOS = 50, 53, 55, 57, 58, 60, 64, 61
## Dois compassos por acorde: baixo e vozes (números de nota MIDI).
ACORDES = [(38, (RE, FA, LA, DO, MI)), (34, (SIB - 12, RE, FA, LA)), (31, (SIB - 12, RE, FA, SOL)), (33, (LA - 12, DOS - 12, MI - 12, SOL))]


def hz(nota):
    return 440 * 2 ** ((nota - 69) / 12)


def por(faixa, tempo, onda, ganho=1.0, lado=0.0):
    """Soma `onda` a partir do `tempo`; o que passa do fim volta para o começo. `lado` vai de -1 a 1."""
    i = (int(tempo * TEMPO * SR) + np.arange(len(onda))) % N
    np.add.at(faixa[0], i, onda * ganho * np.sqrt((1 - lado) / 2))
    np.add.at(faixa[1], i, onda * ganho * np.sqrt((1 + lado) / 2))


def filtro(x, baixo, alto):
    f = np.fft.rfftfreq(x.shape[-1], 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (baixo / np.maximum(f, 1)) ** 4) / (1 + (f / alto) ** 4), x.shape[-1])


def sala(x, segundos, mistura):
    """Eco de sala por convolução circular, diferente em cada ouvido."""
    t = np.arange(N) / SR
    saida = []
    for canal in x:
        cauda = filtro(rng.standard_normal(N), 180, 3200) * np.exp(-t / (segundos / 4))
        cauda /= np.sqrt(np.sum(cauda ** 2))
        saida.append(canal + mistura * np.fft.irfft(np.fft.rfft(canal) * np.fft.rfft(cauda), N))
    return np.array(saida)


def almofada(f, tempos, desafino=0.004):
    """Som sustentado e macio, que respira na entrada e na saída."""
    n = int((tempos * TEMPO + 1.6) * SR); t = np.arange(n) / SR
    env = np.minimum(1, t / 1.4) * np.minimum(1, (n / SR - t) / 1.6)
    x = np.zeros(n)
    for d in (-desafino, 0, desafino):
        fase = 2 * np.pi * f * (1 + d) * t + rng.uniform(0, 6)
        x += np.sin(fase) + 0.3 * np.sin(2 * fase) + 0.12 * np.sin(3 * fase)
    return x * env / 3


def piano(f, queda=1.1):
    n = int(SR * 3); t = np.arange(n) / SR
    corpo = np.sin(2 * np.pi * f * t + 1.2 * np.exp(-t / 0.25) * np.sin(2 * np.pi * f * 2 * t))
    return corpo * np.minimum(1, t / 0.008) * np.exp(-t / queda) * np.minimum(1, (3 - t) / 0.4)


def grave(f, dura, queda):
    n = int(SR * dura); t = np.arange(n) / SR
    return np.tanh(1.6 * (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(4 * np.pi * f * t))) * np.minimum(1, t / 0.008) * np.exp(-t / queda) * np.minimum(1, (dura - t) / 0.03)


def tambor(f0, queda):
    n = int(SR * 0.9); t = np.arange(n) / SR
    return np.sin(2 * np.pi * np.cumsum(f0 * (1 + 1.2 * np.exp(-t / 0.03))) / SR) * np.exp(-t / queda)


def chiado(queda):
    n = int(SR * 0.12); t = np.arange(n) / SR
    return filtro(rng.standard_normal(n), 5000, 11000) * np.exp(-t / queda)


def calma():
    x = np.zeros((2, N))
    for i, (baixo, vozes) in enumerate(ACORDES):
        por(x, i * 8, almofada(hz(baixo), 8, 0.001), 0.5)
        for j, v in enumerate(vozes):
            por(x, i * 8, almofada(hz(v), 8), 0.2, (j / (len(vozes) - 1) - 0.5) * 1.2)
    # Poucas notas de piano, com ar entre elas.
    for tempo, nota in ((1, 74), (2.5, 72), (4, 69), (7, 65), (9, 69), (11, 70), (12.5, 65), (17, 67), (18.5, 70), (20, 74), (23, 72), (25, 73), (27, 69), (28.5, 64)):
        por(x, tempo, piano(hz(nota)), 0.34, rng.uniform(-0.4, 0.4))
    return sala(x, 4.5, 0.55)


def tensa():
    x = np.zeros((2, N))
    for c in range(COMPASSOS):
        baixo = ACORDES[c // 2][0]
        for meio in range(8):  # colcheias graves, como um coração que não descansa
            por(x, c * 4 + meio / 2, grave(hz(baixo + 12), 0.36, 0.16), 0.55 if meio % 2 == 0 else 0.33)
        for tempo in (0, 0.42):
            por(x, c * 4 + tempo, tambor(55, 0.16), 0.9 if tempo == 0 else 0.55)
        for s in range(8):
            por(x, c * 4 + s / 2 + 0.25, chiado(0.018), 0.10 if s % 2 else 0.16, 0.5 if s % 2 else -0.5)
    # Uma nota aguda que nunca resolve.
    for i, n in enumerate((81, 82, 81, 79)):
        por(x, i * 8, almofada(hz(n), 8, 0.006), 0.09, 0.3)
    return sala(x, 2.0, 0.25)


def chefe():
    x = np.zeros((2, N))
    # Terça, vizinha e sexta de cada acorde, para não brigar com a camada calma.
    cores = ((15, 14, 20), (16, 14, 21), (15, 14, 21), (16, 13, 20))
    for c in range(COMPASSOS):
        baixo = ACORDES[c // 2][0]
        terca, vizinha, _ = cores[c // 2]
        desenho = (0, 7, 12, terca, 12, 7, vizinha, 12)
        for s in range(16):  # arpejo rápido que sobe e volta
            por(x, c * 4 + s / 4, grave(hz(baixo + 24 + desenho[s % 8]), 0.2, 0.075), 0.3 if s % 4 == 0 else 0.19, 0.6 * np.sin(s * np.pi / 4))
        for tempo, g in ((0, 1.3), (1.5, 0.8), (2, 1.1), (3.25, 0.6), (3.5, 0.9)):
            por(x, c * 4 + tempo, tambor(73.4, 0.24), g)
            por(x, c * 4 + tempo, filtro(rng.standard_normal(4000), 200, 1500) * np.exp(-np.arange(4000) / 600), 0.12 * g)
    for i, (baixo, _) in enumerate(ACORDES):  # metais graves em quinta e sexta
        for intervalo, g in ((12, 0.5), (19, 0.3), (cores[i][2], 0.12)):
            por(x, i * 8, almofada(hz(baixo + intervalo), 7, 0.007), g)
    return sala(x, 2.6, 0.3)


def salvar(nome, x, volume):
    """`volume` é o volume médio (RMS); a dinâmica entre camadas é acertada aqui, não no jogo."""
    x = filtro(x, 35, 9000)
    x = np.tanh(x / np.sqrt(np.mean(x ** 2)) * volume)
    SAIDA.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
         "-c:a", "libvorbis", "-q:a", "0", "-bitexact", str(SAIDA / f"{nome}.ogg")],
        input=x.T.astype("<f4").tobytes(), check=True)
    print(f"{nome}: {N / SR:.2f} s, pico {np.max(np.abs(x)):.2f}")


salvar("calma", calma(), 0.14)
salvar("tensa", tensa(), 0.12)
salvar("chefe", chefe(), 0.15)

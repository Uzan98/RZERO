class_name ECG
extends RefCounted
## Gerador de ECG sintético.
## Cada batimento é uma soma de gaussianas (P, Q, R, S, T) mais um platô para o segmento ST.
## Amplitudes em mV; escala padrão de 25 mm/s e 10 mm/mV.

const DERIVACOES := ["DI", "DII", "DIII", "aVR", "aVL", "aVF", "V1", "V2", "V3", "V4", "V5", "V6"]

## [p, q, r, s, t] em mV para cada derivação de um ECG normal.
const NORMAL := {
	"DI": [0.1, -0.05, 0.7, -0.1, 0.25],
	"DII": [0.15, -0.05, 1.1, -0.2, 0.3],
	"DIII": [0.05, -0.05, 0.5, -0.2, 0.1],
	"aVR": [-0.1, 0.0, 0.1, -0.8, -0.25],
	"aVL": [0.05, -0.05, 0.4, -0.2, 0.1],
	"aVF": [0.1, -0.05, 0.8, -0.2, 0.2],
	"V1": [0.05, 0.0, 0.2, -0.9, 0.1],
	"V2": [0.08, 0.0, 0.4, -1.2, 0.35],
	"V3": [0.08, 0.0, 0.7, -0.8, 0.4],
	"V4": [0.1, -0.05, 1.2, -0.5, 0.4],
	"V5": [0.1, -0.08, 1.1, -0.3, 0.3],
	"V6": [0.1, -0.08, 0.9, -0.2, 0.25],
}

## Cada laudo: frequência cardíaca e desnível de ST (mV) por derivação.
const LAUDOS := {
	"normal": {"fc": 72, "st": {}},
	"iamcsst-anterior": {
		"fc": 100,
		"st": {"V1": 0.2, "V2": 0.35, "V3": 0.4, "V4": 0.3, "V5": 0.1, "DII": -0.1, "DIII": -0.15, "aVF": -0.12},
	},
}


static func _gauss(t: float, centro: float, largura: float) -> float:
	return exp(-pow(t - centro, 2) / (2.0 * largura * largura))


static func _degrau(t: float, borda: float, k: float = 0.006) -> float:
	return 1.0 / (1.0 + exp(-(t - borda) / k))


## Ondas [p, q, r, s, t, st] de uma derivação num laudo.
static func ondas(padrao: String, derivacao: String) -> Array:
	var base: Array = NORMAL[derivacao].duplicate()
	var st: float = LAUDOS[padrao].st.get(derivacao, 0.0)
	if st > 0.0:
		base[4] = maxf(base[4], 0.2) * 1.6  # T hiperaguda
	base.append(st)
	return base


## Voltagem (mV) no instante t (s) dentro de um batimento.
static func voltagem(t: float, o: Array) -> float:
	return (
		o[0] * _gauss(t, 0.1, 0.022)
		+ o[1] * _gauss(t, 0.205, 0.007)
		+ o[2] * _gauss(t, 0.225, 0.009)
		+ o[3] * _gauss(t, 0.248, 0.009)
		+ o[5] * (_degrau(t, 0.262) - _degrau(t, 0.42, 0.02))
		+ o[4] * _gauss(t, 0.42, 0.045)
	)

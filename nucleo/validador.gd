class_name Validador
extends RefCounted
## Confere o conteúdo em JSON. Cada função devolve a lista de problemas (vazia = ok).
## As regras estão explicadas em docs/formato-de-caso.md.

const TIPOS := ["perguntar", "examinar", "exame"]
const SENTIDOS := ["favorece", "afasta", "neutra"]
const RARIDADES := ["comum", "rara", "lendaria"]
const SINAIS := ["fc", "pas", "pad", "sat", "fr", "tax"]
const CAMPOS_CASO := [
	"id", "titulo", "area", "dificuldade", "chefe", "paciente", "sinais", "piora", "acoes",
	"hipoteses", "diagnostico", "pistas", "condutas", "desfecho", "ensinamento", "perola",
	"relampago", "referencias", "revisao",
]


static func caso(c: Dictionary) -> Array[String]:
	var e: Array[String] = []
	for campo: String in CAMPOS_CASO:
		if not c.has(campo):
			e.append("falta o campo '%s'" % campo)
	if not e.is_empty():
		return e
	for s: String in SINAIS:
		_exigir(e, c.sinais.has(s), "falta o sinal '%s'" % s)
	_exigir(e, c.acoes >= 3 and c.acoes <= 5, "acoes fora de 3 a 5")
	_exigir(e, c.dificuldade >= 1 and c.dificuldade <= 3, "dificuldade fora de 1 a 3")
	_texto(e, "queixa", c.paciente.queixa, 140)

	var ids: Array = c.hipoteses.map(func(h: Dictionary) -> String: return h.id)
	_exigir(e, ids.size() == 4, "precisa de 4 hipóteses")
	_sem_repetir(e, "hipótese", ids)
	_exigir(e, ids.has(c.diagnostico), "diagnóstico não está entre as hipóteses")
	for h: Dictionary in c.hipoteses:
		_texto(e, "hipótese " + h.id, h.nome, 28)

	_exigir(e, c.pistas.size() >= 8 and c.pistas.size() <= 10, "precisa de 8 a 10 pistas")
	_sem_repetir(e, "pista", c.pistas.map(func(p: Dictionary) -> String: return p.id))
	for tipo: String in TIPOS:
		var n: int = c.pistas.filter(func(p: Dictionary) -> bool: return p.tipo == tipo).size()
		_exigir(e, n >= 2, "menos de 2 pistas do tipo '%s'" % tipo)
	for p: Dictionary in c.pistas:
		_pista(e, p, ids)
	_exigir(e, c.pistas.any(func(p: Dictionary) -> bool: return e_isca(c, p)), "falta uma pista-isca")

	var qualidades: Array = c.condutas.map(func(k: Dictionary) -> String: return k.qualidade)
	_exigir(e, c.condutas.size() == 4 and qualidades.count("ideal") == 1 and qualidades.count("aceitavel") == 1
		and qualidades.count("perigosa") == 2, "condutas: 1 ideal, 1 aceitável e 2 perigosas")
	for k: Dictionary in c.condutas:
		_texto(e, "conduta " + k.id, k.texto, 110)
	_tamanho_das_condutas(e, c.condutas)

	_exigir(e, c.relampago.size() == 2, "precisa de 2 perguntas relâmpago")
	for q: Dictionary in c.relampago:
		_exigir(e, q.opcoes.size() == 3 and q.certa >= 0 and q.certa < 3, "relâmpago mal formada: " + q.pergunta)
	_exigir(e, c.referencias.size() >= 2, "precisa de 2 referências")
	for r: Dictionary in c.referencias:
		_exigir(e, r.ano > 1990 and String(r.url).begins_with("https://"), "referência incompleta: " + r.texto)
	_exigir(e, c.revisao.status in ["rascunho", "aprovado"], "status de revisão inválido")
	_exigir(e, c.revisao.status == "rascunho" or c.revisao.revisor != "", "aprovado sem revisor")
	return e


## Achado verdadeiro que pesa mais para uma hipótese errada do que para a certa.
static func e_isca(c: Dictionary, p: Dictionary) -> bool:
	return p.leitura.sentido == "favorece" and not p.leitura.alvos.has(c.diagnostico)


## O tamanho do texto não pode entregar a resposta: a ideal não é a mais longa
## nem foge mais de 20% da média das outras.
static func _tamanho_das_condutas(e: Array[String], condutas: Array) -> void:
	var ideal := 0
	var maior := 0
	var soma := 0
	for k: Dictionary in condutas:
		var n: int = k.texto.length()
		if k.qualidade == "ideal":
			ideal = n
		else:
			maior = maxi(maior, n)
			soma += n
	_exigir(e, ideal < maior, "a conduta ideal é a mais longa (%d caracteres)" % ideal)
	var media := soma / 3.0
	_exigir(e, absf(ideal - media) <= media * 0.2, "a conduta ideal foge do tamanho das outras (%d contra %d)" % [ideal, media])


static func _pista(e: Array[String], p: Dictionary, hipoteses: Array) -> void:
	var onde: String = "pista " + p.id
	_exigir(e, p.tipo in TIPOS, onde + ": tipo inválido")
	_exigir(e, p.custo in [1.0, 2.0], onde + ": custo inválido")
	_texto(e, onde + " rótulo", p.rotulo, 34)
	_texto(e, onde + " achado", p.achado, 170)
	_texto(e, onde + " porque", p.porque, 190)
	_exigir(e, not p.has("ecg") or ECG.LAUDOS.has(p.get("ecg")), onde + ": laudo de ECG desconhecido")
	for id: String in p.efeitos:
		_exigir(e, hipoteses.has(id) and absf(p.efeitos[id]) <= 3, onde + ": efeito inválido em " + id)
	var maior: float = p.efeitos.values().max() if not p.efeitos.is_empty() else 0.0
	var alvos: Array = p.leitura.alvos
	match p.leitura.sentido:
		"favorece":
			_exigir(e, not alvos.is_empty(), onde + ": favorece sem alvo")
			for a: String in alvos:
				_exigir(e, p.efeitos.get(a, 0) > 0 and p.efeitos.get(a, 0) == maior, onde + ": alvo não tem o maior efeito")
		"afasta":
			_exigir(e, not alvos.is_empty(), onde + ": afasta sem alvo")
			for a: String in alvos:
				_exigir(e, p.efeitos.get(a, 0) < 0, onde + ": alvo afastado sem efeito negativo")
		"neutra":
			_exigir(e, alvos.is_empty() and p.efeitos.is_empty(), onde + ": neutra com alvo ou efeito")
		_:
			e.append(onde + ": sentido inválido")


static func melhoria(m: Dictionary) -> Array[String]:
	var e: Array[String] = []
	_exigir(e, m.raridade in RARIDADES, m.id + ": raridade inválida")
	_exigir(e, not m.efeitos.is_empty(), m.id + ": sem efeito")
	_texto(e, m.id, m.descricao, 90)
	return e


static func cena(c: Dictionary, elenco: Dictionary) -> Array[String]:
	var e: Array[String] = []
	_exigir(e, c.momento in ["antes", "depois"], c.id + ": momento inválido")
	for f: Dictionary in c.falas:
		_exigir(e, elenco.has(f.quem), "%s: '%s' não está no elenco" % [c.id, f.quem])
		_texto(e, c.id, f.texto, 190)
		for o: Dictionary in f.get("opcoes", []):
			_texto(e, c.id + " opção", o.texto, 60)
			_texto(e, c.id + " resposta", o.resposta, 190)
	return e


static func _exigir(e: Array[String], ok: bool, problema: String) -> void:
	if not ok:
		e.append(problema)


static func _texto(e: Array[String], onde: String, texto: String, limite: int) -> void:
	_exigir(e, texto != "" and texto.length() <= limite, "%s: texto vazio ou com mais de %d caracteres (%d)" % [onde, limite, texto.length()])


static func _sem_repetir(e: Array[String], onde: String, ids: Array) -> void:
	for id: String in ids:
		if ids.count(id) > 1:
			e.append("%s repetida: %s" % [onde, id])
			return

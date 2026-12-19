class_name Casos
extends RefCounted
## Carrega e valida os casos clínicos de res://content/casos/.

const PASTA := "res://content/casos/"
const CATEGORIAS := ["anamnese", "exame_fisico", "exames", "medidas"]
const PESOS := ["essencial", "util", "irrelevante", "contraindicada"]
const RESULTADOS := ["ideal", "aceitavel", "inadequada", "perigosa"]
const EQUIPAMENTOS := ["esfigmomanometro", "oximetro", "glicosimetro", "eletrocardiografo"]


static func carregar(caminho: String) -> Dictionary:
	var texto := FileAccess.get_file_as_string(caminho)
	var dados = JSON.parse_string(texto)
	if typeof(dados) != TYPE_DICTIONARY:
		push_error("JSON inválido: %s" % caminho)
		return {}
	return dados


static func todos() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for arquivo in DirAccess.get_files_at(PASTA):
		if arquivo.ends_with(".json"):
			lista.append(carregar(PASTA + arquivo))
	return lista


static func buscar(id: String) -> Dictionary:
	for c in todos():
		if c.get("id") == id:
			return c
	return {}


## Devolve a lista de problemas do caso. Lista vazia = caso válido.
static func validar(caso: Dictionary) -> Array[String]:
	var erros: Array[String] = []
	var id: String = caso.get("id", "(sem id)")
	var exigir := func(cond: bool, msg: String) -> void:
		if not cond:
			erros.append("%s: %s" % [id, msg])

	exigir.call(caso.has("id"), "falta id")
	exigir.call(caso.has("titulo"), "falta título")
	exigir.call(caso.get("paciente", {}).has("queixa"), "falta a queixa do paciente")
	exigir.call(float(caso.get("tempoIdeal", 0)) > 0, "tempoIdeal deve ser positivo")
	exigir.call(caso.get("referencias", []).size() > 0, "todo caso precisa de pelo menos uma referência")
	exigir.call(caso.has("ensinamento"), "falta o ensinamento")

	var ids := {}
	var tem_essencial := false
	for a in caso.get("acoes", []):
		var aid: String = a.get("id", "?")
		exigir.call(not ids.has(aid), "ação repetida: %s" % aid)
		ids[aid] = true
		exigir.call(a.get("categoria") in CATEGORIAS, "categoria inválida em %s" % aid)
		exigir.call(a.get("peso") in PESOS, "peso inválido em %s" % aid)
		exigir.call(float(a.get("tempo", -1)) >= 0, "tempo inválido em %s" % aid)
		exigir.call(a.has("resposta") and a.has("porque"), "%s precisa de resposta e porque" % aid)
		exigir.call(not a.has("requer") or a.requer in EQUIPAMENTOS, "equipamento inválido em %s" % aid)
		if a.has("anexo") and a.anexo.get("tipo") == "ecg":
			exigir.call(ECG.LAUDOS.has(a.anexo.get("padrao")), "padrão de ECG inexistente em %s" % aid)
		if a.get("peso") == "essencial":
			tem_essencial = true
	exigir.call(tem_essencial, "o caso precisa de pelo menos uma ação essencial")

	var destinos: Array = caso.get("destinos", [])
	exigir.call(destinos.size() >= 2, "o caso precisa de pelo menos 2 destinos")
	exigir.call(destinos.any(func(d): return d.get("resultado") == "ideal"), "o caso precisa de um destino ideal")
	for d in destinos:
		exigir.call(d.get("resultado") in RESULTADOS, "resultado inválido em %s" % d.get("id"))
		exigir.call(d.has("desfecho") and d.has("porque"), "%s precisa de desfecho e porque" % d.get("id"))
	return erros

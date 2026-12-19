class_name Atendimento
extends RefCounted
## Um atendimento de um caso clínico: registra as ações do jogador,
## conta o tempo de jogo e calcula a nota no final.
##
## Nota = 60% ações essenciais + 40% destino, menos penalidades.
## Ações úteis rendem XP extra (e custam tempo).

const PESO_ESSENCIAIS := 60.0
const PONTOS_DESTINO := {"ideal": 40, "aceitavel": 25, "inadequada": 5, "perigosa": 0}
const REPUTACAO_DESTINO := {"ideal": 2, "aceitavel": 0, "inadequada": -3, "perigosa": -6}
const PENALIDADE_CONTRAINDICADA := 20
const XP_POR_UTIL := 3.0

var caso: Dictionary
var equipamentos: Array
var minuto: int = 0
var destino: Dictionary = {}
## Lista de { "id": String, "minuto": int } na ordem em que foram feitas.
var registros: Array[Dictionary] = []


func _init(caso_: Dictionary, equipamentos_: Array) -> void:
	caso = caso_
	equipamentos = equipamentos_


func encerrado() -> bool:
	return not destino.is_empty()


func acoes_da_categoria(categoria: String) -> Array:
	return caso.acoes.filter(func(a): return a.categoria == categoria)


func disponivel(acao: Dictionary) -> bool:
	return not acao.has("requer") or equipamentos.has(acao.requer)


func feita(acao_id: String) -> bool:
	return _registro(acao_id) != {}


## Executa a ação e devolve o dicionário dela (com a resposta para o prontuário).
## Devolve {} se a ação não puder ser feita.
func executar(acao_id: String) -> Dictionary:
	if encerrado():
		return {}
	var acao := buscar(acao_id)
	if acao.is_empty() or not disponivel(acao):
		return {}
	if feita(acao_id):
		return acao
	minuto += int(acao.tempo)
	registros.append({"id": acao_id, "minuto": minuto})
	return acao


func encerrar(destino_id: String) -> Dictionary:
	if encerrado():
		push_error("Atendimento já encerrado")
		return {}
	for d in caso.destinos:
		if d.id == destino_id:
			destino = d
			return _avaliar()
	push_error("Destino desconhecido: %s" % destino_id)
	return {}


func buscar(acao_id: String) -> Dictionary:
	for a in caso.acoes:
		if a.id == acao_id:
			return a
	return {}


func _registro(acao_id: String) -> Dictionary:
	for r in registros:
		if r.id == acao_id:
			return r
	return {}


func _item(acao: Dictionary, porque: String = "") -> Dictionary:
	return {"rotulo": acao.rotulo, "porque": porque if porque != "" else acao.porque}


func _avaliar() -> Dictionary:
	var acertos: Array = []
	var faltou: Array = []
	var erros: Array = []
	var atrasos: Array = []
	var trancadas: Array = []

	var essenciais := 0.0
	var essenciais_feitas := 0.0
	var uteis := 0.0
	var penalidade := 0
	var reputacao: int = REPUTACAO_DESTINO[destino.resultado]

	for acao in caso.acoes:
		var reg := _registro(acao.id)
		match acao.peso:
			"contraindicada":
				if reg:
					erros.append(_item(acao))
					penalidade += PENALIDADE_CONTRAINDICADA
					reputacao -= 3
				continue
			"irrelevante":
				continue

		if not disponivel(acao):
			if acao.peso == "essencial":
				trancadas.append(_item(acao))
			continue

		var essencial: bool = acao.peso == "essencial"
		if essencial:
			essenciais += 1.0
		if not reg:
			if essencial:
				faltou.append(_item(acao))
			continue

		var fracao := 1.0
		if acao.has("prazo") and reg.minuto > int(acao.prazo):
			fracao = 0.5
			atrasos.append(_item(acao, "Feito no minuto %d; o ideal é em até %d min. %s" % [reg.minuto, int(acao.prazo), acao.porque]))
		else:
			acertos.append(_item(acao))
		if essencial:
			essenciais_feitas += fracao
		else:
			uteis += fracao

	var proporcao := essenciais_feitas / essenciais if essenciais > 0 else 1.0
	var nota := roundi(PESO_ESSENCIAIS * proporcao + PONTOS_DESTINO[destino.resultado] - penalidade)
	var tempo_ideal := int(caso.tempoIdeal)
	if minuto > tempo_ideal:
		nota -= mini(20, minuto - tempo_ideal)
	if destino.resultado == "perigosa":
		nota = mini(nota, 20)
	elif destino.resultado == "inadequada":
		nota = mini(nota, 50)
	nota = clampi(nota, 0, 100)

	var estrelas := 3 if nota >= 90 else 2 if nota >= 70 else 1 if nota >= 40 else 0

	return {
		"nota": nota,
		"estrelas": estrelas,
		"xp": nota + roundi(uteis * XP_POR_UTIL),
		"moedas": (nota / 10) * 2 + estrelas * 5,
		"reputacao": reputacao,
		"tempo_total": minuto,
		"destino": destino,
		"acertos": acertos,
		"faltou": faltou,
		"erros": erros,
		"atrasos": atrasos,
		"trancadas": trancadas,
	}

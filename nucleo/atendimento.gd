class_name Atendimento
extends RefCounted
## Regras de um atendimento: pedir pistas, lê-las, apostar no diagnóstico e
## escolher a conduta. Não conhece a interface; devolve o que aconteceu.

enum Certeza { PALPITE = 1, PROVAVEL = 2, CERTEZA = 3 }

const PONTOS_CERTEZA := {Certeza.PALPITE: 100, Certeza.PROVAVEL: 200, Certeza.CERTEZA: 300}
const FOLEGOS_CERTEZA := {Certeza.PALPITE: 0, Certeza.PROVAVEL: 1, Certeza.CERTEZA: 3}
const PONTOS_LEITURA := 10
const COMBO_MAXIMO := 5
const PONTOS_CONDUTA := {"ideal": 100, "aceitavel": 40, "perigosa": 0}
const PONTOS_SOBRA := 40
## Quanto cada ponto de efeito pesa na probabilidade (softmax).
const PESO_EVIDENCIA := 0.8
## Pistas do caso que aparecem em cada atendimento; o resto fica para outra noite.
const PISTAS_POR_NOITE := 6
## Chance mínima que as pistas sorteadas precisam permitir à hipótese certa.
const CAMINHO_MINIMO := 0.8
const FAIXA_NORMAL := {"fc": [60, 96], "pas": [110, 136], "pad": [70, 86], "fr": [14, 19], "sat": [95, 99]}

var caso: Dictionary
var mods: Modificadores
## Pistas sorteadas para este atendimento.
var pistas: Array = []
## Tudo que o jogador fez, em ordem; refazer os passos leva ao mesmo ponto.
var passos: Array = []
var acoes_totais: int
var acoes_restantes: int
var combo := 0
var melhor_combo := 0
var pontos := 0
var folegos_perdidos := 0
var lidas: Array[String] = []
## Lidas errado: não moveram a barra e são explicadas no desfecho.
var mal_lidas: Array[String] = []
var leituras_certas := 0
var hipotese_descartada := ""
## Pista pedida que ainda espera a leitura do jogador.
var pendente: Dictionary = {}
## Hipótese e certeza escolhidas; vazio até fechar.
var aposta: Dictionary = {}
var conduta: Dictionary = {}
## Condutas perigosas que o Josué já fez o jogador repensar.
var avisadas: Array[String] = []

var _pesos: Dictionary = {}
var _gratis_usadas: Dictionary = {}
var _tropeco_perdoado := false
## Última hipótese que esteve sozinha na frente; um empate no meio não a apaga.
var _ultimo_lider := ""


## `semente` negativa mantém todas as pistas do caso (testes e conferência de conteúdo).
func _init(caso_: Dictionary, mods_: Modificadores = null, combo_inicial := 0, semente := -1) -> void:
	caso = caso_
	pistas = caso.pistas if semente < 0 else sortear_pistas(caso, semente)
	mods = mods_ if mods_ else Modificadores.new()
	combo = combo_inicial
	acoes_totais = int(caso.acoes) + mods.valor("acoes_extra")
	acoes_restantes = acoes_totais
	# Todas começam iguais: a barra só conta o que o jogador descobriu.
	for h: Dictionary in caso.hipoteses:
		_pesos[h.id] = 0.0
	if mods.tem("elimina_hipotese"):
		_descartar_menos_provavel()


# ------------------------------------------------------------------- pistas

func pistas_de(tipo: String) -> Array:
	return pistas.filter(func(p: Dictionary) -> bool: return p.tipo == tipo)


func custo(pista: Dictionary) -> int:
	var tipo: String = pista.tipo
	if mods.tem("gratis_" + tipo) and not _gratis_usadas.has(tipo):
		return 0
	if tipo == "exame":
		return maxi(1, int(pista.custo) - mods.valor("desconto_exame"))
	return int(pista.custo)


func pode_pedir(pista: Dictionary) -> bool:
	return pendente.is_empty() and aposta.is_empty() \
		and not lidas.has(pista.id) and custo(pista) <= acoes_restantes


func tem_pista_possivel() -> bool:
	return pistas.any(pode_pedir)


## Gasta as ações e deixa a pista esperando a leitura.
func pedir(pista_id: String) -> bool:
	var pista := _por_id(pistas, pista_id)
	if pista.is_empty() or not pode_pedir(pista):
		return false
	acoes_restantes -= custo(pista)
	_gratis_usadas[pista.tipo] = true
	pendente = pista
	passos.append(["pedir", pista_id])
	return true


## Lê a pista pendente: o que ela faz ("favorece" ou "afasta") com qual hipótese.
## `hipotese_id` vazio significa "não muda nada". Só leitura certa move a barra.
func ler(hipotese_id: String, sentido := "favorece") -> Dictionary:
	assert(not pendente.is_empty(), "não há pista esperando leitura")
	var pista := pendente
	var acertou := leitura_vale(hipotese_id, sentido)
	var antes := probabilidades()
	var combo_antes := combo
	var ganho := 0
	var perdoado := false
	if acertou:
		combo = mini(combo + 1, COMBO_MAXIMO)
		melhor_combo = maxi(melhor_combo, combo)
		leituras_certas += 1
		ganho = (PONTOS_LEITURA + mods.valor("pontos_leitura")) * combo
		pontos += ganho
	elif mods.tem("escudo_combo") and not _tropeco_perdoado:
		_tropeco_perdoado = true
		perdoado = true
	else:
		combo = 0
	if acertou:
		for id: String in pista.efeitos:
			_pesos[id] += float(pista.efeitos[id])
	else:
		mal_lidas.append(pista.id)
	lidas.append(pista.id)
	pendente = {}
	passos.append(["ler", hipotese_id, sentido])
	var depois := probabilidades()
	var na_frente := lider(depois)
	var virou := na_frente != "" and _ultimo_lider != "" and na_frente != _ultimo_lider
	if na_frente != "":
		_ultimo_lider = na_frente
	return {
		"acertou": acertou, "perdoado": perdoado, "ganho": ganho, "combo": combo, "combo_antes": combo_antes,
		"virou": virou,
		"alvos": pista.leitura.alvos, "sentido": pista.leitura.sentido, "porque": pista.porque,
		"antes": antes, "depois": depois,
	}


## Vale a leitura principal e qualquer outra que o achado sustente: raciocínio certo não é punido.
## Se ele só fala da hipótese já riscada, não muda nada entre as que sobraram.
func leitura_vale(hipotese_id: String, sentido: String) -> bool:
	var efeitos: Dictionary = pendente.efeitos.duplicate()
	efeitos.erase(hipotese_descartada)
	if hipotese_id == "":
		return efeitos.is_empty()
	var efeito := float(efeitos.get(hipotese_id, 0))
	return efeito > 0 if sentido == "favorece" else efeito < 0


## Probabilidade de cada hipótese dadas as pistas lidas certo.
func probabilidades() -> Dictionary:
	var brutas := {}
	var soma := 0.0
	for id: String in _pesos:
		var b := 0.0 if id == hipotese_descartada else exp(_pesos[id] * PESO_EVIDENCIA)
		brutas[id] = b
		soma += b
	for id: String in brutas:
		brutas[id] /= soma
	return brutas


## A hipótese na frente das outras; "" enquanto houver empate.
static func lider(probabilidades_: Dictionary) -> String:
	var melhor := ""
	var maior := -1.0
	for id: String in probabilidades_:
		if is_equal_approx(probabilidades_[id], maior):
			melhor = ""
		elif probabilidades_[id] > maior:
			maior = probabilidades_[id]
			melhor = id
	return melhor


# ------------------------------------------------------------------ paciente

func sinais() -> Dictionary:
	var gastas := acoes_totais - acoes_restantes
	var s := {}
	for chave: String in caso.sinais:
		s[chave] = float(caso.sinais[chave]) + float(caso.piora.get(chave, 0)) * gastas
	s.sat = clampf(s.sat, 60.0, 100.0)
	return s


## Sinais depois da conduta certa: quase tudo volta para a faixa normal.
func sinais_tratados() -> Dictionary:
	var s := sinais()
	for chave: String in FAIXA_NORMAL:
		if s.has(chave):
			var faixa: Array = FAIXA_NORMAL[chave]
			s[chave] = lerpf(clampf(s[chave], faixa[0], faixa[1]), s[chave], 0.2)
	return s


## 1 = acabou de chegar; 0 = não dá mais para esperar.
func estabilidade() -> float:
	return clampf(float(acoes_restantes) / acoes_totais, 0.0, 1.0)


# ------------------------------------------------------------------- decisão

## Fecha o diagnóstico com uma certeza (Certeza). Devolve o resultado da aposta.
func apostar(hipotese_id: String, certeza: int) -> Dictionary:
	assert(aposta.is_empty(), "a aposta já foi feita")
	var acertou: bool = hipotese_id == caso.diagnostico
	var ganho := 0
	var perdidos := 0
	var protegido := false
	if acertou:
		ganho = PONTOS_CERTEZA[certeza]
		if certeza == Certeza.CERTEZA:
			ganho += mods.valor("bonus_certeza")
		elif certeza == Certeza.PALPITE:
			ganho += mods.valor("bonus_palpite")
		ganho += acoes_restantes * (PONTOS_SOBRA + mods.valor("bonus_sobra"))
	else:
		perdidos = FOLEGOS_CERTEZA[certeza]
		combo = 0
		if perdidos > 0 and mods.gastar("protege_aposta"):
			perdidos = 0
			protegido = true
	pontos += ganho
	folegos_perdidos += perdidos
	aposta = {
		"hipotese": hipotese_id, "certeza": certeza, "acertou": acertou, "ganho": ganho,
		"folegos": perdidos, "protegido": protegido,
	}
	passos.append(["apostar", hipotese_id, certeza])
	return aposta


## Escolhe a conduta. Com o aviso do Josué, a primeira perigosa volta atrás.
func conduzir(conduta_id: String) -> Dictionary:
	assert(conduta.is_empty(), "a conduta já foi escolhida")
	var c := _por_id(caso.condutas, conduta_id)
	var perigosa: bool = c.qualidade == "perigosa"
	passos.append(["conduzir", conduta_id])
	if perigosa and mods.gastar("avisa_conduta"):
		avisadas.append(c.id)
		return {"avisado": true, "id": c.id}
	var ganho: int = PONTOS_CONDUTA[c.qualidade]
	pontos += ganho
	if perigosa:
		folegos_perdidos += 1
	conduta = {
		"avisado": false, "id": c.id, "qualidade": c.qualidade, "porque": c.porque,
		"ganho": ganho, "folegos": 1 if perigosa else 0,
	}
	return conduta


func resultado() -> Dictionary:
	var acertou: bool = aposta.get("acertou", false)
	return {
		"caso": caso.id, "acertou": acertou, "certeza": aposta.get("certeza", 0),
		"hipotese": aposta.get("hipotese", ""), "qualidade": conduta.get("qualidade", ""),
		"pontos": pontos, "folegos": folegos_perdidos, "combo": combo, "melhor_combo": melhor_combo,
		"leituras": lidas.size(), "leituras_certas": leituras_certas,
		"perfeito": acertou and conduta.get("qualidade", "") == "ideal" and leituras_certas == lidas.size(),
	}


## Refaz passos salvos. Falso se o caso mudou numa atualização e eles não servem mais.
func refazer(salvos: Array) -> bool:
	for passo: Array in salvos:
		match passo[0]:
			"pedir":
				if not pedir(passo[1]):
					return false
			"ler":
				if pendente.is_empty():
					return false
				ler(passo[1], passo[2])
			"apostar":
				if not aposta.is_empty() or not pendente.is_empty() or hipotese(passo[1]).is_empty():
					return false
				apostar(passo[1], int(passo[2]))
			"conduzir":
				if aposta.is_empty() or not conduta.is_empty() or _por_id(caso.condutas, passo[1]).is_empty():
					return false
				conduzir(passo[1])
			_:
				return false
	return true


func hipotese(id: String) -> Dictionary:
	return _por_id(caso.hipoteses, id)


func _descartar_menos_provavel() -> void:
	var pior := ""
	var menor := INF
	for h: Dictionary in caso.hipoteses:
		if h.id != caso.diagnostico and float(h.previa) < menor:
			menor = float(h.previa)
			pior = h.id
	hipotese_descartada = pior


## Sorteia as pistas da noite: um tipo nunca some e sempre dá para chegar ao diagnóstico.
static func sortear_pistas(caso_: Dictionary, semente: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([caso_.id, semente])
	for tentativa in 60:
		var copia: Array = caso_.pistas.duplicate()
		Plantao.embaralhar(copia, rng)
		var escolhidas := copia.slice(0, PISTAS_POR_NOITE)
		var tipos := {}
		for p: Dictionary in escolhidas:
			tipos[p.tipo] = true
		if tipos.size() == 3 and melhor_chance(caso_, escolhidas) > CAMINHO_MINIMO:
			# Volta à ordem do arquivo, que é a ordem natural da consulta.
			return caso_.pistas.filter(func(p: Dictionary) -> bool: return escolhidas.has(p))
	return caso_.pistas


## Maior chance da hipótese certa lendo tudo certo, dentro das ações do caso.
static func melhor_chance(caso_: Dictionary, entre: Array) -> float:
	var melhor := 0.0
	for mascara in 1 << entre.size():
		var custo_total := 0
		var pesos := {}
		for i in entre.size():
			if mascara & (1 << i):
				custo_total += int(entre[i].custo)
				for id: String in entre[i].efeitos:
					pesos[id] = pesos.get(id, 0.0) + float(entre[i].efeitos[id])
		if custo_total > int(caso_.acoes):
			continue
		var soma := 0.0
		for h: Dictionary in caso_.hipoteses:
			soma += exp(pesos.get(h.id, 0.0) * PESO_EVIDENCIA)
		melhor = maxf(melhor, exp(pesos.get(caso_.diagnostico, 0.0) * PESO_EVIDENCIA) / soma)
	return melhor


static func _por_id(lista: Array, id: String) -> Dictionary:
	for item: Dictionary in lista:
		if item.id == id:
			return item
	return {}

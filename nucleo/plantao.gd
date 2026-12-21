class_name Plantao
extends RefCounted
## Uma partida: sequência de pacientes, fôlego, melhorias e pontos.
## Tudo que é sorteado sai de `semente`, para o plantão do dia ser igual para todos.

const FOLEGOS := 5
const PACIENTES := 4
const OFERTAS := 3
## Quem chega ao jogo começa sempre por este: queixa comum e pistas claras.
const PRIMEIRO_CASO := "iam-inferior"
## Chance de cada raridade por oferta; o desempenho empurra para cima.
const PESOS_RARIDADE := {"comum": 70.0, "rara": 25.0, "lendaria": 5.0}

var semente: int
## Dia do plantão do dia; 0 num plantão comum.
var dia := 0
var do_dia: bool:
	get: return dia > 0
var casos: Array[String] = []
var indice := 0
var folegos := FOLEGOS
var pontos := 0
var combo := 0
var melhorias: Array[String] = []
var mods := Modificadores.new()
var resultados: Array[Dictionary] = []

## Paciente em curso. É salvo como passos, para fechar o jogo não desfazer uma aposta.
var _atendimento: Atendimento
var _passos_salvos: Array = []
var _mods_antes: Dictionary = {}


## Escolhe os casos: vencidos no caderno, depois inéditos, depois o resto; o chefe fecha.
## Na `estreia`, o primeiro paciente é sempre o mesmo.
static func montar(todos: Array, caderno: Caderno, hoje: int, semente_: int, estreia := false) -> Plantao:
	var p := Plantao.new()
	p.semente = semente_
	var rng := RandomNumberGenerator.new()
	rng.seed = semente_
	var comuns: Array = todos.filter(func(c: Dictionary) -> bool: return not c.chefe)
	var chefes: Array = todos.filter(func(c: Dictionary) -> bool: return c.chefe)
	embaralhar(comuns, rng)
	embaralhar(chefes, rng)
	comuns = _por_urgencia(comuns, caderno, hoje)
	chefes = _por_urgencia(chefes, caderno, hoje)
	var escolhidos: Array = comuns.slice(0, PACIENTES)
	escolhidos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.dificuldade < b.dificuldade)
	if estreia:
		escolhidos = comuns.filter(func(c: Dictionary) -> bool: return c.id == PRIMEIRO_CASO) \
			+ escolhidos.filter(func(c: Dictionary) -> bool: return c.id != PRIMEIRO_CASO)
		escolhidos = escolhidos.slice(0, PACIENTES)
	for c: Dictionary in escolhidos + chefes.slice(0, 1):
		p.casos.append(c.id)
	return p


## O mesmo plantão para todo mundo: só depende do dia, não do caderno.
static func do_dia_de(todos: Array, hoje: int) -> Plantao:
	var p := montar(todos, Caderno.new(), hoje, hash(hoje))
	p.dia = hoje
	return p


func caso_atual() -> String:
	return casos[indice]


func eh_chefe() -> bool:
	return indice == casos.size() - 1


## Abre o paciente da vez. Se ele já tinha começado, volta exatamente onde parou.
func atender(caso: Dictionary) -> Atendimento:
	_mods_antes = mods.para_dicionario()
	_atendimento = _abrir(caso)
	if not _atendimento.refazer(_passos_salvos):
		mods = Modificadores.de(_mods_antes)
		_atendimento = _abrir(caso)
	_passos_salvos = []
	return _atendimento


func _abrir(caso: Dictionary) -> Atendimento:
	return Atendimento.new(caso, mods, combo, hash([semente, indice]))


func registrar(resultado: Dictionary) -> void:
	_atendimento = null
	resultados.append(resultado)
	pontos += int(resultado.pontos)
	combo = int(resultado.combo)
	folegos = maxi(0, folegos - int(resultado.folegos))
	indice += 1


func acabou() -> bool:
	return folegos <= 0 or indice >= casos.size()


func completou() -> bool:
	return folegos > 0 and indice >= casos.size()


## Três melhorias diferentes, sem repetir as que já estão com o jogador.
func ofertas(catalogo: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([semente, indice])
	var sorte := 1.0
	if not resultados.is_empty():
		sorte += 1.0 if resultados[-1].perfeito else 0.0
		sorte += resultados[-1].combo * 0.15
	var livres: Array = catalogo.filter(func(m: Dictionary) -> bool: return not melhorias.has(m.id))
	var saida: Array = []
	while saida.size() < OFERTAS and not livres.is_empty():
		var pesos := PackedFloat32Array()
		for m: Dictionary in livres:
			var peso: float = PESOS_RARIDADE[m.raridade]
			pesos.append(peso if m.raridade == "comum" else peso * sorte)
		var i := rng.rand_weighted(pesos)
		saida.append(livres[i])
		livres.remove_at(i)
	return saida


func pegar(melhoria: Dictionary) -> void:
	melhorias.append(melhoria.id)
	var efeitos: Dictionary = melhoria.efeitos.duplicate()
	folegos += int(efeitos.get("folego", 0))
	efeitos.erase("folego")
	mods.somar(efeitos)


func diagnosticos_certos() -> int:
	return resultados.filter(func(r: Dictionary) -> bool: return r.acertou).size()


func para_dicionario() -> Dictionary:
	return {
		"semente": semente, "dia": dia, "casos": casos, "indice": indice, "folegos": folegos,
		"pontos": pontos, "combo": combo, "melhorias": melhorias,
		"mods": _mods_antes if _atendimento else mods.para_dicionario(),
		"passos": _atendimento.passos if _atendimento else _passos_salvos, "resultados": resultados,
	}


## Um plantão salvo pela metade ou de outra versão não pode travar o "Continuar".
static func valido(d: Dictionary) -> bool:
	for campo: String in ["semente", "dia", "indice", "folegos", "pontos", "combo"]:
		if not (d.get(campo) is float or d.get(campo) is int):
			return false
	for campo: String in ["casos", "melhorias", "resultados"]:
		if not d.get(campo) is Array:
			return false
	return d.get("mods") is Dictionary and d.get("passos", []) is Array and not d.casos.is_empty() \
		and int(d.indice) == d.resultados.size() and int(d.indice) <= d.casos.size()


static func de_dicionario(d: Dictionary) -> Plantao:
	var p := Plantao.new()
	p.semente = int(d.semente)
	p.dia = int(d.dia)
	p.casos.assign(d.casos)
	p.indice = int(d.indice)
	p.folegos = int(d.folegos)
	p.pontos = int(d.pontos)
	p.combo = int(d.combo)
	p.melhorias.assign(d.melhorias)
	p.mods = Modificadores.de(d.mods)
	p.resultados.assign(d.resultados)
	p._passos_salvos = d.get("passos", [])
	return p


static func _por_urgencia(lista: Array, caderno: Caderno, hoje: int) -> Array:
	var faixas: Array[Array] = [[], [], []]
	for c: Dictionary in lista:
		if not caderno.conhece(c.id):
			faixas[1].append(c)
		elif caderno.ficha(c.id).proxima <= hoje:
			faixas[0].append(c)
		else:
			faixas[2].append(c)
	return faixas[0] + faixas[1] + faixas[2]


static func embaralhar(lista: Array, rng: RandomNumberGenerator) -> void:
	for i in range(lista.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = lista[i]
		lista[i] = lista[j]
		lista[j] = t

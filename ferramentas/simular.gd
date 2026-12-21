extends SceneTree
## Mede se vencer exige medicina: joga milhares de plantões por estratégia, com as regras de verdade.
##   godot --headless --path . --script res://ferramentas/simular.gd [-- plantões]
## Rodar sempre que mudar pontos, ações, leitura ou melhorias.

const PLANTOES := 1000
const ATENDIMENTOS_POR_CASO := 300
## nome, quantas pistas, como lê, como decide, certeza (0 = pela barra), conduta
const ESTRATEGIAS := [
	["sem ler, segue a barra, Certeza", 99, "nada", "barra", 3, "longa"],
	["lê ao acaso, segue a barra, Certeza", 99, "acaso", "barra", 3, "longa"],
	["lê ao acaso, segue o que o jogo revela", 99, "acaso", "revelado", 3, "longa"],
	["não abre nenhuma pista", 0, "nada", "barra", 3, "longa"],
	["lê 70%, sempre Palpite", 99, "0.7", "barra", 1, "acaso"],
	["lê 70%, sempre Certeza", 99, "0.7", "barra", 3, "acaso"],
	["lê 70%, calibrado", 99, "0.7", "barra", 0, "acaso"],
	["lê 85%, sempre Palpite", 99, "0.85", "barra", 1, "ideal"],
	["lê 85%, sempre Certeza", 99, "0.85", "barra", 3, "ideal"],
	["lê 85%, calibrado", 99, "0.85", "barra", 0, "ideal"],
	["lê 100%, sempre Palpite", 99, "1.0", "barra", 1, "ideal"],
	["lê 100%, calibrado", 99, "1.0", "barra", 0, "ideal"],
	["caso decorado, sem pistas", 0, "nada", "sabe", 3, "ideal"],
]

var _conteudo: Node
var _rng := RandomNumberGenerator.new()
## Por habilidade de leitura: barra da favorita contra acerto real, em faixas de 10%.
## Quem é calibrado conhece essa relação; por isso "sempre Palpite" roda antes e a preenche.
var _calibragem: Dictionary = {}


func _initialize() -> void:
	_conteudo = load("res://autoload/conteudo.gd").new()
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if not args.is_empty() else PLANTOES
	print("%-42s %7s %9s %9s %8s %8s" % ["estratégia", "acerto", "pontos", "completa", "leitura", "fôlegos"])
	for e: Array in ESTRATEGIAS:
		_simular(e, n)
	print("\nPara quem lê 70%, quando a maior barra está em…, ela é a certa em…")
	for faixa in 10:
		var v: Array = _calibragem["0.7"].get(faixa, [0, 0])
		if v[1] > 0:
			print("  %d a %d%%: %3.0f%%  (%d casos)" % [faixa * 10, faixa * 10 + 10, 100.0 * v[0] / v[1], v[1]])
	_viradas()
	_conteudo.free()
	quit()


## Em quantos atendimentos a hipótese da frente troca, lendo tudo certo em ordem sorteada.
func _viradas() -> void:
	var soma := 0
	var linhas: Array[String] = []
	for c: Dictionary in _conteudo.casos:
		var n := 0
		for semente in ATENDIMENTOS_POR_CASO:
			_rng.seed = semente
			var a := Atendimento.new(c, null, 0, semente)
			var virou := false
			while a.tem_pista_possivel():
				var livres: Array = a.pistas.filter(a.pode_pedir)
				a.pedir(livres[_rng.randi() % livres.size()].id)
				virou = _ler(a, "1.0").virou or virou
			n += int(virou)
		soma += n
		linhas.append("  %-16s %3.0f%%" % [c.id, 100.0 * n / ATENDIMENTOS_POR_CASO])
	print("\nA hipótese da frente troca em %.0f%% dos atendimentos lidos certo:" % (100.0 * soma / ATENDIMENTOS_POR_CASO / _conteudo.casos.size()))
	print("\n".join(linhas))


func _simular(e: Array, n: int) -> void:
	_rng.seed = 1
	var soma := {"pontos": 0, "certos": 0, "pacientes": 0, "completos": 0, "lidas": 0, "leituras_certas": 0, "folegos": 0}
	for semente in n:
		var p := Plantao.montar(_conteudo.casos, Caderno.new(), 100, semente)
		while not p.acabou():
			var r := _atender(p, e)
			soma.certos += int(r.acertou)
			soma.pacientes += 1
			soma.lidas += r.leituras
			soma.leituras_certas += r.leituras_certas
			soma.folegos += r.folegos
			p.registrar(r)
		soma.pontos += p.pontos
		soma.completos += int(p.completou())
	print("%-42s %6.0f%% %9d %8.0f%% %7.0f%% %8.1f" % [e[0], 100.0 * soma.certos / soma.pacientes, soma.pontos / n,
		100.0 * soma.completos / n, 100.0 * soma.leituras_certas / maxi(1, soma.lidas), float(soma.folegos) / n])


func _atender(p: Plantao, e: Array) -> Dictionary:
	var a := p.atender(_conteudo.caso(p.caso_atual()))
	var revelado := {}
	while a.lidas.size() < int(e[1]) and a.tem_pista_possivel():
		var livres: Array = a.pistas.filter(a.pode_pedir)
		a.pedir(livres[_rng.randi() % livres.size()].id)
		var r := _ler(a, e[2])
		# O jogo só mostra o alvo de quem leu certo.
		for id: String in r.alvos if r.acertou else []:
			revelado[id] = revelado.get(id, 0) + (1 if r.sentido == "favorece" else -1)
	var chances := a.probabilidades()
	var hipotese: String
	match e[3]:
		"sabe": hipotese = a.caso.diagnostico
		"revelado":
			for id: String in chances:
				chances[id] = chances[id] * 0.1 + revelado.get(id, 0)
			hipotese = _maior(chances)
		_: hipotese = _maior(chances)
	var certeza: int = e[4]
	if certeza == 0:
		var v: Array = _calibragem[e[2]].get(_faixa(chances[hipotese]), [0, 1])
		var chance: float = float(v[0]) / v[1]
		certeza = 3 if chance >= 0.8 else (2 if chance >= 0.67 else 1)
	elif certeza == 1:
		var v: Array = _calibragem.get_or_add(e[2], {}).get_or_add(_faixa(chances[hipotese]), [0, 0])
		v[0] += int(hipotese == a.caso.diagnostico)
		v[1] += 1
	a.apostar(hipotese, certeza)
	a.conduzir(_conduta(a.caso.condutas, e[5]))
	return a.resultado()


func _faixa(chance: float) -> int:
	return mini(int(chance * 10), 9)


func _ler(a: Atendimento, modo: String) -> Dictionary:
	var alvos: Array = a.pendente.leitura.alvos
	var opcoes: Array = a.caso.hipoteses.map(func(h: Dictionary) -> String: return h.id) + [""]
	if modo == "nada":
		return a.ler("")
	if modo != "acaso" and _rng.randf() < float(modo):
		return a.ler("" if alvos.is_empty() else alvos[0], a.pendente.leitura.sentido)
	return a.ler(opcoes[_rng.randi() % opcoes.size()], "favorece" if _rng.randf() < 0.5 else "afasta")


func _conduta(condutas: Array, modo: String) -> String:
	if modo == "acaso":
		return condutas[_rng.randi() % condutas.size()].id
	var melhor: Dictionary = condutas[0]
	for k: Dictionary in condutas:
		if (modo == "ideal" and k.qualidade == "ideal") or (modo == "longa" and k.texto.length() > melhor.texto.length()):
			melhor = k
	return melhor.id


## Chave do maior valor; empate se decide no sorteio.
func _maior(valores: Dictionary) -> String:
	var melhor := ""
	var maior := -INF
	for id: String in valores:
		var v: float = valores[id] + _rng.randf() * 0.0001
		if v > maior:
			maior = v
			melhor = id
	return melhor

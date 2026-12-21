extends SceneTree
## Testes do núcleo e do conteúdo:
##   godot --headless --path . --script res://testes/rodar_testes.gd
## Cada função que começa com "teste_" é um teste; `ok` anota as falhas.

var _falhas: Array[String] = []
var _atual := ""
var _conteudo: Node


func _initialize() -> void:
	_conteudo = load("res://autoload/conteudo.gd").new()
	var testes: Array = (get_script() as GDScript).get_script_method_list() \
		.map(func(m: Dictionary) -> String: return m.name) \
		.filter(func(n: String) -> bool: return n.begins_with("teste_"))
	for nome: String in testes:
		_atual = nome
		var antes := _falhas.size()
		call(nome)
		print("%s %s" % ["ok   " if _falhas.size() == antes else "FALHA", nome.trim_prefix("teste_")])
	for f in _falhas:
		printerr("  - " + f)
	print("%d testes, %d falhas" % [testes.size(), _falhas.size()])
	_conteudo.free()
	quit(0 if _falhas.is_empty() else 1)


func ok(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append("%s: %s" % [_atual, mensagem])


func _iam(mods: Dictionary = {}, combo := 0) -> Atendimento:
	return Atendimento.new(_conteudo.caso("iam-inferior"), Modificadores.de(mods), combo)


# ----------------------------------------------------------------- conteúdo

func teste_todo_caso_e_valido() -> void:
	var arquivos := Array(DirAccess.get_files_at("res://content/casos/")).filter(
		func(a: String) -> bool: return a.ends_with(".json"))
	ok(not arquivos.is_empty(), "nenhum caso encontrado")
	for a: String in arquivos:
		var c: Dictionary = _conteudo.ler_json("res://content/casos/" + a)
		for p in Validador.caso(c):
			ok(false, "%s: %s" % [a, p])
		ok(c.get("id", "") + ".json" == a, a + ": id diferente do arquivo")


func teste_casos_sao_equilibrados() -> void:
	for c: Dictionary in _conteudo.casos:
		ok(_melhor_leitura(c) > 0.8, "%s: com as melhores pistas a correta não passa de 80%%" % c.id)
		var a := Atendimento.new(c)
		for p: Dictionary in a.pistas_de("perguntar"):
			if a.pedir(p.id):
				a.ler("")
		var chance: float = a.probabilidades()[c.diagnostico]
		ok(chance > 0.3 and chance < 0.75, "%s: só com perguntas dá %d%%" % [c.id, chance * 100])


## Maior probabilidade da hipótese correta possível dentro das ações do caso.
func _melhor_leitura(c: Dictionary) -> float:
	var melhor := 0.0
	for mascara in 1 << c.pistas.size():
		var custo := 0
		for i in c.pistas.size():
			if mascara & (1 << i):
				custo += int(c.pistas[i].custo)
		if custo > int(c.acoes):
			continue
		var a := Atendimento.new(c)
		for i in c.pistas.size():
			if mascara & (1 << i):
				a.pedir(c.pistas[i].id)
				a.ler("")
		melhor = maxf(melhor, a.probabilidades()[c.diagnostico])
		if melhor > 0.8:
			break
	return melhor


func teste_melhorias_validas_e_com_icone() -> void:
	for m: Dictionary in _conteudo.melhorias:
		for p in Validador.melhoria(m):
			ok(false, p)
		ok(Icone.TRACOS.has(m.icone), m.id + ": ícone desconhecido")


func teste_historia_valida() -> void:
	for c: Dictionary in _conteudo.cenas:
		for p in Validador.cena(c, _conteudo.elenco):
			ok(false, p)


func teste_validador_pega_erros() -> void:
	var c: Dictionary = _conteudo.caso("iam-inferior").duplicate(true)
	c.diagnostico = "gripe"
	c.pistas[0].efeitos = {"iam": -1}
	c.condutas[1].qualidade = "ideal"
	ok(Validador.caso(c).size() >= 3, "deveria apontar diagnóstico, leitura e condutas")


# --------------------------------------------------------------- atendimento

func teste_pista_gasta_acao_e_espera_leitura() -> void:
	var a := _iam()
	ok(a.pedir("ecg"), "deveria aceitar o ECG")
	ok(a.acoes_restantes == 5, "ECG custa 1")
	ok(not a.pedir("abdome"), "não pode pedir outra pista antes de ler")
	var r := a.ler("iam")
	ok(r.acertou and r.combo == 1 and r.ganho == 10, "leitura certa soma combo e pontos")
	ok(r.depois.iam > r.antes.iam, "a barra do infarto deveria subir")
	ok(not a.pedir("ecg"), "não repete pista")
	a.pedir("amilase")
	ok(a.acoes_restantes == 3, "amilase custa 2")


func teste_leitura_errada_zera_combo() -> void:
	var a := _iam({}, 3)
	a.pedir("inicio")
	ok(not a.ler("drge").acertou, "refluxo não é o alvo")
	ok(a.combo == 0, "combo deveria zerar")


func teste_leitura_neutra() -> void:
	var a := _iam()
	a.pedir("comida")
	ok(a.ler("").acertou, "feijoada não muda nada")


func teste_acoes_acabam() -> void:
	var a := _iam()
	for id in ["ecg", "amilase", "inicio", "abdome", "pescoco"]:
		a.pedir(id)
		a.ler("")
	ok(a.acoes_restantes == 0 and not a.tem_pista_possivel(), "acabaram as ações")
	ok(a.estabilidade() == 0.0, "sem ações, estabilidade zero")
	ok(a.sinais().pas == 102 - 3 * 6, "a pressão cai a cada ação")


func teste_conduta_certa_melhora_os_sinais() -> void:
	var a := _iam()
	var antes := a.sinais()
	var depois := a.sinais_tratados()
	for chave: String in Atendimento.FAIXA_NORMAL:
		var faixa: Array = Atendimento.FAIXA_NORMAL[chave]
		var erro_antes := absf(antes[chave] - clampf(antes[chave], faixa[0], faixa[1]))
		var erro_depois := absf(depois[chave] - clampf(depois[chave], faixa[0], faixa[1]))
		ok(erro_depois <= erro_antes, "%s piorou depois do tratamento" % chave)


func teste_aposta_paga_e_cobra() -> void:
	var a := _iam()
	ok(a.apostar("iam", 3).ganho == 300 + 6 * 15, "certeza paga 300 mais as sobras")
	for par in [[1, 0], [2, 1], [3, 3]]:
		a = _iam()
		ok(a.apostar("drge", par[0]).folegos == par[1], "certeza %d deveria custar %d" % par)


## A tabela deve premiar quem é calibrado: cada nível só compensa acima da sua faixa.
func teste_aposta_premia_calibracao() -> void:
	const VALOR_FOLEGO := 200.0
	var esperado := func(p: float, certeza: int) -> float:
		return p * Atendimento.PONTOS_CERTEZA[certeza] - (1 - p) * Atendimento.FOLEGOS_CERTEZA[certeza] * VALOR_FOLEGO
	for par in [[0.5, 1], [0.74, 2], [0.95, 3]]:
		var melhor := 1
		for c in [2, 3]:
			if esperado.call(par[0], c) > esperado.call(par[0], melhor):
				melhor = c
		ok(melhor == par[1], "com %d%% a melhor aposta deveria ser %d, foi %d" % [par[0] * 100, par[1], melhor])


func teste_conduta() -> void:
	var a := _iam({"avisa_conduta": 1})
	a.apostar("iam", 2)
	ok(a.conduzir("nitrato").avisado, "Josué deveria tossir")
	var c := a.conduzir("nitrato")
	ok(c.qualidade == "perigosa" and c.folegos == 1, "na segunda vez vale")


func teste_melhorias_mudam_regras() -> void:
	ok(_iam({"acoes_extra": 1}).acoes_totais == 7, "café dá ação")
	var a := _iam({"desconto_exame": 1, "gratis_perguntar": 1})
	ok(a.custo(Atendimento._por_id(a.caso.pistas, "ecg")) == 1, "ECG com desconto")
	a.pedir("inicio")
	a.ler("iam")
	ok(a.acoes_restantes == 6, "primeira pergunta grátis")
	ok(a.custo(Atendimento._por_id(a.caso.pistas, "comida")) == 1, "a segunda custa")
	a = _iam({"elimina_hipotese": 1})
	ok(a.hipotese_descartada == "ulcera" and a.probabilidades().ulcera == 0.0, "risca a menos provável")
	a = _iam({"protege_aposta": 1})
	ok(a.apostar("drge", 3).folegos == 0, "assinatura protege")


# ------------------------------------------------------------------- plantão

func _casos_de_mentira() -> Array:
	var lista: Array = []
	for i in 8:
		lista.append({"id": "c%d" % i, "chefe": false, "dificuldade": 1 + i % 3})
	return lista + [{"id": "x", "chefe": true, "dificuldade": 3}, {"id": "y", "chefe": true, "dificuldade": 3}]


func teste_plantao_repete_com_a_mesma_semente() -> void:
	var a := Plantao.do_dia_de(_casos_de_mentira(), 42)
	var b := Plantao.do_dia_de(_casos_de_mentira(), 42)
	ok(a.casos == b.casos and a.casos.size() == 5, "5 casos iguais")
	ok(a.casos[-1] in ["x", "y"], "o chefe fecha")
	ok(a.ofertas(_conteudo.melhorias) == b.ofertas(_conteudo.melhorias), "mesmas ofertas")


func teste_plantao_traz_o_que_venceu() -> void:
	var caderno := Caderno.new()
	caderno.registrar("c3", false, 2, 10)
	for id in ["c0", "c1", "c2", "c4", "c5", "c6"]:
		caderno.registrar(id, true, 3, 10)
	var p := Plantao.montar(_casos_de_mentira(), caderno, 11, 7)
	ok(p.casos.has("c3"), "o erro de ontem deveria voltar")
	ok(p.casos.has("c7"), "o inédito deveria entrar")


func teste_ofertas_e_folego() -> void:
	var p := Plantao.montar(_casos_de_mentira(), Caderno.new(), 10, 1)
	var o := p.ofertas(_conteudo.melhorias)
	ok(o.size() == 3 and o[0] != o[1] and o[1] != o[2] and o[0] != o[2], "três diferentes")
	p.pegar(_conteudo.melhoria("folego"))
	ok(p.folegos == Plantao.FOLEGOS + 2, "recupera fôlego")
	p.pegar(o[0] if o[0].id != "folego" else o[1])
	for nova: Dictionary in p.ofertas(_conteudo.melhorias):
		ok(not p.melhorias.has(nova.id), "não oferece repetida")


func teste_plantao_acaba_e_volta_do_arquivo() -> void:
	var p := Plantao.montar(_casos_de_mentira(), Caderno.new(), 10, 1)
	var r := {"pontos": 200, "folegos": 3, "combo": 2, "acertou": false, "certeza": 3, "perfeito": false}
	p.registrar(r)
	var q := Plantao.de_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))
	ok(q.folegos == 2 and q.indice == 1 and q.casos == p.casos and q.pontos == 200, "salva e volta igual")
	q.registrar(r)
	ok(q.acabou() and not q.completou(), "sem fôlego o plantão termina")
	ok(Compartilhar.texto(q, Compartilhar.ESTREIA).contains("nº 1\n🟥🟥⬛⬛⬛"), "resumo para compartilhar")


# ------------------------------------------------------------------- caderno

func teste_repeticao_espacada() -> void:
	var c := Caderno.new()
	ok(c.registrar("tep", true, 3, 100).proxima == 103, "certeza certa: domínio 2, volta em 3 dias")
	ok(c.registrar("tep", true, 2, 103).proxima == 110, "domínio 3, volta em 7 dias")
	var f := c.registrar("tep", false, 3, 110)
	ok(f.dominio == 1 and f.proxima == 111, "erro derruba e volta amanhã")
	ok(c.vencidas(110).is_empty() and c.vencidas(111).size() == 1, "vence no dia certo")
	c.revisar("tep", true, 111)
	ok(c.vencidas(111).is_empty(), "revisão certa adia")


func teste_sequencia_com_folga() -> void:
	ok(Calendario.nova_sequencia(0, 0, 50) == 1, "começa em 1")
	ok(Calendario.nova_sequencia(4, 50, 50) == 4, "mesmo dia não soma")
	ok(Calendario.nova_sequencia(4, 50, 51) == 5, "dia seguinte soma")
	ok(Calendario.nova_sequencia(4, 50, 52) == 5, "um dia de folga não quebra")
	ok(Calendario.nova_sequencia(4, 50, 53) == 1, "dois dias quebram")


func teste_ecg() -> void:
	ok(ECG.ondas("iamcsst-inferior", "DIII")[5] > ECG.ondas("iamcsst-inferior", "DII")[5], "supra maior em DIII")
	ok(ECG.ondas("fa", "DII")[0] == 0.0, "FA não tem onda P")
	ok(ECG.intervalo_rr("fa", 1) != ECG.intervalo_rr("fa", 2), "FA é irregular")
	ok(is_equal_approx(ECG.intervalo_rr("normal", 1), 60.0 / 72), "normal é regular")

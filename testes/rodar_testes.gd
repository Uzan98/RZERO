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
		ok(Atendimento.melhor_chance(c, c.pistas) > 0.8, "%s: com as melhores pistas a correta não passa de 80%%" % c.id)
		var perguntas: Array = c.pistas.filter(func(p: Dictionary) -> bool: return p.tipo == "perguntar")
		var chance := Atendimento.melhor_chance(c, perguntas)
		ok(chance > 0.3 and chance < 0.95, "%s: só com perguntas dá %d%%" % [c.id, chance * 100])


## Toda noite sorteada precisa ter saída, e a mesma semente precisa dar a mesma noite.
func teste_sorteio_de_pistas() -> void:
	for c: Dictionary in _conteudo.casos:
		var vistas := {}
		for semente in 200:
			var sorteadas := Atendimento.sortear_pistas(c, semente)
			ok(sorteadas.size() == Atendimento.PISTAS_POR_NOITE, "%s: a semente %d não achou caminho" % [c.id, semente])
			if semente < 5:
				ok(sorteadas == Atendimento.sortear_pistas(c, semente), c.id + ": mesma semente, pistas diferentes")
				ok(Atendimento.melhor_chance(c, sorteadas) > Atendimento.CAMINHO_MINIMO, c.id + ": sorteio sem saída")
			vistas[",".join(sorteadas.map(func(p: Dictionary) -> String: return p.id))] = true
		ok(vistas.size() >= 5, "%s: só %d noites diferentes" % [c.id, vistas.size()])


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
	c = _conteudo.caso("iam-inferior").duplicate(true)
	c.condutas[0].texto += ", com bastante detalhe a mais do que as outras"
	var problemas := "\n".join(Validador.caso(c))
	ok(problemas.contains("é a mais longa") and problemas.contains("foge do tamanho"), "deveria apontar a conduta ideal longa demais")


## Nem a mais longa nem a mais curta pode virar um atalho.
func teste_tamanho_nao_entrega_a_conduta() -> void:
	var curtas := 0
	var longas := 0
	for c: Dictionary in _conteudo.casos:
		var ordem: Array = c.condutas.duplicate()
		ordem.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.texto.length() < b.texto.length())
		curtas += int(ordem[0].qualidade == "ideal")
		longas += int(ordem[-1].qualidade == "aceitavel")
	ok(curtas <= _conteudo.casos.size() * 0.4, "a mais curta é a ideal em %d casos" % curtas)
	ok(longas <= _conteudo.casos.size() * 0.5, "a mais longa é a aceitável em %d casos" % longas)


# --------------------------------------------------------------- atendimento

## Com uma hipótese riscada, toda pista ainda precisa ter uma resposta certa na tela.
func teste_hipotese_riscada_nao_deixa_pista_sem_resposta() -> void:
	for c: Dictionary in _conteudo.casos:
		for riscada: Dictionary in c.hipoteses:
			if riscada.id == c.diagnostico:
				continue
			for p: Dictionary in c.pistas:
				var a := Atendimento.new(c)
				a.hipotese_descartada = riscada.id
				a.pendente = p
				var tem_resposta := a.leitura_vale("", "")
				for h: Dictionary in c.hipoteses:
					if a.leitura_vale(h.id, "favorece") or a.leitura_vale(h.id, "afasta"):
						ok(h.id != riscada.id, "%s/%s: a resposta certa está riscada" % [c.id, p.id])
						tem_resposta = true
				ok(tem_resposta, "%s/%s: sem resposta com %s riscada" % [c.id, p.id, riscada.id])


func teste_pista_gasta_acao_e_espera_leitura() -> void:
	var a := _iam()
	ok(a.pedir("ecg"), "deveria aceitar o ECG")
	ok(a.acoes_restantes == 3, "ECG custa 1")
	ok(not a.pedir("abdome"), "não pode pedir outra pista antes de ler")
	var r := a.ler("iam")
	ok(r.acertou and r.combo == 1 and r.ganho == 10, "leitura certa soma combo e pontos")
	ok(r.depois.iam > r.antes.iam, "a barra do infarto deveria subir")
	ok(not a.pedir("ecg"), "não repete pista")
	a.pedir("amilase")
	ok(a.acoes_restantes == 1, "amilase custa 2")


func teste_barras_comecam_iguais() -> void:
	for chance: float in _iam().probabilidades().values():
		ok(is_equal_approx(chance, 0.25), "nenhuma hipótese pode sair na frente")


func teste_leitura_errada_zera_combo_e_nao_move_a_barra() -> void:
	var a := _iam({}, 3)
	a.pedir("inicio")
	var r := a.ler("drge", "favorece")
	ok(not r.acertou, "refluxo não é favorecido")
	ok(a.combo == 0, "combo deveria zerar")
	ok(r.antes == r.depois, "a barra não pode andar")
	ok(Array(a.mal_lidas) == ["inicio"], "deveria explicar no desfecho")


func teste_lider_e_virada() -> void:
	ok(Atendimento.lider({"a": 0.25, "b": 0.25, "c": 0.25, "d": 0.25}) == "", "empate não tem líder")
	ok(Atendimento.lider({"a": 0.2, "b": 0.5, "c": 0.3}) == "b", "a maior lidera")
	ok(Atendimento.lider({"a": 0.1, "b": 0.45, "c": 0.45}) == "", "empate no topo não tem líder")
	var a := _iam()
	a.pistas = [
		{"id": "x", "tipo": "perguntar", "custo": 1, "efeitos": {"outra": 1}, "porque": "", "leitura": {"alvos": ["outra"], "sentido": "favorece"}},
		{"id": "y", "tipo": "perguntar", "custo": 1, "efeitos": {"iam": 3}, "porque": "", "leitura": {"alvos": ["iam"], "sentido": "favorece"}},
	]
	a._pesos = {"iam": 0.0, "outra": 0.0}
	a.pedir("x")
	ok(not a.ler("outra").virou, "a primeira a sair na frente não é virada")
	a.pedir("y")
	var r := a.ler("iam")
	ok(r.virou and r.combo_antes == 1, "trocou a líder: virada")
	a._pesos = {"iam": 1.0, "outra": 0.0}
	a.lidas.clear()
	a.acoes_restantes = 2
	a.pedir("x")
	ok(not a.ler("outra").virou, "empatar ainda não é virada")
	a.lidas.clear()
	a.pedir("x")
	ok(a.ler("outra").virou, "passou à frente depois do empate: virada")


func teste_carimbos() -> void:
	var c := Caderno.new()
	ok(Caderno.carimbo(0, c.registrar("tep", false, 1, 100)) == "nova", "primeira vez, mesmo errando")
	ok(Caderno.carimbo(0, c.registrar("tep", true, 1, 101)) == "subiu", "domínio subiu")
	ok(Caderno.carimbo(1, c.registrar("tep", true, 1, 101)) == "", "repetir no mesmo dia não carimba")
	c.fichas.tep.dominio = 4
	c.fichas.tep.proxima = 100
	ok(Caderno.carimbo(4, c.registrar("tep", true, 3, 102)) == "dominada", "chegou ao máximo")


func teste_musica_acompanha_o_risco() -> void:
	var som: GDScript = load("res://autoload/som.gd")
	var calmo: Dictionary = som.camadas_do_risco(0.0, false)
	var tenso: Dictionary = som.camadas_do_risco(1.0, false)
	ok(calmo == {"calma": 1.0, "tensa": 0.0, "chefe": 0.0}, "paciente estável só tem a camada calma")
	ok(tenso.tensa == 1.0 and tenso.calma > 0.0 and tenso.chefe == 0.0, "risco abre a tensa sem calar a calma")
	ok(som.camadas_do_risco(0.0, true).chefe > 0.5, "chefe tem camada própria desde a chegada")


func teste_quem_jogava_sem_som_continua_sem_musica() -> void:
	const ARQUIVO := "user://teste_musica.json"
	for som: bool in [true, false]:
		var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
		f.store_string(JSON.stringify({"versao": 1, "som": som}))
		f.close()
		var g := _progresso(ARQUIVO)
		g.carregar()
		ok(g.musica == som, "jogo salvo antigo com som %s" % som)
		g.free()
	DirAccess.remove_absolute(ARQUIVO)


func teste_leitura_tem_sentido() -> void:
	var a := _iam()
	a.pedir("ecg")
	ok(not a.ler("iam", "afasta").acertou, "supra não afasta infarto")
	a = _iam()
	a.pedir("ecg")
	ok(a.ler("drge", "afasta").acertou, "supra afasta refluxo: raciocínio certo também vale")


func teste_leitura_neutra() -> void:
	var a := Atendimento.new(_conteudo.caso("tep"))
	a.pedir("ecg")
	ok(a.ler("").acertou, "taquicardia sinusal não separa as hipóteses")


## Quem lê a isca e depois o exame certo precisa ver a liderança trocar.
func teste_isca_e_virada() -> void:
	var a := _iam()
	a.pedir("azia")
	ok(not a.ler("drge").virou, "a primeira líder não é virada")
	ok(Atendimento.lider(a.probabilidades()) == "drge", "azia antiga põe o refluxo na frente")
	a.pedir("ecg")
	ok(a.ler("iam").virou, "o ECG vira o jogo")


func teste_acoes_acabam() -> void:
	var a := _iam()
	for id in ["ecg", "amilase", "inicio"]:
		a.pedir(id)
		a.ler("")
	ok(a.acoes_restantes == 0 and not a.tem_pista_possivel(), "acabaram as ações")
	ok(a.estabilidade() == 0.0, "sem ações, estabilidade zero")
	ok(a.sinais().pas == 102 - 3 * 4, "a pressão cai a cada ação")


func teste_refazer_volta_ao_mesmo_ponto() -> void:
	var a := _iam({"avisa_conduta": 1})
	a.pedir("ecg")
	a.ler("iam", "favorece")
	a.pedir("pescoco")
	a.ler("drge", "favorece")
	a.apostar("drge", 3)
	a.conduzir("nitrato")
	var passos: Array = JSON.parse_string(JSON.stringify(a.passos))
	var b := _iam({"avisa_conduta": 1})
	ok(b.refazer(passos), "os passos deveriam valer")
	ok(b.aposta == a.aposta and b.pontos == a.pontos and b.probabilidades() == a.probabilidades(), "mesmo estado")
	ok(b.avisadas == a.avisadas and b.conduta.is_empty(), "Josué já tossiu, conduta aberta")
	ok(not _iam().refazer([["pedir", "pista-que-saiu"]]), "passo inválido é recusado")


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
	ok(a.apostar("iam", 3).ganho == 300 + 4 * Atendimento.PONTOS_SOBRA, "certeza paga 300 mais as sobras")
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
	ok(_iam({"acoes_extra": 1}).acoes_totais == 5, "café dá ação")
	var a := _iam({"desconto_exame": 1, "gratis_perguntar": 1})
	ok(a.custo(Atendimento._por_id(a.caso.pistas, "ecg")) == 1, "ECG com desconto")
	a.pedir("inicio")
	a.ler("iam")
	ok(a.acoes_restantes == 4, "primeira pergunta grátis")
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


func teste_estreia_abre_sempre_no_mesmo_paciente() -> void:
	for semente in 50:
		var p := Plantao.montar(_conteudo.casos, Caderno.new(), 10, semente, true)
		ok(p.casos[0] == Plantao.PRIMEIRO_CASO, "a estreia abriu em " + p.casos[0])
		ok(p.casos.size() == Plantao.PACIENTES + 1, "a estreia tem %d pacientes" % p.casos.size())
		ok(p.casos.count(Plantao.PRIMEIRO_CASO) == 1, "paciente repetido na estreia")
		ok(_conteudo.caso(p.casos[-1]).chefe, "a estreia não fecha com chefe")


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


func teste_fechar_o_jogo_nao_desfaz_a_aposta() -> void:
	var p := Plantao.montar(_conteudo.casos, Caderno.new(), 10, 1)
	p.pegar(_conteudo.melhoria("carta-helena"))
	var a := p.atender(_conteudo.caso(p.caso_atual()))
	a.pedir(a.pistas[0].id)
	a.ler("")
	var errada: String = a.caso.hipoteses.filter(func(h: Dictionary) -> bool: return h.id != a.caso.diagnostico)[0].id
	a.apostar(errada, 3)
	ok(a.aposta.protegido, "a assinatura segura o erro")
	var q := _ida_e_volta(p)
	var b := q.atender(_conteudo.caso(q.caso_atual()))
	ok(b.aposta == a.aposta and b.lidas == a.lidas and b.pistas == a.pistas, "a aposta continua feita")
	ok(not q.mods.tem("protege_aposta"), "a assinatura foi gasta uma vez só")
	q.registrar(b.resultado())
	ok(_ida_e_volta(q).atender(_conteudo.caso(q.caso_atual())).passos.is_empty(), "o próximo paciente começa limpo")


func teste_plantao_salvo_pela_metade() -> void:
	var d: Dictionary = Plantao.montar(_casos_de_mentira(), Caderno.new(), 10, 1).para_dicionario()
	ok(Plantao.valido(d), "o completo vale")
	ok(not Plantao.valido({}), "vazio não vale")
	for campo: String in d:
		var falho := d.duplicate(true)
		falho.erase(campo)
		ok(Plantao.valido(falho) == (campo == "passos"), "sem '%s'" % campo)


func _ida_e_volta(p: Plantao) -> Plantao:
	return Plantao.de_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))


# --------------------------------------------------------------- jogo salvo

func _progresso(arquivo: String) -> Node:
	var g: Node = load("res://autoload/progresso.gd").new()
	g.arquivo = arquivo
	return g


## Corta o arquivo em vários pontos: o jogo volta para a gravação anterior, nunca para o zero.
func teste_jogo_salvo_cortado_recupera_o_anterior() -> void:
	const ARQUIVO := "user://teste_salvo.json"
	var g := _progresso(ARQUIVO)
	g.xp = 100
	g.caderno.registrar("tep", false, 3, 100)
	g.salvar()
	g.xp = 200
	g.salvar()
	var inteiro := FileAccess.get_file_as_string(ARQUIVO)
	var lido := _progresso(ARQUIVO)
	lido.carregar()
	ok(lido.xp == 200 and lido.caderno.ficha("tep").retornos == [101, 103, 107], "lê o último")
	for parte: float in [0.0, 0.2, 0.5, 0.8, 0.99]:
		var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
		f.store_string(inteiro.left(int(inteiro.length() * parte)))
		f.close()
		lido.carregar()
		ok(lido.xp == 100, "cortado em %d%%, deveria voltar para 100 XP" % (parte * 100))
		lido.salvar()
		ok(FileAccess.file_exists(ARQUIVO + lido.COPIA), "a cópia boa não pode ser trocada pela ruim")
	for a: String in [ARQUIVO, ARQUIVO + g.COPIA]:
		DirAccess.remove_absolute(a)
	g.free()
	lido.free()


func teste_relogio() -> void:
	var g := _progresso("user://nao_existe.json")
	g.gravar = false
	var hoje := Calendario.hoje()
	g.dia_do_plantao_do_dia = hoje + 1
	ok(g.ja_jogou_o_do_dia(), "voltar um dia não libera outro plantão do dia")
	g.sequencia = 4
	g.ultimo_dia = hoje + 400
	g._acertar_relogio(hoje)
	ok(g.ultimo_dia == hoje and g.sequencia == 4, "relógio que estava errado não prende a sequência")
	g.free()


# ------------------------------------------------------------------- caderno

func teste_repeticao_espacada() -> void:
	var c := Caderno.new()
	ok(c.registrar("tep", true, 3, 100).proxima == 103, "certeza certa: domínio 2, volta em 3 dias")
	ok(c.registrar("tep", true, 2, 103).proxima == 110, "domínio 3, volta em 7 dias")
	var f := c.registrar("tep", false, 3, 110)
	ok(f.dominio == 1 and f.proxima == 111, "erro derruba e volta amanhã")
	ok(c.vencidas(110).is_empty() and c.vencidas(111).size() == 1, "vence no dia certo")
	c.revisar("tep", true, 111)
	ok(c.vencidas(111).size() == 1, "pergunta certa não adia o paciente")


func teste_repetir_no_mesmo_dia_nao_sobe_dominio() -> void:
	var c := Caderno.new()
	for i in 3:
		c.registrar("tep", true, 3, 100)
	ok(c.ficha("tep").dominio == 2, "três acertos no mesmo dia valem um")
	ok(c.ficha("tep").proxima == 103, "e não adiam a revisão")


func teste_erro_com_certeza_volta_tres_vezes() -> void:
	var c := Caderno.new()
	c.registrar("tep", false, 3, 100)
	var voltas: Array = []
	for dia in range(101, 111):
		if c.vencidas(dia).has("tep"):
			voltas.append(dia - 100)
			c.registrar("tep", true, 3, dia)
	ok(voltas == [1, 3, 7], "deveria voltar em 1, 3 e 7 dias, voltou em %s" % [voltas])
	c = Caderno.new()
	c.registrar("tep", false, 1, 100)
	ok(c.registrar("tep", true, 3, 101).proxima == 104, "erro no palpite segue o intervalo normal")


func teste_passagem_nao_entrega_a_noite() -> void:
	var c := Caderno.new()
	for id in ["a", "b", "c"]:
		c.registrar(id, true, 2, 100)
	var perguntas := c.para_perguntar(101, ["b"])
	ok(Array(perguntas) == ["a", "c"], "a doença da noite fica de fora")
	c.revisar("a", true, 101)
	ok(Array(c.para_perguntar(101, [])) == ["b", "c"], "não repete no mesmo dia")


func teste_sequencia_com_folga() -> void:
	ok(Calendario.nova_sequencia(0, 0, 50) == 1, "começa em 1")
	ok(Calendario.nova_sequencia(4, 50, 50) == 4, "mesmo dia não soma")
	ok(Calendario.nova_sequencia(4, 50, 51) == 5, "dia seguinte soma")
	ok(Calendario.nova_sequencia(4, 50, 52) == 5, "um dia de folga não quebra")
	ok(Calendario.nova_sequencia(4, 50, 53) == 1, "dois dias quebram")
	ok(Calendario.nova_sequencia(4, 50, 48) == 4, "voltar o relógio não soma")


func teste_ecg() -> void:
	ok(ECG.ondas("iamcsst-inferior", "DIII")[5] > ECG.ondas("iamcsst-inferior", "DII")[5], "supra maior em DIII")
	ok(ECG.ondas("fa", "DII")[0] == 0.0, "FA não tem onda P")
	ok(ECG.intervalo_rr("fa", 1) != ECG.intervalo_rr("fa", 2), "FA é irregular")
	ok(is_equal_approx(ECG.intervalo_rr("normal", 1), 60.0 / 72), "normal é regular")

extends SceneTree
## Testes do motor. Rodar com:
##   godot --headless --path . --script res://testes/rodar_testes.gd

const TODOS := ["esfigmomanometro", "oximetro", "glicosimetro", "eletrocardiografo"]
const BASICO := ["esfigmomanometro"]

var falhas := 0
var total := 0
var caso: Dictionary


func _init() -> void:
	caso = Casos.carregar("res://content/casos/postinho-dor-toracica.json")
	for m in get_method_list():
		if m.name.begins_with("teste_"):
			total += 1
			_falhou_neste = false
			call(m.name)
			print(("  FALHOU " if _falhou_neste else "  ok   ") + m.name)
	print("\n%d de %d testes passaram" % [total - _testes_com_falha, total])
	quit(1 if falhas > 0 else 0)


var _testes_com_falha := 0
var _falhou_neste := false


func checar(cond: bool, msg: String) -> void:
	if not cond:
		falhas += 1
		printerr("    ✗ " + msg)
		if not _falhou_neste:
			_testes_com_falha += 1
			_falhou_neste = true


func jogar(equip: Array, acoes: Array, destino: String) -> Dictionary:
	var at := Atendimento.new(caso, equip)
	for id in acoes:
		at.executar(id)
	return at.encerrar(destino)


func rotulos(itens: Array) -> Array:
	return itens.map(func(i): return i.rotulo)


# ---------- conteúdo ----------

func teste_todos_os_casos_sao_validos() -> void:
	var lista := Casos.todos()
	checar(lista.size() >= 1, "nenhum caso encontrado")
	for c in lista:
		var erros := Casos.validar(c)
		checar(erros.is_empty(), "caso inválido: %s" % ", ".join(erros))


# ---------- motor ----------

func teste_atendimento_ideal_tira_3_estrelas() -> void:
	var r := jogar(TODOS, ["caracterizar-dor", "inicio-dor", "sinais-vitais", "ecg", "aas", "nitrato", "acesso-monitor"], "samu")
	checar(r.estrelas == 3, "esperava 3 estrelas, veio %d (nota %d)" % [r.estrelas, r.nota])
	checar(r.faltou.is_empty(), "não deveria faltar nada")
	checar(r.erros.is_empty(), "não deveria haver erros")
	checar(r.reputacao > 0, "reputação deveria subir")


func teste_sem_eletrocardiografo_ecg_fica_trancado() -> void:
	var at := Atendimento.new(caso, BASICO)
	checar(not at.disponivel(at.buscar("ecg")), "ECG deveria estar trancado")
	checar(at.executar("ecg").is_empty(), "executar ECG trancado deveria falhar")
	for id in ["caracterizar-dor", "inicio-dor", "sinais-vitais", "aas"]:
		at.executar(id)
	var r := at.encerrar("samu")
	checar(r.faltou.is_empty(), "ECG trancado não conta como falta")
	checar("ECG de 12 derivações" in rotulos(r.trancadas), "ECG deveria aparecer em trancadas")
	checar(r.estrelas >= 2, "deveria ter pelo menos 2 estrelas")


func teste_ecg_depois_de_10_min_e_atraso() -> void:
	var r := jogar(TODOS, ["caracterizar-dor", "inicio-dor", "sintomas-associados", "fatores-risco", "medicamentos-alergias", "sinais-vitais", "ausculta-cardiaca", "ausculta-pulmonar", "ecg"], "samu")
	checar("ECG de 12 derivações" in rotulos(r.atrasos), "ECG deveria estar atrasado")


func teste_destino_perigoso_limita_nota() -> void:
	var r := jogar(TODOS, ["caracterizar-dor", "inicio-dor", "sinais-vitais", "ecg", "aas"], "liberar")
	checar(r.nota <= 20, "nota deveria ser no máximo 20, veio %d" % r.nota)
	checar(r.reputacao < 0, "reputação deveria cair")


func teste_medida_contraindicada_vira_erro() -> void:
	var r := jogar(TODOS, ["diclofenaco"], "samu")
	checar("Diclofenaco IM para a dor" in rotulos(r.erros), "diclofenaco deveria estar nos erros")


func teste_troponina_estoura_o_tempo() -> void:
	var base := ["caracterizar-dor", "inicio-dor", "sinais-vitais", "ecg", "aas"]
	var rapido := jogar(TODOS, base, "samu")
	var lento := jogar(TODOS, base + ["troponina"], "samu")
	checar(lento.nota < rapido.nota, "esperar troponina deveria baixar a nota")


func teste_nao_age_depois_de_encerrar() -> void:
	var at := Atendimento.new(caso, TODOS)
	at.encerrar("samu")
	checar(at.executar("aas").is_empty(), "não deveria executar depois de encerrar")


# ---------- ECG ----------

func teste_supra_de_st_em_v3() -> void:
	var iam := ECG.voltagem(0.32, ECG.ondas("iamcsst-anterior", "V3"))
	var normal := ECG.voltagem(0.32, ECG.ondas("normal", "V3"))
	checar(iam > normal + 0.3, "V3 deveria ter supra de ST")

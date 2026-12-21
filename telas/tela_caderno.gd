class_name TelaCaderno
extends Tela
## Doenças vistas, domínio de cada uma e o que levar delas.

var _na_ficha := false


func montar() -> void:
	palco.mostrar("")
	palco.escurecer(0.6)
	_lista()


func _exit_tree() -> void:
	palco.escurecer(0.0)


func voltar() -> bool:
	if _na_ficha:
		_lista()
	else:
		terminou.emit(null)
	return true


func _limpar() -> void:
	for filho in get_children():
		filho.queue_free()


func _lista() -> void:
	_na_ficha = false
	_limpar()
	var fora := area_segura()
	cabecalho(fora, "Caderno")
	var caderno := Progresso.caderno
	fora.add_child(Tema.paragrafo("%d de %d doenças vistas, %d dominadas" % [caderno.fichas.size(), Conteudo.casos.size(), caderno.dominadas()], Tema.T_APOIO, Tema.SUAVE))
	var c := rolagem(fora)
	var vistos := Conteudo.casos.filter(func(k: Dictionary) -> bool: return caderno.conhece(k.id))
	vistos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return caderno.ficha(a.id).proxima < caderno.ficha(b.id).proxima)
	for caso: Dictionary in vistos:
		var f := caderno.ficha(caso.id)
		var dias: int = f.proxima - Calendario.hoje()
		var quando := "Para rever hoje" if dias <= 0 else ("Volta amanhã" if dias == 1 else "Volta em %d dias" % dias)
		var nome: String = Atendimento._por_id(caso.hipoteses, caso.diagnostico).nome
		var marca: Control = Carimbo.new("dominada") if f.dominio >= Caderno.DOMINIO_MAXIMO else FichaDoenca.Dominio.new(f.dominio)
		c.add_child(Botao.criar(nome, _abrir.bind(caso), "secundario", "", quando, false).anexar(marca))
	var faltam := Conteudo.casos.size() - vistos.size()
	if faltam > 0:
		var cartao := Tema.cartao(Color(Tema.CARTAO, 0.7))
		var fila := Tema.linha(10)
		fila.add_child(Icone.criar("cadeado", 20, Tema.SUAVE))
		fila.add_child(Tema.paragrafo("%d ainda por conhecer no plantão" % faltam, Tema.T_APOIO, Tema.SUAVE))
		cartao.add_child(fila)
		c.add_child(cartao)


func _abrir(caso: Dictionary) -> void:
	_na_ficha = true
	_limpar()
	var fora := area_segura()
	var certa := Atendimento._por_id(caso.hipoteses, caso.diagnostico)
	var c := rolagem(fora)
	c.add_child(Tema.rotulo(caso.area, Tema.T_NOTA, Tema.AMBAR, "negrito"))
	c.add_child(Tema.paragrafo(certa.nome, Tema.T_TITULO, Tema.CREME, "titulo"))
	c.add_child(Tema.paragrafo(caso.perola, Tema.T_SUBTITULO, Tema.AMBAR, "titulo"))
	c.add_child(Tema.paragrafo(caso.ensinamento))
	c.add_child(Tema.rotulo("Pistas que contam", Tema.T_NOTA, Tema.SUAVE, "negrito"))
	for p: Dictionary in caso.pistas:
		if p.leitura.sentido != "neutra":
			c.add_child(Tema.paragrafo("%s: %s" % [p.rotulo, p.porque], Tema.T_APOIO))
	c.add_child(Tema.rotulo("Conduta ideal", Tema.T_NOTA, Tema.SUAVE, "negrito"))
	for k: Dictionary in caso.condutas:
		if k.qualidade == "ideal":
			c.add_child(Tema.paragrafo("%s. %s" % [k.texto, k.porque], Tema.T_APOIO))
	c.add_child(FichaDoenca.referencias(caso))
	fora.add_child(Botao.criar("Voltar ao caderno", _lista, "secundario", "voltar"))

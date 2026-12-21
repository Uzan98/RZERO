class_name TelaHistoria
extends Tela
## Uma cena da história: quem fala aparece no palco e o texto entra aos poucos.

const LETRAS_POR_SEGUNDO := 55.0

var _cena: Dictionary
var _falas: Array
var _i := 0
var _folha: Folha
var _texto: Label
var _escrita: Tween


func _init(cena: Dictionary) -> void:
	_cena = cena
	_falas = cena.falas.filter(_vale)


func montar() -> void:
	palco.perigo = 0.0
	var c := area_segura()
	var fila := Tema.linha(10)
	var local := PanelContainer.new()
	local.add_theme_stylebox_override("panel", Tema.caixa(Color(Tema.NOITE, 0.62), 16, Color.TRANSPARENT, 0, Vector2(12, 6)))
	local.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	local.add_child(Tema.rotulo(_cena.titulo, Tema.T_NOTA, Tema.CREME, "negrito", Tema.TETO_FIXO))
	fila.add_child(local)
	fila.add_child(Tema.espaco_elastico())
	fila.add_child(Botao.de_icone("seguir", "Pular a cena", func() -> void: terminou.emit(null)))
	c.add_child(fila)
	_folha = Folha.new(0.7)
	add_child(_folha)
	_falar()


func _process(_delta: float) -> void:
	palco.topo = Tema.bordas(self).y + 54
	palco.piso = size.y - _folha.altura


## Falas com "se" só aparecem para quem fez aquela escolha antes.
func _vale(f: Dictionary) -> bool:
	for chave: String in f.get("se", {}):
		if Progresso.escolhas.get(chave, "") != f.se[chave]:
			return false
	return true


func _falar() -> void:
	if _i >= _falas.size():
		terminou.emit(null)
		return
	var f: Dictionary = _falas[_i]
	var quem: Dictionary = Conteudo.elenco[f.quem]
	palco.mostrar("" if quem.arte == "" else "res://arte/elenco/%s.webp" % quem.arte)
	var c := _dizer(quem.nome if quem.arte != "" else "", f.texto)
	parar_de_seguir()
	if f.has("opcoes"):
		for o: Dictionary in f.opcoes:
			c.add_child(Botao.criar(o.texto, _responder.bind(f.chave, o), "secundario", "", "", false).som("select-item"))
	else:
		_deixar_seguir()


func _responder(chave: String, opcao: Dictionary) -> void:
	Progresso.escolhas[chave] = opcao.marca
	Progresso.salvar()
	var quem: Dictionary = Conteudo.elenco[_falas[_i].quem]
	_dizer(quem.nome if quem.arte != "" else "", opcao.resposta)
	_deixar_seguir()


func _deixar_seguir() -> void:
	_folha.acao(Botao.criar("Continuar", _avancar, "primario").som("tab-switch"))
	tocar_para_seguir(_avancar, 0)


func _dizer(nome: String, texto: String) -> VBoxContainer:
	var c := _folha.limpar()
	if nome != "":
		c.add_child(Tema.rotulo(nome, Tema.T_SUBTITULO, Tema.AMBAR, "titulo"))
	_texto = Tema.paragrafo(texto, Tema.T_CORPO + 1, Tema.CREME if nome != "" else Tema.SUAVE)
	_texto.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	c.add_child(_texto)
	if _escrita:
		_escrita.kill()
	if not Progresso.movimento_reduzido():
		_texto.visible_ratio = 0.0
		_escrita = create_tween()
		_escrita.tween_property(_texto, "visible_ratio", 1.0, texto.length() / LETRAS_POR_SEGUNDO)
	return c


## O primeiro toque completa o texto; o segundo avança.
func _avancar() -> void:
	if _texto.visible_ratio < 1.0:
		_escrita.kill()
		_texto.visible_ratio = 1.0
		return
	_i += 1
	_falar()

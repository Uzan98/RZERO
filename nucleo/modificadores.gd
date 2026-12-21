class_name Modificadores
extends RefCounted
## Soma dos efeitos das melhorias que o jogador pegou no plantão.
## Efeitos são inteiros guardados por chave; os de uso único são gastos.

var _valores: Dictionary = {}


static func de(efeitos: Dictionary) -> Modificadores:
	var m := Modificadores.new()
	m.somar(efeitos)
	return m


func somar(efeitos: Dictionary) -> void:
	for chave: String in efeitos:
		_valores[chave] = valor(chave) + int(efeitos[chave])


func valor(chave: String) -> int:
	return int(_valores.get(chave, 0))


func tem(chave: String) -> bool:
	return valor(chave) > 0


## Consome uma unidade de um efeito de uso único.
func gastar(chave: String) -> bool:
	if not tem(chave):
		return false
	_valores[chave] -= 1
	return true


func para_dicionario() -> Dictionary:
	return _valores.duplicate()

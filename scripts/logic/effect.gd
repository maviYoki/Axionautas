class_name Effect
extends Resource

## Os 4 efeitos de defesa. Valem as operações que NÃO foram escolhidas no turno.

enum Tipo { ADICAO, SUBTRACAO, MULTIPLICACAO, DIVISAO }

const VIDA_MAX := 100
const CURA_ADICAO := 20
const DANO_BASE := 10
const DANO_COM_SUBTRACAO := 5
const VELOCIDADE_BASE := 80
const VELOCIDADE_COM_MULTIPLICACAO := 160
const PROJETEIS_BASE := 24
const PROJETEIS_COM_DIVISAO := 6

@export var tipo: Tipo = Tipo.ADICAO


static func adicao() -> Effect:
	return _criar(Tipo.ADICAO)


static func subtracao() -> Effect:
	return _criar(Tipo.SUBTRACAO)


static func multiplicacao() -> Effect:
	return _criar(Tipo.MULTIPLICACAO)


static func divisao() -> Effect:
	return _criar(Tipo.DIVISAO)


static func os_quatro() -> Array[Effect]:
	return [divisao(), multiplicacao(), subtracao(), adicao()]


static func _criar(qual: Tipo) -> Effect:
	var efeito := Effect.new()
	efeito.tipo = qual
	return efeito


func codigo() -> String:
	match tipo:
		Tipo.ADICAO:
			return TurnBasedCalc.OP_ADI
		Tipo.SUBTRACAO:
			return TurnBasedCalc.OP_SUB
		Tipo.MULTIPLICACAO:
			return TurnBasedCalc.OP_MUL
		Tipo.DIVISAO:
			return TurnBasedCalc.OP_DIV
	return ""


## cura, dano, velocidade e projéteis deste turno.
static func defesas(op_escolhida: String) -> Dictionary:
	var cura := 0
	var dano := DANO_BASE
	var velocidade := VELOCIDADE_BASE
	var projeteis := PROJETEIS_BASE
	for efeito in os_quatro():
		if efeito.codigo() == op_escolhida:
			continue
		match efeito.tipo:
			Tipo.ADICAO:
				cura = CURA_ADICAO
			Tipo.SUBTRACAO:
				dano = DANO_COM_SUBTRACAO
			Tipo.MULTIPLICACAO:
				velocidade = VELOCIDADE_COM_MULTIPLICACAO
			Tipo.DIVISAO:
				projeteis = PROJETEIS_COM_DIVISAO
	return {
		"cura": cura,
		"dano": dano,
		"velocidade": velocidade,
		"projeteis": projeteis,
	}

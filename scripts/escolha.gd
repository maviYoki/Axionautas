extends Control

## Escolha de operação do turno: aplica na equação e ativa as outras 3 como defesa.

const ResumoBatalha := preload("res://scripts/logic/resumo_batalha.gd")
const TEMPO_FEEDBACK := 5.0

@onready var rotulo_boss: Label = $TextoBoss
@onready var rotulo_hp: Label = $TextoHP
@onready var rotulo_equacao: Label = $Equacao
@onready var rotulo_feedback: Label = $CaixaFeedback/Feedback
@onready var botao_div: Button = $BotaoDiv
@onready var botao_mul: Button = $BotaoMul
@onready var botao_adi: Button = $BotaoAdi
@onready var botao_sub: Button = $BotaoSub

var _escolheu: bool = false


func _ready() -> void:
	_atualizar_tela()
	botao_div.grab_focus() if not botao_div.disabled else botao_sub.grab_focus()


func _atualizar_tela() -> void:
	var calc := GameState.calc
	rotulo_equacao.text = calc.texto()
	rotulo_boss.text = "BOSS: %d%%" % calc.vida_boss()
	rotulo_hp.text = "HP: %d" % GameState.vida_jogador

	botao_div.text = "÷ %d" % calc.n_da_operacao(TurnBasedCalc.OP_DIV)
	botao_mul.text = "× %d" % calc.n_da_operacao(TurnBasedCalc.OP_MUL)
	botao_adi.text = "+ %d" % calc.n_da_operacao(TurnBasedCalc.OP_ADI)
	botao_sub.text = "− %d" % calc.n_da_operacao(TurnBasedCalc.OP_SUB)
	botao_div.disabled = not calc.pode_aplicar(TurnBasedCalc.OP_DIV)


func _escolher(op: String) -> void:
	if _escolheu:
		return
	_escolheu = true
	_travar_botoes()

	var calc := GameState.calc
	var a_antes := calc.a
	var b_antes := calc.b
	var equacao_antes := calc.texto()
	var valor_n := calc.n_da_operacao(op)
	var passos_antes := calc.passos_restantes()
	var vida_boss_antes := calc.vida_boss()
	calc.aplicar(op)
	var passos_depois := calc.passos_restantes()
	var vida_boss_depois := calc.vida_boss()
	var equacao_depois := calc.texto()
	var certeira := passos_depois < passos_antes

	rotulo_equacao.text = equacao_depois
	rotulo_boss.text = "BOSS: %d%%" % vida_boss_depois
	rotulo_feedback.text = ResumoBatalha.impacto_jogada(
		op,
		valor_n,
		a_antes,
		b_antes,
		passos_antes,
		vida_boss_antes,
		calc.a,
		calc.b,
		passos_depois,
		vida_boss_depois,
		calc.esta_resolvida()
	)

	GameState.registrar_escolha(op, valor_n, equacao_antes, equacao_depois, certeira, vida_boss_depois)

	# Quando o boss morre (equação final resolvida), encerra a batalha sem abrir a esquiva.
	if calc.esta_resolvida() and calc.concluir_turno():
		GameState.venceu = true
		await get_tree().create_timer(TEMPO_FEEDBACK).timeout
		GameState.ir_explicacao_vitoria()
		return

	GameState.preparar_defesas(op)
	await get_tree().create_timer(TEMPO_FEEDBACK).timeout
	GameState.ir_batalha()


func _travar_botoes() -> void:
	for btn in [botao_div, botao_mul, botao_adi, botao_sub]:
		btn.disabled = true


func _on_botao_div_pressed() -> void:
	_escolher(TurnBasedCalc.OP_DIV)


func _on_botao_mul_pressed() -> void:
	_escolher(TurnBasedCalc.OP_MUL)


func _on_botao_adi_pressed() -> void:
	_escolher(TurnBasedCalc.OP_ADI)


func _on_botao_sub_pressed() -> void:
	_escolher(TurnBasedCalc.OP_SUB)

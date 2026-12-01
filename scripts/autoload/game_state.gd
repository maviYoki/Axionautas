extends Node

## Estado compartilhado e troca de cenas.
## Menu → Introdução → Escolha ⇄ Batalha → Explicação Vitória → Final → Menu

const ResumoBatalha := preload("res://scripts/logic/resumo_batalha.gd")

const CENA_MENU := "res://scenes/menu.tscn"
const CENA_INTRODUCAO := "res://scenes/introducao.tscn"
const CENA_ESCOLHA := "res://scenes/escolha.tscn"
const CENA_BATALHA := "res://scenes/batalha.tscn"
const CENA_EXPLICACAO_VITORIA := "res://scenes/explicacao_vitoria.tscn"
const CENA_FINAL := "res://scenes/final.tscn"

const VIDA_MAX := 100
const POS_PLAYER_BATALHA_INICIAL := Vector2(130, 15)

var vida_jogador: int = VIDA_MAX
var venceu: bool = false
var calc: TurnBasedCalc = TurnBasedCalc.new()
var defesas_turno: Dictionary = {}
var ultima_operacao: String = ""
var pos_player_batalha: Vector2 = POS_PLAYER_BATALHA_INICIAL
var introducao_concluida: bool = false
var equacao_inicial: String = ""
var equacao_final: String = ""
var historico_turnos: Array[Dictionary] = []


func _ready() -> void:
	reiniciar()


func reiniciar() -> void:
	vida_jogador = VIDA_MAX
	venceu = false
	calc = TurnBasedCalc.new()
	calc.gerar()
	defesas_turno = _defesas_padrao()
	ultima_operacao = ""
	pos_player_batalha = POS_PLAYER_BATALHA_INICIAL
	introducao_concluida = false
	equacao_inicial = calc.texto()
	equacao_final = equacao_inicial
	historico_turnos.clear()


func _defesas_padrao() -> Dictionary:
	return {
		"cura": 0,
		"dano": Effect.DANO_BASE,
		"velocidade": Effect.VELOCIDADE_BASE,
		"projeteis": Effect.PROJETEIS_BASE,
	}


func preparar_defesas(op_escolhida: String) -> void:
	ultima_operacao = op_escolhida
	defesas_turno = Effect.defesas(op_escolhida)


func registrar_escolha(
	op: String,
	valor_n: int,
	equacao_antes: String,
	equacao_depois: String,
	certeira: bool,
	boss_hp_depois: int
) -> void:
	equacao_final = equacao_depois
	historico_turnos.append({
		"turno": historico_turnos.size() + 1,
		"operacao": op,
		"operacao_label": _texto_operacao(op, valor_n),
		"equacao_antes": equacao_antes,
		"equacao_depois": equacao_depois,
		"certeira": certeira,
		"boss_hp_depois": boss_hp_depois,
		"entrou_esquiva": false,
		"sobreviveu_esquiva": false,
		"cura_aplicada": 0,
		"dano_por_projetil": Effect.DANO_BASE,
		"velocidade_usada": Effect.VELOCIDADE_BASE,
		"projeteis_turno": Effect.PROJETEIS_BASE,
		"acertos_sofridos": 0,
		"dano_sofrido": 0,
	})


func registrar_inicio_esquiva() -> void:
	if historico_turnos.is_empty():
		return
	var ultimo: Dictionary = historico_turnos[-1]
	ultimo["entrou_esquiva"] = true
	ultimo["dano_por_projetil"] = dano_projetil_atual()
	ultimo["velocidade_usada"] = int(velocidade_player_atual())
	ultimo["projeteis_turno"] = quantidade_projeteis_atual()


func registrar_dano_esquiva(dano_real: int) -> void:
	if historico_turnos.is_empty():
		return
	var ultimo: Dictionary = historico_turnos[-1]
	ultimo["acertos_sofridos"] = int(ultimo.get("acertos_sofridos", 0)) + 1
	ultimo["dano_sofrido"] = int(ultimo.get("dano_sofrido", 0)) + dano_real


func registrar_fim_esquiva() -> void:
	if historico_turnos.is_empty():
		return
	historico_turnos[-1]["sobreviveu_esquiva"] = true


func gerar_texto_vitoria() -> String:
	return ResumoBatalha.texto_explicacao(
		equacao_inicial,
		equacao_final,
		historico_turnos,
		vida_jogador,
		VIDA_MAX
	)


func _texto_operacao(op: String, valor_n: int) -> String:
	match op:
		TurnBasedCalc.OP_DIV:
			return "÷ %d" % valor_n
		TurnBasedCalc.OP_MUL:
			return "× %d" % valor_n
		TurnBasedCalc.OP_ADI:
			return "+ %d" % valor_n
		TurnBasedCalc.OP_SUB:
			return "− %d" % valor_n
	return op


func aplicar_cura_turno() -> void:
	var cura := int(defesas_turno.get("cura", 0))
	if cura > 0:
		var vida_antes := vida_jogador
		aplicar_cura(cura)
		if not historico_turnos.is_empty():
			historico_turnos[-1]["cura_aplicada"] = vida_jogador - vida_antes
		defesas_turno["cura"] = 0


func aplicar_cura(quantidade: int) -> void:
	vida_jogador = clampi(vida_jogador + quantidade, 0, VIDA_MAX)


func aplicar_dano(quantidade: int) -> void:
	vida_jogador = clampi(vida_jogador - quantidade, 0, VIDA_MAX)


func dano_projetil_atual() -> int:
	return int(defesas_turno.get("dano", Effect.DANO_BASE))


func velocidade_player_atual() -> float:
	return float(defesas_turno.get("velocidade", Effect.VELOCIDADE_BASE))


func quantidade_projeteis_atual() -> int:
	return int(defesas_turno.get("projeteis", Effect.PROJETEIS_BASE))


func ir_menu() -> void:
	_trocar(CENA_MENU)


func ir_introducao() -> void:
	_trocar(CENA_INTRODUCAO)


func ir_escolha() -> void:
	_trocar(CENA_ESCOLHA)


func ir_batalha() -> void:
	_trocar(CENA_BATALHA)


func ir_explicacao_vitoria() -> void:
	_trocar(CENA_EXPLICACAO_VITORIA)


func ir_final() -> void:
	_trocar(CENA_FINAL)


func _trocar(caminho: String) -> void:
	get_tree().change_scene_to_file(caminho)

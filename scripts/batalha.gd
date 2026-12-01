extends Node2D

## Fase de esquiva da batalha (6 s). Aplica as defesas do turno e checa fim de turno/jogo.

const DURACAO_TURNO := 6.0

@onready var player: CharacterBody2D = $Battle/Player
@onready var spawner: Node2D = $Battle/Spawner
@onready var rotulo_hp: Label = $UI/TextoHP
@onready var rotulo_boss: Label = $UI/TextoBoss
@onready var rotulo_equacao: Label = $UI/Equacao
@onready var rotulo_tempo: Label = $UI/Tempo
@onready var timer_turno: Timer = $TimerTurno

var _encerrando: bool = false


func _ready() -> void:
	GameState.registrar_inicio_esquiva()
	GameState.aplicar_cura_turno()
	player.global_position = GameState.pos_player_batalha
	player.set_velocidade(GameState.velocidade_player_atual())

	spawner.projetil_acertou_jogador.connect(_on_player_atingido)
	spawner.iniciar(
		GameState.quantidade_projeteis_atual(),
		GameState.dano_projetil_atual(),
		player,
		$Battle
	)

	timer_turno.wait_time = DURACAO_TURNO
	timer_turno.start()
	_atualizar_hud()


func _process(_delta: float) -> void:
	if _encerrando:
		return
	GameState.pos_player_batalha = player.global_position
	rotulo_tempo.text = "%.1fs" % maxf(timer_turno.time_left, 0.0)


func _atualizar_hud() -> void:
	rotulo_hp.text = "HP: %d" % GameState.vida_jogador
	rotulo_boss.text = "BOSS: %d%%" % GameState.calc.vida_boss()
	rotulo_equacao.text = GameState.calc.texto()


func _on_player_atingido(dano: int) -> void:
	if _encerrando:
		return
	var vida_antes := GameState.vida_jogador
	GameState.aplicar_dano(dano)
	GameState.registrar_dano_esquiva(vida_antes - GameState.vida_jogador)
	_atualizar_hud()
	if GameState.vida_jogador <= 0:
		_encerrando = true
		timer_turno.stop()
		GameState.venceu = false
		GameState.ir_final()


func _on_timer_turno_timeout() -> void:
	if _encerrando or GameState.vida_jogador <= 0:
		return
	_encerrando = true
	GameState.registrar_fim_esquiva()
	if GameState.calc.concluir_turno():
		GameState.venceu = true
		GameState.ir_explicacao_vitoria()
	else:
		GameState.ir_escolha()

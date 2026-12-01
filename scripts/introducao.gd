extends Node2D

## Mapa da Introdução: tutorial, conversa com os 4 Axionautas e saída automática ao boss.

const MapaRota := preload("res://scripts/logic/mapa_rota.gd")
const TOTAL_NPCS := 4

@onready var player: CharacterBody2D = $Player
@onready var dialogo_box: CanvasLayer = $DialogoBox
@onready var rotulo_objetivo: Label = $HUD/Objetivo
@onready var saida_boss: Area2D = $SaidaBoss

var _npcs_proximos: Array[Node] = []
var _npc_em_conversa: Node = null
var _conversados: Dictionary = {}
var _sequencia_iniciada: bool = false
var _aguardando_inicio_caminhada: bool = false
var _sequencia_saida_ativa: bool = false
var _transicao_executada: bool = false


func _ready() -> void:
	for npc in _lista_npcs():
		npc.jogador_aproximou.connect(_on_npc_aproximou)
		npc.jogador_afastou.connect(_on_npc_afastou)
	dialogo_box.fechou.connect(_on_dialogo_fechou)
	player.caminho_automatico_concluido.connect(_on_player_caminho_automatico_concluido)
	_atualizar_hud()
	_abrir_tutorial()


func _lista_npcs() -> Array[Node]:
	return [$NpcMult, $NpcDivi, $NpcSub, $NpcAdi]


func _abrir_tutorial() -> void:
	player.pode_mover = false
	dialogo_box.abrir(PackedStringArray([
		"Bem-vindo ao Axionautas! Use WASD ou as setas para andar e Space para falar.",
		"Converse com os quatro Axionautas para entender como eles ajudam na batalha."
	]))


func _unhandled_input(event: InputEvent) -> void:
	if _sequencia_iniciada or dialogo_box.esta_aberto():
		return
	var npc := _npc_alvo()
	if npc == null:
		return
	if not _quer_interagir(event):
		return
	get_viewport().set_input_as_handled()
	player.pode_mover = false
	_npc_em_conversa = npc
	dialogo_box.abrir(npc.falas, npc.retrato)


func _quer_interagir(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_accept"):
		return true
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E


func _on_npc_aproximou(npc: Node) -> void:
	if _sequencia_iniciada:
		npc.dica.visible = false
		return
	if not _npcs_proximos.has(npc):
		_npcs_proximos.append(npc)


func _on_npc_afastou(npc: Node) -> void:
	_npcs_proximos.erase(npc)


func _npc_alvo() -> Node:
	if _npcs_proximos.is_empty():
		return null
	var melhor: Node = null
	var melhor_dist := INF
	for npc in _npcs_proximos:
		var nao_conversado := not _conversados.has(npc.id_npc)
		var melhor_nao_conversado := melhor != null and not _conversados.has(melhor.id_npc)
		var dist := player.global_position.distance_squared_to(npc.global_position)
		if melhor == null:
			melhor = npc
			melhor_dist = dist
		elif nao_conversado and not melhor_nao_conversado:
			melhor = npc
			melhor_dist = dist
		elif nao_conversado == melhor_nao_conversado and dist < melhor_dist:
			melhor = npc
			melhor_dist = dist
	return melhor


func _on_dialogo_fechou() -> void:
	if _aguardando_inicio_caminhada:
		_aguardando_inicio_caminhada = false
		_iniciar_caminhada_para_saida()
		return

	if _npc_em_conversa != null:
		_npc_em_conversa.marcar_conversado()
		_conversados[_npc_em_conversa.id_npc] = true
		_npc_em_conversa = null
		_atualizar_hud()

		if not _sequencia_iniciada and _conversados.size() >= TOTAL_NPCS:
			_sequencia_iniciada = true
			_aguardando_inicio_caminhada = true
			player.pode_mover = false
			_esconder_dicas_npcs()
			dialogo_box.abrir(PackedStringArray([
				"Na batalha, escolha uma operação para resolver a equação. As outras três viram defesa!"
			]))
			return

	if not _sequencia_iniciada:
		player.pode_mover = true


func _esconder_dicas_npcs() -> void:
	for npc in _lista_npcs():
		npc.dica.visible = false


func _iniciar_caminhada_para_saida() -> void:
	if _sequencia_saida_ativa or _transicao_executada:
		return
	_sequencia_saida_ativa = true
	player.pode_mover = false
	rotulo_objetivo.text = "Indo para a sala do chefe..."

	var obstaculos := _coletar_obstaculos()
	var rota := MapaRota.calcular_caminho(
		player.global_position,
		saida_boss.global_position,
		obstaculos
	)
	if rota.is_empty():
		rota.assign([saida_boss.global_position - Vector2(8, 8)])
	player.iniciar_rota_automatica(rota)


func _coletar_obstaculos() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for filho in $Paredes.get_children():
		if filho is CollisionShape2D and filho.shape is RectangleShape2D:
			var tam: Vector2 = filho.shape.size
			rects.append(Rect2(filho.global_position - tam * 0.5, tam))
	for npc in _lista_npcs():
		var col := npc.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if col != null and col.shape is RectangleShape2D:
			var tam: Vector2 = col.shape.size
			rects.append(Rect2(col.global_position - tam * 0.5, tam))
	return rects


func _on_saida_boss_body_entered(body: Node2D) -> void:
	if body != player or not _sequencia_saida_ativa or _transicao_executada:
		return
	_concluir_transicao_boss()


func _on_player_caminho_automatico_concluido() -> void:
	if not _sequencia_saida_ativa or _transicao_executada:
		return
	if saida_boss.overlaps_body(player) or player.global_position.distance_to(saida_boss.global_position - Vector2(8, 8)) <= 12.0:
		_concluir_transicao_boss()


func _concluir_transicao_boss() -> void:
	if _transicao_executada:
		return
	_transicao_executada = true
	player.parar_rota_automatica()
	GameState.introducao_concluida = true
	GameState.ir_escolha()


func _atualizar_hud() -> void:
	rotulo_objetivo.text = "Converse com os Axionautas: %d/%d" % [_conversados.size(), TOTAL_NPCS]

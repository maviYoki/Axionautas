extends CharacterBody2D

## Movimentação do jogador no mapa e na arena de batalha.

signal caminho_automatico_concluido

const DISTANCIA_CHEGADA := 2.5

@export var speed: float = 80.0
@export var pode_mover: bool = true

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var _pontos_rota: Array[Vector2] = []
var _em_rota_automatica: bool = false


func set_velocidade(nova_velocidade: float) -> void:
	speed = nova_velocidade


func iniciar_rota_automatica(pontos: Array[Vector2]) -> void:
	_pontos_rota = pontos.duplicate()
	_em_rota_automatica = not _pontos_rota.is_empty()
	if not _em_rota_automatica:
		velocity = Vector2.ZERO
		animated_sprite_2d.stop()
		caminho_automatico_concluido.emit()


func parar_rota_automatica() -> void:
	_em_rota_automatica = false
	_pontos_rota.clear()
	velocity = Vector2.ZERO
	animated_sprite_2d.stop()


func esta_em_rota_automatica() -> bool:
	return _em_rota_automatica


func _physics_process(delta: float) -> void:
	if _em_rota_automatica:
		_mover_na_rota(delta)
		return

	if not pode_mover:
		velocity = Vector2.ZERO
		animated_sprite_2d.stop()
		return

	var direcao := Vector2.ZERO
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		direcao.x -= 1.0
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		direcao.x += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		direcao.y -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		direcao.y += 1.0

	if direcao == Vector2.ZERO:
		velocity = Vector2.ZERO
		animated_sprite_2d.stop()
		return

	velocity = direcao.normalized() * speed
	_tocar_animacao(direcao)
	move_and_slide()


func _mover_na_rota(delta: float) -> void:
	while not _pontos_rota.is_empty() and global_position.distance_to(_pontos_rota[0]) <= 0.1:
		_pontos_rota.pop_front()

	if _pontos_rota.is_empty():
		_em_rota_automatica = false
		velocity = Vector2.ZERO
		animated_sprite_2d.stop()
		caminho_automatico_concluido.emit()
		return

	var diferenca := _pontos_rota[0] - global_position
	var distancia := diferenca.length()
	var direcao := diferenca / distancia
	var passo_max := speed * delta
	if delta > 0.0 and distancia <= passo_max:
		velocity = diferenca / delta
		_pontos_rota.pop_front()
	else:
		velocity = direcao * speed
	_tocar_animacao(direcao)
	move_and_slide()

	if _pontos_rota.is_empty() and global_position.distance_to(global_position) == 0.0:
		pass


func _tocar_animacao(direcao: Vector2) -> void:
	if absf(direcao.x) >= absf(direcao.y):
		animated_sprite_2d.play("walk_left" if direcao.x < 0.0 else "walk_right")
	else:
		animated_sprite_2d.play("walk_up" if direcao.y < 0.0 else "walk_down")

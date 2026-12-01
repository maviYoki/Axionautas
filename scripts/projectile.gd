extends Area2D

## Projétil disparado na batalha. Pode seguir o jogador e causa dano ao encostar.

signal acertou_jogador(dano: int)

@export var speedProjetil: float = 120.0
@export var dano: int = 10
@export var perseguir_jogador: bool = true
@export var taxa_curva: float = 1.5

var direction: Vector2 = Vector2.DOWN
var alvo: Node2D = null


func _ready() -> void:
	z_index = -1
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if perseguir_jogador and is_instance_valid(alvo):
		var desejado := (alvo.global_position + Vector2(8, 8) - global_position).normalized()
		if desejado != Vector2.ZERO:
			var angulo_diff := direction.angle_to(desejado)
			var passo := clampf(angulo_diff, -taxa_curva * delta, taxa_curva * delta)
			direction = direction.rotated(passo).normalized()

	position += direction * speedProjetil * delta


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		acertou_jogador.emit(dano)
		queue_free()
	else:
		# Parede comum (camada 1) destrói o projétil, como no GDevelop.
		queue_free()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

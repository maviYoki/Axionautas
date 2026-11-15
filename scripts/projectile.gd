extends Area2D

# Velocidade para teste
@export var speedProjetil : float = 100.0
var direction : Vector2 = Vector2.DOWN

func _physics_process(delta: float) -> void:
	# Move o projétil na direção definida multiplicando pelo delta
	position += direction * speedProjetil * delta
	# para a velocidade ser a mesma independente do FPS

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

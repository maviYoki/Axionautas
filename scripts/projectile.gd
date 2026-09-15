extends CharacterBody2D

@export var speed = 30

# Controle do projétil para saber se ele já iniciou (inicia parado)
var started = false

func _physics_process(delta: float) -> void:
	
	# Espera o personagem se mover
	if Input.is_action_pressed("ui_left") || Input.is_action_pressed("ui_right") || Input.is_action_pressed("ui_up") || Input.is_action_pressed("ui_down") || Input.is_key_pressed(KEY_A) || Input.is_key_pressed(KEY_D) || Input.is_key_pressed(KEY_W) || Input.is_key_pressed(KEY_S):
		started = true
	
	if started:
		# O projetil só andará pela vertical (y)
		velocity.x = 0
		velocity.y = speed
		
		# Movimenta e verifica se o projetil bateu
		var collision = move_and_collide(velocity * delta)
		
		# Se sim `queue_free` remove o projetil
		if collision:
			queue_free()
		
		# Verifica se o projetil saiu da parte inferior da tela
		if global_position.y > get_viewport_rect().size.y:
			queue_free()

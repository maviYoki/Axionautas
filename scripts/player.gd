extends CharacterBody2D
@onready var animated_sprite_2d = $AnimatedSprite2D

@export var speed = 100

func _physics_process(delta: float) -> void:
	
	velocity.x = 0
	velocity.y = 0
	
	# Também reconhece a tecla A para esquerda
	if Input.is_action_pressed("ui_left") || Input.is_key_pressed(KEY_A):
		velocity.x -= speed
		animated_sprite_2d.play("walk_left")
	
	# Também reconhece a tecla D para direita
	if Input.is_action_pressed("ui_right") || Input.is_key_pressed(KEY_D):
		velocity.x += speed
		animated_sprite_2d.play("walk_right")
	
	# Também reconhece a tecla W para cima
	if Input.is_action_pressed("ui_up") || Input.is_key_pressed(KEY_W):
		velocity.y -= speed
		animated_sprite_2d.play("walk_up")
	
	# Também reconhece a tecla S para baixo
	if Input.is_action_pressed("ui_down") || Input.is_key_pressed(KEY_S):
		velocity.y += speed
		animated_sprite_2d.play("walk_down")
	
	# Para a animação do personagem
	if velocity.x == 0 && velocity.y == 0:
		animated_sprite_2d.stop()
		
	move_and_collide(velocity * delta)

extends CharacterBody2D
@onready var animated_sprite_2d = $AnimatedSprite2D

@export var speed = 100

func _physics_process(delta: float) -> void:
	
	velocity.x = 0
	velocity.y = 0
	
	if Input.is_action_pressed("ui_left"):
		velocity.x -= speed
		animated_sprite_2d.play("walk_left")
		
	if Input.is_action_pressed("ui_right"):
		velocity.x += speed
		animated_sprite_2d.play("walk_right")
	
	if Input.is_action_pressed("ui_up"):
		velocity.y -= speed
		animated_sprite_2d.play("walk_up")
	
	if Input.is_action_pressed("ui_down"):
		velocity.y += speed
		animated_sprite_2d.play("walk_down")
		
	move_and_collide(velocity * delta)

extends CharacterBody2D

## Mostra o chefão. Aceita uma lista de quadros individuais ou uma spritesheet única.

@export var quadros_lista: Array[Texture2D] = []
@export var textura: Texture2D
@export var quadros: int = 1
@export var fps: float = 3.33

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	var animacoes := SpriteFrames.new()
	animacoes.add_animation("idle")
	animacoes.set_animation_loop("idle", true)
	animacoes.set_animation_speed("idle", fps)

	if not quadros_lista.is_empty():
		for frame_tex in quadros_lista:
			if frame_tex != null:
				animacoes.add_frame("idle", frame_tex)
	elif textura != null:
		var n := maxi(quadros, 1)
		var largura := textura.get_width() / float(n)
		var altura := float(textura.get_height())
		for i in n:
			var pedaco := AtlasTexture.new()
			pedaco.atlas = textura
			pedaco.region = Rect2(i * largura, 0, largura, altura)
			animacoes.add_frame("idle", pedaco)
	else:
		return

	sprite.sprite_frames = animacoes
	sprite.play("idle")

extends CharacterBody2D

## Mostra o chefão. A textura e a quantidade de quadros ficam no Inspector.
## Com 1 quadro, usa a imagem inteira. Com 4, corta a imagem em 4 colunas.

@export var textura: Texture2D
@export var quadros: int = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	if textura == null:
		return
	var animacoes := SpriteFrames.new()
	animacoes.add_animation("idle")
	animacoes.set_animation_loop("idle", true)
	animacoes.set_animation_speed("idle", 6.0)
	var n := maxi(quadros, 1)
	var largura := textura.get_width() / float(n)
	var altura := float(textura.get_height())
	for i in n:
		var pedaco := AtlasTexture.new()
		pedaco.atlas = textura
		pedaco.region = Rect2(i * largura, 0, largura, altura)
		animacoes.add_frame("idle", pedaco)
	sprite.sprite_frames = animacoes
	sprite.play("idle")

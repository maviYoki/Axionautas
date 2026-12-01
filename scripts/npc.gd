extends StaticBody2D

## Personagem-operação no mapa da Introdução.

signal jogador_aproximou(npc: Node)
signal jogador_afastou(npc: Node)

@export var id_npc: String = ""
@export var sprite_frames: SpriteFrames
@export var retrato: Texture2D
@export var falas: PackedStringArray = PackedStringArray()

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dica: Label = $Dica

var conversado: bool = false


func _ready() -> void:
	if sprite_frames != null:
		sprite.sprite_frames = sprite_frames
		if sprite_frames.has_animation("idle"):
			sprite.play("idle")


func marcar_conversado() -> void:
	conversado = true
	_atualizar_dica()


func _atualizar_dica() -> void:
	dica.text = "OK" if conversado else "E"


func _on_zona_interacao_body_entered(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		_atualizar_dica()
		dica.visible = true
		jogador_aproximou.emit(self)


func _on_zona_interacao_body_exited(body: Node2D) -> void:
	if body.name == "Player" or body is CharacterBody2D:
		dica.visible = false
		jogador_afastou.emit(self)

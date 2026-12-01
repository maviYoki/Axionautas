extends CanvasLayer

## Caixa de falas reutilizável. Space ou E mostra a próxima frase.

signal fechou

@onready var rotulo: Label = $Fundo/Painel/Texto
@onready var retrato_rect: TextureRect = $Fundo/Retrato

var _falas: PackedStringArray = PackedStringArray()
var _indice: int = 0


func _ready() -> void:
	visible = false


func esta_aberto() -> bool:
	return visible


func abrir(falas: PackedStringArray, retrato: Texture2D = null) -> void:
	_falas = falas
	_indice = 0
	if retrato != null:
		retrato_rect.texture = retrato
		retrato_rect.visible = true
	else:
		retrato_rect.texture = null
		retrato_rect.visible = false
	visible = true
	_mostrar()


func _mostrar() -> void:
	if _indice < _falas.size():
		rotulo.text = _falas[_indice]


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not _quer_avancar(event):
		return
	get_viewport().set_input_as_handled()
	_indice += 1
	if _indice >= _falas.size():
		visible = false
		retrato_rect.visible = false
		fechou.emit()
	else:
		_mostrar()


func _quer_avancar(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_accept"):
		return true
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E

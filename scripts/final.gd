extends Control

## Volta ao menu com Space. Os textos de vitória e derrota entram depois.


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		GameState.ir_menu()

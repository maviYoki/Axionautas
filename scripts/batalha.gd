extends Node2D

## Cena provisória. As ondas e o HUD entram numa etapa seguinte.


func _on_seguir_pressed() -> void:
	GameState.venceu = true
	GameState.ir_final()

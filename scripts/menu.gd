extends Control

## Menu principal: começa o jogo ou fecha.


func _on_novo_jogo_pressed() -> void:
	GameState.reiniciar()
	GameState.ir_introducao()


func _on_sair_pressed() -> void:
	get_tree().quit()

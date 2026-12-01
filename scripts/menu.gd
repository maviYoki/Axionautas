extends Control

## Menu principal: exibe os personagens, inicia o jogo ou fecha.


func _ready() -> void:
	$NovoJogo.grab_focus()


func _on_novo_jogo_pressed() -> void:
	GameState.reiniciar()
	GameState.ir_introducao()


func _on_sair_pressed() -> void:
	get_tree().quit()

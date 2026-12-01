extends Control

## Tela final: mostra vitória (com créditos) ou derrota e volta ao menu com Space.

@onready var rotulo_resultado: Label = $Resultado
@onready var rotulo_mensagem: Label = $Mensagem
@onready var painel_creditos: TextureRect = $PainelCreditos
@onready var rotulo_dev: Label = $Desenvolvedores


func _ready() -> void:
	if GameState.venceu:
		rotulo_resultado.text = "Parabéns você venceu!!"
		rotulo_mensagem.text = "Obrigada por jogar\ne lembre-se que\n'Matemática não é um\nbicho de sete cabeças'."
		painel_creditos.visible = true
		rotulo_dev.visible = true
	else:
		rotulo_resultado.text = "Não desista, continue ;-;"
		rotulo_mensagem.text = "Pressione a tecla Space para\nvoltar ao menu."
		painel_creditos.visible = false
		rotulo_dev.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		GameState.ir_menu()

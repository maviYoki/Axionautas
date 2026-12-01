extends Control

## Tela explicativa pós-vitória: mostra o resumo real da batalha antes do final.

const TEMPO_ESPERA_INICIAL := 0.35
const VELOCIDADE_ROLAGEM := 90.0

@onready var rotulo_resumo: Label = $Painel/Scroll/Resumo
@onready var scroll: ScrollContainer = $Painel/Scroll
@onready var botao_continuar: Button = $BotaoContinuar

var _avancou: bool = false
var _pode_continuar: bool = false


func _ready() -> void:
	rotulo_resumo.text = GameState.gerar_texto_vitoria()
	await get_tree().create_timer(TEMPO_ESPERA_INICIAL).timeout
	if not is_inside_tree():
		return
	_pode_continuar = true
	botao_continuar.grab_focus()


func _process(delta: float) -> void:
	var dir := 0.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		dir += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		dir -= 1.0
	if dir != 0.0:
		scroll.scroll_vertical = maxi(0, scroll.scroll_vertical + int(round(dir * VELOCIDADE_ROLAGEM * delta)))


func _unhandled_input(event: InputEvent) -> void:
	if not _pode_continuar or _avancou:
		return
	if event.is_action_pressed("ui_accept") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_continuar()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		_continuar()


func _on_botao_continuar_pressed() -> void:
	if not _pode_continuar:
		return
	_continuar()


func _continuar() -> void:
	if _avancou:
		return
	_avancou = true
	GameState.ir_final()

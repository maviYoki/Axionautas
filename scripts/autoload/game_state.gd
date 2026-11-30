extends Node

## Estado compartilhado e troca de cenas.
## Menu → Introdução → Escolha ⇄ Batalha → Final → Menu

const CENA_MENU := "res://scenes/menu.tscn"
const CENA_INTRODUCAO := "res://scenes/introducao.tscn"
const CENA_ESCOLHA := "res://scenes/escolha.tscn"
const CENA_BATALHA := "res://scenes/batalha.tscn"
const CENA_FINAL := "res://scenes/final.tscn"

const VIDA_MAX := 100

var vida_jogador: int = VIDA_MAX
var venceu: bool = false


func reiniciar() -> void:
	vida_jogador = VIDA_MAX
	venceu = false


func ir_menu() -> void:
	_trocar(CENA_MENU)


func ir_introducao() -> void:
	_trocar(CENA_INTRODUCAO)


func ir_escolha() -> void:
	_trocar(CENA_ESCOLHA)


func ir_batalha() -> void:
	_trocar(CENA_BATALHA)


func ir_final() -> void:
	_trocar(CENA_FINAL)


func _trocar(caminho: String) -> void:
	get_tree().change_scene_to_file(caminho)

extends Node2D

## Gerador de ondas circulares de projéteis na batalha.

signal projetil_acertou_jogador(dano: int)

@export var cena_projetil: PackedScene
@export var quantidade: int = 24
@export var ondas: int = 2
@export var intervalo_ondas: float = 2.0
@export var perseguir_alvo: bool = true
@export var iniciar_automatico: bool = true

var _dano_atual: int = 10
var _alvo: Node2D = null
var _container: Node = null
var _ondas_restantes: int = 0
var _qtd_por_onda: int = 4
var _timer_onda: Timer = null


func _ready() -> void:
	if iniciar_automatico and _container == null:
		iniciar(quantidade, _dano_atual, get_parent().get_node_or_null("Player"), get_parent())


func iniciar(qtd_total: int, dano_turno: int, alvo_node: Node2D, container: Node) -> void:
	quantidade = maxi(qtd_total, 1)
	_dano_atual = dano_turno
	_alvo = alvo_node
	_container = container if container != null else get_tree().current_scene
	_ondas_restantes = maxi(ondas, 1)
	_qtd_por_onda = maxi(int(ceil(float(quantidade) / float(_ondas_restantes))), 1)

	_disparar_proxima_onda()
	if _ondas_restantes > 0:
		_criar_timer()


func _criar_timer() -> void:
	if _timer_onda != null:
		_timer_onda.queue_free()
	_timer_onda = Timer.new()
	_timer_onda.wait_time = intervalo_ondas
	_timer_onda.one_shot = false
	_timer_onda.timeout.connect(_disparar_proxima_onda)
	add_child(_timer_onda)
	_timer_onda.start()


func _disparar_proxima_onda() -> void:
	if _ondas_restantes <= 0:
		if _timer_onda != null:
			_timer_onda.stop()
		return
	_ondas_restantes -= 1
	_criar_anel(_qtd_por_onda)
	if _ondas_restantes <= 0 and _timer_onda != null:
		_timer_onda.stop()


func _criar_anel(qtd: int) -> void:
	if cena_projetil == null:
		push_warning("caminho do projetil não definido")
		return

	var espaco_angulo := TAU / float(qtd)
	var angulo_inicial := randf() * TAU
	var destino := _container if _container != null else get_tree().current_scene

	for i in range(qtd):
		var projectile := cena_projetil.instantiate()
		projectile.global_position = global_position
		projectile.direction = Vector2.RIGHT.rotated(angulo_inicial + float(i) * espaco_angulo)
		projectile.dano = _dano_atual
		projectile.perseguir_jogador = perseguir_alvo
		projectile.alvo = _alvo
		if projectile.has_signal("acertou_jogador"):
			projectile.acertou_jogador.connect(_on_projetil_acertou)
		destino.add_child.call_deferred(projectile)


func _on_projetil_acertou(dano: int) -> void:
	projetil_acertou_jogador.emit(dano)

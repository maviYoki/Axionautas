extends Node2D

# caminho da cena do projetil e está como export para que possamos trocar
# diretamente no Inspector, sem necessidade de mexer diretamente no código
@export var cena_projetil: PackedScene

# cria uma variavel que também aparece no Inspector
@export var quantidade: int = 12

func _ready() -> void:
	# essa função é chamada uma vez automaticamente (será usada apenas para teste)

	_criar_anel()
	# chama função que cria os projéteis
	
func _criar_anel() -> void:
	# esta função irá criar os projeteis ao redor do spawner	
	if cena_projetil == null:
		push_warning("caminho do projetil não definido")
		# condição para evitar erros, condição de teste/aviso
		return
	
	var espaco_angulo = TAU / quantidade
	# TAU = 360 graus em radiano (já que o spawner é circular)
	# divide pela quantidade pra ter o espaço/angulo entre cada projétil
	
	for i in range(quantidade):
		var projectile = cena_projetil.instantiate()
		# cria uma cena do projetil
		
		projectile.global_position = global_position
		# coloca o projetil na mesma posição do spawner em relação a cena de batalha
		
		projectile.direction = Vector2.RIGHT.rotated(i * espaco_angulo)
		# define a direção do voo do projétil
		# pega o resultado de espaco_angulo e multiplica pra dar o angulo de disparo
		
		get_tree().current_scene.add_child.call_deferred(projectile)
		# coloca o projétil como filho da cena raiz, mas sem ser filho de spawner
		# call_deferred adicionado pois o pai estava montando outras coisas
		# e tentar criar os projéteis sobrecarregou ele

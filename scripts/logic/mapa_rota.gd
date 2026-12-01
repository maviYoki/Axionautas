extends RefCounted

## Calcula caminho livre de obstáculos no mapa 2D usando AStarGrid2D.

const PASSO_GRADE := 2
const LARGURA_MAPA := 256
const ALTURA_MAPA := 240
const MARGEM_PADRAO := 1.5
const MARGEM_MINIMA := 0.1


static func calcular_caminho(
	pos_inicial: Vector2,
	centro_destino: Vector2,
	obstaculos: Array[Rect2],
	offset_colisor: Vector2 = Vector2(8, 8),
	meia_caixa: Vector2 = Vector2(6, 6)
) -> Array[Vector2]:
	var rota := _tentar_com_margem(
		pos_inicial, centro_destino, obstaculos, offset_colisor, meia_caixa, MARGEM_PADRAO, true
	)
	if not rota.is_empty():
		return rota
	return _tentar_com_margem(
		pos_inicial, centro_destino, obstaculos, offset_colisor, meia_caixa, MARGEM_MINIMA, false
	)


static func _tentar_com_margem(
	pos_inicial: Vector2,
	centro_destino: Vector2,
	obstaculos: Array[Rect2],
	offset_colisor: Vector2,
	meia_caixa: Vector2,
	margem: float,
	permitir_diagonais: bool
) -> Array[Vector2]:
	var cols := int(LARGURA_MAPA / PASSO_GRADE)
	var rows := int(ALTURA_MAPA / PASSO_GRADE)
	var grade := AStarGrid2D.new()
	grade.region = Rect2i(0, 0, cols, rows)
	grade.cell_size = Vector2(PASSO_GRADE, PASSO_GRADE)
	grade.diagonal_mode = (
		AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		if permitir_diagonais
		else AStarGrid2D.DIAGONAL_MODE_NEVER
	)
	grade.update()

	var raio := meia_caixa + Vector2(margem, margem)
	for gx in range(cols):
		for gy in range(rows):
			var centro := Vector2(gx * PASSO_GRADE, gy * PASSO_GRADE)
			var celula := Vector2i(gx, gy)
			if not _centro_livre(centro, raio, obstaculos):
				grade.set_point_solid(celula, true)
			else:
				grade.set_point_weight_scale(celula, _peso_terreno(centro))

	var centro_ini := pos_inicial + offset_colisor
	var caixa_real := meia_caixa - Vector2(0.05, 0.05)
	var cel_ini := _celula_livre_mais_proxima(grade, centro_ini, cols, rows, obstaculos, caixa_real)
	var cel_fim := _celula_livre_mais_proxima(grade, centro_destino, cols, rows, obstaculos, caixa_real)
	if cel_ini.x < 0 or cel_fim.x < 0:
		return []

	var caminho_bruto := grade.get_point_path(cel_ini, cel_fim)
	if caminho_bruto.is_empty():
		return []

	var pontos: Array[Vector2] = []
	for p in caminho_bruto:
		pontos.append(p - offset_colisor)

	var simplificado := _simplificar_colineares(pontos)
	var pos_final := centro_destino - offset_colisor
	if simplificado.is_empty() or simplificado[-1].distance_to(pos_final) > 1.0:
		simplificado.append(pos_final)
	return simplificado


static func _centro_livre(centro: Vector2, raio: Vector2, obstaculos: Array[Rect2]) -> bool:
	if centro.x - raio.x < 0.0 or centro.x + raio.x > float(LARGURA_MAPA):
		return false
	if centro.y - raio.y < 0.0 or centro.y + raio.y > float(ALTURA_MAPA):
		return false
	var caixa := Rect2(centro - raio, raio * 2.0)
	for obs in obstaculos:
		if caixa.intersects(obs):
			return false
	return true


static func _peso_terreno(centro: Vector2) -> float:
	# Prioriza o corredor amarelo inferior para seguir o caminho até a saída.
	if centro.x >= 140.0 and centro.x <= 164.0 and centro.y >= 176.0:
		return 0.5
	# Evita barranco marrom lateral/inferior quando houver caminho na grama.
	if centro.x < 38.0 or (centro.x < 126.0 and centro.y > 176.0):
		return 12.0
	return 1.0


static func _celula_livre_mais_proxima(
	grade: AStarGrid2D,
	centro: Vector2,
	cols: int,
	rows: int,
	obstaculos: Array[Rect2],
	caixa_real: Vector2
) -> Vector2i:
	var base := Vector2i(
		clampi(int(round(centro.x / float(PASSO_GRADE))), 0, cols - 1),
		clampi(int(round(centro.y / float(PASSO_GRADE))), 0, rows - 1)
	)
	if not grade.is_point_solid(base):
		return base

	var melhor := Vector2i(-1, -1)
	var melhor_dist := INF
	for r in range(1, 5):
		for dx in range(-r, r + 1):
			for dy in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r:
					continue
				var cx := base.x + dx
				var cy := base.y + dy
				if cx < 0 or cx >= cols or cy < 0 or cy >= rows:
					continue
				var c := Vector2i(cx, cy)
				if grade.is_point_solid(c):
					continue
				var pos_c := Vector2(cx * PASSO_GRADE, cy * PASSO_GRADE)
				if not _caminho_direto_livre(centro, pos_c, caixa_real, obstaculos):
					continue
				var d := pos_c.distance_squared_to(centro)
				if d < melhor_dist:
					melhor_dist = d
					melhor = c
		if melhor.x >= 0:
			return melhor
	return Vector2i(-1, -1)


static func _caminho_direto_livre(
	de: Vector2,
	para: Vector2,
	raio: Vector2,
	obstaculos: Array[Rect2]
) -> bool:
	var dist := de.distance_to(para)
	var passos := maxi(int(ceil(dist / 2.0)), 1)
	for i in range(1, passos + 1):
		var ponto := de.lerp(para, float(i) / float(passos))
		if not _centro_livre(ponto, raio, obstaculos):
			return false
	return true


static func _simplificar_colineares(pontos: Array[Vector2]) -> Array[Vector2]:
	if pontos.size() <= 2:
		return pontos
	var resultado: Array[Vector2] = [pontos[0]]
	for i in range(1, pontos.size() - 1):
		var d1 := (pontos[i] - resultado[-1]).normalized()
		var d2 := (pontos[i + 1] - pontos[i]).normalized()
		if d1.dot(d2) < 0.999:
			resultado.append(pontos[i])
	resultado.append(pontos[-1])
	return resultado

extends RefCounted

## Monta o texto explicativo da vitória com base apenas no que ocorreu na batalha.


static func impacto_jogada(
	op: String,
	valor_n: int,
	a_antes: int,
	b_antes: int,
	passos_antes: int,
	vida_boss_antes: int,
	a_depois: int,
	b_depois: int,
	passos_depois: int,
	vida_boss_depois: int,
	resolvida: bool
) -> String:
	if resolvida:
		match op:
			TurnBasedCalc.OP_DIV:
				return "Dividiu os 2 lados por %d e isolou o x! Boss: %d%% -> 0%%." % [valor_n, vida_boss_antes]
			TurnBasedCalc.OP_SUB:
				return "Subtraiu %d dos 2 lados e isolou o x! Boss: %d%% -> 0%%." % [valor_n, vida_boss_antes]
			TurnBasedCalc.OP_ADI:
				return "Somou %d nos 2 lados e isolou o x! Boss: %d%% -> 0%%." % [valor_n, vida_boss_antes]
			_:
				return "Multiplicou os 2 lados por %d e isolou o x! Boss: %d%% -> 0%%." % [valor_n, vida_boss_antes]

	if passos_depois < passos_antes:
		if b_antes != 0 and b_depois == 0:
			var sinal_op := "−" if op == TurnBasedCalc.OP_SUB else "+"
			var sinal_b := "+" if b_antes > 0 else "−"
			return "%s%d nos 2 lados anulou o %s%d e deixou %dx. Boss: %d%% -> %d%%." % [
				sinal_op, valor_n, sinal_b, absi(b_antes), a_depois, vida_boss_antes, vida_boss_depois
			]
		if a_antes != 1 and a_depois == 1:
			return "Dividiu os 2 lados por %d: %dx virou x! Boss: %d%% -> %d%%." % [
				valor_n, a_antes, vida_boss_antes, vida_boss_depois
			]
		return "Reduziu um passo nos 2 lados! Boss: %d%% -> %d%%." % [vida_boss_antes, vida_boss_depois]

	if passos_depois > passos_antes:
		if op == TurnBasedCalc.OP_MUL:
			return "×%d nos 2 lados criou %dx em vez de x. Boss: %d%% -> %d%%." % [
				valor_n, a_depois, vida_boss_antes, vida_boss_depois
			]
		return "Não havia termo solto, então criou um novo. Boss: %d%% -> %d%%." % [
			vida_boss_antes, vida_boss_depois
		]

	if op == TurnBasedCalc.OP_ADI and b_antes > 0:
		return "Para anular +%d, use −%d (operação oposta). Boss: %d%%." % [
			b_antes, b_antes, vida_boss_depois
		]
	if op == TurnBasedCalc.OP_SUB and b_antes < 0:
		return "Para anular −%d, use +%d (operação oposta). Boss: %d%%." % [
			absi(b_antes), absi(b_antes), vida_boss_depois
		]
	if op == TurnBasedCalc.OP_MUL:
		return "Multiplicar aumentou todos os termos (use ÷). Boss: %d%%." % vida_boss_depois

	return "Aplicou nos 2 lados; faltam %d passo(s). Boss: %d%%." % [
		passos_depois, vida_boss_depois
	]


static func texto_explicacao(
	equacao_inicial: String,
	equacao_final: String,
	historico: Array[Dictionary],
	vida_restante: int,
	vida_max: int
) -> String:
	var linhas: PackedStringArray = PackedStringArray()
	var total_turnos := historico.size()
	var certeiras := 0
	var esquivas := 0
	var total_hits := 0
	var total_dano := 0
	var total_cura := 0
	var usos_defesa := {
		"adi": 0,
		"sub": 0,
		"mul": 0,
		"div": 0,
	}

	for item in historico:
		if bool(item.get("certeira", false)):
			certeiras += 1
		if bool(item.get("entrou_esquiva", false)):
			esquivas += 1
			total_hits += int(item.get("acertos_sofridos", 0))
			total_dano += int(item.get("dano_sofrido", 0))
			total_cura += int(item.get("cura_aplicada", 0))
			var op := String(item.get("operacao", ""))
			for chave in usos_defesa.keys():
				if chave != op:
					usos_defesa[chave] = int(usos_defesa[chave]) + 1

	linhas.append("Equação: %s -> %s" % [equacao_inicial, equacao_final])
	linhas.append("Turnos: %d (%d jogada(s) certeira(s))" % [total_turnos, certeiras])
	linhas.append("")
	linhas.append("Ações na equação:")
	for item in historico:
		var num := int(item.get("turno", 0))
		var op_txt := String(item.get("operacao_label", ""))
		var antes := String(item.get("equacao_antes", ""))
		var depois := String(item.get("equacao_depois", ""))
		var marca := "certeira" if bool(item.get("certeira", false)) else "alongou a conta"
		if int(item.get("boss_hp_depois", 100)) == 0 and not bool(item.get("entrou_esquiva", false)):
			marca = "derrotou o boss"
		linhas.append("%d) %s: %s -> %s (%s)" % [num, op_txt, antes, depois, marca])

	linhas.append("")
	if esquivas == 0:
		linhas.append("Defesas e esquiva: não houve fase de esquiva.")
	else:
		linhas.append("Defesas e esquiva (%d turno(s)):" % esquivas)
		for item in historico:
			if not bool(item.get("entrou_esquiva", false)):
				continue
			var num := int(item.get("turno", 0))
			var hits := int(item.get("acertos_sofridos", 0))
			var dano := int(item.get("dano_sofrido", 0))
			var defesas_txt := _descrever_defesas_turno(item)
			linhas.append("T%d: %s" % [num, defesas_txt])
			linhas.append("  Esquiva: %d acerto(s), -%d HP" % [hits, dano])

	linhas.append("")
	linhas.append("Resumo final:")
	if total_cura > 0:
		linhas.append("- Adição recuperou %d de HP." % total_cura)
	elif int(usos_defesa["adi"]) > 0:
		linhas.append("- Adição ficou de defesa, mas seu HP já estava em %d." % vida_max)
	if int(usos_defesa["sub"]) > 0:
		linhas.append("- Subtração reduziu dano de %d para %d em %d turno(s)." % [
			Effect.DANO_BASE, Effect.DANO_COM_SUBTRACAO, int(usos_defesa["sub"])
		])
	if int(usos_defesa["mul"]) > 0:
		linhas.append("- Multiplicação dobrou velocidade (%d -> %d) em %d turno(s)." % [
			Effect.VELOCIDADE_BASE, Effect.VELOCIDADE_COM_MULTIPLICACAO, int(usos_defesa["mul"])
		])
	if int(usos_defesa["div"]) > 0:
		linhas.append("- Divisão reduziu projéteis (%d -> %d) em %d turno(s)." % [
			Effect.PROJETEIS_BASE, Effect.PROJETEIS_COM_DIVISAO, int(usos_defesa["div"])
		])
	if esquivas > 0:
		linhas.append("- Dano sofrido na esquiva: %d (%d acerto(s))." % [total_dano, total_hits])
	var fim_sem_esquiva := (
		not historico.is_empty() and not bool(historico[-1].get("entrou_esquiva", false))
	)
	if fim_sem_esquiva:
		linhas.append("- HP restante: %d/%d. Boss chegou a 0%% sem nova esquiva." % [vida_restante, vida_max])
	else:
		linhas.append("- HP restante: %d/%d. Boss chegou a 0%%." % [vida_restante, vida_max])

	return "\n".join(linhas)


static func _descrever_defesas_turno(item: Dictionary) -> String:
	var op := String(item.get("operacao", ""))
	var partes: PackedStringArray = PackedStringArray()
	if op != TurnBasedCalc.OP_ADI:
		var cura := int(item.get("cura_aplicada", 0))
		partes.append("Adi(+%d HP)" % cura)
	if op != TurnBasedCalc.OP_SUB:
		partes.append("Sub(dano %d)" % int(item.get("dano_por_projetil", Effect.DANO_COM_SUBTRACAO)))
	if op != TurnBasedCalc.OP_MUL:
		partes.append("Mul(vel %d)" % int(item.get("velocidade_usada", Effect.VELOCIDADE_COM_MULTIPLICACAO)))
	if op != TurnBasedCalc.OP_DIV:
		partes.append("Div(%d proj)" % int(item.get("projeteis_turno", Effect.PROJETEIS_COM_DIVISAO)))
	return ", ".join(partes)

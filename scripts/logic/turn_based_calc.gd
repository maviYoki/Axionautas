class_name TurnBasedCalc
extends RefCounted

## Equação a·x + b = c. A conta fica aqui, sem nó de cena.

const EQUACOES_POR_BATALHA := 1

const OP_DIV := "div"
const OP_MUL := "mul"
const OP_SUB := "sub"
const OP_ADI := "adi"

var a: int = 1
var b: int = 0
var c: int = 0
var passos_iniciais: int = 1
var resolvidas: int = 0


func gerar() -> void:
	var opcoes: Array[int] = [2, 3, 4, 5]
	a = opcoes[randi() % opcoes.size()]
	var k := randi_range(1, 4)
	var x := randi_range(2, 9)
	b = a * k
	c = a * x + b
	passos_iniciais = passos_restantes()


func texto() -> String:
	var esquerda := "x" if a == 1 else "%dx" % a
	if b > 0:
		esquerda += " + %d" % b
	elif b < 0:
		esquerda += " − %d" % absi(b)
	return "%s = %d" % [esquerda, c]


func n_da_operacao(op: String) -> int:
	if op == OP_ADI or op == OP_SUB:
		if b == 0:
			return 1
		return absi(b)
	if a == 1:
		return 2
	return a


func pode_aplicar(op: String) -> bool:
	if op != OP_DIV:
		return true
	var n := n_da_operacao(op)
	if n == 0:
		return false
	return a % n == 0 and b % n == 0 and c % n == 0


func aplicar(op: String) -> void:
	if not pode_aplicar(op):
		return
	var n := n_da_operacao(op)
	match op:
		OP_ADI:
			b += n
			c += n
		OP_SUB:
			b -= n
			c -= n
		OP_MUL:
			a *= n
			b *= n
			c *= n
		OP_DIV:
			a = int(float(a) / float(n))
			b = int(float(b) / float(n))
			c = int(float(c) / float(n))


func esta_resolvida() -> bool:
	return a == 1 and b == 0


func passos_restantes() -> int:
	return (1 if a != 1 else 0) + (1 if b != 0 else 0)


func vida_boss() -> int:
	if passos_iniciais <= 0:
		return 0
	var vida := int(100.0 * float(passos_restantes()) / float(passos_iniciais))
	return clampi(vida, 0, 100)


## Chamado no fim da esquiva. true quando a batalha inteira acabou.
func concluir_turno() -> bool:
	if not esta_resolvida():
		return false
	resolvidas += 1
	if resolvidas >= EQUACOES_POR_BATALHA:
		return true
	gerar()
	return false

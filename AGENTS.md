# Axionautas — contexto e especificação (leia ANTES de qualquer tarefa)

Jogo educativo 2D pixel art (viewport 256x240). Combate por turnos em que o jogador
resolve equações do 1º grau. TCC de Engenharia de Software.
Godot 4.7, GDScript, GL Compatibility, exportação Web (HTML5). Público: 10–14 anos.
A usuária é iniciante: comentários em português, simples e curtos.

## Regras de trabalho
- Siga as ETAPAS pedidas no prompt, na ordem, e faça `git add -A && git commit -m "..."` ao fim de CADA etapa
  (somente na branch atual; nunca push, nunca mexer em outras branches).
- Se a cota acabar ou algo travar: deixe o projeto abrindo sem erros, atualize docs/STATUS.md
  (etapas concluídas / pendentes / bugs conhecidos) e pare.
- Não explique longamente. Termine com: arquivos alterados + como testar (máx. 5 passos).
- GDScript tipado; arquivos e cenas em snake_case; textos do jogo em português do Brasil.
- Nunca coloque caminho de imagem/som dentro da lógica: use @export / propriedades no Inspector.
  Se a arte ainda não existir, use ColorRect/Label como placeholder.
- NUNCA crie arte, sons ou paletas. Só use os arquivos que estão em sprites/.
- Matemática e regras ficam em scripts sem nós (extends RefCounted), separados da UI.
- Constantes ajustáveis no topo dos scripts (vida, dano, tempos, quantidades).
- Não invente APIs da Godot 4.7; se não tiver certeza, avise em vez de chutar.
- Ao mudar algo relevante, atualize docs/ (ARQUITETURA, COMO-TESTAR, DECISOES, ASSETS, CHANGELOG-MIGRACAO),
  curtos (máx. 25 linhas cada). Sem testes automáticos (GUT) por causa do prazo: registrar em DECISOES.md.
- Não use o addon ClickDev (deve ser removido do projeto).

## Fluxo de telas
Menu → Introdução → Escolha ⇄ Batalha → Final → Menu
- Menu: "Novo Jogo" e "Sair".
- Introdução (RF02–RF05): mapa explorável com os 4 personagens-operação; é aqui que rola a explicação.
- Escolha: mostra a equação e 4 botões de operação (÷ × − +). O jogador escolhe 1.
- Batalha: 6 s de esquiva de projéteis; depois volta para Escolha. Termina quando a equação é resolvida
  (vitória) ou a vida chega a 0 (derrota).
- Final: vitória ou derrota; Space volta ao Menu.

## Lógica da equação — scripts/logic/turn_based_calc.gd (RefCounted, sem nós)
- Equação a·x + b = c, inteiros. Gerar com a ∈ {2,3,4,5}, b = a·k (k de 1 a 4), x de 2 a 9, c = a·x + b.
  Assim a divisão por `a` é sempre exata no primeiro passo. Ex.: 2x + 6 = 14.
- Resolvida quando a == 1 e b == 0 (vira "x = número").
- Texto exibido: "2x + 6 = 14", "x − 1 = 7" (b negativo mostra −), "2x = 8" (b zero some), "x + 3 = 7".
- Cada turno o jogador escolhe 1 operação; ela vale para OS DOIS LADOS da equação:
  - + e −: n = |b| (se b == 0, n = 1).
  - × e ÷: n = a (se a == 1, n = 2).
  - ÷ só é permitido se a, b e c forem todos divisíveis por n; senão o botão fica desabilitado (cinza).
  - Os botões mostram a operação com o número: "+ 6", "− 6", "× 2", "÷ 2".
- Jogada errada é permitida (equação continua verdadeira, só mais comprida).
- passos_restantes = (a != 1 ? 1 : 0) + (b != 0 ? 1 : 0).
  Jogada "certeira" = a que diminui passos_restantes.
- Vida do boss (0 a 100) = 100 × passos_restantes / passos_iniciais. Resolvida = boss derrotado.
- Constante EQUACOES_POR_BATALHA = 1 (ajustável).
- Métodos sugeridos: gerar(), texto(), aplicar(op), n_da_operacao(op), pode_aplicar(op),
  esta_resolvida(), passos_restantes(), vida_boss().

## Defesas (as 3 operações NÃO escolhidas no turno valem durante a Batalha daquele turno)
Valores base: vida do jogador 100 · dano do projétil 10 · velocidade do jogador 80 · projéteis por turno 12.
- Adição (não escolhida): recupera 20 de vida (máx. 100), aplicado ao começar a Batalha.
- Subtração: dano do projétil 10 → 5.
- Multiplicação: velocidade do jogador 80 → 160.
- Divisão: projéteis do turno 12 → 6.
Classe `Effect` (Resource) em scripts/logic/effect.gd com os 4 efeitos, definidos em código.

## Batalha (aproveitar player.gd, projectile.gd, spawner.gd e battle.tscn já existentes)
- Duração 6 s (Timer). Projéteis do turno divididos em ondas (ex.: 3 ondas a cada 2 s), cada onda em
  círculo a partir do boss, com ângulo inicial aleatório. Tudo ajustável por constantes.
- Projétil que encosta no jogador causa dano (valor do turno) e some. Vida ≤ 0 → Final (derrota).
- HUD: "HP: n" do jogador, barra ou texto de vida do boss, equação acima do boss.
- Ao fim dos 6 s: se a equação estiver resolvida → Final (vitória); senão → Escolha.
- Boss: sprite animado (4 frames) em sprites/boss/, com @export para trocar.

## Escolha (layout do protótipo dos slides)
- Equação grande no topo; 4 personagens em fila no meio; caixa de texto embaixo (feedback curto como
  "Boa! Caminho certo." / "Hmm, a equação ficou mais comprida."); 4 botões embaixo (Divi, Multi, Subt, Adi).
- Ao clicar: aplica a operação, mostra o feedback por ~1 s, aplica as defesas e vai para a Batalha.
- Estado compartilhado em scripts/autoload/game_state.gd (autoload "GameState"): vida_jogador,
  calculadora atual, defesas do turno, troca de cenas e reiniciar().

## Introdução (mapa)
- Fundo sprites/fundos/mapa_inicial.webp (256x240). Jogador (player.tscn) começa em (113, 1).
- Colisões: bordas da tela + obstáculos visíveis do mapa (árvores, lago, terra), conforme a imagem.
- 4 NPCs parados: Multiplicação (184,140), Divisão (60,101), Subtração (73,84), Adição (42,97).
  Usar sprites de sprites/personagens_mapa/ (16x16). Colocar @export para trocar a arte.
- Aproximar-se de um NPC e apertar E ou Space abre uma caixa de diálogo reutilizável (cena própria).
- Diálogo inicial automático (tutorial, RF02):
  1) "Bem-vindo ao Axionautas! Use WASD ou as setas para andar e Space para falar."
  2) "Converse com os quatro Axionautas para entender como eles ajudam na batalha."
- Falas dos NPCs:
  - Adição: "Sou a Adição! Se eu NÃO for sua escolha no turno, eu recupero 20 da sua vida."
  - Subtração: "Sou a Subtração! Se eu NÃO for sua escolha, os projéteis causam menos dano."
  - Multiplicação: "Sou a Multiplicação! Se eu NÃO for sua escolha, você fica mais rápido para desviar."
  - Divisão: "Sou a Divisão! Se eu NÃO for sua escolha, aparecem menos projéteis."
- Depois de falar com os 4: mensagem "Na batalha, escolha uma operação para resolver a equação. As outras três
  viram defesa!" e a cena segue para Escolha.

## Final
- Vitória: título "Parabéns você venceu!!" + "Obrigada por jogar e lembre-se que 'Matemática não é um bicho de
  sete cabeças'." + créditos "Código: Duda, Mavi · Arte: Thiago · Documentação: Camila, Pedro".
- Derrota: "Não desista, continue ;-;" + "Pressione Space para voltar ao menu."

## Estrutura de pastas
scripts/logic/ (turn_based_calc.gd, effect.gd) · scripts/autoload/game_state.gd · scripts/ (player, projectile, spawner, boss, npc, ...)
scenes/ (menu, introducao, escolha, batalha, final, dialogo_box, player, boss, npc, projectile) · docs/ · sprites/
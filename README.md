# Axionautas

Jogo educativo 2D em pixel art desenvolvido com **Godot 4.7**, que ensina a resolução de **equações do 1º grau** (`a·x + b = c`) por meio de um sistema de combate por turnos. Destinado a alunos de 10 a 14 anos, foi desenvolvido como Trabalho de Conclusão de Curso (TCC) de Engenharia de Software.

## Índice

- [Sobre o jogo](#sobre-o-jogo)
- [Como jogar](#como-jogar)
- [Tecnologias](#tecnologias)
- [Arquitetura](#arquitetura)
- [Estrutura de pastas](#estrutura-de-pastas)
- [Rodando localmente](#rodando-localmente)
- [Deploy (GitHub + Netlify)](#deploy-github--netlify)
- [Créditos e equipe de desenvolvimento](#créditos-e-equipe-de-desenvolvimento)
- [Direitos autorais](#direitos-autorais)

## Sobre o jogo

Em Axionautas (versão DEMO), cada um dos quatro personagens, representa uma operação matemática: adição, subtração, multiplicação e divisão.

O jogador explora um mapa, conversa com os quatro personagens e, em seguida, enfrenta um chefão cuja vida é reduzida por meio da resolução passo a passo de uma equação do 1º grau.

A cada turno, o jogador escolhe uma das quatro operações matemáticas para aplicar aos dois lados da equação. Ao resolver corretamente a etapa, avança na batalha. As três operações não escolhidas concedem efeitos defensivos durante a fase de esquiva daquele turno: cura, redução de dano, aumento de velocidade ou redução da quantidade de projéteis.

A batalha termina quando a equação é resolvida, chegando ao formato `x = número` (vitória), ou quando a vida do jogador chega a zero (derrota).

## Como jogar

**Fluxo de telas:** Menu → Introdução → Escolha ⇄ Batalha → Explicação da vitória → Final → Menu.

1. No **Menu**, inicie um novo jogo.
2. Na **Introdução**, converse com os quatro Axionautas, cada um representando uma operação matemática, e siga até a saída que leva ao chefão.
3. Na tela de **Escolha**, observe a equação atual e selecione uma das quatro operações.
4. Na **Batalha**, sobreviva durante aproximadamente 6 segundos, desviando dos projéteis. Os efeitos defensivos das operações não escolhidas são aplicados durante esse turno.
5. Repita o processo até resolver a equação e derrotar o chefão.

**Controles:**
- **Setas direcionais ou WASD:** movimentar o personagem.
- **Espaço ou E:** confirmar ações e avançar diálogos.

## Tecnologias

- [Godot Engine 4.7](https://godotengine.org/) — engine utilizada no desenvolvimento do jogo.
- **GDScript** — linguagem de programação utilizada na implementação.
- **GL Compatibility** — renderizador utilizado no projeto.
- **Exportação Web (HTML5/WebAssembly)** — formato de exportação utilizado para disponibilizar o jogo em navegadores.
- **Pixel art própria** — artes desenvolvidas por integrante da equipe.
- [Kenney Fonts](https://kenney.nl/assets?q=fonts) — fontes tipográficas utilizadas no projeto.

## Arquitetura

O projeto separa as regras do jogo (lógica matemática) da apresentação (cenas e interface), permitindo organizar as responsabilidades e facilitar a manutenção e os ajustes nas regras.

| Camada | Local | Responsabilidade |
|---|---|---|
| Estado global | `scripts/autoload/game_state.gd` (`GameState`, autoload) | Gerenciamento da vida, equação atual, defesas do turno, histórico da partida e troca de cenas. |
| Lógica da equação | `scripts/logic/turn_based_calc.gd` (`RefCounted`) | Geração e resolução da equação `a·x + b = c`, sem dependência de nós de cena. |
| Efeitos de defesa | `scripts/logic/effect.gd` (`Resource`) | Definição dos quatro efeitos: cura, redução de dano, velocidade e quantidade de projéteis. |
| Apoio | `scripts/logic/mapa_rota.gd`, `scripts/logic/resumo_batalha.gd` | Gerenciamento da rota automática do mapa (`AStarGrid2D`) e resumo pós-batalha. |
| Entidades e interface | `scripts/player.gd`, `npc.gd`, `boss.gd`, `spawner.gd`, `projectile.gd`, `dialogo_box.gd` | Implementação do jogador, NPCs, chefão, geração de projéteis e caixa de diálogo. |
| Cenas | `scenes/*.tscn` | Organização das telas do jogo, incluindo menu, introdução, escolha, batalha e final. |

A separação da lógica matemática em scripts que não dependem diretamente de nós de cena (`RefCounted` e `Resource`) permite ajustar as regras do jogo sem precisar modificar diretamente os elementos visuais.

## Estrutura de pastas

```text
projeto-matematica/
├── scenes/        # Telas e cenas do jogo (.tscn)
├── scripts/
│   ├── autoload/  # Estado global (GameState)
│   └── logic/     # Regras do jogo (equação, efeitos, rota e resumo)
├── sprites/       # Artes em pixel art do jogo
├── fonts/         # Fontes tipográficas
└── project.godot  # Configuração do projeto Godot
```

## Rodando localmente

### Requisitos

- Godot Engine 4.7 (versão Standard, sem necessidade da versão .NET).

### Passos

1. Instale o [Godot 4.7](https://godotengine.org/download).
2. Clone o repositório:

   ```bash
   git clone [URL_DO_REPOSITORIO]
   ```

3. Abra o Godot.
4. Selecione a opção **Importar** e localize a pasta do projeto clonado.
5. Selecione o arquivo `project.godot`.
6. Pressione **F5** para executar o jogo.

A cena inicial configurada é `scenes/menu.tscn`.

## Deploy (GitHub + Netlify)

O jogo é disponibilizado na Web por meio de uma versão exportada em HTML5, gerada pelo editor do Godot.
disponível em: [Axionautas.Netlify](https://axionautas.netlify.app/)


## Créditos e equipe de desenvolvimento

### Equipe de desenvolvimento

- **Júlia Eduarda Barbosa** — Game Design e Idealização do Projeto ([GitHub](https://github.com/EddyZard)).
- **Maria Vitória Borburema Possidonio** — Programação e Arquitetura de Software ([GitHub](https://github.com/maviYoki)).
- **Thiago Henrique de Andrade Mendes** — Sprites e Animação ([GitHub](https://github.com/Thiago707)).
- **Camila Peixe Muniz Gonçalves** — Documentação Científica ([GitHub](https://github.com/camilamuniz)).
- **Pedro Gabriel Moreira** — Documentação Científica ([GitHub](https://github.com/PedroGabrielMoreiraTech)).

### Autoria das artes

As artes originais do jogo, incluindo os sprites e as animações, são de autoria de **Thiago Henrique de Andrade Mendes**, integrante da equipe de desenvolvimento.

### Recursos de terceiros

Os demais recursos visuais e narrativos foram desenvolvidos pela equipe, exceto os recursos externos identificados abaixo.

- **Fontes tipográficas:** [Kenney Fonts](https://kenney.nl/assets?q=fonts), incluindo *Kenney Pixel* e *Kenney Mini Square*, disponibilizadas sob a licença [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/).

## Direitos autorais

© 2026 Equipe Axionautas. Todos os direitos reservados, respeitados os direitos dos respectivos autores sobre suas contribuições.

Este projeto foi desenvolvido para fins acadêmicos como Trabalho de Conclusão de Curso de Engenharia de Software.

A disponibilização pública deste repositório tem finalidade de apresentação, consulta e avaliação acadêmica. A publicação não representa concessão de licença ou autorização geral para reutilização, modificação, redistribuição ou exploração comercial do código-fonte e dos materiais originais produzidos pela equipe.

Os direitos sobre os materiais de terceiros permanecem sujeitos às respectivas licenças e condições de utilização.

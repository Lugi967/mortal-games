# Manual de combate — Degustador da Noite

35 movimentos disponíveis para os dois personagens e um especial exclusivo do Degustador. Frente e trás são relativos ao oponente. Segure a direção/modificador e pressione o ataque. Pulo deve estar no ar para executar variantes aéreas.

## Comandos

| Ação | P1 | P2 | Xbox |
| --- | --- | --- | --- |
| Socos SL / SM / SP | F / T / Y | J / U / I | X / Y / RB |
| Chutes CL / CM / CP | G / V / B | K / O / ; | B / LB / RT |
| Pular | W | ↑ | A |
| Defender | H | L | LT |
| Técnica | Q | M | Direcional ↑ |
| Correr | Shift + direção | . + direção | LS pressionado + direção |
| Agarrar | E | N | RS pressionado |

Xbox: o mapeamento foi ampliado para seis ataques. **LT agora defende; RT dá chute pesado.** Menu pausa; Menu e depois X abre os golpes. View escolhe personagens. No manual, direcional navega, A testa e B fecha.

F2 abre a lista de golpes. TESTAR reinicia o treino com CPU desligada e executa o movimento, mantendo os personagens escolhidos.

## Regras de impacto

Golpes pesados e giratórios arremessam mais longe; uppercut lança para cima; rasteira e deslizamento derrubam; agarrões ignoram defesa e exigem proximidade. Agarrão aéreo exige dois lutadores no ar. Defesa agachada bloqueia baixos, mas perde para descendentes. Alvo no chão em recuperação não toma golpes. No ar, há limite de três acertos antes do pouso para evitar combos infinitos.

Dano, preparação, período ativo, recuperação, alcance e impulso são dados independentes por golpe. Cada execução acerta no máximo uma vez. Impulso é velocidade inicial em pixels/s, não distância garantida; limites da arena e gravidade continuam ativos. Não há cancelamentos avançados nesta versão.

## Desenhos

24 novas poses-chave (12 por personagem), geradas com ImageGen integrado a partir dos modelos recebidos e dos sprites de guarda. Quatro atlas transparentes em `assets/fighters/*/*-atlas-v1.png`. Poses afins compartilham desenhos, com preparação, duração, alcance e impacto próprios; **não são 35 animações completas quadro a quadro**. Os PNGs originais são preservados. Os prompts integrais estão em `assets/fighters/degustador/MOVES-PROMPTS.md` e `assets/fighters/doug-xbox/MOVES-PROMPTS.md`.


## Golpes básicos

| Movimento | Comando | Dano | Preparação / ativo / recuperação (s) | Impulso X / Y | Pose |
| --- | --- | --- | --- | --- | --- |
| Soco leve | SL | 8 | 0.12 / 0.14 / 0.12 | 420 / 0 | punch |
| Soco médio | SM | 12 | 0.17 / 0.15 / 0.19 | 650 / -100 | punch |
| Soco pesado | SP | 18 | 0.24 / 0.17 / 0.28 | 1050 / -300 | punch |
| Chute leve | CL | 13 | 0.12 / 0.25 / 0.18 | 460 / 0 | kick |
| Chute médio | CM | 17 | 0.20 / 0.18 / 0.25 | 760 / -170 | kick |
| Chute pesado | CP | 23 | 0.29 / 0.18 / 0.33 | 1150 / -340 | spin |
| Soco agachado | ↓ + SL | 7 | 0.10 / 0.14 / 0.17 | 370 / 0 | low_punch |
| Chute agachado | ↓ + CL | 9 | 0.13 / 0.17 / 0.21 | 460 / 0 | sweep |
| Soco ascendente · Uppercut | ↓ + SP | 21 | 0.22 / 0.22 / 0.34 | 480 / -860 | uppercut |
| Rasteira | ↓ + CP | 15 | 0.24 / 0.19 / 0.30 | 740 / -120 | sweep |
| Cotovelada | Técnica + SL | 13 | 0.14 / 0.15 / 0.23 | 660 / -70 | elbow |
| Joelhada | Técnica + CL | 15 | 0.18 / 0.18 / 0.25 | 560 / -330 | knee |
| Soco giratório | Técnica + SM | 19 | 0.26 / 0.20 / 0.31 | 1050 / -250 | elbow |
| Chute giratório | Técnica + CM | 22 | 0.28 / 0.22 / 0.34 | 1150 / -320 | spin |

## Golpes aéreos

| Movimento | Comando | Dano | Preparação / ativo / recuperação (s) | Impulso X / Y | Pose |
| --- | --- | --- | --- | --- | --- |
| Pulo + Soco leve | Pulo + SL | 9 | 0.10 / 0.18 / 0.15 | 440 / 100 | air_punch |
| Pulo + Soco pesado | Pulo + SP | 18 | 0.19 / 0.20 / 0.27 | 850 / 260 | air_punch |
| Pulo + Chute | Pulo + CL | 14 | 0.13 / 0.22 / 0.18 | 650 / 120 | air_kick |
| Pulo + Chute giratório | Pulo + CM | 20 | 0.22 / 0.25 / 0.26 | 1000 / -150 | spin |
| Pulo + Chute descendente | Pulo + CP | 22 | 0.19 / 0.24 / 0.30 | 850 / 540 | descend |
| Pulo + Soco descendente | Pulo + ↓ + SM | 19 | 0.19 / 0.23 / 0.27 | 760 / 490 | air_punch |
| Pulo + Joelhada | Pulo + Técnica + CL | 16 | 0.14 / 0.21 / 0.23 | 670 / 160 | knee |
| Pulo para frente + Chute | Pulo + Frente + CL | 16 | 0.15 / 0.22 / 0.22 | 840 / 100 | air_kick |
| Pulo para trás + Chute | Pulo + Trás + CL | 13 | 0.13 / 0.21 / 0.20 | 600 / 80 | air_kick |
| Pulo + Agarrão aéreo | Pulo + Agarrar | 24 | 0.17 / 0.16 / 0.38 | 950 / 650 | grab |

## Golpes direcionais

| Movimento | Comando | Dano | Preparação / ativo / recuperação (s) | Impulso X / Y | Pose |
| --- | --- | --- | --- | --- | --- |
| Frente + Soco | Frente + SL | 12 | 0.17 / 0.17 / 0.22 | 700 / -100 | punch |
| Frente + Chute | Frente + CL | 17 | 0.20 / 0.20 / 0.25 | 900 / -200 | kick |
| Trás + Soco | Trás + SL | 12 | 0.15 / 0.18 / 0.22 | 620 / -80 | elbow |
| Trás + Chute | Trás + CL | 17 | 0.22 / 0.21 / 0.27 | 820 / -160 | spin |
| Baixo + Soco | ↓ + SM | 11 | 0.15 / 0.16 / 0.21 | 530 / -150 | low_punch |
| Baixo + Chute | ↓ + CM | 12 | 0.18 / 0.18 / 0.24 | 620 / 0 | sweep |
| Corrida + Soco | Correr + Frente + SL | 17 | 0.19 / 0.20 / 0.27 | 1000 / -250 | punch |
| Corrida + Chute | Correr + Frente + CL | 21 | 0.23 / 0.22 / 0.30 | 1120 / -320 | air_kick |
| Corrida + Ombro | Correr + Frente + SP | 24 | 0.27 / 0.24 / 0.36 | 1300 / -390 | shoulder |
| Avanço + Agarrão | Agarrar (avança) | 24 | 0.18 / 0.17 / 0.40 | 1200 / -520 | grab |
| Deslizamento + Chute | ↓ + Frente + CP | 18 | 0.20 / 0.24 / 0.34 | 970 / -140 | slide |

## Especiais do Degustador

| Habilidade | Xbox | Teclado P1 | Teclado P2 | Custo | Dano |
| --- | --- | --- | --- | --- | --- |
| Andar atirando | ↓ e depois → ou ← | S e depois D ou A | ↓ e depois → ou ← | 25% | Três balas, 20 cada |

O tiro usa baixo e depois direita/esquerda em sequência, com até 0,45 s entre os passos. É possível andar durante a rajada; segurar o comando não repete a cobrança.

É necessário ter pelo menos 25% de barra e estar livre para agir. Cada rajada desconta 25 pontos percentuais, mesmo se errar ou for interrompida. Defesa reduz o dano. Dano de habilidade não recarrega a barra; somente golpes normais dão energia. O gancho e seu comando foram removidos.

No F2, role até **04 · ESPECIAIS DO DEGUSTADOR** e escolha TESTAR. A demonstração fornece exatamente o custo, desconta-o e executa a habilidade sem CPU; partidas normais continuam começando com barra vazia.

## Cena de vitória

Quando o Degustador vence, o Onix preto chega, ele entra e vai embora dirigindo; o nome do vencedor aparece em dourado. F2 → **05 · VITÓRIA DO DEGUSTADOR → TESTAR VITÓRIA** reproduz a cena completa. R ou A no Xbox inicia revanche, Tab/View volta à seleção. A animação de nocaute do derrotado continua até ficar deitado.

## Espada de energia do Doug Xbox

Pressione **RS** para invocar ou desligar. Teclado: **Z em P1** ou **vírgula em P2**. A invocação dura 0,5 s, com seis desenhos mantidos em duplas a 24 fps. Doug precisa ter energia e estar livre no chão; um golpe recebido durante a formação interrompe a invocação.

A habilidade consome **10 pontos percentuais de barra por segundo**, desde a ativação, e desliga automaticamente em zero. Sem custo fixo adicional. Quando equipada, os golpes causam **10% a mais**: soco leve 8 → 8,8; pesado 18 → 19,8. O bônus é calculado no impacto; desligar antes de acertar devolve o dano normal. Golpes armados, inclusive bloqueados, não recuperam habilidade. A defesa continua reduzindo o dano a 12%.

Doug tem poses com espada para guarda, caminhada, corte, agachamento e salto. Dor, defesa, tontura e queda conservam suas reações; nocaute e fim da partida desligam a arma. Pausa, fichas, seleção e F2 congelam o consumo. E/N ainda executam agarrão no teclado; RS é reservado à espada quando o personagem é Doug.

F2 → **04B · ESPADA DE ENERGIA DO DOUG → TESTAR** inicia Doug contra Degustador, sem CPU e com 100% de barra para experimentar a invocação e os ataques.
## Vitória do Doug Xbox

Quando Doug vence, ele anda para longe do oponente, faz aparecer uma cadeira gamer e uma TV, senta e puxa um controle de videogame. Após cerca de 4,4 segundos fica sentado jogando até a revanche ou a seleção. O nome do vencedor permanece em dourado; a espada é desligada ao terminar a luta. A sequência funciona como P1 ou P2, espelhada conforme o lado do adversário. O derrotado termina sua queda normalmente.

F2 → **06 · VITÓRIA DO DOUG XBOX → TESTAR VITÓRIA** permite assistir à sequência. P/Menu pausa; R/A inicia revanche e Tab/View volta à seleção, removendo a cadeira e a TV.
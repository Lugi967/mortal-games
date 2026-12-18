# Mortal Games — Degustador da Noite

**Hatsune Neves** é o sétimo lutador, ao lado do SuperKid. Disponível para P1, P2 e CPU, ajusta os óculos na seleção e entra com luzes de palco e um equalizador. A versão base usa os 35 comandos comuns, com poses compartilhadas entre variações, e interage com os barris. Os poderes da ficha ainda não estão ativos. A cena fica em `scenes/hatsune_neves.tscn`, a arte em `assets/fighters/hatsune-neves/` e o teste em `tests/hatsune_neves_test.gd`.

**SuperKid** ocupa o sexto espaço da seleção, à direita do botão aleatório. Pode jogar como P1, P2 ou CPU. A versão de dois braços tem os 35 comandos comuns, com desenhos compartilhados entre variações, e pode pegar, carregar e arremessar barris. As habilidades especiais ainda estão em aberto. A cena fica em `scenes/superkid.tscn`, as 12 folhas em `assets/fighters/superkid/` e o ícone escolhido em `assets/menus/superkid.png`. O teste está em `tests/superkid_test.gd`.

**Entrada do Enzo Games:** uma almôndega gigante cai de fora do céu, acelera com rotação, rastro comprido, riscos de velocidade, fragmentos e sombra crescente. Ao atingir o chão, racha, provoca um tremor breve e explode em molho de tomate. O molho abre e revela o Enzo, que se levanta para a guarda antes da luta. Funciona para P1, P2 e dois Enzos simultâneos, junto das entradas do Degustador e do Doug. Pausa e consulta de golpes congelam a sequência; Enter/A pula, R repete na revanche. Não causa dano nem adiciona habilidades. Arte e prompt: `assets/fighters/enzo-games/ENTRY-PROMPT.md`; teste: `tests/enzo_entry_test.gd`.

**Enzo Games:** quarto personagem disponível para P1, P2, duelo local e CPU. Forma base com 48 quadros de guarda, caminhada, salto, agachamento, defesa e oito sequências de ataques físicos. Altura de guarda de **339 px**, igual à do Degustador. Os comandos normais compartilham essas sequências conforme o tipo de golpe; reações de dano e queda usam 24 desenhos próprios, com dor na cabeça, barriga e pernas, queda, nocaute e recuperação. Ícone com macarronada, molho e borda laranja. Forma especial ativada por RS (Z em P1, vírgula em P2), com transição de raios e aura dourada contínua. Consome 2% da barra por segundo. Transformado, X (F em P1, J em P2) lança almôndegas bloqueáveis de 25 dano. Golpes na base carregam energia; forma ativa não recarrega. F2 permite testar. Prompts em assets/fighters/enzo-games/POWER-PROMPTS.md. Cena: `scenes/enzo_games.tscn`; arte: `assets/fighters/enzo-games/`; teste: `tests/enzo_test.gd`.

**Muro de blocos do Doug Xbox:** Xbox **↓, ↓, B** (dois toques separados em baixo e chute leve, com até 0,45 s entre etapas). Teclado: P1 **S, S, G**; P2 **↓, ↓, K**. Custa **25% de barra** e exige estar no chão e livre. Doug estende o braço para criar um muro de terra com grama, que sobe bloco por bloco à sua frente e dura **3 segundos desde o primeiro bloco**. Barra golpes e projéteis que o atravessariam e impede a passagem do adversário; permite saltar por cima. Doug recupera o movimento após a criação. Pausa congela a duração e revanche limpa o escudo. Demonstração em **F2 → Muro de blocos**. Desenho e animação feitos no Godot usando as poses do Doug; teste: `tests/block_wall_test.gd`.

**Bomba de ponto do Degustador:** Xbox **A + Y juntos**. Teclado: P1 **W + T**, P2 **↑ + U**. Requer estar no chão, livre e ter **25% de barra**. Arremessa uma bomba para a frente que fica no chão por **2 segundos** e explode, causando **40 de dano** em área curta. Permite defesa e derruba ao acertar. O Degustador volta a se mover enquanto a bomba está armada. Pausa congela o pavio; revanche limpa as bombas. Demonstração em **F2 → Bomba de ponto**.

**Efeitos de acerto em estilo de quadrinhos:** explosões curtas em creme/dourado com contorno de tinta, traços direcionais e faíscas; golpes fortes maiores, defesa azul, cortes cianos para espada, fragmentos metálicos para barris e migalhas douradas para Pancada de Forno. Efeitos acompanham câmera e zoom, respeitam pausa/revanche, continuam brevemente no nocaute e têm limite de 24 impactos simultâneos. Desenhados em Godot, sem arquivos de textura novos. Código: `scripts/hit_effects.gd`; teste: `tests/hit_effects_test.gd`.

**Fluidez aplicada também ao Doug Xbox e ao Homem Pão:** 68 quadros novos para cada um, com caminhada/partida/frenagem, soco/chute leves, socos/chutes no ar, técnicas aéreas e salto para trás em oito poses. Os três lutadores compartilham cadência ágil, tolerância de comando de 120 ms, impulso aéreo e encerramento da colisão ao pousar. Guarda, reações, barris, entradas e especiais mantêm suas animações. O Doug equipado continua usando as artes próprias da espada. Referências, prompts e arquivos: `assets/fighters/RIVALS-FLUIDITY-PROMPTS.md`; testes: `tests/rival_motion_test.gd`.

Degustador com 40 novos desenhos para socos/chutes aéreos, golpes descendentes, joelhada, giratório e recuo com salto. Preparação, acerto e recuperação acompanham a colisão; ataques preservam o impulso no ar e terminam ao pousar. Recuo com oito quadros mantém a guarda voltada ao adversário, continua brevemente ao soltar a direção e absorve o pouso antes de voltar à guarda. No Xbox: A + direção para trás; no teclado P1: W + direção para trás (A/D conforme o lado). Comandos aéreos aceitam os mesmos 120 ms de tolerância no fim da recuperação. Artes e prompts: `assets/fighters/degustador/AIR-MOTION-PROMPTS.md`; teste: `tests/degustador_air_test.gd`.

Degustador com 28 novos quadros de caminhada, partida/frenagem, soco e chute leves. Preparação, extensão e recuperação acompanham as colisões. Soco leve em 280 ms e chute leve em 380 ms, mais 20 ms entre golpes; comandos nos últimos 120 ms da recuperação ficam preparados para o próximo ataque. Defesa, salto, dano, especial e barris cancelam o comando pendente. Artes e prompts: `assets/fighters/degustador/FLUIDITY-PROMPTS.md`; testes: `tests/degustador_fluidity_test.gd`.

[Repositório oficial](https://github.com/Lugi967/mortal-games) · [Baixar a versão mais recente](https://github.com/Lugi967/mortal-games/archive/refs/heads/main.zip) · [Como contribuir](CONTRIBUTING.md)

Contribuições públicas por fork e PR são bem-vindas. Por decisão do proprietário, PRs prontos e sem conflito são incorporados automaticamente em `main`, sem revisão ou testes obrigatórios. Veja as condições em [CONTRIBUTING.md](CONTRIBUTING.md). No Windows, use **Atualizar e jogar.cmd** em uma cópia clonada para buscar a versão atual antes de abrir o jogo.

Projeto nativo **Godot 4.5 ou posterior**, em 2D, com Degustador da Noite e Doug Xbox numa arena urbana com chão de cimento. Use **Jogar.cmd** para iniciar ou **Editar no Godot.cmd** para abrir no editor. Os atalhos usam a cópia local do Godot em `tools/`, incluída nesta máquina. Em outro computador, abra `project.godot` com Godot 4.5+ e pressione **F5**.

## O que já funciona

- **Entrada do Doug Xbox com terno marrom e transformação**: chega caminhando com roupa de trabalho, tira o controle do casaco, segura no peito e ergue acima da cabeça. Um aro verde desce de cima para baixo e revela a armadura por onde passa, mantendo o terno abaixo dele; ao chegar aos pés, Doug guarda o controle e assume a pose normal de luta. Oito desenhos próprios, alinhados ao chão, com versão espelhada para P2. As entradas de P1 e P2 acontecem **ao mesmo tempo**, antes do combate e do início da contagem de barris, mantendo a entrada de gancho do Degustador. Enter/Espaço/A pula a apresentação; R repete. Arte e prompt: `assets/fighters/doug-xbox/WORK-ENTRY-PROMPT.md`; teste: `tests/doug_entry_test.gd`.

- **Entrada do Degustador com gancho antes da luta**: o arpão vem de fora da tela pela lateral do próprio jogador, prende no teto junto à parede, e o cabo puxa o Degustador para a subida lateral. Ele sai pelo alto e retorna em queda vertical na posição inicial, reutilizando os desenhos de queda e aterrissagem. Aterrissa agachado com poeira e tremor breve, levanta e libera o combate. Oito desenhos próprios, sequência de aproximadamente 3,9 s, espelhada para P2 e válida com dois Degustadores. A câmera permanece na arena. Comandos de luta, CPU e contagem de reposição dos barris aguardam a entrada terminar; pausa e consulta de golpes congelam a sequência. **Enter / Espaço / A** pula a entrada; **R** reinicia a partida e a repete. A seleção de personagens inicia a entrada automaticamente. Artes e prompt em `assets/fighters/degustador/GRAPPLE-ENTRY-PROMPT.md`; teste em `tests/grapple_entry_test.gd`. A entrada é uma apresentação e não adiciona golpe de gancho ao combate.

- **Animações próprias de barril para Degustador, Doug Xbox e Homem Pão**: oito desenhos por personagem para pegar, levantar, segurar, andar carregando, preparar, impulsionar, soltar e recuperar a guarda. O arremesso libera o objeto físico no quadro de mãos vazias; golpes interrompem o gesto e derrubam o barril. E/N/RS continuam sendo os comandos. **Reposição somente depois de os dois barris anteriores desaparecerem**, incluindo os que estiverem nas mãos ou em voo, com intervalo mínimo de 15 s entre entregas e sem apagar objetos existentes. Pausa congela gesto, física e contagem. Artes e prompts: `assets/fighters/BARREL-ANIMATIONS.md`; teste integrado: `tests/barrel_animation_test.gd`.

- **Entrega por helicóptero com um único operador**: a partida e a revanche começam **sem barris**. Depois de **15 segundos de combate**, o helicóptero passa pela arena e seu único punk de moicano laranja solta o primeiro tambor; o segundo sai 0,6 s depois, na mesma passagem. São **somente dois barris**. O veículo tem hélices animadas, oscila levemente e sai da tela após a entrega. Outra passagem só acontece quando os dois anteriores tiverem desaparecido, contando os que estiverem nas mãos ou em voo, respeitando intervalo mínimo de 15 s entre entregas. Pausa e entradas dos personagens suspendem a contagem e o voo. Os antigos entregadores de marquise foram substituídos. Os tambores mantêm a arte pixelada de ferro, as animações dos lutadores e a vista amassada após pousar. Arte e prompt: `assets/arenas/night-street/HELICOPTER-PROMPT.md`; código: `scripts/helicopter_delivery.gd`; teste: `tests/helicopter_delivery_test.gd`.

- **Torcida punk aprovada aplicada à Rua da Torcida**: quatro personagens ilustrados com jaquetas/colete/sobretudo de couro, moicanos, tachas e correntes, em duas fileiras. Cada modelo usa seis desenhos de comemoração, com fases, ritmos e espelhamentos variados. Atlas com transparência real, pés apoiados e tons mais discretos na fileira traseira. A animação acompanha a pausa do combate. Arte: `assets/arenas/night-street/punk-crowd-v1.png`; origem e prompt em `PUNK-PROMPT.md` da mesma pasta.

- A **Rua da Torcida** usa câmera em **0,76×**, mostrando mais espaço ao redor dos lutadores, com fachadas maiores e multidão preservada. Os objetos são tambores de ferro de **104 × 144 unidades**, com arte em grade de pixels, nervuras metálicas, faixa industrial e ferrugem. Tamanho de colisão, apoio no piso, transporte e entrega acompanham a nova proporção; os comandos continuam E/N/RS.

- **Rua da Torcida**, novo mapa inicial: rua noturna ilustrada, asfalto molhado, torcida com braços animados, chuva e reflexos de giroflex periódicos. **F4 ou o botão de mapa** alterna com a Arena Urbana e reinicia a luta. Barris no chão podem ser pegos com **E (P1), N (P2) ou RS no Xbox**; pressione novamente para arremessar. Perto de um barril esse comando tem prioridade sobre agarrão/espada. Fora do alcance, os comandos anteriores continuam funcionando. Carregar reduz a caminhada e impede saltos, defesa e outros ataques; sofrer golpe solta o objeto. Arremesso causa **38 de dano**, aceita defesa, quebra no primeiro impacto e não recarrega habilidade. A CPU também procura e usa barris. A arena começa sem objetos. Um helicóptero com um operador entrega dois barris após 15 s de luta ativa; novas passagens aguardam os dois anteriores desaparecerem e o intervalo mínimo de 15 s. Barris no chão, carregados ou em voo impedem a reposição. Um círculo sinaliza a queda, que não causa dano; espere pousar para pegar. Pausa e telas de consulta congelam os eventos; revanche limpa objetos e entregas. Arte e prompt: `assets/arenas/night-street/`; teste: `tests/street_test.gd`.

- **Homem Pão** disponível como terceiro personagem na seleção por mouse, teclado e Xbox, incluindo P1/P2 iguais e CPU. Ícone dourado, poses de guarda, locomoção, golpes, defesa, dano e queda. Ao vencer, permanece na guarda normal, sem pose de vitória. Sem gotas: guarda e caminhada com oito desenhos cada, pés alinhados e respiração contínua suave; pausa congela a animação. Especial **Pancada de Forno**: baixo → direita/esquerda em até 0,45 s, custo de 25%, alcance de 300 e um acerto de 45 de dano; bloqueável, sem recarregar habilidade. Especial sem molduras pretas; onda com recorte de transparência próprio. F2 → **04C · HOMEM PÃO** permite testar. Cena: `scenes/homem_pao.tscn`; artes: `assets/fighters/homem-pao/`; poses: `scripts/bread_art.gd`; líquido: `scripts/bread_motion.gdshader`.


- Menu principal e seleção com cidade noturna animada, seguindo as referências recebidas: logo Mortal Games aprovado, menor e centralizado no topo do menu; nuvens, luzes e reflexos sutis. Gato, dirigível e carro removidos da ambientação dos menus. Relógio compartilhado: a cidade continua ao trocar de tela, suspende durante a luta e retoma ao voltar. A ambientação fica atrás dos controles e não captura cliques. Menu com História bloqueada (cadeado), Multiplayer e Personagens, navegável pelo teclado, mouse e Xbox; Esc ou botão Menu na seleção retorna ao início, e B retorna a partir da primeira linha.

- Vitória do **Doug Xbox**: caminha para longe do derrotado, materializa uma cadeira gamer e uma TV com energia verde, senta, pega um controle e fica jogando. Sequência de cerca de 4,4 s até a pose final, com seis desenhos em duplas a 24 fps e caminhada existente. Espelha conforme o lado do oponente; nome dourado, pausa e revanche preservados. F2 → **06 · VITÓRIA DO DOUG XBOX → TESTAR VITÓRIA** reproduz a animação.

- Espada de energia do Doug, inspirada em Halo: **RS liga/desliga** (Z em P1, vírgula em P2), invocação ilustrada de 0,5 s em duplas, guarda, caminhada, corte, agachamento e salto armados. Consome **10 pontos percentuais de barra por segundo**, inclusive ao invocar; desliga em zero. Ataques equipados causam **+10% de dano** e não recarregam habilidade. Sem taxa fixa de ativação; exige energia e estar livre no chão. F2 → **04B · ESPADA DE ENERGIA DO DOUG → TESTAR** fornece 100% para experimentar. E/N conservam o agarrão no teclado.

- Vitória do Degustador com **Onix preto redesenhado do zero**: carro chega, abre a porta, o Degustador entra e vai embora dirigindo. Modelo de entrada reúne personagem, porta e carro na mesma arte. Quatro estados em onix-atlas-v2.png, com rodas alinhadas. Sequência de cerca de 6,6 segundos, nome dourado do vencedor e sem painel central. F2 → 05 · VITÓRIA DO DEGUSTADOR → TESTAR VITÓRIA permite repetir; R/A inicia revanche.
- Barra de habilidade individual abaixo da vida: começa em 0%, carrega conforme o dano real dos **golpes normais** e completa em 200 pontos de dano. Roxa durante a carga, sinaliza especial disponível a partir de 25% e fica dourada em 100%. Defesa reduz ganho; erro e dano excedente no nocaute não contam. **Dano de habilidades não recarrega a barra**, inclusive em defesa ou nocaute. Limite de 100% e reinício na revanche/seleção.
- Especial ativo do Degustador: **andar atirando**, custo de **25 pontos percentuais**, três balas de **20 de dano cada**, com MP5 laranja e cara de raiva. Comando: baixo e depois direita/esquerda, com intervalo máximo de 0,45 s. Clarão, recuo e cápsulas; dano de bala não recarrega habilidade. A habilidade do gancho foi removida do combate, comandos, CPU e F2; seus PNGs anteriores permanecem apenas como histórico.
- Tontura por quebra de defesa: **quatro golpes bloqueados consecutivamente, sem soltar a defesa**, ativam dois segundos de cabeça cambaleando com três passarinhos orbitando. Durante esse período não é possível andar, pular, atacar ou bloquear. Um golpe encerra a tontura imediatamente, causa dano normal e passa à reação de dor/queda. Soltar a defesa antes do quarto bloqueio ou tomar golpe não bloqueado zera a contagem; após expirar, começa outra sequência do zero. Funciona em pé, agachado, no teclado, controle Xbox e CPU.
- Bloqueio ilustrado em pé e agachado para ambos: levantar braços, manter proteção fechada e absorver impacto. Segure LT no Xbox, H em P1 ou L em P2; junto com baixo, defende agachado. Impactos bloqueados preservam a proteção durante o atordoamento e reiniciam a reação visual. Golpes que atravessam a defesa usam dor; dano residual letal leva ao nocaute. Dano bloqueado permanece em 12% do original.
- Guarda animada dos dois personagens parados: oito desenhos de respiração, piscada e ajustes de braços/roupa. Ciclo de ida e volta com desenhos em duplas a 24 fps (cerca de 1,17 s), pés alinhados e escala constante. Andar, atacar, defender, saltar, agachar ou sofrer golpe interrompe o ciclo; pausa congela a animação e revanche a reinicia.
- Saltos ilustrados para direita, esquerda e no lugar, nos dois personagens. Cada sequência tem subida, ápice, descida e aterrissagem; desenhos mantidos em pares a 24 fps. Use A no controle Xbox com o analógico na direção desejada, W com A/D em P1, ou ↑ com ←/→ em P2; sem direção, o salto é reto. Golpes aéreos e reações de dor têm prioridade. Zoom fixo e limite de afastamento permanecem ativos.
- Mapa urbano grande, com 3.840 unidades de largura, prédios ao fundo e piso normal de cimento. Câmera acompanha os lutadores com zoom fixo em 1× e distância máxima de 900 unidades entre eles, mantendo os dois visíveis; HUD fixo e indicador de posição na extensão da arena. A arte panorâmica ativa está em `assets/arenas/city/city-v1.png`, com prompt integral e ferramenta em `PROMPT.md` da mesma pasta. A proposta anterior de teclado está preservada e não é usada na partida.
- Degustador ilustrado com guarda, soco, chute, novas poses de combate e ciclo de caminhada de oito quadros. Arte criada com ImageGen integrado, seguindo o modelo e o prompt recebidos.
- Doug ilustrado com guarda, soco, chute e salto, em PNGs transparentes seguindo sua ficha oficial. A pose de salto aparece durante a subida e a descida; golpes no ar têm prioridade visual. Não há modelos 3D.
- Caminhada animada dos dois personagens, com pernas, braços, capa e abas da roupa variando entre oito quadros. A cadência acompanha a distância percorrida, acelera na corrida e inverte ao recuar. Parar volta à guarda; pulo, ataque, defesa, agachamento, parede e arremesso interrompem os passos. Os controles permanecem iguais.
- Queda e recuperação ilustradas em oito etapas por personagem: reação ao golpe, arremesso, impacto, deitado, pose de nocaute, sentado, ajoelhado e levantando. Quem ainda tem vida se recupera; quem perde fica deitado até a revanche. A animação continua após o anúncio do vencedor, incluindo nocaute por golpe leve ou dano residual de defesa.
- Agachamento aplicado aos dois lutadores: analógico/direcional para baixo no Xbox, S em P1 ou ↓ em P2. Seis desenhos reproduzidos em duplas (dois quadros por desenho a 24 fps), 0,5 s para descer e sequência inversa para subir. Segurar baixo mantém a última pose. Os pés ficam no chão, a colisão acompanha a altura e os golpes baixos/defesa usam a postura correta.
- Mensagem de pausa em camada acima dos personagens; resultado usa anúncio dourado sem painel central. Quando estiver pausado, P ou Menu retoma o combate e suas animações.
- **35 movimentos** para ambos os personagens: seis ataques de intensidades diferentes, golpes baixos, uppercut, rasteira, cotovelo, joelho, giratórios, aéreos, agarrões, corrida, ombrada e deslizamento. Lista completa e comandos em [MOVIMENTOS.md](MOVIMENTOS.md).
- Arremesso horizontal proporcional à força, lançamento vertical, queda e recuperação. 24 novas poses-chave nos quatro atlas; desenhos de famílias afins são compartilhados. Não são 35 animações quadro a quadro.
- Cada lutador começa com **500 pontos de vida**. Barras azuis no topo mostram o nome do personagem e `VIDA atual / 500`, diminuindo proporcionalmente a cada golpe; um rastro azul-escuro destaca o dano recente. Aviso de vida baixa abaixo de 25%, nocaute em zero e revanche com 500. Soco leve tira 8 pontos, chute leve tira 13; os demais danos estão no manual. Defesa reduz dano a 12%; agarrões ignoram defesa. Interface sem faixas brancas, com cenário visível em toda a tela e botões escuros no rodapé.
- Seleção com a arte de referência enviada: painéis inclinados de P1/P2, VS central, retratos de Degustador e Doug, espaços bloqueados para futuros personagens e escolha aleatória no centro (R no teclado / X no Xbox). Clique no painel do jogador e depois no retrato desejado. ↑/↓ alterna jogador/modo/iniciar e ←/→ troca a escolha. O ou Y abre as opções de CPU/duelo local; Enter inicia. Permite personagens iguais nos dois lados.
- Dois jogadores no mesmo teclado ou adversário controlado pela máquina.
- Suporte a até dois controles Xbox, com conexão durante o jogo, zona morta no analógico e pausa ao desconectar um controle usado na luta. Primeiro controle livre assume P1; segundo assume P2. P2 conserva seu lado se P1 desconectar.
- Visualização das fichas originais e das áreas de colisão.

| Ação | Jogador 1 | Jogador 2 |
| --- | --- | --- |
| Andar | A / D | ← / → |
| Pular | W | ↑ |
| Agachar | S | ↓ |
| Soco | F | J |
| Chute | G | K |
| Soco médio / pesado | T / Y | U / I |
| Chute médio / pesado | V / B | O / ; |
| Defender | H | L |
| Técnica | Q | M |
| Correr | Shift + direção | . + direção |
| Agarrar | E | N |
| Espada do Doug (liga/desliga) | Z | Vírgula |

**TAB / botão Personagens:** escolher lutadores · **C:** ligar/desligar CPU · **R:** revanche · **P / Esc:** pausar · **F1:** fichas oficiais · **F2:** golpes e demonstrações · **F3:** áreas de colisão.

Ao abrir, escolha Multiplayer ou Personagens no menu principal. História aparece com cadeado e permanece bloqueada; a opção Jogar contra a máquina foi removida do menu. Na seleção, clique no painel de P1 ou P2 e depois no retrato desejado. Abra **Opções** (O no teclado / Y no Xbox) para selecionar **Contra a máquina** ou **2 jogadores** e clique em **Começar a luta**, ou pressione Enter. A escolha inicial sugere Degustador contra Doug, com CPU. Os controles pertencem ao lado escolhido, independentemente do personagem. Voltar à seleção congela o combate; começar uma nova luta restaura a vida. Teclados comuns podem limitar algumas combinações simultâneas de teclas.

## Controle Xbox

Conecte o controle por USB ou Bluetooth, usando o pareamento do Windows. O jogo usa os controles reconhecidos pelo Godot/Windows; não instala drivers. A quantidade detectada aparece na tela de escolha.

| Ação | Controle |
| --- | --- |
| Andar | Analógico esquerdo ou direcional ← / → |
| Agachar | Analógico para baixo ou direcional ↓ |
| Pular | A |
| Socos leve / médio / pesado | X / Y / RB |
| Chutes leve / médio / pesado | B / LB / RT |
| Defender | LT |
| Técnica | Direcional ↑ |
| Correr | LS pressionado + direção |
| Espada do Doug (liga/desliga) | RS pressionado |
| Agarrar com Degustador | RS pressionado |
| Abrir golpes | Menu para pausar, depois X |
| Pausar / continuar | Menu / Start |
| Escolher personagens | View / Back |
| Revanche após nocaute | A ou Menu |

Na seleção, use ↑/↓ para escolher o campo (P1, rival, modo, começar), ←/→ para trocar a opção e A para confirmar e avançar. Menu inicia a partida diretamente. B volta ao campo anterior. O analógico esquerdo também navega. As instruções da arena acompanham os controles conectados; o teclado continua disponível.

Se o controle ativo desconectar, reconecte e pressione Menu para continuar. Com apenas um controle, ele comanda P1; o segundo lado pode usar teclado ou CPU.

O mapeamento mudou para comportar seis ataques: **LT defende e RT dá chute pesado**. No manual, use direcional para navegar, A para testar e B para voltar. A demonstração desliga a CPU, restaura a vida e executa o golpe selecionado.

## Organização

- `scenes/arena.tscn`: mapa inicial, posições dos dois lutadores. O mapa e os modelos também aparecem na visualização 2D do editor.
- `scenes/fighter.tscn`: cena reutilizável do lutador.
- `scenes/degustador.tscn`: personagem Degustador com a arte ilustrada aplicada.
- `scenes/doug_xbox.tscn`: personagem Doug Xbox com guarda, ataques e salto ilustrados.
- `scenes/doug_poses.tscn`: prancha de soco, chute e salto de Doug, visível no editor e executável com F6; captura em `preview-doug-poses.png`.
- `scripts/fighter.gd`: seleção de poses, alinhamento dos sprites, modelo articulado e estado de combate. A propriedade `identity` escolhe Degustador ou Doug; `use_illustrated_art` permite comparar com o esboço anterior.
- `assets/fighters/degustador/`: PNGs originais gerados, sem recorte destrutivo. `PROMPTS.md` registra a ferramenta, as fontes e os três prompts integrais.
- `assets/fighters/doug-xbox/`: quatro PNGs originais de Doug, com os prompts integrais e as referências em `PROMPTS.md`.
- `scripts/arena.gd`: controles, CPU, resolução de golpes, mundo de 3.840 unidades, câmera e interface fixa. `scripts/city_stage.gd` desenha o panorama urbano e seu deslocamento.
- `scripts/victory_sequence.gd`: nome dourado e chegada/entrada/saída do Onix. `scripts/victory_art.gd`: alinhamento comum do carro. Arte ativa: assets/victory/onix-atlas-v2.png, criada do zero com o Degustador entrando no modelo, usando apenas idle-v1.png como referência de personagem. Prompt integral e ferramenta ImageGen em assets/victory/ONIX-REBUILD-PROMPT.md; atlas v1 preservado como histórico. Poses de aproximação em assets/fighters/degustador/boarding-atlas-v1.png.
- `scripts/special_input.gd`: sequência baixo→direção sem repetição por botão segurado. `scripts/special_projectiles.gd`: somente balas, colisão varrida, clarão e cápsulas. `scripts/special_animation.gd`: oito desenhos de andar atirando com rosto de raiva. Arte ativa: assets/fighters/degustador/walk-shoot-atlas-v2.png. Prompts integrais e histórico em SPECIAL-PROMPTS.md da mesma pasta.
- `scripts/move_database.gd`: definições dos 35 movimentos, comandos e seleção contextual.
- `scripts/move_list.gd`: catálogo com testes de golpes dentro do jogo.
- `scenes/combat_gallery.tscn`: prancha das novas poses; `--doug` mostra Doug, `--both` compara os dois.
- `assets/fighters/*/*-atlas-v1.png`: atlas das 24 novas poses; respectivos `MOVES-PROMPTS.md` registram prompts integrais do ImageGen.
- `scripts/character_select.gd`: tela de escolha de lutadores e modo de jogo.
- `scripts/xbox_input.gd`: atribuição dos controles aos jogadores, mapeamento e conexão/desconexão.
- `scripts/walk_cycle.gd`: reprodução e alinhamento dos oito quadros de caminhada por personagem; usa metadados prontos para evitar analisar os PNGs ao começar a andar.
- `scripts/fall_animation.gd`: regiões, escala e alinhamento das poses de queda e nocaute. `fighter.gd` controla as etapas de voo, chão e recuperação.
- `scripts/jump_animation.gd`: doze quadros por personagem, alinhamento e cadência dos saltos. Arte e prompts integrais em `assets/fighters/*/jump-atlas-v1.png` e `JUMP-PROMPT.md`, criados com ImageGen integrado. A arte anterior de salto do Doug continua preservada. `scenes/jump_gallery.tscn` mostra os desenhos iniciais e finais usados no jogo.
- `scripts/idle_animation.gd`: reprodução e alinhamento da guarda animada. Novas artes em `assets/fighters/*/idle-atlas-v1.png`; prompts integrais e referências em `IDLE-PROMPT.md`, criados com ImageGen integrado. `idle-v1.png` original permanece preservado para seleção e transições.
- `scripts/block_animation.gd`: seis desenhos por personagem para defesa alta/baixa, entrada, sustentação e impacto. Degustador usa os escudos de parênteses em `assets/fighters/degustador/block-parentheses-atlas-v1.png`, seguindo o modelo de equipamento aprovado; modelo, atlas de revisão e prompts integrais estão na subpasta `drafts/` (`PARENTHESIS-BLOCK-MODEL-PROMPT.md` e `PARENTHESIS-BLOCK-POSES-PROMPT.md`). Doug conserva `assets/fighters/doug-xbox/block-atlas-v2.png`. Originais anteriores preservados. Ferramenta: ImageGen integrado. Regiões alinhadas por atlas no Godot para manter cada pose completa.
- `scripts/dizzy_animation.gd`: quatro desenhos de tontura por personagem, em duplas, e pássaros desenhados pelo Godot em órbita com asas animadas e profundidade. Artes em `assets/fighters/*/dizzy-atlas-v1.png`; ferramenta, referências e prompts integrais em `DIZZY-PROMPT.md` (ImageGen integrado). `fighter.gd` controla a sequência de bloqueios e a duração/cancelamento.
- `scripts/crouch_animation.gd`: seis quadros por personagem, alinhamento dos pés e tempo em duplas. Usa `assets/fighters/*/crouch-atlas-v1.png`; propostas e prompts originais preservados nas subpastas `drafts/`. Integração autorizada pelo pedido para aplicar a animação pronta ao puxar para baixo.
- `scripts/hurt_animation.gd`: nove desenhos de dor por personagem, divididos em cabeça, corpo e pernas. Cada desenho dura dois quadros a 24 fps; a recuperação permanece até o fim do atordoamento. Golpes que derrubam mostram a dor inicial e passam à queda após 1/6 de segundo. Defesa mantém a reação de bloqueio. Atlas e prompts integrais em `assets/fighters/*/hurt-atlas-v1.png` e `HURT-PROMPT.md`.
- `assets/fighters/degustador/fall-atlas-v2.png` e `assets/fighters/doug-xbox/fall-atlas-v1.png`: atlas ativos de queda e derrota; prompts integrais nos respectivos `FALL-PROMPT.md` e no `FALL-LAYOUT-PROMPT.md` do Degustador. Originais preservados.
- `assets/fighters/degustador/walk-atlas-v1.png` e `assets/fighters/doug-xbox/walk-atlas-v2.png`: atlas de caminhada ativos. `WALK-PROMPT.md` e `WALK-CLEANUP-PROMPT.md` registram os prompts do ImageGen; a primeira versão de Doug está preservada.
- `assets/fighters/*/walk-alignment.json`: regiões, pivôs e escala dos quadros. Para recalcular após trocar um atlas, execute `scripts/export_walk_alignment.gd` com Godot em modo headless.
- `assets/references/`: cópias integrais das duas imagens recebidas. Os arquivos recebidos na raiz também permanecem intactos.
- `tests/combat_test.gd`: teste executável de movimento, salto, colisão, golpes, defesa e reinício.
- `tests/match_test.gd`: seleção, início pelo botão, identidades trocadas, modos, barras de dano e revanche.
- `tests/xbox_test.gd`: 37 verificações de mapeamento, lados, zona morta, seleção pelo controle, pausa, desconexão e revanche, com eventos simulados do Godot. Nenhum controle físico estava disponível no teste automatizado.
- `tests/moves_test.gd`: 226 verificações: comandos dos 35 golpes, execução por ambos os lutadores, dano único, força, lançamento, queda, defesa e demonstração.
- `tests/walk_test.gd`: 56 verificações dos oito quadros, alinhamento dos pés, recuo, cadência, interrupções e reinício.
- `tests/fall_test.gd`: 55 verificações das poses, queda, impacto, recuperação, derrota persistente, dano residual e conclusão da animação após o fim da partida.
- `tests/crouch_test.gd`: 70 verificações de tempo em duplas, subida/descida, altura de colisão, golpes, defesa, eventos do analógico/direcional e camada do painel de pausa.
- `tests/hurt_test.gd`: 83 verificações das reações, cadência em duplas, interrupção de golpes, defesa, orientação, novos impactos, integração do tipo de golpe, queda e reinício.
- `tests/city_test.gd`: 33 verificações da largura, limites, camadas, câmera nos extremos, zoom fixo, afastamento máximo, limite no ar, orientação invertida, adversário parado, alinhamento dos pés, queda e revanche.
- `tests/jump_test.gd`: 187 verificações de arte, escala, direções com os dois lados, fases do salto, aterrissagem, salto duplo bloqueado, golpes aéreos, impacto, reinício e cadência em duplas.
- `tests/idle_test.gd`: 131 verificações de ciclo, duplas, alinhamento, escala, interrupções, retorno à guarda, vida/posição, pausa e reinício.
- `tests/block_test.gd`: 72 verificações de transparência, escala, desenhos, entrada, sustentação, impacto, defesa baixa durante atordoamento, repetição de golpes, dano reduzido, dor, nocaute residual e revanche.
- `tests/dizzy_test.gd`: 61 verificações de arte, escala, ativação no quarto bloqueio, duração de dois segundos, comandos bloqueados, reset por soltura/dano, cancelamento por golpe, bloqueio agachado, novo ciclo após expirar, pausa, nocaute, revanche e integração com a resolução de combate.
- `tests/skill_test.gd`: 27 verificações da carga por dano real, ambos os jogadores/identidades, dano reduzido de defesa, nocaute, limite, pronta em 100%, erro, dano único, pausa e revanche. `fighter.gd` mantém a carga e `arena.gd` alimenta a barra na resolução dos impactos.
- `tests/special_test.gd`: 50 verificações de tiro, custo, dano, direção, exclusividade, animação, pausa, interrupção, carga, reinício, comandos P1/P2, F2, colisão rápida e rejeição da habilidade removida por API, comandos antigos e Xbox simulado.
- `tests/victory_test.gd`: 48 verificações de arte/transparência, etapas da sequência, anúncio correto, painel removido, vitória real, cena nos dois lados, pausa, nocaute persistente, visibilidade, revanche, seleção, Doug, empate e demonstração.

## Direção visual

Degustador: traje cinza remendado, físico da proposta cartoon recebida, capa azul-escura, barba, óculos, gorro verde com orelhas, óculos de aviador e cinto ocre.

Doug: cabelo preto, rosto descoberto, pelos faciais discretos, colete verde, base preta, luvas pretas, proteções claras e símbolos brancos. A ficha `modelo official.png` e o manual recebido prevalecem para a arte final.

Os dois personagens ilustrados substituem os esboços geométricos iniciais. Guarda, caminhada, saltos, agachamento, dor, queda e recuperação têm sequências ilustradas; os golpes ainda usam poses-chave, sem animação quadro a quadro completa. As fichas completas podem ser vistas no jogo com F1. A arena urbana usa arte panorâmica ilustrada; ainda não há áudio ou exportação para executável independente.

## Verificação

Validado localmente no Godot 4.5.1: **1.392 verificações, sem falhas** (24 de combate, 31 de arte, 19 de seleção/partida, 37 de Xbox, 226 dos movimentos, 56 de caminhada, 55 de queda, 70 de agachamento/pausa 83 de dor, 33 do mapa urbano, 187 de saltos, 131 de guarda, 72 de bloqueio, 61 de tontura, 27 de carga de habilidade, 50 de especiais, 71 da espada, 48 de vitória, 91 da vitória do Doug e 20 de ambientação/menu). As capturas foram produzidas pelo renderizador real do Godot. `preview-walk.png` mostra os dois personagens em movimento; pode ser regenerada com `-- --capture --walk-preview --capture-after=0.32`. `preview-fall.png` mostra ambos derrotados; regenere com `-- --capture --fall-preview --capture-after=1.2`. Para agachamento: `-- --capture --crouch-preview --capture-after=0.65`; para conferir o painel de pausa: `-- --capture --pause-preview`. `-- --capture --hurt-preview` salva `preview-hurt.png`, com a reação de dor na cabeça e no corpo congeladas para inspeção.

Com um executável do Godot disponível:

```powershell
& 'caminho\Godot_console.exe' --headless --path . --editor --import --quit
& 'caminho\Godot_console.exe' --headless --path . --script res://tests/combat_test.gd
```

Para capturar a escolha, execute com `-- --capture`: salva `preview-selection.png`. Para capturar a arena, use `-- --capture --arena`; acrescente `--damage-preview` para demonstrar as barras após dano. A imagem da arena é salva em `preview-arena.png`.

Para capturar saltos na arena: -- --capture --jump-preview (preview-jump.png). Para os quadros de início e fim: abra scenes/jump_gallery.tscn com -- --capture (preview-jump-start-end.png).

Para capturar a guarda animada: -- --capture --idle-preview --capture-after=0.34 (preview-idle.png). O tempo de captura permite inspecionar desenhos diferentes do ciclo; a animação é reproduzida ao vivo na partida.

Para capturar a defesa em pé e agachada no impacto: -- --capture --block-preview (preview-block.png).

Para capturar a tontura dos dois personagens: -- --capture --dizzy-preview (preview-dizzy.png). O preview aplica quatro bloqueios verdadeiros a cada um e congela apenas a demonstração; partidas normais usam os dois segundos e cancelamento por golpe.

Para capturar as barras de habilidade: -- --capture --skill-preview (preview-skill.png). A demonstração mostra P1 em 64% e P2 com carga completa; partidas normais começam em zero.

Captura do especial ativo: -- --capture --special-gun-preview gera preview-special-gun.png. Partidas normais começam com barra vazia; o modo de demonstração fornece 100% e mostra o desconto para 75%.

Captura da vitória: -- --capture --victory-stage=4.8 salva preview-victory.png, com o vencedor dentro do Onix e o nome dourado. Use 3.85 para a entrada e 5.8 para a saída. -- --demo=victory_onix reproduz a sequência ao vivo sem congelamento.

A espada usa `scripts/sword_animation.gd`, `assets/fighters/doug-xbox/sword-summon-atlas-v1.png` e `sword-combat-atlas-v1.png`. Ferramenta ImageGen, referências e prompts integrais em `assets/fighters/doug-xbox/SWORD-PROMPTS.md`. Originais preservados. `tests/sword_test.gd` executa 71 verificações de arte, cadência, invocação, consumo, bônus, defesa, ausência de recarga, pausa, interrupção, nocaute, RS simulado, desligamento, revanche e demonstração. O teste de controle usa eventos simulados; não havia controle físico conectado.

Capturas reais: `-- --capture --sword-summon-preview` gera `preview-sword-summon.png`; `-- --capture --sword-preview` gera `preview-sword.png`; `-- --capture --sword-attack-preview` gera `preview-sword-attack.png`. `-- --demo=special_sword` executa a demonstração ao vivo. Partidas normais começam com barra vazia, carregada pelos golpes sem espada.
A vitória do Doug usa `scripts/doug_victory_art.gd` e `assets/victory/doug-gaming-atlas-v1.png`; o PNG original foi preservado. Ferramenta ImageGen integrada, referência e prompt integral em `assets/victory/DOUG-GAMING-PROMPT.md`. `scripts/victory_sequence.gd` escolhe a celebração pelo personagem vencedor, afasta Doug do rival e restaura os atores ao reiniciar. `tests/doug_victory_test.gd` contém 91 verificações de transparência, escala, etapas, cadência, posição, orientação, ambos os jogadores, espelho, pausa, energia, derrota, revanche, seleção, empate e demonstração.

`-- --capture --doug-victory-stage=4.8` gera `preview-victory-doug.png`. Use `2.1` para a invocação e acrescente `--doug-victory-right` para conferir a versão espelhada. `-- --demo=victory_doug` reproduz a cena ao vivo.
Ambientação: `scripts/menu_ambient.gd` mantém nuvens, luzes e reflexos; `scripts/main_menu.gd` desenha o menu inicial e trata a navegação. `character_select.gd` conserva seleção dos dois lados e modos, com cartões translúcidos sobre a mesma cidade. Artes ativas: `assets/menus/night-city-v1.png` e `mortal-games-logo-v1.png`; referências originais e prompts integrais do ImageGen integrado em `assets/menus/PROMPTS.md`. O atlas antigo do gato permanece como histórico, sem uso no menu. `tests/menu_ambient_test.gd` verifica 20 comportamentos de bloqueio da História, continuidade, suspensão no combate, mouse, teclado, Xbox e início da partida. O logo aprovado foi copiado integralmente e exibido com proporção preservada, em uma área de 400 × 200 no centro superior do menu.

Capturas: `-- --capture --menu-preview --ambient-age=3.0` gera `preview-menu.png`. `-- --capture --ambient-age=1.0` gera `preview-selection.png`. `--ambient-age` escolhe uma fase inicial da ambientação para inspeção; na execução normal o relógio avança continuamente. `--menu-preview` sem `--capture` abre o menu animado ao vivo.

O botão Personagens do menu utiliza a arte aprovada em assets/menus/personagens-button-v1.png, proporcional e com destaque vermelho no foco/hover. A ação continua abrindo a seleção dos dois lutadores. Validado com 15 verificações de menu e 37 de Xbox, sem falhas, além da captura real preview-menu.png.


História: arte em assets/menus/historia-locked-button-v1.png, criada com ImageGen integrado no mesmo estilo dos demais botões; prompt integral em assets/menus/HISTORIA-PROMPT.md. O botão tem cadeado e está desabilitado para mouse, teclado, controle e roteamento direto. A navegação pula História e inicia em Multiplayer. Validação mais recente: 20 verificações de menu, 19 de partida e 37 de Xbox, sem falhas.

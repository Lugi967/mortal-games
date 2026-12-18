# Enzo Games

Forma base integrada como identidade 3. Três pranchas originais RGBA, cada uma com 16 quadros. PNGs copiados integralmente do pacote de criação em `art/characters/enzo-games/`, onde estão as referências de produção, os prompts completos e a prévia independente.

Ferramenta de arte: image_gen.imagegen integrada. Referências visuais fornecidas pelo usuário: `Enzo Games.png`, `Enzo games ficha.png` e o detalhe da forma especial. A transformação e o lançamento de almôndegas foram implementados conforme os pedidos posteriores.

O controlador `scripts/enzo_art.gd` escolhe as poses; `scripts/enzo_frames.gd` contém recortes inteiros, pivôs e escala. A guarda tem 339 px de altura, igual à do Degustador. Oito ataques desenhados são compartilhados pelas variações dos controles. Reações usam 24 desenhos próprios em hurt-atlas-v1.png e fall-atlas-v1.png, controlados por scripts/enzo_reactions.gd. Dor na cabeça, barriga e pernas tem quatro etapas por região; queda inclui contato com o piso, rebote, nocaute e recuperação. Recortes seguem os espaços transparentes da arte para preservar a figura inteira. Prompts em REACTIONS-PROMPTS.md; testes em tests/enzo_reactions_test.gd. Barris continuam sendo objetos físicos separados.

Ícone atual: `assets/menus/enzo-selection-icon-v3.png`, com macarronada, molho e borda laranja. Testes do personagem: `tests/enzo_test.gd`.

Painéis da seleção: `selection-eating-atlas-v2.png`, 16 bustos em grade 4 × 4, comendo macarrão com molho. O ciclo de 2,5 s a 12 fps inclui poses intermediárias do garfo, subida dos fios, ingestão, mastigação e retorno ao prato. `scripts/enzo_selection.gd` estabiliza o rosto pelo nariz; o controlador espelha P2 e congela o relógio quando oculto. Arte gerada por image_gen.imagegen integrada; prompt completo em `SELECTION-EATING-V2-PROMPT.md`. A versão anterior de quatro poses foi preservada.

Entrada: `meatball-entry-atlas-v1.png` contém oito desenhos de almôndega rachando e explosão de molho. `scripts/enzo_entry_art.gd` anima a queda acelerada do céu com rotação, rastro, fragmentos, sombra, impacto e revelação. Integrada ao controlador compartilhado `scripts/grapple_entry.gd`, respeita pausa, pular, revanche e P1/P2. Sem projéteis de combate ou dano. Prompt completo: `ENTRY-PROMPT.md`; teste: `tests/enzo_entry_test.gd`.

Forma especial: RS / Z (P1) / vírgula (P2) alterna a transformação, com raios saindo do corpo na transição e aura dourada contínua. Consumo de 2% de barra por segundo; volta à base quando acaba. Na forma ativa, X / F (P1) / J (P2) lança almôndegas bloqueáveis de 25 dano. Energia carregada pelos golpes normais na base, sem recarga na forma ativa. Duas pranchas novas com 32 desenhos; lógica em `scripts/enzo_power.gd`, arte em `scripts/enzo_power_art.gd`, efeitos em `scripts/enzo_power_visual.gd` e projéteis em `scripts/enzo_meatballs.gd`. Prompts e especificação: `POWER-PROMPTS.md`; teste: `tests/enzo_power_test.gd`.

Fogo do projétil: `meatball-fire-atlas-v1.png`, oito desenhos de chamas cartunizadas em duas colunas e quatro linhas. `scripts/enzo_meatball_fire.gd` anima a 16 fps, mantém o núcleo alinhado à almôndega e espelha a cauda conforme a direção do lançamento. A pausa congela o fogo junto do projétil. Arte original gerada por image_gen.imagegen integrada; prompt em `MEATBALL-FIRE-PROMPT.md`.

Arremesso em chamas: `fire-throw-atlas-v1.png` traz oito poses próprias do Enzo preparando e lançando uma almôndega visível dentro do fogo. Quatro poses com a bola na mão antecedem a soltura aos 0,18 s; quatro poses com mão vazia concluem o gesto e voltam à guarda. A cauda em voo passa atrás do lutador para preservar a leitura do braço. Controlador: `scripts/enzo_power_art.gd`; prompt: `FIRE-THROW-PROMPT.md`.


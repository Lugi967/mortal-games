# Enzo Games — pacote de arte independente

Abra `preview.html` no navegador para visualizar a arte original. O Enzo foi integrado ao jogo a pedido do usuário; as cópias utilizadas ficam em `assets/fighters/enzo-games/` e `assets/menus/enzo-selection-icon-v3.png`. Este diretório de criação permanece isolado pelo `.gdignore`.

Forma base baseada nas duas imagens fornecidas: gato laranja gordo, barba preta, olhos semicerrados, listras, cauda, tatuagem tribal e smartwatch. Sem poderes, transformação ou habilidades especiais.

## Arquivos

| Arquivo | Conteúdo por linha, de cima para baixo |
| --- | --- |
| `mobility-atlas-v1.png` | Guarda/respiração; caminhada; salto; guarda, agachamento, defesa alta e defesa baixa |
| `ground-attacks-atlas-v1.png` | Soco leve; soco forte; chute frontal; chute alto |
| `low-air-attacks-atlas-v1.png` | Soco agachado; rasteira; soco no ar; chute no ar |
| `selection-icon-v3.png` | Retrato com macarronada e molho ao fundo, moldura e contorno laranja; versão atual |
| `selection-icon-v2.png` | Versão anterior com macarronada e moldura roxa |
| `selection-icon-v1.png` | Versão anterior preservada, com cidade ao fundo |
| `atlas.json` | Recortes, limites visíveis, pivôs e fatores de escala |
| `PROMPTS.md` | Prompts completos usados com image_gen.imagegen integrada |

Cada prancha contém 4 colunas × 4 linhas, totalizando 48 quadros. As sequências de ataque seguem preparação, contato, retração e recuperação. PNGs RGBA originais preservados. A direção original é para a direita.

## Tamanho

A referência é a altura de guarda de **339 pixels**, usada em `scripts/degustador_motion.gd`. Os fatores em `atlas.json` e na prévia ajustam a guarda a essa altura sem alterar os PNGs originais. O tamanho de arquivo da prancha não é o tamanho do lutador em cena. Agachar e recolher as pernas reduzem a silhueta conforme a pose.

Os recortes usam limites inteiros proporcionais: início de coluna = piso(coluna × largura / 4), fim = piso((coluna + 1) × largura / 4). Isso preserva todas as bordas das pranchas, cujas dimensões não são múltiplos exatos de quatro. Não usar divisão arredondada fixa.

Integração: `scenes/enzo_games.tscn`, `scripts/enzo_art.gd` e `scripts/enzo_frames.gd`. O personagem usa o combate e as hitboxes normais compartilhadas, com os controles existentes. A transformação e o lançamento de almôndegas foram adicionados depois, com arte e especificação em assets/fighters/enzo-games/POWER-PROMPTS.md. As variações dos comandos usam as oito sequências disponíveis. Dor e queda usam 24 desenhos próprios em assets/fighters/enzo-games/hurt-atlas-v1.png e fall-atlas-v1.png, com controlador scripts/enzo_reactions.gd. Tontura usa inclinação suave; barris usam defesa com o objeto físico separado.

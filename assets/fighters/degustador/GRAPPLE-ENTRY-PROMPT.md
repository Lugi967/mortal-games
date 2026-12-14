# Entrada do Degustador com gancho — v1

Ferramenta: ImageGen integrado. Referência de identidade: `idle-v1.png`. Arte: `grapple-entry-atlas-v1.png`, oito quadros em quatro colunas e duas linhas, PNG transparente. O recorte, a escala e o alinhamento dos pés acontecem só no Godot, preservando o arquivo original.

Quadros: olhar para cima; apontar lançador; disparar; ser puxado; subir; cair com capa erguida; aterrissar agachado; recuperar a guarda. Cabo e gancho voador são desenhados no jogo, com origem na ponta do lançador. Entrada de 3,9 s, saída pelo topo e queda livre; poeira e breve tremor na aterrissagem. Suporta ambos os jogadores e partidas com dois Degustadores. Os outros personagens aguardam o início da luta.

Implementação: `scripts/grapple_entry.gd` e `scripts/grapple_entry_art.gd`; integração em `scripts/arena.gd`. `start_match_intro` é o fluxo da seleção/revanche; `start_match` e `reset_match` fazem a configuração direta usada pelas demonstrações e pelos testes de combate. Enter, Espaço ou A pulam a entrada; pausa congela a apresentação. O relógio de reposição dos barris começa depois da entrada.

## Trajeto atualizado

O disparo começa fora da tela pela parede do lado do jogador: esquerda para P1 e direita para P2. O arpão fixa no beiral/teto lateral, o cabo traz o herói até a parede e ele sobe por ela até desaparecer pelo alto. A passagem para a posição da luta acontece fora da tela; a queda seguinte é vertical e reutiliza os quadros 5 e 6, de queda e aterrissagem. As entradas continuam simultâneas, com pausa e combate bloqueado até a conclusão.

## Prompt integral

Use case: identity-preserve animation asset. Asset type: eight-keyframe GRAPPLING HOOK MATCH INTRO atlas for Mortal Games, a 2D side-view fighting game.
Input is the approved Degustador da Noite character reference ONLY. Preserve EXACT identity: short stocky adult bearded man, black rectangular glasses, green helmet with pointed catlike ears and green tuft, red goggles on helmet, patched grey bat-emblem suit, gold utility belt, dark navy gloves, boots and long cape. Same confident scrappy superhero personality and proportions. Bold clean black ink outlines, polished cartoon cel shading identical to reference, no 3D or photorealism.
Create exactly EIGHT different full-body poses in strict 4 equal columns by 2 equal rows, wide 2:1 canvas, ideally 2048x1024. All cells same size, poses in reading order, fixed foot/ground baseline at 95% of cell, same scale of character's head and body across ALL frames, same horizontal body anchor near cell middle. Character facing RIGHT in three-quarter side view, looking UP in the first five frames. Leave generous EMPTY space above his head for arm and grappling launcher, full figure, entire feet and hands and cape never cropped, nothing crossing cell boundaries. TRUE alpha transparent background, no grid, no labels, no text, no scenery, no ground shadows.
New small gadget: compact ORANGE grappling-hook launcher held in right glove, with dark barrel and silver hook tip, handheld like a small superhero gadget, not a rifle. In raised-arm poses point the launcher straight UP with only a slight angle right (10 degrees), never aim horizontally. NO painted long cable, NO detached hook projectile, NO explosion or muzzle flash: cable, flying hook and flash will be rendered dynamically in game. Maintain exact same gadget shape in frames 1-4.
Frame 0: standing on both feet, notices roof, chin lifted looking upward, taking small launcher from gold utility belt.
Frame 1: plants feet, lifts right arm and points launcher UP above head, left hand braces forearm, eyes track upward.
Frame 2: fires upward, right arm fully extended up, slight recoil, left hand near wrist, body preparing to be lifted. No projectile/cable drawn.
Frame 3: sudden upward pull by gadget hand high above head, feet just lifting and knees slightly bending, cape trailing DOWN. Visibly airborne and pulled upward, not jumping with cape flapping up.
Frame 4: ascends hanging from raised right hand, knees tucked, launcher still held upward, long cape hanging/downstream beneath him. Torso same size as previous frames.
Frame 5: FREE FALL from the sky, launcher stowed, no rope, arms out for balance, knees tucked ready to land, cape and its tips swept UP by air, face determined looking slightly downward/right.
Frame 6: heavy landing crouch, one glove touches the ground, other arm back, knees deeply bent, cape settling up/out behind. Body compresses by posture but head size stays same.
Frame 7: rises from landing into normal combat guard, both empty fists raised, gadget stowed, boots planted, same standing height as frame 0.
Exactly eight key poses with strong readable motion. No blood, damage, additional characters, barrels, vehicle, or extra props. Transparent pixels all around each silhouette.


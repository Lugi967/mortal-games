# Animações de barril dos três lutadores

Ferramenta: ImageGen integrado, com os modelos existentes de cada personagem e o tambor de ferro como referências. PNGs com alpha real em `degustador/barrel-atlas-v1.png`, `doug-xbox/barrel-atlas-v1.png` e `homem-pao/barrel-atlas-v1.png`.

Cada atlas tem oito quadros, em quatro colunas e duas linhas: 0 alcançar o objeto (mãos vazias), 1 levantar, 2 segurar, 3 caminhar segurando, 4 preparar lançamento, 5 impulsionar com o barril nas mãos, 6 soltar (mãos vazias), 7 recuperar a guarda. Pivô dos pés e escala alinhados no Godot, sem modificar os PNGs. Código: `scripts/barrel_animation.gd`.

Pegar leva 0,24 s; o lançamento solta o objeto em 0,24 s e termina em 0,56 s. Durante os desenhos que já contêm o barril, a representação separada do objeto é ocultada. Um golpe interrompe o gesto e derruba o barril. Pausa congela os quadros e a física; revanche limpa as poses. Funciona com P1, P2, CPU e ambos os sentidos.

Reposição: no máximo dois barris presentes. A próxima dupla só é anunciada quando os dois anteriores desaparecerem, contando objetos no chão, carregados e em voo; preserva o intervalo mínimo de 15 segundos entre entregas. Não remove objetos existentes para abrir espaço.

## Prompts completos

### degustador

Use case: identity-preserve animation asset. Create a NEW transparent sprite animation atlas for the SAME fighter shown in reference image 1, with reference image 2 defining the steel drum. References are identity and prop design only, not edit targets. Production asset for a 2D side-view fighting game. Exactly EIGHT separate full-body poses, reading order in a strict 4 columns by 2 rows equal-cell grid, wide 2:1 canvas preferably 2048x1024, square cells. GENUINE alpha-transparent backdrop, NO solid background, no grid lines, no labels, no scenery, no shadows. Uniform character scale across ALL cells, fixed foot baseline at 95% of each cell, body at same horizontal anchor (45% of each cell). Face RIGHT in a clear side/three-quarter fighting-game view. All boots, heads, hands, cloak, barrel fully INSIDE their cells, no clipping and no overlaps. Leave room to right for extending arms. Preserve the approved visual identity and all clothing exactly from reference 1. Bold clean black outlines, polished cel-shaded arcade cartoon matching reference, no realistic rendering, no 3D.
The SAME heavy industrial barrel in frames 1-5: blue-grey iron, reinforced silver rims and two ribs, black/yellow diagonal hazard stripe, small rust scratches. Match reference 2 front view. Barrel height about 42% of fighter standing height and width 30%, constant size in all poses. Hands must really grip its two sides.
Frame 0 (top left): bend knees and lean down to pick up, both EMPTY hands reaching toward ground on right; NO drawn barrel in this cell because the actual ground prop remains separately rendered.
Frame 1: lifting heavy drum from knee/waist level with both hands, knees bent, weight showing.
Frame 2: upright sturdy hold, drum against lower chest/upper abdomen in BOTH hands, elbows bent, feet planted. Head and entire face visible above barrel.
Frame 3: holding same drum while taking a small forward step, slightly different knees, shoulders and arms; stable walk-carry pose.
Frame 4 (bottom left): windup for a horizontal throw to RIGHT: drum drawn slightly back close to torso, knees flexed and torso rotating, hands still gripping.
Frame 5: forward thrust to RIGHT: arms extending with drum STILL IN HANDS at chest height, weight shifting onto front leg.
Frame 6: moment AFTER release, both EMPTY hands extended forward toward right, NO barrel whatsoever in this cell (the physical barrel will be rendered separately).
Frame 7: recover after throw, EMPTY hands retract toward guard, torso settling upright; NO barrel in this cell.
IMPORTANT: there must be NO extra floating barrel drawn in frames 0,6,7 and no duplicates in any frame. Exactly one identical barrel in each of frames 1,2,3,4,5. Authentic readable keyframes of lifting, holding and throwing, consistent anatomy, five fingers when hands open.
Fighter: Degustador da Noite, the short stocky bearded adult man with black glasses, green-eared helmet/red goggles/green tuft, patched grey bat-emblem suit, gold utility belt, navy gloves/boots/cape. Preserve all the humorous scrappy superhero design; cloak reacts to throw.

### doug

Use case: identity-preserve animation asset. Create a NEW transparent sprite animation atlas for the SAME fighter shown in reference image 1, with reference image 2 defining the steel drum. References are identity and prop design only, not edit targets. Production asset for a 2D side-view fighting game. Exactly EIGHT separate full-body poses, reading order in a strict 4 columns by 2 rows equal-cell grid, wide 2:1 canvas preferably 2048x1024, square cells. GENUINE alpha-transparent backdrop, NO solid background, no grid lines, no labels, no scenery, no shadows. Uniform character scale across ALL cells, fixed foot baseline at 95% of each cell, body at same horizontal anchor (45% of each cell). Face RIGHT in a clear side/three-quarter fighting-game view. All boots, heads, hands, cloak, barrel fully INSIDE their cells, no clipping and no overlaps. Leave room to right for extending arms. Preserve the approved visual identity and all clothing exactly from reference 1. Bold clean black outlines, polished cel-shaded arcade cartoon matching reference, no realistic rendering, no 3D.
The SAME heavy industrial barrel in frames 1-5: blue-grey iron, reinforced silver rims and two ribs, black/yellow diagonal hazard stripe, small rust scratches. Match reference 2 front view. Barrel height about 42% of fighter standing height and width 30%, constant size in all poses. Hands must really grip its two sides.
Frame 0 (top left): bend knees and lean down to pick up, both EMPTY hands reaching toward ground on right; NO drawn barrel in this cell because the actual ground prop remains separately rendered.
Frame 1: lifting heavy drum from knee/waist level with both hands, knees bent, weight showing.
Frame 2: upright sturdy hold, drum against lower chest/upper abdomen in BOTH hands, elbows bent, feet planted. Head and entire face visible above barrel.
Frame 3: holding same drum while taking a small forward step, slightly different knees, shoulders and arms; stable walk-carry pose.
Frame 4 (bottom left): windup for a horizontal throw to RIGHT: drum drawn slightly back close to torso, knees flexed and torso rotating, hands still gripping.
Frame 5: forward thrust to RIGHT: arms extending with drum STILL IN HANDS at chest height, weight shifting onto front leg.
Frame 6: moment AFTER release, both EMPTY hands extended forward toward right, NO barrel whatsoever in this cell (the physical barrel will be rendered separately).
Frame 7: recover after throw, EMPTY hands retract toward guard, torso settling upright; NO barrel in this cell.
IMPORTANT: there must be NO extra floating barrel drawn in frames 0,6,7 and no duplicates in any frame. Exactly one identical barrel in each of frames 1,2,3,4,5. Authentic readable keyframes of lifting, holding and throwing, consistent anatomy, five fingers when hands open.
Fighter: Doug Xbox, the athletic black-haired adult man in green/black/white futuristic Xbox armor and jacket, green shoulder pads, black gloves, white/green armored boots, white circular green X chest emblem. No helmet, sword, guns or other weapon; hands grasp only barrel. Preserve face and armor.

### pao

Use case: identity-preserve animation asset. Create a NEW transparent sprite animation atlas for the SAME fighter shown in reference image 1, with reference image 2 defining the steel drum. References are identity and prop design only, not edit targets. Production asset for a 2D side-view fighting game. Exactly EIGHT separate full-body poses, reading order in a strict 4 columns by 2 rows equal-cell grid, wide 2:1 canvas preferably 2048x1024, square cells. GENUINE alpha-transparent backdrop, NO solid background, no grid lines, no labels, no scenery, no shadows. Uniform character scale across ALL cells, fixed foot baseline at 95% of each cell, body at same horizontal anchor (45% of each cell). Face RIGHT in a clear side/three-quarter fighting-game view. All boots, heads, hands, cloak, barrel fully INSIDE their cells, no clipping and no overlaps. Leave room to right for extending arms. Preserve the approved visual identity and all clothing exactly from reference 1. Bold clean black outlines, polished cel-shaded arcade cartoon matching reference, no realistic rendering, no 3D.
The SAME heavy industrial barrel in frames 1-5: blue-grey iron, reinforced silver rims and two ribs, black/yellow diagonal hazard stripe, small rust scratches. Match reference 2 front view. Barrel height about 42% of fighter standing height and width 30%, constant size in all poses. Hands must really grip its two sides.
Frame 0 (top left): bend knees and lean down to pick up, both EMPTY hands reaching toward ground on right; NO drawn barrel in this cell because the actual ground prop remains separately rendered.
Frame 1: lifting heavy drum from knee/waist level with both hands, knees bent, weight showing.
Frame 2: upright sturdy hold, drum against lower chest/upper abdomen in BOTH hands, elbows bent, feet planted. Head and entire face visible above barrel.
Frame 3: holding same drum while taking a small forward step, slightly different knees, shoulders and arms; stable walk-carry pose.
Frame 4 (bottom left): windup for a horizontal throw to RIGHT: drum drawn slightly back close to torso, knees flexed and torso rotating, hands still gripping.
Frame 5: forward thrust to RIGHT: arms extending with drum STILL IN HANDS at chest height, weight shifting onto front leg.
Frame 6: moment AFTER release, both EMPTY hands extended forward toward right, NO barrel whatsoever in this cell (the physical barrel will be rendered separately).
Frame 7: recover after throw, EMPTY hands retract toward guard, torso settling upright; NO barrel in this cell.
IMPORTANT: there must be NO extra floating barrel drawn in frames 0,6,7 and no duplicates in any frame. Exactly one identical barrel in each of frames 1,2,3,4,5. Authentic readable keyframes of lifting, holding and throwing, consistent anatomy, five fingers when hands open.
Fighter: Homem Pão, the muscular anthropomorphic golden-orange BREAD/DOUGH creature in reference 1. Reference 1 is an idle animation sheet of the same character, NOT eight different characters. Preserve round bread curl head, two angry white eyes with black outlines, thick dough muscular arms/legs and broad dough fists/feet. NO human clothing, hair, nose, mouth, gloves or boots. Smooth solid golden bread body, NO liquid drops or dripping effects. Match exactly existing cartoon design, no new costume.


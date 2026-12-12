# Correção do especial e remoção da pose de vitória

Removidas as molduras retangulares desenhadas no atlas do especial. Arte corrigida com ImageGen integrado em special-atlas-v2.png; prompt integral em SPECIAL-FIX-PROMPT.json. A onda é desenhada em um Node2D separado com recorte de alpha, sem aplicar o material ao HUD. Capturas nativas no Godot confirmaram o especial sem moldura e o vencedor na guarda normal.

O Homem Pão não usa mais a animação/pose de vitória. O anúncio de vencedor e os comandos de revanche permanecem.

Testes: personagem (169 verificações), renderização da onda e vitória (1335 comparações/verificações), especiais e vitórias dos outros personagens, todos sem falhas.

---

# Homem Pão — animação mais fluida, sem gotas

Pedido atual: remover as gotas e deixar o personagem mais fluido.

As gotas externas e o shader de líquido foram removidos do combate e da vitória. A guarda e a caminhada usam novos atlas de oito desenhos cada. O ciclo de guarda faz ida e volta a 12 desenhos por segundo; a caminhada acompanha a distância percorrida, inclusive corrida e recuo. O alinhamento usa escala comum pela mediana das alturas, com os pés no chão. A respiração recebe um movimento contínuo de até 1,4 unidade no torso, mantendo os pés fixos. Pausa e hit stop congelam o movimento.

Artes feitas com ImageGen integrado. Prompts integrais: SMOOTH-PROMPTS.json. Ativos: idle-atlas-v3.png e walk-atlas-v2.png; versões anteriores preservadas. O arquivo bread_motion.gdshader controla apenas a respiração, sem líquido.

Personagem disponível como terceiro ícone na seleção, para ambos os lados e CPU. Mantém as famílias de poses dos 35 movimentos e a Pancada de Forno: baixo → direção em até 0,45 s, custo 25%, dano único de 45, alcance máximo 300; bloqueável, sem recarga de habilidade por dano especial.

Verificação: testes do personagem, partida e prévias de seleção; captura nativa no Godot 4.5.1 com OpenGL.

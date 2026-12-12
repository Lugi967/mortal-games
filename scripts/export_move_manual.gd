extends SceneTree
const Moves = preload("res://scripts/move_database.gd")

func _initialize() -> void:
	var text := "# Manual de combate — Degustador da Noite\n\n35 movimentos disponíveis para os dois personagens. Frente e trás são relativos ao oponente. Segure a direção/modificador e pressione o ataque. Pulo deve estar no ar para executar variantes aéreas.\n\n## Comandos\n\n| Ação | P1 | P2 | Xbox |\n| --- | --- | --- | --- |\n| Socos SL / SM / SP | F / T / Y | J / U / I | X / Y / RB |\n| Chutes CL / CM / CP | G / V / B | K / O / ; | B / LB / RT |\n| Pular | W | ↑ | A |\n| Defender | H | L | LT |\n| Técnica | Q | M | Direcional ↑ |\n| Correr | Shift + direção | . + direção | LS pressionado + direção |\n| Agarrar | E | N | RS pressionado |\n\nXbox: o mapeamento foi ampliado para seis ataques. **LT agora defende; RT dá chute pesado.** Menu pausa; Menu e depois X abre os golpes. View escolhe personagens. No manual, direcional navega, A testa e B fecha.\n\nF2 abre a lista de golpes. TESTAR reinicia o treino com CPU desligada e executa o movimento, mantendo os personagens escolhidos.\n\n## Regras de impacto\n\nGolpes pesados e giratórios arremessam mais longe; uppercut lança para cima; rasteira e deslizamento derrubam; agarrões ignoram defesa e exigem proximidade. Agarrão aéreo exige dois lutadores no ar. Defesa agachada bloqueia baixos, mas perde para descendentes. Alvo no chão em recuperação não toma golpes. No ar, há limite de três acertos antes do pouso para evitar combos infinitos.\n\nDano, preparação, período ativo, recuperação, alcance e impulso são dados independentes por golpe. Cada execução acerta no máximo uma vez. Impulso é velocidade inicial em pixels/s, não distância garantida; limites da arena e gravidade continuam ativos. Não há cancelamentos avançados nesta versão.\n\n## Desenhos\n\n24 novas poses-chave (12 por personagem), geradas com ImageGen integrado a partir dos modelos recebidos e dos sprites de guarda. Quatro atlas transparentes em `assets/fighters/*/*-atlas-v1.png`. Poses afins compartilham desenhos, com preparação, duração, alcance e impacto próprios; **não são 35 animações completas quadro a quadro**. Os PNGs originais são preservados. Os prompts integrais estão em `assets/fighters/degustador/MOVES-PROMPTS.md` e `assets/fighters/doug-xbox/MOVES-PROMPTS.md`.\n\n"
	var group := -1
	for row in Moves.SPECS:
		if row[2] != group:
			group = row[2]
			text += "\n## %s\n\n| Movimento | Comando | Dano | Preparação / ativo / recuperação (s) | Impulso X / Y | Pose |\n| --- | --- | --- | --- | --- | --- |\n" % ["Golpes básicos", "Golpes aéreos", "Golpes direcionais"][group]
		text += "| %s | %s | %d | %.2f / %.2f / %.2f | %d / %d | %s |\n" % [row[1],Moves.command(row[0]),row[4],row[5],row[6],row[7],row[10],row[11],row[3]]
	var file := FileAccess.open("res://MOVIMENTOS.md",FileAccess.WRITE)
	file.store_string(text)
	file.close()
	print("Manual gerado: MOVIMENTOS.md")
	quit()

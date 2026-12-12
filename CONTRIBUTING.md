# Contribuir com Mortal Games

1. Faça um fork de https://github.com/Lugi967/mortal-games e clone seu fork.
2. Instale Godot 4.5 ou posterior, importe `project.godot` e pressione F5.
3. Crie uma branch, altere o projeto e teste o comportamento no Godot. Os testes existentes estão em `tests/`; comandos e movimentos estão no README e em `MOVIMENTOS.md`.
4. Abra um pull request para `Lugi967/mortal-games`, branch `main`. Descreva a mudança e como testou. Inclua uma captura se alterar o visual.

## Aceitação automática

Por decisão do proprietário, qualquer pessoa pode propor PRs e os PRs prontos para `main`, sem conflito, são incorporados automaticamente, sem revisão humana obrigatória e sem testes obrigatórios. Isso também pode incorporar mudanças com erros. Use um PR em rascunho enquanto ainda estiver trabalhando.

A automação confere PRs pendentes a cada 15 minutos e pode ser iniciada manualmente em Actions. O agendamento do GitHub pode sofrer atrasos. Conflitos precisam ser resolvidos pelo autor. A automação usa o token temporário do GitHub Actions, roda a partir de `main` e não baixa nem executa código enviado no PR. Eventos públicos de PR não recebem esse token de escrita.

## Versão mais recente

A branch `main` é a versão mais recente integrada:

- Código: https://github.com/Lugi967/mortal-games/tree/main
- Download: https://github.com/Lugi967/mortal-games/archive/refs/heads/main.zip

Em uma cópia clonada, use `git pull --ff-only origin main`. No Windows, `Atualizar e jogar.cmd` atualiza antes de abrir. Alterações locais, outra branch ou falhas de atualização interrompem o atalho para preservar seu trabalho. Um ZIP deve ser baixado novamente para receber novidades.

Não envie `.godot/`, a pasta local `tools/`, senhas ou tokens. O executável do Godot não faz parte do repositório.

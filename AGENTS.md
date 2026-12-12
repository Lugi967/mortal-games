# Mortal Games

Repositório oficial: https://github.com/Lugi967/mortal-games

Antes de trabalhar ou apresentar uma versão, consulte `origin/main` com `git fetch origin main` e compare com a cópia local. Atualize com `git merge --ff-only origin/main` quando não houver alterações locais. Preserve trabalho local e informe divergências; nunca use reset destrutivo para atualizar.

O proprietário solicitou contribuições públicas por fork e PR, com incorporação automática dos PRs prontos e sem conflito para `main`. Rascunhos continuam abertos até ficarem prontos. A automação fica em `.github/workflows/aceitar-prs.yml`; ela não executa código do PR.

O jogo usa Godot 4.5 ou posterior. Abra `project.godot` e pressione F5. Para atualizar e jogar no Windows, use `Atualizar e jogar.cmd`. Código, cenas, artes e testes pertencem a este projeto independente. Não incluir `.godot/`, executáveis locais, logs ou segredos no Git.

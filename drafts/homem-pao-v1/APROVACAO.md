# Atualização: integrado no Godot

O usuário autorizou adicionar líquido dourado escorrendo no corpo e aplicar no Godot. A integração está concluída; a proposta abaixo permanece como histórico. Consulte assets/fighters/homem-pao/IMPLEMENTACAO.md para o resultado aplicado.

# Homem Pão — proposta V1

**Status: aguardando aprovação. Não aplicado ao jogo.**

Referência: `Homem Pão - Modelo frente costas e paleta.png`, na raiz do projeto. Preservar corpo compacto de pão, braços entrelaçados, olhos brancos semicerrados, contornos escuros e paleta da ficha. Nenhuma roupa ou arma adicionada.

## Pacote visual para avaliar

- Ícone de seleção com moldura dourada e cidade noturna, seguindo a composição dos retratos existentes.
- Guarda e ataques básicos: respiração, piscada, socos, chutes, uppercut, golpe baixo, rasteira e cotovelada.
- Movimentação: caminhada, corrida, salto, aterrissagem e agachamento.
- Combate avançado: golpes aéreos, joelhada, ombrada, deslizamento e agarrão.
- Defesa, dor, tontura, queda, derrota e recuperação.
- Especial e celebração de vitória próprios.

As pranchas são desenhos de poses para revisão visual. Ainda não constituem animações montadas, recortes calibrados, colisões ou personagem jogável. Os 35 comandos atuais compartilham famílias de poses, como nos personagens existentes. `move-coverage.json` relaciona cada um dos 35 movimentos atuais a um desenho proposto; todos possuem correspondência, sem alterar o catálogo ativo.

## Especial proposto: Pancada de Forno

O Homem Pão ergue os dois punhos e golpeia o chão. Uma onda curta de impacto dourado com migalhas avança à frente. O corpo continua feito de pão, sem se transformar em fogo.

Valores iniciais para aprovação e futura implementação:

| Propriedade | Proposta |
| --- | --- |
| Comando | Baixo e depois frente, em até 0,45 s |
| Custo | 25 pontos percentuais de habilidade |
| Dano | 45 em um único acerto |
| Preparação / ativo / recuperação | 0,30 / 0,15 / 0,40 s |
| Alcance máximo | 300 unidades à frente |
| Defesa | Bloqueável; segue a redução atual do jogo |
| Efeito | Empurra e derruba no acerto sem defesa |
| Recarga | Dano do especial não recarrega habilidade |

Todos os números são proposta; não foram inseridos no código. Vida sugerida de 500 e danos normais iguais ao catálogo atual para manter a base de comparação.

## Organização das pranchas

Todas as posições são lidas por linha, da esquerda para a direita. Os atlas de 12 desenhos usam 4 colunas × 3 linhas. As sequências do especial e da vitória usam 3 colunas × 2 linhas. O arquivo `manifest.json` registra a ordem exata dos desenhos e os prompts integrais ficam em `PROMPTS.json`.

## Próxima etapa após aprovação

Recortar e alinhar os desenhos; montar e revisar as animações; cadastrar personagem e retrato na seleção; implementar e testar especial, combate e vitória. Essa integração depende da aprovação do usuário.

Esta pasta está sob `drafts/.gdignore`, impedindo sua importação pelo Godot. Nenhum script, cena, menu, catálogo de golpes ou configuração do jogo foi alterado para esta proposta.

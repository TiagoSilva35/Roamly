# Registo de IA · F1 Total por pessoa em Dafny (2026-12-10 / 2026-12-11)

**Ferramenta:** Claude Code. Dafny 4.11.0 (zip oficial da release, instalado durante a sessão).
**Tarefa:** G1, `dafny/TotalPorPessoa.dfy`, relatório §3.1 e §4.1. Revisor: João.
**Ponto de partida:** uma primeira versão minha dos contratos, feita antes de o `AGENTS.md` existir. Tinha as mesmas
regras do total, dos extras, do limite, de mudar o preço, de cortar e de repor, mas sem classe, sem `Valid()` e sem
cenários executáveis. Verificava com «23 verified, 0 errors» no Dafny 4.9.1.

## Prompt

Pedi à IA que refizesse o ficheiro seguindo o `dafny/AGENTS.md`:

1. Usar a funcionalidade BDD inteira do UC-02 (`2nd_submission/bdd/UC-02-know-the-real-total-per-person.feature`,
   9 cenários).
2. Aplicar o prompt do tutorial «From BDD to Dafny», sem alterações, com o «Domain context for Roamly» do `AGENTS.md`.

Antes, a IA leu o UC-02 corrigido, a lista de requisitos do cabeçalho do ficheiro, a caixa «Por fazer» do §3.1 e o
`DecisaoGrupo.dfy` (F2), para a F1 usar os mesmos nomes e a mesma regra do total (`Soma`, `ValorNoTotal`,
`TotalPorPessoa`), como pedia o registo do Tiago de 2026-12-10.

## O que a IA fez

1. Escreveu o `TotalPorPessoa.dfy` com a estrutura do tutorial: cabeçalho com o texto integral da funcionalidade,
   tabela «passo Dado/Quando/Então → elemento Dafny», tabela «requisito → elemento Dafny», secção sobre a interação
   entre cenários, uma classe `Proposta` com um `ghost predicate Valid()`, um método verificado por cenário (com um
   cenário negativo ou de limite por cada positivo) e um `Main`, e, no fim, (a) pressupostos, (b) ambiguidades e
   (c) omissões.
2. Correu `dafny verify` e corrigiu o erro abaixo. Resultado: **54 verified, 0 errors**.
3. Correu os cenários com `dafny run --no-verify --target:py` (sem .NET instalado): os 17 escrevem `ok`.
4. Fez o teste de mutação com 5 cópias estragadas (tabela abaixo). O verificador recusou todas.

## Sugestão da IA que não verificou (para o §6, Jo2)

| # | Primeira versão da IA | Erro do Dafny | Correção | Tipo |
|---|---|---|---|---|
| 1 | Em `MudarPreco` (*a), o corpo calculava o novo total com `old(...)`: `totalPorPessoa := totalPorPessoa - ValorNoTotal(old(opcoes)[i]) + ValorNoTotal(nova);` | `Error: old expressions are allowed only in specification and ghost contexts` | Guardar o valor antigo numa variável **antes** de trocar a opção: `var valorAntigo := ValorNoTotal(opcoes[i]);` e usar `valorAntigo` | Semântica do Dafny: `old` só existe na especificação (`ensures`, código ghost), não no código que se executa |

Foi o único erro do verificador. Depois da correção, o ficheiro verificou sem mais ajudas à prova: o lema
`SomaComItemTrocado` (igual ao da F2) chegou para o *a e o *b, e, como o `Valid()` diz que «o total guardado é a soma
das opções», os totais dos cenários (294 €, 303 €, 313 €, 322 €) provaram-se só com aritmética, sem desdobrar a `Soma`.

## Revisão

- **João (revisor)** propôs modelar o *c, que a minha versão deixava de fora: um sinal `desatualizada` em cada opção,
  o `MarcarIlegivel` (mantém o último preço conhecido e o total, só muda o sinal), o `AssinalarDesatualizadas`, a
  retirada do sinal quando o preço volta a ser lido em `MudarPreco`, e 4 cenários novos (*c, um negativo, *c com *b, e
  *c com *a nas duas ordens). Verifiquei antes de aceitar: 62 verified, 0 errors, todos os cenários `ok` e 3 mutações
  novas recusadas (tabela abaixo). Detetar que um site deixou de poder ser lido continua a ser do sistema externo; o
  modelo trata do que o Roamly faz depois.
- **Eu:** percorri cada cenário do BDD e comparei-o com os contratos e com os métodos de cenário. Alteração: o
  `MudarPreco` passou a devolver também o `aviso`, para o *a («volta a compará-lo com o limite») ficar verificado na
  mesma chamada.
- **Versão final** (`main`, commit `baec3ba`): 62 verified, 0 errors; 21 cenários, todos `ok` com
  `dafny run --no-verify --target:py`.

## Teste de mutação (os contratos não estão vazios)

A IA fez cópias temporárias do ficheiro, cada uma com um único erro posto de propósito na implementação, e correu
o `dafny verify` sobre cada cópia. As cópias não foram para o repositório. O objetivo é ver se o Dafny recusa a
cópia; recusou todas.

Na primeira versão (54 verified):

| Erro posto de propósito numa cópia | Resultado |
|---|---|
| `AdicionarOpcao` não atualiza o total | 1 erro: a pós-condição do total falha |
| `CortarOpcao` não verifica se a opção já está cortada | 3 erros: pós-condições de `ok` e do total; subtração de `nat` |
| `VerificarLimite` usa `>=` em vez de `>` | 1 erro: `aviso <==> PassaLimite(...)` falha |
| `AssinalarExtrasPorConfirmar` assinala também as opções cortadas | 1 erro: o invariante do ciclo falha |
| `CortarOpcao` apaga a opção em vez de a marcar como cortada | 2 erros: «a opção continua na proposta» falha |

No código do *c proposto pelo João (62 verified):

| Erro posto de propósito numa cópia | Resultado |
|---|---|
| `MarcarIlegivel` também muda o preço | 2 erros |
| `AssinalarDesatualizadas` assinala também as opções cortadas | 1 erro |
| `MudarPreco` não retira o sinal de desatualizada | 1 erro |



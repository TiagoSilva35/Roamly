# Dafny: Entrega 3

Uma funcionalidade crítica por ficheiro (ver `../TODO.md` e o relatório, §2–§5):

| Ficheiro | Funcionalidade | Caso de uso | Responsável | Revisor |
|---|---|---|---|---|
| `TotalPorPessoa.dfy` | F1. Total por pessoa | UC-02 | Gonçalo | João |
| `DecisaoGrupo.dfy` | F2. Decisão do grupo | UC-04 | Tiago | José |
| `LimitesViagem.dfy` | F3. Limites da viagem | UC-01 | Tiago | Gonçalo |

## Instalar e verificar

```bash
brew install dafny        # ou a extensão Dafny do VS Code, que traz o verificador
                          # Windows: zip da release em github.com/dafny-lang/dafny, pasta no PATH
                          # versão da equipa: Dafny 4.11.0
./verify.sh               # verifica todos os .dfy; tem de acabar com "0 errors" em todos
```

## Gerar com IA: passos obrigatórios

Todo o Dafny desta pasta segue o tutorial da cadeira, **«From BDD to Dafny»** (`RS2026_Tutorial_3_from_BDD_to_Dafny_v1.1.pdf`, nesta pasta):

1. Escolher os cenários BDD (a funcionalidade inteira, da Entrega 2).
2. Dar ao LLM o prompt do tutorial, sem alterações, com o contexto do Roamly.
3. Deixar o Dafny verificar (`./verify.sh`) e corrigir cada erro, percebendo porquê.
4. (Opcional) Gerar código executável (`dafny translate py`).

Os passos completos, o prompt e o contexto do Roamly estão em **[`AGENTS.md`](AGENTS.md)**. Os agentes leem-no sozinhos: o Claude Code através de `CLAUDE.md` e da skill `dafny-from-bdd`; o Codex, o Cursor e o Copilot através de `AGENTS.md`. Quem usar um LLM em chat (ChatGPT, etc.) copia o prompt e o contexto de lá.

## Regras

- Nada entra no `main` sem verificar (`./verify.sh` sem erros). Um ficheiro que não verifica é um rascunho, não uma entrega.
- Proibido `assume`, `{:axiom}` e `{:verify false}` no código entregue (o `verify.sh` recusa-os).
- Contratos revistos por humanos: a IA pode gerar contratos e implementação, mas o responsável e o revisor leem cada `requires`/`ensures`/`Valid()` contra o caso de uso antes de fazer merge (o Dafny prova que o código cumpre os contratos, não que os contratos estão certos).
- Os nomes seguem o glossário da Entrega 2 (`../../2nd_submission/ddd/glossario.md`).
- Valores em cêntimos (`nat`); datas em dias (`nat`) desde uma data de referência.
- Sempre que a IA sugerir um contrato ou invariante que não verifica, guardar no AI log: sugestão, erro do Dafny, correção (alimenta o §6, Jo2).

# Dafny: Entrega 3

Uma funcionalidade crítica por ficheiro (ver `../TODO.md` e o relatório, §2–§5):

| Ficheiro | Funcionalidade | Caso de uso | Responsável | Revisor |
|---|---|---|---|---|
| `TotalPorPessoa.dfy` | F1. Total por pessoa | UC-02 | Gonçalo | João |
| `DecisaoGrupo.dfy` | F2. Decisão do grupo | UC-04 | Tiago | José |
| `LimitesViagem.dfy` | F3. Limites da viagem | UC-01 | João | Gonçalo |

## Instalar e verificar

```bash
brew install dafny        # ou a extensão Dafny do VS Code, que traz o verificador
                          # Windows: zip da release em github.com/dafny-lang/dafny, pasta no PATH
                          # versão da equipa: Dafny 4.11.0
./verify.sh               # verifica todos os .dfy; tem de acabar com "0 errors" em todos
```

## Regras

- Nada entra no `main` sem verificar (`./verify.sh` sem erros). Um ficheiro que não verifica é um rascunho, não uma entrega.
- Proibido `assume`, `{:axiom}` e `{:verify false}` no código entregue (o `verify.sh` recusa-os).
- Contratos primeiro: escrever `requires`/`ensures` a partir do caso de uso; a implementação pode ser gerada por IA.
- Os nomes seguem o glossário da Entrega 2 (`../../2nd_submission/ddd/glossario.md`).
- Valores em cêntimos (`nat`); datas em dias (`nat`) desde uma data de referência.
- Sempre que a IA sugerir um contrato ou invariante que não verifica, guardar no AI log: sugestão, erro do Dafny, correção (alimenta o §6, Jo2).

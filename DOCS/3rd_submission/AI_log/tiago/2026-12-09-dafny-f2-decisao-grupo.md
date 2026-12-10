# AI log · F2 Group decision in Dafny (2026-12-09)

**Tool:** Claude Code (Claude Opus 5.5).
**Task:** T2, `dafny/DecisaoGrupo.dfy`, report §3.2 and §4.2. Also T1 (intro sentence).
**Starting point:** João's first draft, commit `a2f028a` ("dafny DecisaoGrupo adicionado").

> **Superseded (2026-12-10).** When merging `main` into `tiago/dafny-f2-f3`, the team kept the F2 regenerated with the tutorial steps (`2026-12-10-dafny-f2-f3.md`) instead of this version. This log stays as history: the failed `RegistarDecisao` contract below is still a real AI suggestion that failed to verify, and Jo2 can use it for §6. The code it describes is in commit `6be025e`.

## Prompt

> Perform the T2 task. Also fill the corresponding report sections and update the TODOs to everything I will end up doing

Context the AI read first: UC-04 (`2nd_submission/casos_de_uso/corrigidos/UC-04-decide-with-the-group.tex`), the D2 glossary (`2nd_submission/ddd/glossario.md`), the UC-04 feature file, the requirement list in the header of `DecisaoGrupo.dfy`, the report skeleton and João's draft.

---

## For João: what changed in your draft and why

Your draft **verified** (Dafny 4.11.0: 39 verified, 0 errors), and several of its ideas are still in the file. The problem was elsewhere: some contracts said less than UC-04 asks, and some said the opposite. A file that verifies only proves the code matches its contracts, so §5 (reverse traceability) would have found clauses with no requirement and requirements with no clause. Changes, most important first:

| # | Your draft | Now | Why (UC-04 / story) |
|---|---|---|---|
| 1 | No proposal version. `IncreaseFlightPrice` leaves `Opinions` alone, so an "accept" given at 294 € still counts after the 19 € rise. | `versao: nat`. Every answer stores the version it answered (`Resposta(versao, …)`). `AlterarItem`, `CortarItem` and `SubirPreco` do `versao + 1` and ensure `QuemFalta() == Convidados()` and `forall m, j :: !Aceita(m, j)`. Old answers stay stored (`respostas == old(respostas)`). | *a, *b, US-14, US-08. This is the core of F2: it's the breakdown "the group answers slowly and the price goes up" (UE08). The minimal guarantee says old answers stay **stored**, but they can't count as accepting the new price. |
| 2 | Only `HasResponded(m)`, one member at a time. | `QuemFalta()` and `QuemRespondeu()` as sets, plus lemma `PainelParticao` (they split the invitees with no overlap). `Responder` ensures `QuemFalta() == old(QuemFalta()) - {m}`. | Step 5 and 5a ask for **exactly** who is missing (US-31), so the organiser chases only those. |
| 3 | `RegisterDecision` `requires !HasDivergence()` and doesn't check who calls it. | `RegistarDecisao(quem, texto)` `requires quem == organizador`, with nothing about divergence or missing answers. The decision stores the current version (`Decisao(versao, texto)`), and `DecisaoAtual()` turns false when the proposal changes. | 6: only the organiser records (glossary: "Organizador … regista decisões"). 4a: "or keeps it and continues to step 6", so a divergence must not block the decision. 6b: members may still be missing. |
| 4 | `HasDivergence()` is a yes/no. | `ItensEmDivergencia(): set<Item>`, the active items that some member who answered the current version doesn't accept. | 4a: "shows the organiser **which items** have a divergence" (US-16). |
| 5 | `requires !HasDivergence()` on `ShareProposal`, `ReplyCanAttend` and `AcceptItem`. | Removed. | Nothing in UC-04 supports it. Once one member rejected an item, nobody else could answer or re-share. |
| 6 | Fixed group and items (`datatype MemberId = Organizer \| FriendA \| FriendB`, `ItemId = Flight \| …`), and a constructor that hard-codes 294 € and days 6–10. | `const membros: set<Membro>` and `const organizador`, with invariant `organizador in membros`. Items are a `set<Item>` with prices. The constructor takes dates, prices and the total. The BDD values (294 €, 3 members) moved into the scenarios (`NovaProposta()`). | The contracts have to hold for **any** group. Otherwise we've proved one example, not the feature. |
| 7 | `TotalPerPerson: int`. | `totalPorPessoa: nat` in cents (29400 = 294 €). | Team convention (TODO, dafny/README). Money is never negative. |
| 8 | `Valid()` didn't say who can have answers. Methods used `requires m != Organizer`. | `respostas.Keys <= Convidados()` (members minus organiser). Every answer's version is `<= versao`. Opinions only refer to items in the proposal. Alternative dates are valid. No answers or decision before sharing. | The invariant at the top of the header ("only group members have answers; each answer refers to a version"). |
| 9 | Price alert modelled as `AlertText == "subiu"`. | `ultimoAlerta: Option<nat>`, set to `Some(aumento)`, and `totalPorPessoa == old(totalPorPessoa) + aumento`. | US-08 / *b: the alert shows **how much** it rose and nothing else (no urgency). A fixed string doesn't say how much, and the contract couldn't check the amount. |
| 10 | `DecisionVisible: set<MemberId>`, filled in by `RegisterDecision`. | `PropostaVista(m)` returns the same `Vista` (version, dates, active items, cut items, total, decision) for every member. Lemma `TodosVeemOMesmo`. | Minimal guarantee: everyone sees the same, **current** version. A stored "who can see" set can drift from the state. A view computed from the one shared state can't. |
| 11 | Separate `ReplyCanAttend`, `ReplyAlternativeDates`, `AcceptItem`, `RejectItem`. | One `Responder(m, d, opinioes)` with `requires opinioes.Keys == ItensAtivos()`. | It gives "has answered" a clear meaning: dates plus an opinion on every active item, for the current version. Trade-off: a member can't answer only some items. Say if you think partial answers should count. |
| 12 | `ProposalDatesRemainUnchanged(oldS, oldE)` predicate, used in one scenario. | Postcondition `inicio == old(inicio) && fim == old(fim)` on `Responder`. | 3a: alternative dates are recorded **beside** the answer and never change the proposal. As a postcondition it holds for every call, not just one scenario. |
| 13 | BDD step → method table in the header. | Header lists each requirement → clause. | §5 traceability goes from clause to requirement (Gonçalo, G2). |

**Kept from your draft:**
- items are never deleted, only marked cut with a reason (`cortados: map<Item, string>`, invariant `cortados.Keys <= itens`), from your "shared-state discussion";
- the organiser doesn't answer (`m != Organizer` became `Convidados()`);
- one verified method per BDD scenario, rewritten for the new API.

**Dropped:**
- `Main`: we only verify, we don't run the file;
- `Scenario_AllMembersAccept_ReversedOrder`: with one `Responder` per member there's no order between dates and opinions;
- `Edge_NoDivergenceWithoutRejection` (now in `Cenario_Divergencia`), `Edge_ZeroPriceIncrease` (`SubirPreco` now requires `aumento > 0`, because a 0 € "rise" doesn't trigger an alert).

**What the verifier caught that our contracts got wrong:** see the next section. It's the case for §6 (Jo2).

---

## What the AI did

1. Wrote the contracts from the header list and UC-04 first (types, predicates, `Valid()`, `requires`/`ensures`), then the method bodies (one or a few assignments each, no loops).
2. Wrote 7 scenarios from the UC-04 feature file as verified methods, plus `NovaProposta()` with the Contexto values.
3. Installed Dafny 4.11.0 (official GitHub release) and ran it until it showed 0 errors.
4. Checked that the contracts aren't empty by breaking the implementation on purpose (mutation check, below).
5. Wrote report §3.2 and §4.2, the intro sentence (T1), and updated `TODO.md`.

## A contract suggested by the AI that failed to verify (for §6, Jo2)

The first version of `RegistarDecisao` only promised what the decision changes:

```dafny
method RegistarDecisao(quem: Membro, texto: string)
  ...
  ensures decisao == Some(Decisao(versao, texto))
  ensures DecisaoAtual()
  ensures versao == old(versao) && respostas == old(respostas)
  ensures QuemFalta() == old(QuemFalta())
```

Dafny:

```
DecisaoGrupo.dfy(462,16): Error: a precondition for this call could not be proved
462 |     p.CortarItem("Organizador", "mina de sal", "fora do orçamento", 22400);
DecisaoGrupo.dfy(303,17): Related location: this is the precondition that could not be proved
303 |       requires i in ItensAtivos()
Dafny program verifier finished with 37 verified, 1 error
```

**Why:** the method has `modifies this`, so to a caller **anything** may have changed: items, cut items, total, dates. The scenario "cut an item after the decision" could no longer prove the item was still active. The contract verified on its own, but it was too weak to use. It's the "frame problem", and it's also a domain gap: UC-04 step 7 only *stores* the decision. It doesn't say the proposal stays the same, and the AI didn't think to say it either.

**Fix:** state what registering the decision doesn't change:

```dafny
  ensures ItensAtivos() == old(ItensAtivos()) && cortados == old(cortados)
  ensures totalPorPessoa == old(totalPorPessoa) && inicio == old(inicio) && fim == old(fim)
```

Result: 38 verified, 0 errors.

(Z3 also printed `Prover error: Model parsing error … Could not parse any models` on that failing run. That's Z3 failing to build a counterexample, not a second error. It went away once the file verified.)

## Mutation check (contracts are not empty)

| Change to the implementation | Result |
|---|---|
| `Responder` stores the answer with version `0` instead of `versao` | 1 error: `Respondeu(m)` / `QuemFalta()` postcondition fails |
| `SubirPreco` forgets `versao := versao + 1` | 1 error: `versao == old(versao) + 1` postcondition fails |
| Remove the helper `assert`s in the scenarios | still 38 verified, so they weren't needed and were removed |

## Gaps left open (for §5 / §7)

- 5b (deadline, US-17) is Release 2 and isn't modelled.
- Sending the notifications and "no urgency wording" are UI. The contract only ensures the alert carries the amount.
- The total is consistent with the item prices only through F1 (`novoTotal` is a parameter for `AlterarItem`/`CortarItem`). F2 does no sum.
- Members answering at the same time (concurrency) is outside the model. Each call is atomic.

## My notes

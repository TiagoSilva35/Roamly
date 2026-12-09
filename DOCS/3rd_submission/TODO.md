# Deliverable 3 (Formal Proof)

What to hand in: **a .zip** with the git repository (the `.git` folder included, with the history as a sequence of commits; branches must be merged back into `main`), with the Dafny code and the report as a PDF.

## Repository layout

```
DOCS/
  1st_submission/            # frozen: Deliverable 1
  2nd_submission/            # frozen: Deliverable 2 (use cases in casos_de_uso/corrigidos/, glossary in ddd/)
  3rd_submission/
    TODO.md                  # this file
    AI_log/                  # everyone's AI logs (feed Jo2): prompt, what came out, what you kept or changed and why
    dafny/                   # one .dfy per feature + verify.sh + README.md (how to install and verify)
    relatorio/               # LaTeX report (latexmk -pdf main.tex). Cover, intro and brief done; red «Por fazer» boxes mark what is missing
```

## Decisions (first meeting)

- [ ] **Which features get the formal treatment** (brief: "no less than two"). Proposal, one per use case from D2, in the report (§2, Table 1):
  - **F1 Total per person** (UC-02; US-06, US-09, US-10): the number the group decides with. Minimal guarantee: "no known cost is left out of the total". Cutting/restoring an item, price changes, over-limit warning.
  - **F2 Group decision** (UC-04; US-14, US-15, US-16, US-18, US-31): everyone sees the same, current version; answers to an old version don't count as accepting the new one; "who is missing" is exactly who hasn't answered.
  - **F3 Trip limits** (UC-01; US-02, US-28): no option is compared against a limit that wasn't set; after the date window changes, exactly the options left outside are flagged.
  - F1 and F2 are the core (they meet the minimum of two). F3 is smaller and makes the work even; drop it only if F1/F2 run late.
- [ ] Modelling conventions: money in cents (`nat`), dates as days (`nat`), names from the D2 glossary. Confirm.

## Task list by report section

Rule: **contracts first** (`requires`/`ensures`/`invariant` written from the use case), implementation after; AI may write the implementation. A feature is only done when `./verify.sh` passes with 0 errors and no `assume`/`{:axiom}`.

| # | Section (brief §) | Task | Owner | Reviewer |
|---|---|---|---|---|
| ~~T1~~ | ~~Front page, Intro, §1 Brief~~ | ~~Create `3rd_submission/` (report from D2's `main.tex`, title "Entrega 3: Prova formal", Dafny listings style, `dafny/` folder with stubs and `verify.sh`). Intro and brief updated. Intro sentence naming the three features (F1 UC-02, F2 UC-04, F3 UC-01).~~ **Done.** If J1 drops a feature from §2, change that sentence in `00-introducao.tex`. | Tiago | Gonçalo |
| J1 | §2 Your choice, §3 intro | Justify each chosen feature (**mandatory**): use case and stories, which guarantee it protects, what goes wrong for the group if it's wrong (evidence ids), why it suits contracts. Say what was left out and why (reading supplier sites, UI). Opening paragraph of §3 (design by contract, conventions). | José | Tiago |
| G1 | §3.1 + §4.1 F1 | `dafny/TotalPorPessoa.dfy`: contracts for UC-02 steps 2–5, 2a, 4a, 4b, *a, *b (list in the file header) and verified implementation. Write §3.1 (contracts) and §4.1 (implementation, loop invariants/lemmas needed). | Gonçalo | João |
| ~~T2~~ | ~~§3.2 + §4.2 F2~~ | ~~`dafny/DecisaoGrupo.dfy`: class with `Valid()` invariant, contracts for UC-04 steps 5–7, 4a, 5a, 6b, *a, *b and verified implementation. Write §3.2 and §4.2.~~ **Done, waiting for review (José).** Rewritten from João's first draft (`a2f028a`): proposal versions, `QuemFalta()`/`ItensEmDivergencia()` as exact sets, organiser-only `RegistarDecisao` tied to the current version, `PropostaVista` + lemma `TodosVeemOMesmo` for the minimal guarantee, 7 BDD scenarios as verified methods. Dafny 4.11.0: **38 verified, 0 errors**; mutation check done. What changed in João's draft and why, plus the failed AI contract for §6: `AI_log/tiago/2026-12-09-dafny-f2-decisao-grupo.md`. Open question for José/João: should partial answers (some items only) count as "answered"? | Tiago | José |
| Jo1 | §3.3 + §4.3 F3 | `dafny/LimitesViagem.dfy`: contracts for UC-01 steps 1–4, 1a, 3a, *a and verified implementation. Write §3.3 and §4.3. | João | Gonçalo |
| Jo3 | §4 intro | Verification evidence: Dafny version, `./verify.sh` output per file ("N verified, 0 errors"), where the verifier needed help. Run it on the final `main`. | João | José |
| J2 | §5 Reverse traceability F1 | Table: each clause of `TotalPorPessoa.dfy` → plain-language requirement → UC step/extension, story, guarantee. Read **only the Dafny** first, then compare with UC-02; flag clauses with no requirement and requirements with no clause. | José | Gonçalo |
| G2 | §5 Reverse traceability F2 | Same, for `DecisaoGrupo.dfy` against UC-04. | Gonçalo | Tiago |
| J3 | §5 Reverse traceability F3 | Same, for `LimitesViagem.dfy` against UC-01. | José | João |
| Jo2 | §6 AI reflection | From everyone's AI logs. **Mandatory:** at least one contract/invariant suggested by AI that failed to verify: original suggestion, Dafny error, fix, side by side. Where AI helped, where it was wrong, where it didn't "get" the domain (e.g. contracts that verify but are too weak). | João | Everyone |
| G3 | §7 Conclusion | How our understanding changed (what the formal spec showed that the UCs/BDD left ambiguous); open concerns about a formal approach to critical components (cost, what stays outside the proof, keeping contracts in step with requirements). | Gonçalo | Everyone |
| J4 | Final pass + zip | Remove every «Por fazer» box; same names in Dafny, report and D2 glossary; version 1.0; compile; check page numbers and TOC; all branches merged into `main`; `./verify.sh` passes; build the .zip (repo with `.git` + PDF). Starts when every other task is reviewed. Fix the overfull Table 1 in §2 (≈7 pt too wide). | Tiago | Everyone |

Reverse traceability (§5) is done by someone who did **not** write the contracts, so it is a real check and not a paraphrase. The author reviews it to confirm the reading.

## Totals

Sizes: small = 1, medium = 2, large = 3 (a feature's contracts + implementation). In D2 Tiago carried 14 points against 6–8 for the rest, so this time everyone gets 5. Tiago took J4 from José on 2026-12-09 (Tiago 6, José 4).

| Person | Tasks | Reviews |
|---|---|---|
| **Tiago** | T1 setup, intro, brief (2, done), T2 F2 group decision (3, done), J4 final pass + zip (1) — 6 | J1, G2 |
| **Gonçalo** | G1 F1 total per person (3), G2 traceability F2 (1), G3 conclusion (1) — 5 | T1, Jo1, J2 |
| **José** | J1 choice and justification (2), J2 traceability F1 (1), J3 traceability F3 (1) — 4 | T2, Jo3 |
| **João** | Jo1 F3 trip limits (2), Jo2 AI reflection (2), Jo3 verification evidence (1) — 5 | G1, J3 |

## Everyone

- [ ] Install Dafny (`brew install dafny`, the VS Code extension, or on Windows the release zip from github.com/dafny-lang/dafny, added to PATH) and run `dafny/verify.sh`. Team version: **Dafny 4.11.0**.
- [ ] Keep an **AI log** in `AI_log/<name>/`. Owners of F1–F3: save **every** AI-suggested contract or invariant that failed to verify (suggestion, error, fix). Jo2 needs at least one.
- [ ] Work on a branch, merge into `main` through a PR, and only merge Dafny that verifies.
- [ ] Do the reviews assigned above. A task is only done after review.

## Quality checklist (from the brief)

- At least two critical features, each with a written justification for why it gets formal treatment.
- Contracts capture the requirement: signatures, `requires`, `ensures`, class/loop invariants. No `ensures true`-style empty contracts; postconditions say what the caller gets, not how it is computed.
- The verifier passes on every file, "no exceptions". No `assume`, `{:axiom}`, `{:verify false}`.
- Every clause maps back to a plain-language requirement (§5), and every critical requirement of the chosen UCs has a clause or a stated reason why not.
- AI reflection shows one concrete failed-to-verify suggestion and its fix.
- Front page (title, course, authors and emails, Coimbra + month-year, version), page numbers except on the cover, table of contents.

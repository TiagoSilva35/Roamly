# Deliverable 3 (Formal Proof)

**Hand in:** a `.zip` with the git repo (`.git` included, all branches merged into `main`) and the report PDF.

```
3rd_submission/
  AI_log/<name>/   AI logs (prompt, output, what you kept/changed, every failed-to-verify suggestion)
  dafny/           one .dfy per feature, verify.sh, AGENTS.md (how to generate with AI), tutorial PDF
  relatorio/       LaTeX report (latexmk -pdf main.tex); red «Por fazer» boxes = still missing
```

## Features

| | Feature | Use case | File | Status |
|---|---|---|---|---|
| F1 | Total per person | UC-02 | `TotalPorPessoa.dfy` | stub |
| F2 | Group decision | UC-04 | `DecisaoGrupo.dfy` | verifies, awaiting review |
| F3 | Trip limits | UC-01 | `LimitesViagem.dfy` | verifies, awaiting review |

## Tasks

| # | Report § | Task | Owner | Reviewer |
|---|---|---|---|---|
| ~~T1~~ | Cover, intro, §1 | ~~Report and `dafny/` setup, intro sentence naming the features.~~ Done. If §2 drops a feature, update `00-introducao.tex`. | Tiago | Gonçalo |
| J1 | §2, §3 intro | Why each feature gets formal treatment (guarantee, what goes wrong, evidence ids); what was left out. §3 opening (design by contract, conventions). | José | Tiago |
| G1 | §3.1, §4.1 | F1 Dafny + contracts and implementation sections. | Gonçalo | João |
| T2 | §3.2, §4.2 | F2 Dafny + contracts and implementation sections. **Written, awaiting review.** | Tiago | José |
| T3 | §3.3, §4.3 | F3 Dafny + contracts and implementation sections. **Written, awaiting review.** | Tiago | Gonçalo |
| Jo3 | §4 intro | Verification evidence. Drafted (table with F2/F3 numbers); left: re-run on final `main`, add F1. | João | José |
| J2 | §5 | Reverse traceability F1: each clause → requirement → UC step, story. Read the Dafny first, then compare. | José | Gonçalo |
| G2 | §5 | Reverse traceability F2. | Gonçalo | Tiago |
| J3 | §5 | Reverse traceability F3. | José | João |
| Jo2 | §6 | AI reflection. Drafted by Tiago from the F2/F3 logs (3 failed suggestions, side by side). Left: review, add the F1 case from G1's log. | João | Everyone |
| G3 | §7 | Conclusion: what the formal spec revealed; open concerns. | Gonçalo | Everyone |
| J4 | Final | Remove «Por fazer» boxes, consistent names, compile, merge all branches, `./verify.sh` passes, build the zip. Starts after all reviews. | Tiago | Everyone |

Load: Tiago 8, Gonçalo 5, José 4, João 3 (T3 moved from João, J4 moved from José; Tiago also drafted João's Jo2/Jo3). **Rebalance at the next meeting.**

## Rules

- Dafny **4.11.0** (`brew install dafny`, VS Code extension, or on Windows the release zip in PATH); run `dafny/verify.sh`.
- Generating Dafny with AI: follow `dafny/AGENTS.md` (the course tutorial's steps).
- A feature is done only when `./verify.sh` gives 0 errors (no `assume`, `{:axiom}`, `{:verify false}`) **and** a human reviewed every contract against the use case.
- Keep an AI log in `AI_log/<name>/`, with every AI suggestion that failed to verify (suggestion, error, fix).
- Reverse traceability (§5) is done by someone who didn't write the contracts.
- Work on a branch, merge through a PR. A task is done only after its review.

## Order

1. J1 any time. Features' contracts first (G1, T2, T3).
2. Contracts stable → reverse traceability (J2, G2, J3).
3. All files verify → Jo3, Jo2.
4. G3, then J4.

## Quality checklist (brief)

- At least two features, each with a written justification.
- Contracts capture the requirement (no empty `ensures`); the verifier passes on every file.
- Every clause maps to a requirement, and every critical requirement has a clause or a reason why not.
- AI reflection shows one failed-to-verify suggestion and its fix.
- Cover (title, course, authors and emails, Coimbra + month-year, version), page numbers, TOC.

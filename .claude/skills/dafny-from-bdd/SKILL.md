---
name: dafny-from-bdd
description: Generate, fix or review the Dafny specification and implementation of a Roamly feature (Deliverable 3) from its BDD feature file, following the course tutorial "From BDD to Dafny" (RS2026 Tutorial 3). Use this skill whenever the user asks to write, generate, complete, fix, verify or review a .dfy file, Dafny contracts, requires/ensures, class invariants, Valid(), loop invariants or lemmas for F1 TotalPorPessoa, F2 DecisaoGrupo or F3 LimitesViagem, or anything in DOCS/3rd_submission/dafny/, even if they don't mention the tutorial.
---

# Dafny from BDD (course tutorial)

The steps, the tutorial's prompt (verbatim) and the Roamly conventions are in
`DOCS/3rd_submission/dafny/AGENTS.md`. **Read that file in full first and follow it.** It is the single source of
truth, shared with teammates who use other agents. Don't restate or change its rules here. The tutorial PDF is
next to it (`RS2026_Tutorial_3_from_BDD_to_Dafny_v1.1.pdf`).

Workflow in short:

1. **Step 1:** read the whole feature file, the corrected use case, the stub's requirement list and the report's
   `\porfazer` box for that feature.
2. **Step 2:** apply the tutorial prompt to yourself, with the Roamly domain context from AGENTS.md. Meet each of
   its 7 requirement groups. Check them one by one before running the verifier.
3. **Step 3:** run `./verify.sh` (install with `brew install dafny` if missing). Fix each error after
   understanding it, and keep a record of every one (suggestion → Dafny error → fix) for the AI log. Run the
   scenarios with `dafny run --no-verify`.
4. Run the mutation check from AGENTS.md (deliberately broken copies in the scratchpad must fail).
5. Write the AI log entry in `DOCS/3rd_submission/AI_log/<name>/`.
6. Tell the user what you assumed, what is ambiguous and what you left out (the (a)/(b)/(c) list), and that the
   contracts still need a human review against the use case. Never say "verified" without having run it.

When **reviewing** a `.dfy` instead of generating one: check it against the same 7 requirement groups and the
project rules in AGENTS.md (no `assume`/`{:axiom}`, glossary names, cents/days, every stub requirement mapped), run
`./verify.sh`, and report contracts that are too weak (an `ensures` that would still hold if the implementation
were wrong).

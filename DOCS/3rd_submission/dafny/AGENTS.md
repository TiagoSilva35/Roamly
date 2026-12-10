# Generating Dafny with an AI agent: mandatory steps

Every `.dfy` in this folder is generated from a BDD feature following the course tutorial
**RS2026 Tutorial 3, "From BDD to Dafny: correctness proof" (v1.1)**, a copy of which is in this folder:
`RS2026_Tutorial_3_from_BDD_to_Dafny_v1.1.pdf`. This file is the single source of truth for any agent (Claude Code,
Codex, Cursor, Copilot, ChatGPT…) that writes or changes Dafny here. Follow all the steps, in order. Don't skip
one because the change "looks small".

Technical constraint (tutorial §3): the system is built around **one centralized data model** that holds the whole
state. In Dafny, that means one stateful class per feature (or a clearly justified alternative).

## Step 1. Pick the BDD scenarios

Use the **whole** feature file from Deliverable 2, all scenarios, not just one:

| File | Feature | Feature file | Use case |
|---|---|---|---|
| `TotalPorPessoa.dfy` | F1 Total per person | `../../2nd_submission/bdd/UC-02-know-the-real-total-per-person.feature` | UC-02 |
| `DecisaoGrupo.dfy` | F2 Group decision | `../../2nd_submission/bdd/UC-04-decide-with-the-group.feature` | UC-04 |
| `LimitesViagem.dfy` | F3 Trip limits | `../../2nd_submission/bdd/UC-01-define-the-trip-limits.feature` | UC-01 |

Also read the corrected use case (`../../2nd_submission/casos_de_uso/corrigidos/UC-0N-*.tex`: guarantees and
extensions), the requirement list in the header of the stub `.dfy`, and the matching `\porfazer` box in
`../relatorio/seccoes/03-especificacao.tex`. Those requirements must all be covered, in addition to the scenarios.

## Step 2. Run the tutorial's prompt

Apply the prompt below **verbatim** (an agent applies it to itself; in a chat LLM, paste it). Fill `<feature>` with
the full feature file and **Domain context** with the Roamly block that follows it.

```text
You are an expert in formal verification with Dafny 4.x.

Below is a BDD feature file with several scenarios. Produce a single,
comprehensively commented Dafny program that specifies, implements, and
verifies the feature.

## Input
<feature>
[PASTE YOUR FEATURE FILE HERE, ALL SCENARIOS]
</feature>

## Domain context (this field is optional)
[Constants, thresholds, or business rules the scenarios leave open, e.g.
"critical = severity >= 8". If omitted, choose reasonable values and
flag each one as an assumption.]

## Requirements

1. Structure
   - One module or file covering ALL scenarios, with shared domain types,
     predicates and a single stateful class (or a clearly justified
     alternative).
   - Header comment: the full feature text and a table mapping every
     Given/When/Then step to the Dafny element that realizes it.

2. Specification
   - Give each scenario its own methods with `requires`/`ensures` that state
     its Then-clauses formally.
   - Define a `ghost predicate Valid()` class invariant. Every method must
     assume and re-establish it. Comment each conjunct in plain English.
   - Express business rules (e.g. "criticality") as named predicates used by
     both the spec and the implementation, so they cannot drift apart.
   - Say what each method leaves unchanged (frame conditions), not just
     what it changes.

3. Interaction between scenarios
   - State which scenarios share state and which invariants they must
     preserve together.
   - Where a scenario's When-steps have no stated order, model every
     plausible order and verify each.
   - Where scenarios could conflict (e.g. one removes what another
     creates), call it out in a comment and show how the invariant
     resolves it.

4. Implementation
   - Executable code (not only ghost code) that meets the spec.
   - Prefer simple code; add `assert`, `decreases`, , loop invariants or
     lemmas only where the verifier needs them, and comment why.

5. Executable scenarios
   - One `method` per scenario, written as Given/When/Then, with each Then
     checked by an `assert`.
   - Include at least one negative or edge-case scenario per positive one
     (e.g. the "non-critical" counterpart), even if the feature omits it.
   - A `Main` that runs them all.

6. Comments
   - Every type, predicate, field, method, and non-obvious line gets a
     comment explaining WHAT it does and WHY.
   - Quote the relevant BDD step next to the code that realizes it.

7. Output
   - Deliver the code as a single `.dfy` file.
   - After the code, list: (a) assumptions you made, (b) anything the
     feature leaves ambiguous, (c) what the model deliberately omits.
   - Do not claim the code verifies unless you ran `dafny verify`. If you
     could not run it, say so and note which proofs are most likely to
     need adjustment.
```

**Domain context for Roamly** (paste into the field above):

```text
- Language: identifiers and comments in Portuguese, using the Deliverable 2 glossary
  (../../2nd_submission/ddd/glossario.md): Viagem, Ideia, Proposta, Opção, Preço, Total por pessoa,
  Grupo, Membro, Organizador, Opinião, Disponibilidade, Decisão, Alerta de preço.
- Money in cents as `nat` (no `real`). Dates as days (`nat`) since a reference date; in the examples,
  day 0 = 28 February, so day N reads as "N de março".
- One module per file, named as the file (module DecisaoGrupo in DecisaoGrupo.dfy).
- Forbidden in delivered code: `assume`, `{:axiom}`, `{:verify false}` (verify.sh rejects them).
- Business rules a user can break (wrong person, invalid dates, 0 € limit) are checked at run time and
  reported with an `ok: bool` result that leaves the state unchanged, so the negative scenario can be
  executed. Structural conditions the caller always controls (a valid index) are `requires`.
- Also cover the requirement list in the header of the stub .dfy (use case steps, extensions and
  guarantees), and add a second table mapping each of those requirements to its Dafny element.
- Use the concrete values from the feature (300 €, 294 €, 19 €, dates). Any other value you need
  (item prices, reasons) is an assumption: list it in (a).
- Comments and output sections (a)(b)(c) go at the end of the .dfy file, as comments.
```

## Step 3. Let Dafny check it

1. Run `./verify.sh` in this folder (or `dafny verify <file>.dfy`). It must end with **0 errors** for every file.
2. For each error: understand **why** before fixing (ask the LLM to explain it), then fix it. Fix the proof
   (an `assert`, a loop invariant, a lemma) or the contract. **Never** weaken a contract just to make it verify
   unless the requirement really is weaker. Say so in the log if you do.
3. Run the scenarios: `dafny run --no-verify <file>.dfy`. Every line should print `ok`.
4. Do not commit or claim "verified" unless you ran it yourself and saw the output.

## Step 4 (optional). Create executable code

`dafny translate py <file>.dfy` generates Python. Not required for the delivery; don't commit generated code.

## After generating (project rules, from ../TODO.md)

- **Check the contracts aren't too weak** (recommended; our addition to the tutorial): make 3–4 copies of the file
  in a temp folder, each with one deliberate bug in the *implementation* (skip a rule check, drop an update, return
  a wrong value), and run `dafny verify` on each. Every copy must fail. If one verifies, a contract is missing.
- **AI log**: write `../AI_log/<your-name>/YYYY-MM-DD-dafny-<feature>.md`, with the prompt, what came out, **every
  verifier error the AI's code produced** (the suggestion, the Dafny error and the fix, side by side), and what
  you kept or changed. Jo2 (§6 of the report) needs at least one failed suggestion; don't throw them away.
- **Human review**: the tutorial says your role changes from writing code to *reviewing the annotations*. Dafny
  proves the code matches the contracts, not that the contracts match the use case. The owner and the reviewer read
  every `requires`, `ensures` and `Valid()` conjunct against the use case before merging.
- Work on a branch and merge into `main` through a PR; only merge Dafny that passes `./verify.sh`.

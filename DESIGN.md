# CLAWD CLEAN ROOM — design v0.1 (2026-12-08)

## What toly's clean room is (the baseline)

Pattern observed across lean-svm / percolator-lean, Nov–Dec 2026: an external
contribution arrives (PR #21 Keccak, PR #29, PR #42 CPI, issue reports). Toly
closes it unmerged and writes his own implementation of the same behavior,
committed under his name, tagged "clean-room" (latest: lean-svm `6a942af8`,
"clean-room #42"). The guarantee is personal: *he* didn't copy the code, so
*he* trusts the result. Nothing about the process is independently checkable —
no spec artifact, no equivalence evidence, no record of what was or wasn't
seen.

## The Clawd Clean Room — same discipline, one step further

**Principle: a clean room whose cleanliness is a receipt, not a reputation.**

A run takes a *target* (a syscall model, a program instruction, a protocol
behavior) and produces an implementation plus a **Clean Room Certificate**
that any third party can re-verify end-to-end.

### The five walls

1. **Spec-only intake.** The implementing agent receives a Spec Sheet and
   nothing else: behavior description, ABI/byte layout, test vectors, the
   deployed artifact's sha256, error semantics. It never receives the
   reference source. The Spec Sheet is hashed; the hash goes in the
   certificate.
2. **Sealed implementation context.** The implementer works in a fresh
   workspace/session with the reference repos absent. Every file the session
   opens is logged. The access log is hashed into the certificate — "never
   saw the source" becomes an auditable claim, not an assertion.
3. **Dual implementation.** Two independent sealed sessions implement from
   the same Spec Sheet. Behavioral disagreements between the two are treated
   as spec ambiguities and resolved against the reference *behavior* (never
   by reading reference code). This is the step toly's process doesn't take:
   his room has one implementer; ours has two who cannot see each other.
4. **Differential + kernel verification.** Both implementations run against
   the reference artifact (LiteSVM / deployed ELF) over generated and
   adversarial vectors — counts, CU bounds, and mismatches recorded. Where
   the implementation is Lean, the equivalence theorems are re-checked by
   two independent kernels (`leanchecker --fresh` and nanoda) and the axiom
   audit must be exactly ⊆ {propext, Classical.choice, Quot.sound}.
5. **Certificate + ledger.** The run emits a Clean Room Certificate:
   spec hash, both implementation hashes, access-log hash, vector counts,
   differential result, kernel verdicts, axiom set. It is recorded in the
   LeanChain Ledger as *evidence*, and labelled a *proof* only for the
   kernel-checked theorem entries — the AXIOM honesty rule applies to our
   own artifacts first.

### How it differs, in one table

| | Toly's clean room | Clawd Clean Room |
|---|---|---|
| Implementers | 1 (himself) | 2 sealed agent sessions, mutually blind |
| Input | the report/PR, from memory | hashed Spec Sheet only |
| "Clean" guarantee | his word | hashed access log per session |
| Correctness evidence | his review | differential vs the deployed artifact + dual-kernel re-check |
| Output | a commit | a re-verifiable certificate in the Ledger |

### What it's for

- **Bounty-grade claims:** a clean-room reproduction of a suspected bug
  (e.g. Percolator ChainLegSum / frontLoss rehearsals) is evidence the
  finding is real behavior, not an artifact of reading the source wrong.
- **Upstream contributions:** a PR that arrives with a certificate — spec,
  dual implementation, differential counts, kernel verdicts — is a different
  conversation than a bare PR. It answers "why should I trust this code"
  before it's asked.
- **Syscall/program models for the Lean stack:** every model in the SVM
  spec can carry a certificate tying it to the deployed artifact's behavior.

### First run (proposed)

A small, fully-checkable target: clean-room the `sol_keccak256` syscall
model (behavior is public, vectors exist, deployed semantics are Agave's) —
or a Percolator matcher op against the Round 7 deployed ELF. Spec Sheet
first, two sealed Smol-box sessions, LiteSVM differential, dual-kernel
re-check, certificate out.

### Non-goals

- Not a way to launder copied code: if a session's access log shows the
  reference source, the run is void and the certificate must say so.
- Not a proof of the *spec*: if the Spec Sheet is wrong, both
  implementations will be faithfully wrong together — the differential
  against the deployed artifact is the guard, and its coverage bounds go in
  the certificate, stated plainly.

# CLEAN ROOM CERTIFICATE — Run keccak256-001

Issued: 2026-12-08 (America/New_York) · Protocol: Clawd Clean Room v0.1
Target: `sol_keccak256` — Keccak-256 with Agave semantics (original Keccak
padding, domain byte 0x01; NOT NIST SHA3-256).

## Inputs

- Spec Sheet: `SPEC.md`
  sha256 `2ce03b2d45d44a14dc7a64855e4ba47e791fa6746b31ad317c4c0b51b3ec7ca4`
  (public algorithm definition only: sponge parameters, round constants,
  rotation offsets, three known-answer vectors)
- Toolchain: Lean 4.36.0 (commit 611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9)

## Sealing

Two implementation sessions ran in separate directories (`session-a/`,
`session-b/`) with the Spec Sheet as their only input. Each was instructed
to read no existing Keccak/SHA3 implementation (web, local repos — including
this fleet's own lean-svm trees — or package sources) and not to inspect the
other session. Each session's directory contains only its implementation and
its own scratch test files. Sealing mechanism: instruction + workspace
separation, attested by the sessions' reports; the access-log hash of the
v0.1 design is represented here by the session directory listings, recorded
at issue time (session-a: KeccakImpl.lean, ScratchTest.lean; session-b:
KeccakImpl.lean, RunTest.lean, TestBody.lean).

## Implementations (both Lean core / Init only, no imports, no FFI)

- A: `session-a/KeccakImpl.lean` — 4,378 bytes
  sha256 `aabbeedea16649d8975e488b3bef6d196e436645f0ae226c9b24e034b9f9172e`
- B: `session-b/KeccakImpl.lean` — 4,734 bytes
  sha256 `abe46f9346302d12d996f3cee2e4ebfc846b33a53dee77427c06a4b387b86fa9`
- Both compile clean under `lean KeccakImpl.lean` (no errors, no warnings).
  No `sorry`, no `native_decide`, no added axioms in either file.

## Evidence tier — differential testing

- Corpus: `harness/inputs.txt`
  sha256 `a84711f29f409e319e2cadf3cc412388f2c5ec82e312b65977db952b9095b851`
  354 cases: every input length 0–300 bytes (includes the rate-boundary
  lengths 135/136/137 and 271/272/273), 50 seeded pseudo-random inputs up
  to 4,096 bytes, and the three known-answer strings.
- Referee oracle: an independent Keccak-256 implementation (pycryptodome),
  used only as referee, itself spot-verified against the published
  empty-string vector before the run.
  Expected digests: `harness/expected.txt`
  sha256 `fdfc9f97485609473fafeb6aeea3ab605a89eab46b278092fb9cb4305ff7e30e`
- Driver: `harness/Driver.lean`
  sha256 `8a42183f510179a6b171f7828602986ccbce541d778e67d552d81fb7c87aefdc`
- **Result: A = oracle on 354/354 cases. B = oracle on 354/354 cases.
  A = B on 354/354 cases. Zero mismatches.**

## Proof tier — kernel-checked claims

For EACH implementation, the following theorems were proved by kernel
`decide` (maxRecDepth 100000) and independently re-checked with
`leanchecker` (exit 0 on both modules, both sessions):

- `kat_empty`: keccak256("") =
  c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470
- `kat_abc`: keccak256("abc") =
  4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45

Axiom audit for all four theorems: exactly **[propext, Quot.sound]** — a
subset of the standard three; no `sorryAx`, no `Lean.ofReduceBool`.
`leanchecker` also re-checked both `KeccakImpl` modules in full (exit 0).

## Stated limits (read before citing this certificate)

- The proof tier covers the two known-answer vectors above, per
  implementation. Full functional equivalence of either implementation to
  the Keccak specification is supported by the 354-case differential
  (evidence tier), NOT by a machine-checked equivalence proof.
- nanoda (second independent kernel) is not installed on the issuing
  machine; the kernel tier rests on Lean's kernel via `decide` plus the
  `leanchecker` re-check. A nanoda pass is an open upgrade for this run.
- The differential referee is a software oracle, not the deployed Agave
  artifact; a LiteSVM pass against the live syscall is a future run.
- Sealing in v0.1 is instruction + workspace separation with attested
  session reports, not OS-level confinement.

Verdict: **CERTIFIED (evidence-complete; proof tier as scoped above).**

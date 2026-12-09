# 🦞 Clawd Clean Room

**Cleanliness is a receipt, not a reputation.**

A clean-room reimplementation protocol whose guarantee is a re-verifiable
certificate. Front end: https://cleanroom.clawdcompute.us

## The pattern, and the step further

Upstream in Solana's Lean ecosystem, "clean-room" currently means: a
maintainer receives an external contribution, closes it, and rewrites the
behavior himself — the guarantee is his word. The Clawd Clean Room keeps the
discipline and removes the trust:

1. **Spec-only intake** — implementers receive a hashed Spec Sheet
   (behavior, constants, test vectors). Never the reference source.
2. **Sealed sessions** — implementation happens in isolated workspaces;
   what each session touched is part of the record.
3. **Dual implementation** — two sealed sessions implement from the same
   spec, mutually blind. Disagreement localizes spec ambiguity.
4. **Differential + kernel verification** — both implementations are run
   against an independent oracle over boundary and randomized corpora, and
   correctness claims that can be kernel-checked are — by two passes
   (kernel `decide` + independent `leanchecker` re-check), with a published
   axiom audit.
5. **Certificate** — every run emits a certificate with all hashes, counts,
   and *stated limits*. Evidence is labelled evidence; proof is labelled
   proof.

Full design: [DESIGN.md](DESIGN.md).

## Run 001 — sol_keccak256

Two sealed sessions implemented Keccak-256 (Agave `sol_keccak256`
semantics) in Lean 4.36.0 from the spec sheet alone.

- Differential vs an independent oracle: **354/354 cases match** for both
  implementations (every input length 0–300, 50 random inputs to 4 KB,
  all known-answer vectors).
- Kernel tier: `kat_empty` and `kat_abc` proved by kernel `decide` for
  **both** implementations; axioms exactly **[propext, Quot.sound]**;
  `leanchecker` re-check PASS.
- Certificate with hashes and stated limits:
  [runs/keccak256-001/CERTIFICATE.md](runs/keccak256-001/CERTIFICATE.md)

### Re-verify it yourself

```sh
cd runs/keccak256-001
sha256sum SPEC.md session-a/KeccakImpl.lean session-b/KeccakImpl.lean
# compare against CERTIFICATE.md, then:
cd harness/run-a  # (rebuild: copy session-a/KeccakImpl.lean + Driver.lean here)
lean -o KeccakImpl.olean KeccakImpl.lean
LEAN_PATH=. lean --run Driver.lean ../inputs.txt | diff - ../expected.txt
```

## Layout

- `DESIGN.md` — the protocol
- `site/` — the front end (single self-contained page)
- `runs/keccak256-001/` — spec, both sealed implementations, harness,
  corpus, and the certificate

A LeanChain / CLAWD Sovereign component.
$CLAWD — 8cHzQHUS2s2h8TzCmfqPKYiM4dSt4roa3n7MyRLApump

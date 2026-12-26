# 🦞 Crust Clean Room

**Cleanliness is a receipt, not a reputation.**

The Crust ecosystem's research lab for independent, spec-driven implementations and reproducible evidence. Formerly Clawd Clean Room; the original Lean research, commits, run IDs and certificates remain intact.

Inspired by @toly's clean-room work in the Solana Lean ecosystem. This is an independent Crust initiative, not an affiliation, endorsement or audit by Toly or Solana.

- [Start contributing](CONTRIBUTING.md)
- [Read the protocol](DESIGN.md)
- [Crust](https://github.com/Solizardking/Crust) · [Studio](https://studio.crust.trade) · [Bounties](https://bounty.crust.trade)
- Historical frontend: https://cleanroom.clawdcompute.us (site update requires deployment).

## The five walls

1. Spec-only input: a pinned, rights-cleared public specification, ordinary fictional fixtures and expected behavior, not reference implementation source.
2. Isolated implementation context: document what each implementer received; record provenance honestly. File hashes alone do not prove isolation.
3. Two independent implementations where practical; discrepancies are specification questions to resolve before claims.
4. Local differential checks against an independent reference and scoped theorem verification where supported. No live targets, exploit research or deployed-program probing.
5. Re-verifiable receipts with hashes, scope, tool versions, results and limits. Test evidence is not formal proof. No claim of full correctness.

## Run 001 — sol_keccak256 (historical)

The original dual Lean 4.36.0 implementation run reports 354/354 matching known and randomized test vectors per implementation. Two known-answer theorems per implementation were kernel-checked and leanchecker rechecked; the certificate records exactly the stated axiom set.

The scope is sampled software-oracle comparison and four concrete known-answer theorems, not full Keccak equivalence, compiled ELF or deployed syscall proof. The sessions were instructed and workspace-separated, not OS-attested; nanoda was not run.

Read the [original certificate](runs/keccak256-001/CERTIFICATE.md) and [spec](runs/keccak256-001/SPEC.md). Preserve these bytes as historical evidence.

## Next runs

Start with small original native Crust programs, deterministic ordinary arithmetic or serialization fixtures, portable exact-integer references, and independent repeatability. Apply clean-room discipline to the Crust compiler race and library research where appropriate; honor licenses and avoid copying reference code. See CONTRIBUTING.md.

This is a research lab, not a security certification service. No signing, transactions, funds, deployments or paid bounty commitments from this repository without separate owner authorization.

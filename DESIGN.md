# Crust Clean Room — protocol v0.2 (draft)

This document supersedes the project-facing v0.1 design for future runs; historical certificates and commits are unchanged. Inspired by clean-room work in @toly's Solana Lean ecosystem. Independent project, no official affiliation.

## Purpose
Build original implementations from clearly specified behavior and support evidence that a third party can independently check. Prefer native Crust for new Crust research; retain Lean where it serves as an independent mathematical reference. Scope is offline, ordinary synthetic workloads. Avoid operational security-target details, exploit investigation, live probing or transaction workflows.

## Protocol
- Intake: define task, spec provenance/licensing, permitted materials, ordinary fixture corpus and acceptance criteria. Hash spec and pin references. Separate the specification role from the independent implementer roles. Respect rights; do not use a clean-room claim to override licensing.
- Separation: give each implementer only the authorized spec and toolchain; isolate workspaces. Record the access-control method and limitations. Attestation, separation and a hashed log are distinct facts, not proofs of original authorship.
- Independent implementation: use two independently produced variants if feasible. Compare normal expected behavior to an independent exact reference. Resolve specification ambiguity in the spec, not by copying the reference implementation.
- Reproduction: clean build from pinned revision, ordinary synthetic inputs, compare outputs and artifact hashes, document any nondeterministic fields. Record discrepancies, unsupported cases and not-run stages; do not weaken checks.
- Proof tier: machine-check only stated theorem claims and list assumptions/axioms, checker and tool versions. Distinguish source model and compiled-byte evidence. A passing sample is not proof for all inputs. A second checker is a separate status, not implied.
- Certificate: see CERTIFICATE-TEMPLATE.md. Store reproducible commands and hashes, review identity/method, scope limits and status. A human maintainer evaluates the result before acceptance or public claims.

## Evidence labels
Documented / Author-reported / Independently reproduced / Scoped theorem checked / Compiled artifact checked / Not run or blocked. Use the most accurate label for each individual claim. Do not claim complete security or an independent audit.

## First Crust-native tracks
Original bounded counter, integer rounding and neutral byte-record codec programs are suitable. Reuse prior evidence conventions from Crust rather than duplicating active bounty work. Before adding benchmark competitors, pin specifications and permitted reuse; compare matched ordinary local workloads. No live protocol models that map unpatched gaps, exploit reproduction, target-specific vulnerability work, funds, keys, wallets, network transactions, signing, deployment or autonomous external workflows.

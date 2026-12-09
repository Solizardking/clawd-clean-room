#!/usr/bin/env python3
"""Generate the differential test corpus + oracle digests.
Corpus: every length 0..300 (covers rate boundaries 135/136/137, 271/272/273),
50 pseudo-random inputs up to 4096 bytes (seeded, deterministic), the 3 KAT strings.
inputs.txt format: first line = case count, then one hex string per case.
expected.txt: oracle digest hex, one per case.
"""
import random
from Crypto.Hash import keccak

def K(b: bytes) -> str:
    h = keccak.new(digest_bits=256)
    h.update(b)
    return h.hexdigest()

rng = random.Random(0xC1EA4)
cases = []
for n in range(0, 301):
    cases.append(bytes(rng.randrange(256) for _ in range(n)))
for _ in range(50):
    n = rng.randrange(0, 4097)
    cases.append(bytes(rng.randrange(256) for _ in range(n)))
cases += [b"", b"abc", b"The quick brown fox jumps over the lazy dog"]

with open("harness/inputs.txt", "w") as f:
    f.write(f"{len(cases)}\n")
    for c in cases:
        f.write(c.hex() + "\n")
with open("harness/expected.txt", "w") as f:
    for c in cases:
        f.write(K(c) + "\n")
print(f"{len(cases)} cases written")

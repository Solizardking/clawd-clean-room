# SPEC SHEET — sol_keccak256 / Keccak-256 (Clean Room Run keccak256-001)

Target behavior: the Solana `sol_keccak256` syscall semantics — Keccak-256 as
used by Agave: the ORIGINAL Keccak submission's padding (domain byte 0x01),
NOT NIST SHA3-256 (which uses 0x06). Given a byte string (the concatenation
of the syscall's input slices), output the 32-byte digest.

## Algorithm (Keccak-f[1600] sponge, from the public Keccak/FIPS-202 spec)

- State: 25 lanes of 64 bits, A[x][y] for x,y in 0..4. Lane (x,y) occupies
  bytes 8*(x + 5*y) .. 8*(x + 5*y)+7 of the 200-byte state, little-endian.
- Sponge: rate r = 136 bytes, capacity c = 512 bits. Absorb: XOR each
  136-byte block into the first 136 bytes of the state, apply Keccak-f[1600]
  after each full block. Padding (pad10*1, Keccak domain): append byte 0x01
  after the message, then zeros, and set the top bit (0x80) of the last byte
  of the final rate block. Squeeze: output the first 32 state bytes after
  the final permutation.
- Keccak-f[1600]: 24 rounds of θ, ρ, π, χ, ι:
  - θ: C[x] = A[x][0]⊕A[x][1]⊕A[x][2]⊕A[x][3]⊕A[x][4];
       D[x] = C[x-1 mod 5] ⊕ rotl(C[x+1 mod 5], 1);
       A[x][y] ⊕= D[x].
  - ρ: rotate lane (x,y) left by offset r[x][y] (table below).
  - π: B[y][(2x + 3y) mod 5] = ρ(A[x][y]).
  - χ: A[x][y] = B[x][y] ⊕ ((¬B[(x+1) mod 5][y]) ∧ B[(x+2) mod 5][y]).
  - ι: A[0][0] ⊕= RC[round].
- Rotation offsets r[x][y], rows x = 0..4, entries y = 0..4:
  x=0:  0 36  3 41 18
  x=1:  1 44 10 45  2
  x=2: 62  6 43 15 61
  x=3: 28 55 25 21 56
  x=4: 27 20 39  8 14
- Round constants RC[0..23]:
  0x0000000000000001, 0x0000000000008082, 0x800000000000808A,
  0x8000000080008000, 0x000000000000808B, 0x0000000080000001,
  0x8000000080008081, 0x8000000000008009, 0x000000000000008A,
  0x0000000000000088, 0x0000000080008009, 0x000000008000000A,
  0x000000008000808B, 0x800000000000008B, 0x8000000000008089,
  0x8000000000008003, 0x8000000000008002, 0x8000000000000080,
  0x000000000000800A, 0x800000008000000A, 0x8000000080008081,
  0x8000000000008080, 0x0000000080000001, 0x8000000080008008.

## Known-answer vectors (Keccak-256)

- ""        -> c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470
- "abc"     -> 4e03657aea45a94fc7d47ba826c8d667c0d1e6e33a64a036ec44f58fa12d6c45
- "The quick brown fox jumps over the lazy dog"
            -> 4d741b6f1eb29cb2a9b9911c82f56fa8d73b04959d3d9d222895df6c0b28aa15

## Deliverable contract (identical for both sealed sessions)

- One file: `KeccakImpl.lean` in your session directory.
- It defines exactly: `def keccak256 (input : ByteArray) : ByteArray`
  returning a 32-byte ByteArray.
- Lean core only (Init) — no imports beyond what a bare `lean` invocation
  provides by default, no external packages, no FFI.
- Must compile with `~/.elan/bin/lean KeccakImpl.lean` (warnings OK, errors
  not), and the three vectors above must hold under `#eval`.

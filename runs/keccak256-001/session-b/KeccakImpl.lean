/-
  Keccak-256 — clean-room implementation written from the public algorithm
  specification (Keccak-f[1600] sponge, rate 136 bytes, capacity 512 bits,
  original Keccak padding with domain byte 0x01 — NOT NIST SHA3's 0x06).

  State representation: an `Array UInt64` of 25 lanes; lane (x, y) lives at
  index `x + 5 * y` and corresponds to bytes `8*(x + 5*y) .. +7` of the
  200-byte state, little-endian.
-/

/-- Bounds-tolerant lane read (indices are in range by construction). -/
private def gL (a : Array UInt64) (i : Nat) : UInt64 :=
  (a[i]?).getD 0

/-- Bounds-tolerant Nat read. -/
private def gN (a : Array Nat) (i : Nat) : Nat :=
  (a[i]?).getD 0

/-- Rotate a 64-bit word left by `n` bits (`n` in `0..63`). -/
private def rotl64 (x : UInt64) (n : Nat) : UInt64 :=
  if n == 0 then x
  else (x <<< n.toUInt64) ||| (x >>> (64 - n).toUInt64)

/-- ρ rotation offsets r[x][y], flattened in lane order `x + 5 * y`. -/
private def rhoOffsets : Array Nat :=
  #[0, 1, 62, 28, 27,
    36, 44, 6, 55, 20,
    3, 10, 43, 25, 39,
    41, 45, 15, 21, 8,
    18, 2, 61, 56, 14]

/-- ι round constants RC[0..23]. -/
private def roundConstants : Array UInt64 :=
  #[0x0000000000000001, 0x0000000000008082, 0x800000000000808A,
    0x8000000080008000, 0x000000000000808B, 0x0000000080000001,
    0x8000000080008081, 0x8000000000008009, 0x000000000000008A,
    0x0000000000000088, 0x0000000080008009, 0x000000008000000A,
    0x000000008000808B, 0x800000000000008B, 0x8000000000008089,
    0x8000000000008003, 0x8000000000008002, 0x8000000000000080,
    0x000000000000800A, 0x800000008000000A, 0x8000000080008081,
    0x8000000000008080, 0x0000000080000001, 0x8000000080008008]

/-- Build a 25-lane state by a function of the lane index. -/
private def mkState (f : Nat → UInt64) : Array UInt64 :=
  ((List.range 25).map f).toArray

/-- One Keccak-f[1600] round: θ, then ρ∘π, then χ, then ι with `rc`. -/
private def keccakRound (a : Array UInt64) (rc : UInt64) : Array UInt64 :=
  -- θ: column parities C[x], then D[x] = C[x-1] ⊕ rotl(C[x+1], 1)
  let c : Array UInt64 := ((List.range 5).map fun x =>
    gL a x ^^^ gL a (x + 5) ^^^ gL a (x + 10) ^^^ gL a (x + 15) ^^^ gL a (x + 20)).toArray
  let d : Array UInt64 := ((List.range 5).map fun x =>
    gL c ((x + 4) % 5) ^^^ rotl64 (gL c ((x + 1) % 5)) 1).toArray
  let a1 : Array UInt64 := mkState fun i => gL a i ^^^ gL d (i % 5)
  -- ρ then π: B[y][(2x + 3y) mod 5] = rotl(A[x][y], r[x][y]);
  -- in lane indices the destination of source lane s = x + 5*y is
  -- y + 5 * ((2x + 3y) mod 5).
  let b : Array UInt64 := (List.range 25).foldl (fun acc s =>
    let x := s % 5
    let y := s / 5
    let dst := y + 5 * ((2 * x + 3 * y) % 5)
    acc.set! dst (rotl64 (gL a1 s) (gN rhoOffsets s))) (Array.replicate 25 0)
  -- χ: A[x][y] = B[x][y] ⊕ ((¬B[x+1][y]) ∧ B[x+2][y])
  let a2 : Array UInt64 := mkState fun i =>
    let x := i % 5
    let y := i / 5
    gL b i ^^^ ((~~~ gL b ((x + 1) % 5 + 5 * y)) &&& gL b ((x + 2) % 5 + 5 * y))
  -- ι
  a2.set! 0 (gL a2 0 ^^^ rc)

/-- The full Keccak-f[1600] permutation: 24 rounds. -/
private def keccakF (a : Array UInt64) : Array UInt64 :=
  roundConstants.foldl keccakRound a

/--
  Keccak-256 of `input`: sponge with rate 136 bytes, pad10*1 padding using
  the Keccak domain byte 0x01 and the top bit of the final rate block,
  squeezing the first 32 state bytes.
-/
def keccak256 (input : ByteArray) : ByteArray :=
  let rate : Nat := 136
  let len := input.size
  -- Number of padding bytes to append so the total is a multiple of rate.
  -- Always ≥ 1: the 0x01 domain byte always gets appended; when it lands on
  -- the last byte of the block it merges with the 0x80 top bit (0x81).
  let padLen := rate - (len % rate)
  let withDomain : Array UInt8 := input.data.push 0x01
  let padded0 : Array UInt8 :=
    (List.range (padLen - 1)).foldl (fun acc _ => acc.push 0) withDomain
  let lastIdx := padded0.size - 1
  let padded : Array UInt8 :=
    padded0.set! lastIdx ((padded0[lastIdx]?).getD 0 ||| 0x80)
  let nBlocks := padded.size / rate
  -- Absorb: XOR each block's bytes into the lanes little-endian, then permute.
  let absorbBlock : Array UInt64 → Nat → Array UInt64 := fun st blk =>
    let st' := (List.range rate).foldl (fun acc p =>
      let byte := (padded[blk * rate + p]?).getD 0
      let lane := p / 8
      let shift := (8 * (p % 8)).toUInt64
      acc.set! lane (gL acc lane ^^^ (byte.toUInt64 <<< shift))) st
    keccakF st'
  let state := (List.range nBlocks).foldl absorbBlock (Array.replicate 25 0)
  -- Squeeze: first 32 state bytes, little-endian within each lane.
  ⟨((List.range 32).map fun i =>
    ((gL state (i / 8) >>> (8 * (i % 8)).toUInt64) &&& 0xff).toUInt8).toArray⟩

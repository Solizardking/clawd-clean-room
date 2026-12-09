/-
  Keccak-256 (original Keccak padding, domain byte 0x01), implemented from
  the public algorithm specification.

  State: 25 lanes of 64 bits held in an `Array UInt64`; lane (x, y) lives at
  index `x + 5 * y`. The sponge uses rate 136 bytes / capacity 512 bits and
  the Keccak-f[1600] permutation (24 rounds of θ, ρ, π, χ, ι).
-/

namespace KeccakRoom

/-- Rotate a 64-bit word left by `n` bits (`n` taken mod 64). -/
def rotl (v : UInt64) (n : Nat) : UInt64 :=
  let n := n % 64
  if n == 0 then v
  else (v <<< UInt64.ofNat n) ||| (v >>> UInt64.ofNat (64 - n))

/-- Rotation offsets r[x][y], stored at index `x * 5 + y`. -/
def rotOff : Array Nat := #[
  0, 36, 3, 41, 18,
  1, 44, 10, 45, 2,
  62, 6, 43, 15, 61,
  28, 55, 25, 21, 56,
  27, 20, 39, 8, 14]

/-- Round constants RC[0..23] for the ι step. -/
def roundConst : Array UInt64 := #[
  0x0000000000000001, 0x0000000000008082, 0x800000000000808A,
  0x8000000080008000, 0x000000000000808B, 0x0000000080000001,
  0x8000000080008081, 0x8000000000008009, 0x000000000000008A,
  0x0000000000000088, 0x0000000080008009, 0x000000008000000A,
  0x000000008000808B, 0x800000000000008B, 0x8000000000008089,
  0x8000000000008003, 0x8000000000008002, 0x8000000000000080,
  0x000000000000800A, 0x800000008000000A, 0x8000000080008081,
  0x8000000000008080, 0x0000000080000001, 0x8000000080008008]

/-- One round of Keccak-f[1600] with round constant `rc`. -/
def keccakRound (a : Array UInt64) (rc : UInt64) : Array UInt64 :=
  -- θ: column parities C[x], then D[x] = C[x-1] ⊕ rotl(C[x+1], 1)
  let c : Array UInt64 := (List.range 5).foldl
    (fun acc x => acc.set! x
      (a[x]! ^^^ a[x + 5]! ^^^ a[x + 10]! ^^^ a[x + 15]! ^^^ a[x + 20]!))
    (Array.replicate 5 0)
  let d : Array UInt64 := (List.range 5).foldl
    (fun acc x => acc.set! x
      (c[(x + 4) % 5]! ^^^ rotl c[(x + 1) % 5]! 1))
    (Array.replicate 5 0)
  let a1 : Array UInt64 := (List.range 25).foldl
    (fun acc i => acc.set! i (acc[i]! ^^^ d[i % 5]!)) a
  -- ρ and π combined: B[y][(2x + 3y) mod 5] = rotl(A[x][y], r[x][y])
  let b : Array UInt64 := (List.range 25).foldl
    (fun acc i =>
      let x := i % 5
      let y := i / 5
      acc.set! (y + 5 * ((2 * x + 3 * y) % 5)) (rotl a1[i]! rotOff[x * 5 + y]!))
    (Array.replicate 25 0)
  -- χ: A[x][y] = B[x][y] ⊕ ((¬B[x+1][y]) ∧ B[x+2][y])
  let a2 : Array UInt64 := (List.range 25).foldl
    (fun acc i =>
      let x := i % 5
      let y := i / 5
      acc.set! i
        (b[i]! ^^^ ((b[(x + 1) % 5 + 5 * y]! ^^^ 0xffffffffffffffff)
                      &&& b[(x + 2) % 5 + 5 * y]!)))
    (Array.replicate 25 0)
  -- ι: A[0][0] ⊕= RC
  a2.set! 0 (a2[0]! ^^^ rc)

/-- The full Keccak-f[1600] permutation: 24 rounds. -/
def permute (s : Array UInt64) : Array UInt64 :=
  (List.range 24).foldl (fun st r => keccakRound st roundConst[r]!) s

/-- Load 8 bytes starting at `off` as a little-endian 64-bit word. -/
def loadLane (bytes : Array UInt8) (off : Nat) : UInt64 :=
  (List.range 8).foldl
    (fun acc j => acc ||| (bytes[off + j]!.toUInt64 <<< UInt64.ofNat (8 * j)))
    0

/-- XOR one full 136-byte rate block into the first 17 lanes of the state. -/
def absorbBlock (s : Array UInt64) (block : Array UInt8) : Array UInt64 :=
  (List.range 17).foldl
    (fun acc i => acc.set! i (acc[i]! ^^^ loadLane block (8 * i))) s

/-- Keccak-256 sponge over the padded message. -/
def sponge (input : ByteArray) : ByteArray :=
  let rate : Nat := 136
  let data := input.data
  -- pad10*1 with Keccak domain byte: total pad length in 1..136.
  let padLen := rate - (data.size % rate)
  let padded : Array UInt8 :=
    if padLen == 1 then
      data.push 0x81
    else
      let p := (List.range (padLen - 2)).foldl (fun acc _ => acc.push 0) (data.push 0x01)
      p.push 0x80
  let numBlocks := padded.size / rate
  let state : Array UInt64 := (List.range numBlocks).foldl
    (fun st blk =>
      permute (absorbBlock st (padded.extract (blk * rate) (blk * rate + rate))))
    (Array.replicate 25 0)
  -- Squeeze: first 32 bytes of the state, lanes little-endian.
  (List.range 32).foldl
    (fun acc i =>
      acc.push ((state[i / 8]! >>> UInt64.ofNat (8 * (i % 8))) &&& 0xff).toUInt8)
    ByteArray.empty

end KeccakRoom

/-- Keccak-256 digest of `input` (32 bytes), as in the `sol_keccak256` syscall. -/
def keccak256 (input : ByteArray) : ByteArray :=
  KeccakRoom.sponge input

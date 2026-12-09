import KeccakImpl

def hexDigits : Array Char := "0123456789abcdef".toList.toArray

/-- Hex-encode a ByteArray, lowercase, no separators. -/
def hexOf (bs : ByteArray) : String :=
  bs.data.foldl (fun s b =>
    let n := b.toNat
    (s.push hexDigits[n / 16]!).push hexDigits[n % 16]!) ""

def hexVal (c : Char) : Nat :=
  if '0' <= c && c <= '9' then c.toNat - '0'.toNat
  else if 'a' <= c && c <= 'f' then c.toNat - 'a'.toNat + 10
  else 0

/-- Decode one hex line to bytes. -/
def unhex (line : String) : ByteArray :=
  let cs := line.toList.toArray
  ByteArray.mk (Array.range (cs.size / 2) |>.map fun i =>
    UInt8.ofNat (hexVal cs[2 * i]! * 16 + hexVal cs[2 * i + 1]!))

/-- Corpus format: first line is the case count, then one hex case per line. -/
def main (args : List String) : IO Unit := do
  let text ← IO.FS.readFile args[0]!
  let lines := text.splitOn "\n"
  let count := (lines[0]!).toNat!
  for line in lines.drop 1 |>.take count do
    IO.println (hexOf (keccak256 (unhex line)))

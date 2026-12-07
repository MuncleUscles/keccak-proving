import Init

namespace AnnexC.CollisionCount

def masks : List UInt32 :=
  [0x40c50b, 0x7f79f2, 0x4b4e0a, 0x72740c, 0x5357da, 0x1d1c9e, 0x04be6e,
   0x785246, 0x097cdc, 0x109e7e, 0x1f1454, 0x213cfc, 0x4cfcc8, 0x775770,
   0x187386, 0x818a16]

def xtime (a : UInt32) : UInt32 :=
  let shifted := a <<< 1
  if shifted &&& 0x10000 == 0 then shifted else shifted ^^^ 0x1100b

def mulLoop : Nat → UInt32 → UInt32 → UInt32 → UInt32
  | 0, _, _, acc => acc
  | n + 1, a, b, acc =>
    if b == 0 then acc
    else mulLoop n (xtime a) (b >>> 1) (if b &&& 1 == 0 then acc else acc ^^^ a)

def powers (x : UInt32) : List UInt32 :=
  ((List.range 23).foldl
    (fun acc _ => mulLoop 16 x (acc.headD 0) 0 :: acc) [1]).reverse

def evalMask (mask : UInt32) (powers : List UInt32) : UInt32 :=
  ((powers.zipIdx).foldl
    (fun acc (power, i) => if (mask >>> UInt32.ofNat i) &&& 1 == 0 then acc else acc ^^^ power) 0)

def insertPivot (value : UInt32) : List (UInt32 × UInt32) → Option (List (UInt32 × UInt32))
  | [] =>
    if value == 0 then none
    else some [(value &&& (0 - value), value)]
  | (bit, pivot) :: tail =>
    (insertPivot (if value &&& bit == 0 then value else value ^^^ pivot) tail).map
      ((bit, pivot) :: ·)

def collides (x : Nat) : Bool :=
  let ps := powers (UInt32.ofNat x)
  (masks.foldlM (fun pivots m => insertPivot (evalMask m ps) pivots) []).isNone

def countChunk (start length : Nat) : Nat :=
  (List.range length).foldl (fun n i => if collides (start + i) then n + 1 else n) 0

theorem zero_and_one_collide : countChunk 0 2 = 2 := by decide

end AnnexC.CollisionCount

#print axioms AnnexC.CollisionCount.zero_and_one_collide

-- Executable cross-check only. The final theorem must certify this count
-- and link the executable rank predicate to the deployed evaluator.
#eval AnnexC.CollisionCount.countChunk 0 65536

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

/-- Membership in the set of XORs of sublists of the supplied columns. -/
def xorSpan : List UInt32 → UInt32 → Prop
  | [], x => x = 0
  | v :: vs, x => xorSpan vs x ∨ xorSpan vs (x ^^^ v)

private theorem mask_xor (x y bit : UInt32) :
    (x ^^^ y) &&& bit = (x &&& bit) ^^^ (y &&& bit) := by
  apply UInt32.toBitVec_inj.mp
  apply BitVec.eq_of_getLsbD_eq
  intro i _
  simp [Bool.and_xor_distrib_right]

theorem xorSpan_zero_mask (columns : List UInt32) (bit x : UInt32)
    (zero : ∀ c ∈ columns, c &&& bit = 0) (member : xorSpan columns x) :
    x &&& bit = 0 := by
  induction columns generalizing x with
  | nil =>
    change x = 0 at member
    simp [member]
  | cons c cs ih =>
    have cZero := zero c (by simp)
    have tailZero : ∀ v ∈ cs, v &&& bit = 0 :=
      fun v h => zero v (List.mem_cons_of_mem _ h)
    rcases member with direct | shifted
    · exact ih x tailZero direct
    · have h := ih (x ^^^ c) tailZero shifted
      have recover : x ^^^ c ^^^ c = x := by simp [UInt32.xor_assoc]
      have distribute := mask_xor (x ^^^ c) c bit
      rw [recover, h, cZero] at distribute
      exact distribute

/-- A pivot bit absent from every tail column selects exactly one of the two
    cosets. This is the invariant needed to verify the executable rank test. -/
theorem eliminate_pivot (tail : List UInt32) (pivot bit x : UInt32)
    (bitNonzero : bit ≠ 0) (pivotBit : pivot &&& bit = bit)
    (tailZero : ∀ c ∈ tail, c &&& bit = 0)
    (xBit : x &&& bit = 0 ∨ x &&& bit = bit) :
    xorSpan (pivot :: tail) x ↔
      xorSpan tail (if x &&& bit == 0 then x else x ^^^ pivot) := by
  have distribute := mask_xor x pivot bit
  change (xorSpan tail x ∨ xorSpan tail (x ^^^ pivot)) ↔ _
  rcases xBit with zero | set
  · have impossible : ¬ xorSpan tail (x ^^^ pivot) := by
      intro member
      have z := xorSpan_zero_mask tail bit (x ^^^ pivot) tailZero member
      rw [distribute, zero, pivotBit] at z
      exact bitNonzero (by simpa using z)
    simp [zero, impossible]
  · have impossible : ¬ xorSpan tail x := by
      intro member
      exact bitNonzero (set.symm.trans (xorSpan_zero_mask tail bit x tailZero member))
    simp [set, bitNonzero, impossible]

def pivotBit (v : UInt32) : UInt32 :=
  UInt32.ofBitVec (BitVec.twoPow 32 v.toBitVec.ctz.toNat)

def insertPivot (value : UInt32) : List (UInt32 × UInt32) → Option (List (UInt32 × UInt32))
  | [] =>
    if value == 0 then none
    else some [(pivotBit value, value)]
  | (bit, pivot) :: tail =>
    (insertPivot (if value &&& bit == 0 then value else value ^^^ pivot) tail).map
      ((bit, pivot) :: ·)

def echelon : List (UInt32 × UInt32) → Prop
  | [] => True
  | (bit, pivot) :: tail =>
    bit ≠ 0 ∧ (∀ x : UInt32, x &&& bit = 0 ∨ x &&& bit = bit) ∧
    pivot &&& bit = bit ∧ (∀ c ∈ tail.map Prod.snd, c &&& bit = 0) ∧ echelon tail

theorem insert_rejects_exactly_span (basis : List (UInt32 × UInt32)) (value : UInt32)
    (valid : echelon basis) :
    (insertPivot value basis).isNone = true ↔ xorSpan (basis.map Prod.snd) value := by
  induction basis generalizing value with
  | nil =>
    by_cases h : value = 0 <;> simp [insertPivot, xorSpan, h]
  | cons pair tail ih =>
    obtain ⟨bit, pivot⟩ := pair
    obtain ⟨nonzero, mask, set, zero, rest⟩ := valid
    rw [List.map_cons]
    change (Option.map _ (insertPivot (if value &&& bit == 0 then value else value ^^^ pivot)
      tail)).isNone = true ↔ xorSpan (pivot :: tail.map Prod.snd) value
    rw [Option.isNone_map, ih _ rest]
    exact (eliminate_pivot _ pivot bit value nonzero set zero (mask value)).symm

private theorem lowBit_valid (v : UInt32) (nonzero : v ≠ 0) :
    let b := pivotBit v
    b ≠ 0 ∧ (∀ x : UInt32, x &&& b = 0 ∨ x &&& b = b) ∧ v &&& b = b := by
  have hv : v.toBitVec ≠ 0 := by
    intro h
    exact nonzero (UInt32.toBitVec_inj.mp h)
  let i := v.toBitVec.ctz.toNat
  have hi : i < 32 := BitVec.ctz_lt_iff_ne_zero.mpr hv
  have set : v.toBitVec.getLsbD i = true := BitVec.getLsbD_true_ctz_of_ne_zero hv
  refine ⟨?_, ?_, ?_⟩
  · intro zero
    have eq := congrArg (fun x : UInt32 => x.toBitVec.getLsbD i) zero
    simp [pivotBit, i, hi] at eq
  · intro x
    simp only [← UInt32.toBitVec_inj, UInt32.toBitVec_and, pivotBit,
      BitVec.and_twoPow]
    cases x.toBitVec.getLsbD i <;> simp [i] at *
  · apply UInt32.toBitVec_inj.mp
    simp [pivotBit, BitVec.and_twoPow, i, set]

private theorem reduce_bit (x pivot bit : UInt32)
    (mask : x &&& bit = 0 ∨ x &&& bit = bit) (set : pivot &&& bit = bit) :
    (if x &&& bit == 0 then x else x ^^^ pivot) &&& bit = 0 := by
  rcases mask with hz | hb
  · simp [hz]
  · by_cases empty : bit = 0
    · simp [empty]
    · simp [hb, empty, mask_xor, set]

theorem insert_preserves_echelon (basis next : List (UInt32 × UInt32)) (v : UInt32)
    (valid : echelon basis) (inserted : insertPivot v basis = some next) :
    echelon next ∧ (∀ bit : UInt32, v &&& bit = 0 →
      (∀ c ∈ basis.map Prod.snd, c &&& bit = 0) → ∀ c ∈ next.map Prod.snd, c &&& bit = 0) := by
  induction basis generalizing v next with
  | nil =>
    by_cases h : v = 0
    · simp [insertPivot, h] at inserted
    · simp [insertPivot, h] at inserted
      subst next
      have low := lowBit_valid v h
      exact ⟨⟨low.1, low.2.1, low.2.2, by simp, trivial⟩, by simp⟩
  | cons pair tail ih =>
    obtain ⟨bit, pivot⟩ := pair
    obtain ⟨nonzero, mask, set, zero, rest⟩ := valid
    let reduced := if v &&& bit == 0 then v else v ^^^ pivot
    change (insertPivot reduced tail).map ((bit, pivot) :: ·) = some next at inserted
    cases h : insertPivot reduced tail with
    | none => simp [h] at inserted
    | some updated =>
      simp [h] at inserted
      subst next
      have step := ih updated reduced rest h
      refine ⟨⟨nonzero, mask, set, step.2 bit (reduce_bit v pivot bit (mask v) set) zero,
        step.1⟩, ?_⟩
      intro keep vZero oldZero c member
      have pZero := oldZero pivot (by simp)
      rcases List.mem_cons.mp member with same | memTail
      · simpa [same] using pZero
      · have reducedZero : reduced &&& keep = 0 := by
          dsimp [reduced]
          split <;> simp [vZero, pZero, mask_xor]
        exact step.2 keep reducedZero (fun d hd => oldZero d (List.mem_cons_of_mem _ hd)) c memTail

def collides (x : Nat) : Bool :=
  let ps := powers (UInt32.ofNat x)
  (masks.foldlM (fun pivots m => insertPivot (evalMask m ps) pivots) []).isNone

def countChunk (start length : Nat) : Nat :=
  (List.range length).foldl (fun n i => if collides (start + i) then n + 1 else n) 0

set_option maxRecDepth 4096 in
theorem zero_and_one_collide : countChunk 0 2 = 2 := by decide

end AnnexC.CollisionCount

#print axioms AnnexC.CollisionCount.zero_and_one_collide
#print axioms AnnexC.CollisionCount.eliminate_pivot
#print axioms AnnexC.CollisionCount.insert_rejects_exactly_span
#print axioms AnnexC.CollisionCount.insert_preserves_echelon

-- Executable cross-check only. The final theorem must certify this count
-- and link the executable rank predicate to the deployed evaluator.
#eval AnnexC.CollisionCount.countChunk 0 65536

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

private theorem xor_swap (x y z : UInt32) :
    x ^^^ y ^^^ z = x ^^^ z ^^^ y := by
  rw [UInt32.xor_assoc, UInt32.xor_assoc, UInt32.xor_comm y z]

private theorem span_commute (tail : List UInt32) (a b x : UInt32) :
    xorSpan (a :: b :: tail) x ↔ xorSpan (b :: a :: tail) x := by
  simp only [xorSpan, xor_swap x a b]
  constructor <;> intro h <;> rcases h with (h | h) | (h | h)
  · exact Or.inl (Or.inl h)
  · exact Or.inr (Or.inl h)
  · exact Or.inl (Or.inr h)
  · exact Or.inr (Or.inr h)
  · exact Or.inl (Or.inl h)
  · exact Or.inr (Or.inl h)
  · exact Or.inl (Or.inr h)
  · exact Or.inr (Or.inr h)

private theorem span_add_pivot (tail : List UInt32) (pivot v x : UInt32) :
    xorSpan (pivot :: (v ^^^ pivot) :: tail) x ↔ xorSpan (v :: pivot :: tail) x := by
  have cancel : (x ^^^ pivot) ^^^ (v ^^^ pivot) = x ^^^ v := by
    rw [← UInt32.xor_assoc, xor_swap x pivot v]
    simp [UInt32.xor_assoc]
  simp only [xorSpan, ← UInt32.xor_assoc x v pivot, cancel]
  constructor <;> intro h <;> rcases h with (h | h) | (h | h)
  · exact Or.inl (Or.inl h)
  · exact Or.inr (Or.inr h)
  · exact Or.inl (Or.inr h)
  · exact Or.inr (Or.inl h)
  · exact Or.inl (Or.inl h)
  · exact Or.inr (Or.inl h)
  · exact Or.inr (Or.inr h)
  · exact Or.inl (Or.inr h)

theorem insertion_span (basis next : List (UInt32 × UInt32)) (v : UInt32)
    (inserted : insertPivot v basis = some next) (x : UInt32) :
    xorSpan (next.map Prod.snd) x ↔ xorSpan (v :: basis.map Prod.snd) x := by
  induction basis generalizing v next x with
  | nil =>
    by_cases h : v = 0
    · simp [insertPivot, h] at inserted
    · simp [insertPivot, h] at inserted
      subst next
      rfl
  | cons pair tail ih =>
    obtain ⟨bit, pivot⟩ := pair
    let reduced := if v &&& bit == 0 then v else v ^^^ pivot
    change (insertPivot reduced tail).map ((bit, pivot) :: ·) = some next at inserted
    cases h : insertPivot reduced tail with
    | none => simp [h] at inserted
    | some updated =>
      simp [h] at inserted
      subst next
      change xorSpan (pivot :: updated.map Prod.snd) x ↔
        xorSpan (v :: pivot :: tail.map Prod.snd) x
      have e : xorSpan (pivot :: updated.map Prod.snd) x ↔
          xorSpan (pivot :: reduced :: tail.map Prod.snd) x := by
        change (_ ∨ _) ↔ (_ ∨ _)
        exact or_congr (ih updated reduced h x) (ih updated reduced h (x ^^^ pivot))
      rw [e]
      unfold reduced
      split
      · exact span_commute _ _ _ _
      · exact span_add_pivot _ _ _ _

/-- A dependence exists when a new column is a combination of its predecessors. -/
def hasDependence (seen : List UInt32) : List UInt32 → Prop
  | [] => False
  | v :: vs => xorSpan seen v ∨ hasDependence (v :: seen) vs

inductive Selection : List UInt32 → Bool → UInt32 → Prop where
  | empty : Selection [] false 0
  | skip : Selection vs used x → Selection (v :: vs) used x
  | take : Selection vs used x → Selection (v :: vs) true (x ^^^ v)

private theorem empty_selection (h : Selection vs used x) : used = false → x = 0 := by
  induction h with
  | empty => intro _; rfl
  | skip _ ih => exact ih
  | take _ _ => simp

private theorem select_none (vs : List UInt32) : Selection vs false 0 := by
  induction vs with
  | nil => exact .empty
  | cons _ _ ih => exact .skip ih

theorem dependence_selection (seen pending : List UInt32) :
    hasDependence seen pending ↔ ∃ x, Selection pending true x ∧ xorSpan seen x := by
  induction pending generalizing seen with
  | nil =>
    constructor
    · exact False.elim
    · rintro ⟨x, h, _⟩
      cases h
  | cons v tail ih =>
    constructor
    · intro h
      rcases h with first | rest
      · exact ⟨v, by simpa using Selection.take (v := v) (select_none tail), first⟩
      · obtain ⟨x, picked, sx⟩ := (ih (v :: seen)).mp rest
        rcases sx with unshifted | shifted
        · exact ⟨x, .skip picked, unshifted⟩
        · exact ⟨x ^^^ v, .take picked, shifted⟩
    · rintro ⟨x, picked, sx⟩
      cases picked with
      | skip h => exact Or.inr ((ih _).mpr ⟨x, h, Or.inl sx⟩)
      | @take _ used y _ h =>
        cases used with
        | false =>
          have e := empty_selection h rfl
          subst y
          exact Or.inl (by simpa using sx)
        | true => exact Or.inr ((ih _).mpr ⟨y, h, Or.inr sx⟩)

theorem fold_detects_dependence (pending seen : List UInt32)
    (basis : List (UInt32 × UInt32)) (valid : echelon basis)
    (same : ∀ x, xorSpan (basis.map Prod.snd) x ↔ xorSpan seen x) :
    (pending.foldlM (fun pivots v => insertPivot v pivots) basis).isNone = true ↔
      hasDependence seen pending := by
  induction pending generalizing basis seen with
  | nil => simp [hasDependence, List.foldlM]
  | cons v tail ih =>
    have dependent := (insert_rejects_exactly_span basis v valid).trans (same v)
    cases h : insertPivot v basis with
    | none =>
      have hit : xorSpan seen v := dependent.mp (by simp [h])
      simp [List.foldlM, h, hasDependence, hit]
    | some next =>
      have miss : ¬ xorSpan seen v := by
        intro hit
        have no := dependent.mpr hit
        simp [h] at no
      have newValid := (insert_preserves_echelon basis next v valid h).1
      have newSame (x : UInt32) :
          xorSpan (next.map Prod.snd) x ↔ xorSpan (v :: seen) x :=
        (insertion_span basis next v h x).trans (or_congr (same x) (same (x ^^^ v)))
      simpa [List.foldlM, h, hasDependence, miss] using ih (v :: seen) next newValid newSame

def collides (x : Nat) : Bool :=
  let ps := powers (UInt32.ofNat x)
  (masks.foldlM (fun pivots m => insertPivot (evalMask m ps) pivots) []).isNone

theorem collides_iff_dependence (x : Nat) :
    collides x = true ↔
      hasDependence [] (masks.map fun m => evalMask m (powers (UInt32.ofNat x))) := by
  have recode (ms : List UInt32) (initial : List (UInt32 × UInt32)) :
      ms.foldlM (fun pivots m => insertPivot (evalMask m (powers (UInt32.ofNat x))) pivots)
        initial =
      (ms.map fun m => evalMask m (powers (UInt32.ofNat x))).foldlM
        (fun pivots v => insertPivot v pivots) initial := by
    induction ms generalizing initial with
    | nil => rfl
    | cons m ms ih =>
      simp only [List.map_cons, List.foldlM_cons]
      cases insertPivot (evalMask m (powers (UInt32.ofNat x))) initial <;> simp [ih]
  simp only [collides]
  rw [recode]
  exact fold_detects_dependence _ [] [] trivial (fun _ => Iff.rfl)

theorem collides_iff_nonempty_zero_xor (x : Nat) :
    collides x = true ↔
      Selection (masks.map fun m => evalMask m (powers (UInt32.ofNat x))) true 0 := by
  rw [collides_iff_dependence, dependence_selection]
  constructor
  · rintro ⟨v, picks, eq⟩
    change v = 0 at eq
    simpa [eq] using picks
  · intro h
    exact ⟨0, h, rfl⟩

/-- Evaluation of one Boolean input against an ordered column vector. -/
def pack : List UInt32 → List Bool → UInt32
  | c :: cs, b :: bs => if b then pack cs bs ^^^ c else pack cs bs
  | _, _ => 0

def difference : List Bool → List Bool → List Bool
  | a :: as, b :: bs => (a != b) :: difference as bs
  | _, _ => []

theorem pack_difference (cs : List UInt32) (a b : List Bool)
    (la : a.length = cs.length) (lb : b.length = cs.length) :
    pack cs (difference a b) = pack cs a ^^^ pack cs b := by
  induction cs generalizing a b with
  | nil => simp [pack]
  | cons c cs ih =>
    cases a with
    | nil => simp at la
    | cons x a =>
      cases b with
      | nil => simp at lb
      | cons y b =>
        simp at la lb
        have step := ih a b la lb
        have commute (p q r : UInt32) : p ^^^ (q ^^^ r) = q ^^^ (p ^^^ r) := by
          rw [← UInt32.xor_assoc, ← UInt32.xor_assoc, UInt32.xor_comm p q]
        cases x <;> cases y <;> simp [pack, difference, step]
        · exact UInt32.xor_assoc _ _ _
        · first | exact xor_swap _ _ _ | exact (UInt32.xor_assoc _ _ _).symm.trans (xor_swap _ _ _)
        · rw [UInt32.xor_assoc, commute c (pack cs b)]
          simp

theorem selected_input (h : Selection cs used value) :
    ∃ bits : List Bool, bits.length = cs.length ∧ bits.contains true = used ∧
      pack cs bits = value := by
  induction h with
  | empty => exact ⟨[], rfl, rfl, rfl⟩
  | skip _ ih =>
    obtain ⟨bits, length, found, eval⟩ := ih
    exact ⟨false :: bits, by simp [length], by simpa using found, by simpa [pack] using eval⟩
  | take _ ih =>
    obtain ⟨bits, length, _, eval⟩ := ih
    exact ⟨true :: bits, by simp [length], by simp, by simp [pack, eval]⟩

theorem input_selection (cs : List UInt32) (bits : List Bool)
    (len : bits.length = cs.length) :
    Selection cs (bits.contains true) (pack cs bits) := by
  induction cs generalizing bits with
  | nil =>
    cases bits with
    | nil => exact .empty
    | cons _ _ => simp at len
  | cons c cs ih =>
    cases bits with
    | nil => simp at len
    | cons b bits =>
      simp at len
      cases b
      · simpa [pack] using Selection.skip (v := c) (ih bits len)
      · simpa [pack] using Selection.take (v := c) (ih bits len)

theorem difference_contains (a b : List Bool) (len : a.length = b.length) :
    (difference a b).contains true = true ↔ a ≠ b := by
  induction a generalizing b with
  | nil => cases b <;> simp_all [difference]
  | cons x a ih =>
    cases b with
    | nil => simp at len
    | cons y b =>
      simp at len
      have rest : true ∈ difference a b ↔ a ≠ b := by simpa using ih b len
      cases x <;> cases y <;> simp [difference, rest]

theorem difference_length (a b : List Bool) (len : a.length = b.length) :
    (difference a b).length = a.length := by
  induction a generalizing b with
  | nil => cases b <;> simp [difference]
  | cons x as ih =>
    cases b with
    | nil => simp at len
    | cons y bs =>
      simp at len
      simp [difference, ih bs len]

theorem zero_xor_iff_packing_collision (cs : List UInt32) :
    Selection cs true 0 ↔ ∃ a b : List Bool,
      a.length = cs.length ∧ b.length = cs.length ∧ a ≠ b ∧ pack cs a = pack cs b := by
  constructor
  · intro h
    obtain ⟨a, len, found, eval⟩ := selected_input h
    have zeroPack (cols : List UInt32) : pack cols (List.replicate cols.length false) = 0 := by
      induction cols with
      | nil => rfl
      | cons _ cols ih => simpa [List.length_cons, List.replicate_succ, pack] using ih
    refine ⟨a, List.replicate cs.length false, len, by simp, ?_, eval.trans (zeroPack cs).symm⟩
    intro eq
    simp [eq] at found
  · rintro ⟨a, b, la, lb, diff, eq⟩
    have len := la.trans lb.symm
    have picked := input_selection cs (difference a b) ((difference_length a b len).trans la)
    rw [(difference_contains a b len).mpr diff, pack_difference cs a b la lb, eq, UInt32.xor_self] at picked
    exact picked

theorem collides_iff_packing_collision (x : Nat) :
    let cs := masks.map fun m => evalMask m (powers (UInt32.ofNat x))
    collides x = true ↔ ∃ a b : List Bool,
      a.length = cs.length ∧ b.length = cs.length ∧ a ≠ b ∧ pack cs a = pack cs b :=
  (collides_iff_nonempty_zero_xor x).trans (zero_xor_iff_packing_collision _)

def packWith (zero : F) (add : F → F → F) : List F → List Bool → F
  | c :: cs, b :: bs => if b then add (packWith zero add cs bs) c else packWith zero add cs bs
  | _, _ => zero

theorem pack_transport (embed : UInt32 → F) (zero : F) (add : F → F → F)
    (zero_eq : embed 0 = zero)
    (xor_eq : ∀ a b, embed (a ^^^ b) = add (embed a) (embed b))
    (cs : List UInt32) (bits : List Bool) :
    embed (pack cs bits) = packWith zero add (cs.map embed) bits := by
  induction cs generalizing bits with
  | nil => exact zero_eq
  | cons c cs ih =>
    cases bits with
    | nil => exact zero_eq
    | cons b bs => cases b <;> simp [pack, packWith, ih, xor_eq]

theorem collision_transport (x : Nat) (embed : UInt32 → F)
    (zero : F) (add : F → F → F) (zero_eq : embed 0 = zero)
    (xor_eq : ∀ a b, embed (a ^^^ b) = add (embed a) (embed b))
    (injective : ∀ a b, embed a = embed b → a = b) :
    let cs := masks.map fun m => evalMask m (powers (UInt32.ofNat x))
    collides x = true ↔ ∃ a b : List Bool, a.length = cs.length ∧ b.length = cs.length ∧
      a ≠ b ∧ packWith zero add (cs.map embed) a = packWith zero add (cs.map embed) b := by
  dsimp only
  have localCollision := collides_iff_packing_collision x
  dsimp only at localCollision
  rw [localCollision]
  constructor
  · rintro ⟨a, b, la, lb, ne, eq⟩
    refine ⟨a, b, la, lb, ne, ?_⟩
    rw [← pack_transport embed zero add zero_eq xor_eq,
      ← pack_transport embed zero add zero_eq xor_eq, eq]
  · rintro ⟨a, b, la, lb, ne, eq⟩
    refine ⟨a, b, la, lb, ne, injective _ _ ?_⟩
    rwa [pack_transport embed zero add zero_eq xor_eq,
      pack_transport embed zero add zero_eq xor_eq]

/-- Descending binary polynomial long division. The modulus is monic of
degree `degree`, and the shift counter starts above the largest quotient term. -/
def reducePolynomial (modulus : UInt32) (degree : Nat) : Nat → UInt32 → UInt32
  | 0, value => value
  | n + 1, value =>
    let high := (1 : UInt32) <<< UInt32.ofNat (degree + n)
    let next := if value &&& high == 0 then value else value ^^^ (modulus <<< UInt32.ofNat n)
    reducePolynomial modulus degree n next

def degreeOf (a : UInt32) : Nat := a.toNat.log2

def polynomialRemainder (value modulus : UInt32) : UInt32 :=
  let degree := degreeOf modulus
  reducePolynomial modulus degree (degreeOf value + 1 - degree) value

/-- Each step XORs a shifted copy of the modulus or leaves the input alone.
An evaluator at a root of the modulus annihilates all those shifted copies. -/
theorem reducePolynomial_preserves_eval (eval : UInt32 → F) (add : F → F → F)
    (zero : F) (add_zero : ∀ x, add x zero = x)
    (eval_xor : ∀ a b, eval (a ^^^ b) = add (eval a) (eval b))
    (modulus : UInt32) (degree steps : Nat) (value : UInt32)
    (annihilates : ∀ n < steps, eval (modulus <<< UInt32.ofNat n) = zero) :
    eval (reducePolynomial modulus degree steps value) = eval value := by
  induction steps generalizing value with
  | zero => rfl
  | succ steps ih =>
    simp only [reducePolynomial]
    rw [ih _ (fun n hn => annihilates n (Nat.lt_succ_of_lt hn))]
    split
    · rfl
    · rw [eval_xor, annihilates steps (Nat.lt_succ_self steps), add_zero]

theorem remainder_preserves_eval (eval : UInt32 → F) (add : F → F → F)
    (zero : F) (add_zero : ∀ x, add x zero = x)
    (eval_xor : ∀ a b, eval (a ^^^ b) = add (eval a) (eval b))
    (value modulus : UInt32)
    (annihilates : ∀ n < degreeOf value + 1 - degreeOf modulus,
      eval (modulus <<< UInt32.ofNat n) = zero) :
    eval (polynomialRemainder value modulus) = eval value :=
  reducePolynomial_preserves_eval eval add zero add_zero eval_xor _ _ _ _ annihilates

theorem remainder_columns_eval (eval : UInt32 → F) (add : F → F → F)
    (zero : F) (add_zero : ∀ x, add x zero = x)
    (eval_xor : ∀ a b, eval (a ^^^ b) = add (eval a) (eval b))
    (modulus : UInt32)
    (annihilates : ∀ m ∈ masks, ∀ n < degreeOf m + 1 - degreeOf modulus,
      eval (modulus <<< UInt32.ofNat n) = zero) :
    (masks.map (fun m => polynomialRemainder m modulus)).map eval = masks.map eval := by
  rw [List.map_map]
  apply List.map_congr_left
  intro m member
  exact remainder_preserves_eval eval add zero add_zero eval_xor m modulus (annihilates m member)

private theorem lt_power_of_top_bit_clear {value bit : Nat}
    (upper : value < 2 ^ (bit + 1))
    (clear : value.testBit bit = false) : value < 2 ^ bit := by
  apply Nat.lt_of_not_ge
  intro lower
  have nonzero : value ≠ 0 := by
    have positive := Nat.two_pow_pos bit
    omega
  have below := (Nat.log2_lt nonzero).2 upper
  have above : ¬ value.log2 < bit := fun h => Nat.not_lt_of_ge lower ((Nat.log2_lt nonzero).1 h)
  have atTop : value.log2 = bit := by omega
  have set := Nat.testBit_log2 nonzero
  rw [atTop, clear] at set
  contradiction

theorem reducePolynomial_degree_bound (modulus : UInt32) (nonzero : modulus.toNat ≠ 0)
    (steps : Nat) (value : UInt32) (width : degreeOf modulus + steps ≤ 32)
    (upper : value.toNat < 2 ^ (degreeOf modulus + steps)) :
    (reducePolynomial modulus (degreeOf modulus) steps value).toNat < 2 ^ degreeOf modulus := by
  induction steps generalizing value with
  | zero => exact upper
  | succ n ih =>
    let bit := degreeOf modulus + n
    have bitWidth : bit < 32 := by dsimp [bit]; omega
    have widthN : n < 32 := by dsimp [bit] at bitWidth; omega
    have modUpper : modulus.toNat < 2 ^ (degreeOf modulus + 1) :=
      (Nat.log2_lt nonzero).1 (Nat.lt_succ_self _)
    have shiftedUpper : (modulus.toNat <<< n) < 2 ^ (bit + 1) := by
      rw [Nat.shiftLeft_eq, show bit + 1 = degreeOf modulus + 1 + n by dsimp [bit]; omega, Nat.pow_add]
      exact Nat.mul_lt_mul_of_pos_right modUpper (Nat.two_pow_pos n)
    have bitLimit : 2 ^ bit < 2 ^ 32 := Nat.pow_lt_pow_right (by decide) bitWidth
    have shiftLimit : modulus.toNat <<< n < 2 ^ 32 :=
      Nat.lt_of_lt_of_le shiftedUpper (Nat.pow_le_pow_right (by decide) width)
    have highNat : ((1 : UInt32) <<< UInt32.ofNat bit).toNat = 2 ^ bit := by
      rw [UInt32.toNat_shiftLeft, UInt32.toNat_ofNat',
        Nat.mod_eq_of_lt (show bit < UInt32.size from Nat.lt_trans bitWidth (by decide)),
        Nat.mod_eq_of_lt bitWidth]
      simp [Nat.shiftLeft_eq, Nat.mod_eq_of_lt bitLimit]
    have shiftedNat : (modulus <<< UInt32.ofNat n).toNat = modulus.toNat <<< n := by
      rw [UInt32.toNat_shiftLeft, UInt32.toNat_ofNat',
        Nat.mod_eq_of_lt (show n < UInt32.size from Nat.lt_trans widthN (by decide)),
        Nat.mod_eq_of_lt widthN,
        Nat.mod_eq_of_lt shiftLimit]
    have shiftedBit : (modulus.toNat <<< n).testBit bit = true := by
      rw [Nat.testBit_shiftLeft]
      have h : n ≤ bit := by dsimp [bit]; omega
      simp [h, show bit - n = modulus.toNat.log2 by simp [bit, degreeOf],
        Nat.testBit_log2 nonzero]
    simp only [reducePolynomial]
    change (reducePolynomial modulus (degreeOf modulus) n
      (if value &&& ((1 : UInt32) <<< UInt32.ofNat bit) == 0 then value
       else value ^^^ (modulus <<< UInt32.ofNat n))).toNat < 2 ^ degreeOf modulus
    apply ih _ (Nat.le_of_lt bitWidth)
    apply lt_power_of_top_bit_clear
    · split
      · exact upper
      · rw [UInt32.toNat_xor, shiftedNat]
        exact Nat.xor_lt_two_pow upper shiftedUpper
    · have masked : (value &&& ((1 : UInt32) <<< UInt32.ofNat bit)).toNat.testBit bit =
          value.toNat.testBit bit := by
        rw [UInt32.toNat_and, highNat, Nat.testBit_and, Nat.testBit_two_pow_self, Bool.and_true]
      split
      · rename_i h
        have hz : value &&& ((1 : UInt32) <<< UInt32.ofNat bit) = 0 := by simpa using h
        simpa [hz] using masked.symm
      · rename_i h
        have set : value.toNat.testBit bit = true := by
          cases hb : value.toNat.testBit bit
          · exfalso
            apply h
            have hz : (value &&& ((1 : UInt32) <<< UInt32.ofNat bit)).toNat = 0 := by
              rw [UInt32.toNat_and, highNat]
              apply Nat.eq_of_testBit_eq
              intro i
              by_cases eq : bit = i
              · subst i
                simp [Nat.testBit_and, hb]
              · simp [Nat.testBit_and, Nat.testBit_two_pow_of_ne eq]
            have eq : value &&& ((1 : UInt32) <<< UInt32.ofNat bit) = 0 :=
              UInt32.toNat_inj.mp hz
            simp [eq]
          · rfl
        rw [UInt32.toNat_xor, shiftedNat, Nat.testBit_xor, set, shiftedBit]
        rfl

private theorem degreeOf_lt_width (value : UInt32) : degreeOf value < 32 := by
  by_cases h : value.toNat = 0
  · simp [degreeOf, h]
  · exact (Nat.log2_lt h).2 value.toBitVec.isLt

theorem polynomialRemainder_degree_bound (value modulus : UInt32)
    (nonzero : modulus.toNat ≠ 0) :
    (polynomialRemainder value modulus).toNat < 2 ^ degreeOf modulus := by
  unfold polynomialRemainder
  have hmodulus := degreeOf_lt_width modulus
  have hvalue := degreeOf_lt_width value
  apply reducePolynomial_degree_bound modulus nonzero
  · omega
  · by_cases h : value.toNat = 0
    · rw [h]
      exact Nat.two_pow_pos _
    · apply (Nat.log2_lt h).1
      change degreeOf value < degreeOf modulus + (degreeOf value + 1 - degreeOf modulus)
      omega

private theorem pack_degree_bound (degree : Nat) (cs : List UInt32)
    (columns : ∀ c ∈ cs, c.toNat < 2 ^ degree) (bits : List Bool) :
    (pack cs bits).toNat < 2 ^ degree := by
  induction cs generalizing bits with
  | nil => exact Nat.two_pow_pos _
  | cons c cs ih =>
    cases bits with
    | nil => exact Nat.two_pow_pos _
    | cons b bs =>
      have bound := ih (fun x hx => columns x (List.mem_cons_of_mem c hx)) bs
      cases b with
      | false => exact bound
      | true =>
        change ((pack cs bs) ^^^ c).toNat < 2 ^ degree
        rw [UInt32.toNat_xor]
        exact Nat.xor_lt_two_pow bound (columns c List.mem_cons_self)

def polynomialGcd : Nat → UInt32 → UInt32 → UInt32
  | 0, a, _ => a
  | n + 1, a, b =>
    if b == 0 then a else polynomialGcd n b (polynomialRemainder a b)

/-- Squaring a binary polynomial places coefficient i at position 2*i.
These masks interleave the low sixteen bits in four stages. -/
def squareCoefficients (a : BitVec 32) : BitVec 32 :=
  let a := a &&& 0xffff
  let a := (a ||| (a <<< 8)) &&& 0x00ff00ff
  let a := (a ||| (a <<< 4)) &&& 0x0f0f0f0f
  let a := (a ||| (a <<< 2)) &&& 0x33333333
  (a ||| (a <<< 1)) &&& 0x55555555

def polynomialSquare (a : UInt32) : UInt32 :=
  UInt32.ofBitVec (squareCoefficients a.toBitVec)

set_option maxHeartbeats 4000000 in
theorem squareCoefficients_correct (a : BitVec 32) :
    squareCoefficients a = (List.range 16).foldl (fun (acc : BitVec 32) i =>
      acc ^^^ (((a >>> i) &&& (1 : BitVec 32)) <<< (2*i))) 0 := by
  apply BitVec.eq_of_getLsbD_eq
  intro i hi
  have positions : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 ∨ i = 4 ∨ i = 5 ∨ i = 6 ∨ i = 7 ∨
      i = 8 ∨ i = 9 ∨ i = 10 ∨ i = 11 ∨ i = 12 ∨ i = 13 ∨ i = 14 ∨ i = 15 ∨
      i = 16 ∨ i = 17 ∨ i = 18 ∨ i = 19 ∨ i = 20 ∨ i = 21 ∨ i = 22 ∨ i = 23 ∨
      i = 24 ∨ i = 25 ∨ i = 26 ∨ i = 27 ∨ i = 28 ∨ i = 29 ∨ i = 30 ∨ i = 31 := by omega
  rcases positions with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [squareCoefficients, List.range_succ]

def frobenius (modulus : UInt32) (steps : Nat) (x : UInt32) : UInt32 :=
  (List.range steps).foldl
    (fun a _ => polynomialRemainder (polynomialSquare a) modulus) x

/-- Rabin's criterion for a degree which is a power of two. -/
def primePowerDegreeTest (degree : Nat) (modulus : UInt32) : Bool :=
  let x := polynomialRemainder 2 modulus
  let half := frobenius modulus (degree / 2) x
  (degree == 1 || polynomialGcd 32 modulus (half ^^^ x) == 1) &&
    (frobenius modulus (degree - degree / 2) half == x)

def modulusCollides (modulus : UInt32) : Bool :=
  ((masks.map (fun column => polynomialRemainder column modulus)).foldlM
    (fun basis column => insertPivot column basis) []).isNone

theorem modulusCollides_iff_collision (modulus : UInt32) :
    let cs := masks.map fun column => polynomialRemainder column modulus
    modulusCollides modulus = true ↔ ∃ a b : List Bool,
      a.length = cs.length ∧ b.length = cs.length ∧ a ≠ b ∧ pack cs a = pack cs b := by
  dsimp only
  unfold modulusCollides
  rw [fold_detects_dependence _ [] [] trivial (fun _ => Iff.rfl), dependence_selection]
  apply Iff.trans _ (zero_xor_iff_packing_collision _)
  constructor
  · rintro ⟨v, picks, eq⟩
    change v = 0 at eq
    simpa [eq] using picks
  · intro h
    exact ⟨0, h, rfl⟩

/-- A reduced-column collision is exactly a collision in the original encoder
evaluated at a root whose evaluation separates remainders below the degree. -/
theorem modulus_collision_at_root (modulus : UInt32) (nonzero : modulus.toNat ≠ 0)
    (eval : UInt32 → F) (zero : F) (add : F → F → F)
    (add_zero : ∀ x, add x zero = x) (eval_zero : eval 0 = zero)
    (eval_xor : ∀ a b, eval (a ^^^ b) = add (eval a) (eval b))
    (annihilates : ∀ m ∈ masks, ∀ n < degreeOf m + 1 - degreeOf modulus,
      eval (modulus <<< UInt32.ofNat n) = zero)
    (separates : ∀ a b : UInt32, a.toNat < 2 ^ degreeOf modulus →
      b.toNat < 2 ^ degreeOf modulus → eval a = eval b → a = b) :
    modulusCollides modulus = true ↔ ∃ a b : List Bool,
      a.length = masks.length ∧ b.length = masks.length ∧ a ≠ b ∧
      packWith zero add (masks.map eval) a = packWith zero add (masks.map eval) b := by
  let cs := masks.map fun column => polynomialRemainder column modulus
  have columns : ∀ c ∈ cs, c.toNat < 2 ^ degreeOf modulus := by
    intro c member
    obtain ⟨m, _, rfl⟩ := List.mem_map.mp member
    exact polynomialRemainder_degree_bound m modulus nonzero
  have length : cs.length = masks.length := List.length_map _
  have evaluation (bits : List Bool) :
      eval (pack cs bits) = packWith zero add (masks.map eval) bits := by
    rw [pack_transport eval zero add eval_zero eval_xor,
      remainder_columns_eval eval add zero add_zero eval_xor modulus annihilates]
  have collision := modulusCollides_iff_collision modulus
  change (modulusCollides modulus = true ↔ ∃ a b : List Bool,
    a.length = cs.length ∧ b.length = cs.length ∧ a ≠ b ∧ pack cs a = pack cs b) at collision
  rw [collision]
  rw [length]
  constructor
  · rintro ⟨a, b, la, lb, ne, eq⟩
    exact ⟨a, b, la, lb, ne, by rw [← evaluation a, ← evaluation b, eq]⟩
  · rintro ⟨a, b, la, lb, ne, eq⟩
    refine ⟨a, b, la, lb, ne, separates _ _ (pack_degree_bound _ cs columns a)
      (pack_degree_bound _ cs columns b) ?_⟩
    rwa [evaluation a, evaluation b]

/-- Minimality rules out evaluation collisions between distinct low-degree
binary polynomials, since their XOR is another low-degree polynomial. -/
theorem minimal_root_separates (degree : Nat) (eval : UInt32 → F) (zero : F)
    (add : F → F → F) (eval_xor : ∀ a b, eval (a ^^^ b) = add (eval a) (eval b))
    (add_self : ∀ x, add x x = zero)
    (minimal : ∀ a : UInt32, a.toNat < 2 ^ degree → eval a = zero → a = 0)
    (a b : UInt32) (aBound : a.toNat < 2 ^ degree) (bBound : b.toNat < 2 ^ degree)
    (eq : eval a = eval b) : a = b := by
  have bound : (a ^^^ b).toNat < 2 ^ degree := by
    rw [UInt32.toNat_xor]
    exact Nat.xor_lt_two_pow aBound bBound
  have vanishes : eval (a ^^^ b) = zero := by
    rw [eval_xor, eq, add_self]
  have same := congrArg (fun v : UInt32 => v ^^^ b) (minimal _ bound vanishes)
  simpa [UInt32.xor_assoc] using same

def oddCandidates (degree : Nat) : List Nat :=
  if degree == 1 then [2, 3]
  else (List.range (2^(degree-1))).map fun i => 2^degree + 2*i + 1

def tallyClasses (degree : Nat) (candidates : List Nat) (initial : Nat × Nat) : Nat × Nat :=
  candidates.foldl (fun (all, bad) m =>
    let modulus := UInt32.ofNat m
    if primePowerDegreeTest degree modulus then
      (all + 1, bad + (if modulusCollides modulus then 1 else 0))
    else (all, bad)) initial

def countCollisionClasses (degree : Nat) : Nat × Nat :=
  tallyClasses degree (oddCandidates degree) (0, 0)

def countClassRange (degree first count : Nat) : Nat × Nat :=
  tallyClasses degree ((List.range' first count).map fun i => 2^degree + 2*i + 1) (0, 0)

private theorem tallyClasses_offset (degree : Nat) (candidates : List Nat)
    (initial offset : Nat × Nat) :
    tallyClasses degree candidates (initial.1 + offset.1, initial.2 + offset.2) =
      let tallied := tallyClasses degree candidates initial
      (tallied.1 + offset.1, tallied.2 + offset.2) := by
  induction candidates generalizing initial with
  | nil => rfl
  | cons m ms ih =>
    rcases initial with ⟨all, bad⟩
    simp only [tallyClasses, List.foldl_cons]
    split
    · simpa only [tallyClasses, Nat.add_right_comm] using
        ih (all + 1, bad + if modulusCollides (UInt32.ofNat m) then 1 else 0)
    · exact ih (all, bad)

theorem countClassRange_append (degree first left right : Nat) :
    countClassRange degree first (left + right) =
    let a := countClassRange degree first left
    let b := countClassRange degree (first + left) right
    (a.1 + b.1, a.2 + b.2) := by
  unfold countClassRange
  rw [← List.range'_append_1 (s := first) (m := left) (n := right), List.map_append]
  simp only [tallyClasses, List.foldl_append]
  have h := tallyClasses_offset degree
    ((List.range' (first + left) right).map fun i => 2^degree + 2*i + 1)
    (0, 0) (countClassRange degree first left)
  simpa [countClassRange, tallyClasses, Nat.add_comm] using h

theorem degree_sixteen_full_range : countCollisionClasses 16 = countClassRange 16 0 32768 := by
  simp only [countCollisionClasses, oddCandidates, Nat.reduceBEq, Bool.false_eq_true, ite_false,
    List.range_eq_range', countClassRange, Nat.reduceSub, Nat.reducePow]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 12000000 in
theorem degree_sixteen_first_chunk : countClassRange 16 0 128 = (10, 8) := by decide

def weightedCount (degrees : List Nat) : Nat :=
  degrees.foldl (fun count degree => count + degree * (countCollisionClasses degree).2) 0

/-- Once minimal-polynomial fibers are constructed, rank is constant on
each fiber. This lemma reduces a count over represented challenges to
the weighted count over their polynomial classes. -/
theorem count_by_fibers (bad : A → Bool) (classes : List (List A × Bool))
    (invariant : ∀ c ∈ classes, ∀ x ∈ c.1, bad x = c.2) :
    ((classes.flatMap Prod.fst).filter bad).length =
      (classes.map fun c => if c.2 then c.1.length else 0).sum := by
  induction classes with
  | nil => rfl
  | cons c rest ih =>
    have here := invariant c (by simp)
    have later : ∀ d ∈ rest, ∀ x ∈ d.1, bad x = d.2 :=
      fun d hd => invariant d (List.mem_cons_of_mem c hd)
    have count : (c.1.filter bad).length = if c.2 then c.1.length else 0 := by
      cases flag : c.2
      · have no : ∀ x ∈ c.1, bad x = false := by
          intro x hx
          exact (here x hx).trans flag
        simpa [flag] using congrArg List.length
          (List.filter_eq_nil_iff.mpr (fun x hx => by simp [no x hx]) : c.1.filter bad = [])
      · have yes : ∀ x ∈ c.1, bad x = true := by
          intro x hx
          exact (here x hx).trans flag
        simpa [flag] using congrArg List.length
          (List.filter_eq_self.mpr yes : c.1.filter bad = c.1)
    simp [List.flatMap_cons, List.filter_append, count, ih later]

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem degree_one_and_two : countCollisionClasses 1 = (2, 2) ∧
    countCollisionClasses 2 = (1, 1) := by decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 8000000 in
theorem degree_four : countCollisionClasses 4 = (3, 3) := by decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 8000000 in
theorem degree_eight : countCollisionClasses 8 = (30, 30) := by decide

theorem small_degree_weight : weightedCount [1, 2, 4, 8] = 256 := by
  simp [weightedCount, degree_one_and_two.1, degree_one_and_two.2, degree_four, degree_eight]

def countChunk (start length : Nat) : Nat :=
  (List.range length).foldl (fun n i => if collides (start + i) then n + 1 else n) 0

set_option maxRecDepth 4096 in
theorem zero_and_one_collide : countChunk 0 2 = 2 := by decide

end AnnexC.CollisionCount

#print axioms AnnexC.CollisionCount.zero_and_one_collide
#print axioms AnnexC.CollisionCount.eliminate_pivot
#print axioms AnnexC.CollisionCount.insert_rejects_exactly_span
#print axioms AnnexC.CollisionCount.insert_preserves_echelon
#print axioms AnnexC.CollisionCount.insertion_span
#print axioms AnnexC.CollisionCount.fold_detects_dependence
#print axioms AnnexC.CollisionCount.collides_iff_dependence
#print axioms AnnexC.CollisionCount.collides_iff_nonempty_zero_xor
#print axioms AnnexC.CollisionCount.collides_iff_packing_collision
#print axioms AnnexC.CollisionCount.collision_transport
#print axioms AnnexC.CollisionCount.modulusCollides_iff_collision
#print axioms AnnexC.CollisionCount.degree_one_and_two
#print axioms AnnexC.CollisionCount.degree_four
#print axioms AnnexC.CollisionCount.count_by_fibers
#print axioms AnnexC.CollisionCount.small_degree_weight
#print axioms AnnexC.CollisionCount.remainder_columns_eval
#print axioms AnnexC.CollisionCount.modulus_collision_at_root
#print axioms AnnexC.CollisionCount.countClassRange_append
#print axioms AnnexC.CollisionCount.degree_sixteen_first_chunk
#print axioms AnnexC.CollisionCount.squareCoefficients_correct
#print axioms AnnexC.CollisionCount.minimal_root_separates

-- Executable cross-check only. The final theorem must certify this count
-- and link the executable rank predicate to the deployed evaluator.
#eval AnnexC.CollisionCount.countChunk 0 65536
#eval [1, 2, 4, 8, 16].map AnnexC.CollisionCount.countCollisionClasses
#eval AnnexC.CollisionCount.weightedCount [1, 2, 4, 8, 16]

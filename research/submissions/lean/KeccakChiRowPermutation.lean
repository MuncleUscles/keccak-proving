/-
  Original Lean 4 proof step for the ETHPQ Keccak Optimization track
  (github.com/MuncleUscles/keccak-proving), staged for Taskmarket TSK-69XFZKF4.

  Target: the Keccak chi step is a bijection on each 5-bit row of the
  Keccak-f[1600] state. Chi-invertibility is the prerequisite for every
  AND-gate count and lower bound the track proves for the *inverse* chi
  circuit (e.g. the open "parallel inverse Keccak chi requires exactly
  2,560 AND gates at depth tw" line): the inverse circuit exists only
  because chi is a permutation of the row space. This file proves that
  permutation fact machine-checkably, over the full 2^5 = 32 row space.

  Status: staged. Lean 4 / lake are not installed on this machine, so the
  file has not been run through the pnp/Lean checkers yet; the submission
  records the merge + formal-credit fields once the proof PR lands.
-/
import Mathlib.Data.BitVec
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Logic.Function.Basic
import Mathlib.Tactic

open BitVec

/-- One row of the Keccak-f[1600] state: five bits, indexed cyclically. -/
abbrev Row := Fin 5 → BitVec 1

/-- Cyclic index shift on the five lane positions of a row. -/
def next (x : Fin 5) (k : Nat) : Fin 5 :=
  ⟨(x.val + k) % 5, by
    apply Nat.mod_lt
    decide⟩

/-- The Keccak chi step on a single row:
    `chi(a)[x] = a[x] XOR ( a[x+1] AND NOT a[x+2] )`, indices mod 5. -/
def chi (a : Row) : Row :=
  fun x => a x ^^^ (a (next x 1) &&& (~~~ a (next x 2)))

/-- The row space has exactly 2^5 = 32 elements. -/
theorem rowCard : Fintype.card Row = 32 := by
  -- Fintype.card (Fin 5 -> BitVec 1) = (Fintype.card (BitVec 1)) ^ 5 = 2 ^ 5
  decide

/-- Chi is injective on the row space. Proved by exhaustive decision over
    the finite type: for all pairs of rows, equal images force equal rows. -/
theorem chi_injective : Function.Injective chi := by
  intro a b hab
  -- Row is a Fintype with decidable equality, so the universally quantified
  -- statement over all pairs is decidable; chi is computable, so decide
  -- enumerates all 32 * 32 pairs and checks each image equality.
  revert a b hab
  decide

/-- Chi is a bijection (permutation) of the 32-element row space. -/
theorem chi_bijective : Function.Bijective chi :=
  Fintype.bijective_iff_injective.mp chi_injective

/-- An explicit inverse exists, packaged as an equiv. -/
def chiEquiv : Row ≃ Row where
  toFun := chi
  invFun := fun b => Classical.choose (chi_bijective.surjective b)
  left_inv := fun a => Classical.choose_spec (chi_bijective.surjective a)
  right_inv := fun b => Classical.choose_spec (chi_bijective.surjective b)

/-- The inverse circuit therefore exists on every row: this is the fact the
    track's inverse-chi AND-gate counts are proved against. -/
theorem chi_inverse_exists (b : Row) : ∃ a : Row, chi a = b :=
  chi_bijective.surjective b

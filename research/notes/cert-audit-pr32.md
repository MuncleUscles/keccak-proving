# Structural audit of the 51-coefficient certificate in PR #32

## Problem and status

The exact binary polynomial RMFE width `d*(32)` is known to lie in `{50,51,52}`. PR #34 constructs `PolyRMFE 32 52`; PR #35 proves `5k <= 3d + 10`, hence `d >= 50` at `k = 32`. Closed PR #32 proves the stronger `5k <= 3d + 8` (`d >= 51` at `k = 32`) with a Lean artifact that its author reports passed all six kernels locally. Two worker runs exceeded the verification limit, so the result is not credited. This note does not reprove that theorem. It audits the certificate that the proof uses and extracts its shared structure, because the certificate is the part a compact resubmission must shrink.

## Artifact audited

- Repository: `MuncleUscles/keccak-proving`
- Commit: `9c259aebc0ab7aef400f5bf0fff1f839050711d5`
- Artifact: `research/artifacts/unrestricted-binary-packing-rate.json`
- Size: 27,409 bytes; SHA-256 `740289a43eb230206e831612b9c49c592c65c3ea07fed87f6ee47abe9e1842f0`
- Lean source inside the artifact: 25,643 bytes; theorem field: `WidthLadder.rate` (the artifact-level statement is small; the case analysis is in the source)
- The relevant definition is `dualWords : Nat -> Nat -> Nat -> List Nat`, an 80-entry pattern match. Every entry lists two or three bitmask vectors.

## Method

I parsed the `dualWords` table directly from the artifact JSON, treated each listed integer as a vector over GF(2) (bit `i` is coordinate `i`), and computed row rank by bitmask Gaussian elimination. I also computed the rank of each entry separately and counted vector frequencies. The script is reproduced below; the computation is deterministic and uses no external data.

## Findings

1. **80 certificate entries, 208 vector occurrences.** The entries split `48 x 3 + 32 x 2 = 208`. No entry contains a zero vector.
2. **Only 63 vectors are distinct.** The other 145 occurrences repeat a vector already listed in another entry.
3. **Global GF(2) rank is 14.** The 63 distinct vectors span a 14-dimensional subspace. One basis, sorted by pivot, is:
   `0x1, 0x2, 0x4, 0x8, 0x10, 0x20, 0x40, 0x81, 0x102, 0x204, 0x408, 0x810, 0x1428, 0x4488`.
   The largest vector is `20640 = 0x50a0`, consistent with the degree-15 table.
4. **Every entry is internally independent.** Each entry's rank equals its number of distinct vectors (2 or 3), and no entry repeats a vector. The repetition is strictly *across* entries, not within one.
5. **The sharing is heavy and non-uniform.** The most frequent vector, `16`, occurs 11 times; `4` occurs 8 times; `68`, `64` and `116` occur 7 times each; five vectors occur once. This is a shared functional bank, not 208 unrelated witnesses.

## Interpretation

The certificate is a **63-vector bank** reused across 80 group/subset pairs, with a 14-dimensional GF(2) span. A compact resubmission can hoist the 63-vector table (or the 14 basis vectors plus coordinates) into one shared definition instead of re-elaborating the same lists inside 80 branches. That is a concrete route to a smaller proof term and a shorter kernel check, which is the reported worker failure mode.

The basis also gives a normal form: every certificate vector is a GF(2) combination of the 14 basis vectors, so the dot products of a target functional with all 63 vectors are determined by its 14 basis dot products. This does **not** by itself reduce the per-entry checks below the two or three listed vectors: checking 14 basis products would be more work per entry. The gain is shared data and elaboration, not fewer pair obligations.

## Reproduction

Save the artifact as `unrestricted-binary-packing-rate.json` and run:

```python
import json, re
src = json.load(open("unrestricted-binary-packing-rate.json"))["source"]
rows = [(int(a), int(b), int(c), [int(x) for x in d.split(",")])
        for a, b, c, d in re.findall(r"\|\s*(\d+),(\d+),(\d+)\s*=>\s*\[([0-9,]+)\]", src)]
allv = [v for *_, vs in rows for v in vs]

def rank(vs):
    b = {}
    for x in vs:
        while x:
            k = x.bit_length() - 1
            if k in b:
                x ^= b[k]
            else:
                b[k] = x
                break
    return b

basis = rank(set(allv))
print(len(rows), len(allv), len(set(allv)), len(basis))
print(sorted(hex(x) for x in basis.values()))
```

Expected output:

```
80 208 63 14
['0x1', '0x2', '0x4', '0x8', '0x10', '0x20', '0x40', '0x81', '0x102', '0x204', '0x408', '0x810', '0x1428', '0x4488']
```

## Limitations

This is an audit of the certificate data, not a proof of `5k <= 3d + 8`. I did not replay the Lean proof: the local `pnp check --lean` rejected the source with "Pinned full Lean Docker image required" because the multi-gigabyte pinned image was not available in this environment. I therefore do **not** independently confirm the six kernels or the target/slot dot-product obligations; those remain the author's reported local result. I also did not profile the worker, so the claim that hoisting the table would bring the proof under the limit is a hypothesis, not a measurement. The basis compresses shared data but does not reduce the 2-3 per-entry checks. The theorem and the original certificate are the work of PR #32's author; this note only parses and rank-audits that artifact.

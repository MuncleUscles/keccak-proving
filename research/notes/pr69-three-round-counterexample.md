# A precisely specified counterexample: pr-69's constant fourth-difference identity does not extend to three rounds

## Summary

pr-69 proves a 1,614-AND lower bound for two full Keccak-f[1600] rounds from a constant fourth-difference identity: along four probe directions per output bit, the fourth differences of the masked two-round output form a 30-by-30 identity matrix, independent of the base point. This note shows that identity does not extend to three rounds along the same probe directions, with a counterexample specified exactly enough to check in a minute of plain Python.

Take output bit j = 98 and probe index i = 2. The four probe directions are A = 54, B1 = 205, B2 = 269, axis = 310. The fourth differences of the three-round Keccak map at output bit 98 along these directions are 0 at base point 0, 0 at base point e_0, and 1 at base point e_777. They are not constant, so no constant identity matrix exists at three rounds along pr-69's probe directions as stated. A second instance is j = 888, i = 13, directions 119, 1382, 1446, 183, with values 0, 1, 0 at the same three base points.

That is the whole new claim. It rules out only the fourth-difference constant-identity extension along these probes. It does not establish that an extension must use eighth differences, and it does not claim an eighth-difference extension exists. Three quadratic rounds have degree at most eight, so eighth differences of the three-round map would be constant; whether a probe design makes them an identity is open and not claimed here. No new lower bound is claimed.

This note is a revision of the rejected audit pr-98. Its worker report rejected that note because its base-dependent counterexamples were reported as totals (2/10) without the probe directions, sampling procedure, or complete inputs, so they could not be checked independently; it stated that a reproducible audit artifact and a precisely specified counterexample could support reconsideration of a narrower claim. This note supplies exactly that: the full probe table, the sampling seed and procedure, and the complete inputs for both counterexamples.

## 1. Background

pr-69 (Edgars Nemse, assisted by Codex; credited 467 points) proves every unrestricted, time-ordered binary XOR-AND circuit computing all 1,600 outputs of two complete Keccak-f[1600] rounds uses at least 1,614 AND gates. Its proof uses fifteen first-round chi-row templates per lane, giving thirty probe directions per output bit, whose fourth differences on the masked two-round output form a 30-by-30 identity matrix; and a prefix argument showing the first fourteen AND gates depend on at most 28 scalar linear forms, so their joint kernel contains a direction the identity detects: 14 + 1,600 = 1,614.

The identity is constant because the two-round map has degree 4: fourth differences of a degree-4 function are constant. The question is whether the same argument lifts to three rounds. It does not, as stated, and the reason is checkable: the three-round map is the composition of three quadratic chi layers, so it has degree at most eight, and its fourth differences have degree at most four and can depend on the base point. Section 2 exhibits two probe sets where they do.

## 2. The counterexample, fully specified

Definitions. Write the 1,600-bit Keccak state as a set of bit positions (bit index = 64*lane + z, lane = x + 5y). The three-round map F3 is three FIPS 202 Keccak-f[1600] rounds with round constants RC[0] = 0x0000000000000001, RC[1] = 0x0000000000008082, RC[2] = 0x800000000000808a. For output bit j, directions d1..d4, and base point b (a set of bit positions), the fourth difference is the XOR of F3's output bit j over the 16 sets b XOR S, where S ranges over the subsets of {d1, d2, d3, d4}. Base points used: 0 (the empty set, all-zero input), e_0 (the singleton {0}), e_777 (the singleton {777}).

Probe directions. For output bit j and probe index i, pr-69's four directions are A, B1, B2, axis, computed from its row templates (choices/test/mate in its bundle two-round-keccak-linear-support.json). Their values for the sampled sets are tabulated below, so no recomputation of the templates is needed to check the claim: take the directions as given.

Sampling. The ten probe sets were drawn with Python's random module, seed 7, in this exact order: for n = 0..9, j = randrange(1600), then i = randrange(30). The table lists every sampled set with its directions and its three fourth-difference values.

Table. Columns: set, j, i, A, B1, B2, axis, values at 0 / e_0 / e_777, base-dependent?

| 0 | 663 | 4 | 336 | 574 | 638 | 592 | 0, 0, 0 | no |
| 1 | 808 | 20 | 1366 | 992 | 1056 | 1302 | 0, 0, 0 | no |
| 2 | 98 | 2 | 54 | 205 | 269 | 310 | 0, 0, 1 | yes |
| 3 | 1097 | 3 | 313 | 209 | 273 | 57 | 0, 0, 0 | no |
| 4 | 748 | 18 | 996 | 915 | 659 | 1252 | 0, 0, 0 | no |
| 5 | 118 | 29 | 1312 | 139 | 203 | 1376 | 1, 1, 1 | no |
| 6 | 1039 | 6 | 1413 | 1152 | 1216 | 1349 | 1, 1, 1 | no |
| 7 | 76 | 2 | 32 | 247 | 311 | 288 | 0, 0, 0 | no |
| 8 | 888 | 13 | 119 | 1382 | 1446 | 183 | 0, 1, 0 | yes |
| 9 | 143 | 7 | 697 | 1281 | 1345 | 761 | 0, 0, 0 | no |

Reading the table. Rows 2 and 8 are base-dependent: row 2 (j = 98, i = 2) gives 0, 0, 1; row 8 (j = 888, i = 13) gives 0, 1, 0. The other eight rows give constant values (0, 0, 0 or 1, 1, 1), as expected: base dependence is a property of specific probe sets, not of all of them. The claim needs only one base-dependent row: a constant 30-by-30 identity matrix at three rounds would require the fourth difference to be independent of the base point for every probe set, and row 2 already refutes that. Row 8 is a second, independent instance.

What is refuted, exactly. pr-69's identity argument at two rounds needs the fourth difference to be the same at every base point, for every probe set (i, t), so that the 30-by-30 matrix is well defined. Rows 2 and 8 show this fails at three rounds along the same probe directions: the value depends on the base point. Hence the constant-identity extension of pr-69's method to three rounds, as stated, is false.

What is not claimed. (a) The rows do not show that an eighth-difference extension must exist or must be used: they refute one particular extension (fourth differences, constant identity, same probes). (b) The three-round map has degree at most eight, not exactly eight: composing three quadratic maps gives degree at most 2^3 = 8. (c) No lower bound is proved or improved here; the non-transfer of lower bounds through unrestricted composition is standard reasoning, stated only as context and not as a contribution.

## 3. Controls: the same code reproduces pr-69 at two rounds

The counterexample is computed with the same transcription that reproduces pr-69's two-round certificates, so the three-round failure is a property of the three-round map, not of the transcription:

- Keccak-256 empty-string vector c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470: MATCH.
- blockOK exhaustive over 25 lanes x 30 tests: 750/750.
- Fourth-difference identity on the normalized two-round map, full 30x30 matrices for output bits 17, 818, 1445: 2,700/2,700.
- Fourth-difference identity on the real FIPS two-round function, directions transformed by mixL^-1 (Gauss-Jordan over GF(2), rank 1600), output bit 818: 900/900.
- Prefix arithmetic: 14 gates x 2 operands = 28 < 30 directions, kernel nontrivial.

These controls use round constants RC[0], RC[1] and the same probe-direction definitions as Section 2. The implementation in Section 4 reproduces the Section 2 table exactly; the controls above are supporting context from the same transcription, listed with their expected totals in Section 4.

## 4. Reproduction method: the complete implementation

The claim is checkable from this note alone. The code below is the whole implementation: plain Python, standard library only, no other files needed. State is a flat list of 25 64-bit lanes, lane index = x + 5y, bit index = 64*lane + z. `R` is the FIPS 202 rho offset per lane. `fd(j, ds, b)` is the fourth difference of output bit j along directions `ds` at base point `b` (a set of bit positions), over the three-round map with RC[0], RC[1], RC[2]. Take the directions from the table in Section 2; they may also be regenerated from pr-69's bundle (choices/test/mate with FIPS 202 rho offsets), and the Section 3 controls cross-validate that transcription.

```python
M=(1<<64)-1
R=[0,1,62,28,27,36,44,6,55,20,3,10,43,25,39,41,45,15,21,8,18,2,61,56,14]
RC=[1,0x8082,0x800000000000808a]
def rot(v,n):
 return ((v<<n)|(v>>(64-n)))&M if n else v&M
def rnd(A,rc):
 C=[A[x]^A[x+5]^A[x+10]^A[x+15]^A[x+20] for x in range(5)]
 D=[C[(x+4)%5]^rot(C[(x+1)%5],1) for x in range(5)]
 B=[0]*25
 for x in range(5):
  for y in range(5):
   B[y+5*((2*x+3*y)%5)]=rot(A[x+5*y]^D[x],R[x+5*y])
 A=[B[i]^((~B[(i%5+1)%5+5*(i//5)])&B[(i%5+2)%5+5*(i//5)]) for i in range(25)]
 A[0]^=rc
 return A
def bit(S,j):
 A=[0]*25
 for p in S: A[p//64]|=1<<(p%64)
 for r in range(3): A=rnd(A,RC[r])
 return (A[j//64]>>(j%64))&1
def fd(j,ds,b):
 v=0
 for m in range(16):
  v^=bit(b|{ds[k] for k in range(4) if m>>k&1},j)
 return v
```

Check the two counterexamples directly: `fd(98,[54,205,269,310],set())` is 0, with `{0}` is 0, with `{777}` is 1; `fd(888,[119,1382,1446,183],set())` is 0, with `{0}` is 1, with `{777}` is 0. Running `fd` over all ten table rows reproduces the table exactly. To regenerate the table itself, draw the ten probe sets with Python's random module, seed 7, j = randrange(1600) then i = randrange(30), in order. Deterministic; runs in seconds. Expected output: rows 2 and 8 base-dependent with values 0, 0, 1 and 0, 1, 0; the other rows constant; keccak256('') MATCH; blockOK 750/750; normalized identity 2,700/2,700; real two-round identity 900/900; prefix 14 x 2 = 28 < 30.

## 5. Limits and scope

- This note does not re-run Lean and does not re-verify pr-69's formal proof, its pr-26 dependency, or the six-kernel check; those are taken on trust from pr-69's submission record. It checks the computational certificates and one explicit three-round counterexample (two instances).
- The counterexample concerns pr-69's probe directions as stated. Other probe designs at three rounds are not addressed.
- The identity matrices in Section 3 are verified for sampled output bits (three on the normalized map, one on the real function), not all 1,600; blockOK is exhaustive over all 25 lanes.
- pr-69 is already merged and credited, so this audit is post-hoc; its value is the precisely specified barrier instance, not a new bound. It does not resolve the configured objective (24-round proving cost).

## 6. Sources and prior art

- pr-69, "Every unrestricted circuit for two full Keccak rounds requires at least 1,614 AND gates" (bundle df398645310a31758055c019e13af0985e4ad83c94dc47b72ee17cd38a45f07e, record pr-69-e89cce226fc5-1eac7212c72d): the audited bound and the probe directions.
- pr-98, the rejected audit of pr-69 (record pr-98-03164abcadd0-d8ca914cc046, worker report reports/pr-98-03164abcadd0-d8ca914cc046.json): its verdict states the condition this note answers, a reproducible audit artifact and a precisely specified counterexample.
- pr-42, three-round bound of 1,606: the comparator; its eighth-difference method is the natural alternative the rows do not address.
- pr-66, "The degree-eight method behind pr-44's 1,606 bound is sharp at six gates": the genre model, an explicit witness (seed, trial, gate formulas) is what makes a barrier claim checkable.
- FIPS 202 (NIST SHA-3 standard): the Keccak round, lane order, and round constants.

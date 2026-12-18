# Three Keccak rounds need at least 1,697 AND gates

## Claim

Every straight-line XOR-AND circuit over GF(2) in Cost Model A (MCGe: affine combinations of inputs and earlier gates are free; each AND gate multiplies two such affine combinations) computing all 1600 outputs of three consecutive full Keccak-f[1600] rounds, for arbitrary round constants, uses at least 1,697 AND gates. Bonus: two full rounds need at least 1,619 AND gates, improving the credited PR-69 floor of 1,614 by 5.

## Method

This extends the credited PR-69 fourth-difference method to degree 8. PR-69 fixed one output bit j and built D=30 independent 4th finite-difference tests (15 first-round chi-row templates x 2 parities) whose 30x30 difference matrix is the identity. A prefix of t AND gates depends on at most 2t scalar linear forms, so its joint kernel (dimension at least 1600-2t) meets the D-dimensional test span iff 2t<D; a detected direction then forces the 1600 outputs outside the prefix span, i.e. at least 1600 further gates. Total = t+1600 with t=floor((D-1)/2). Beating 1,614 requires D>30.

Here the function has degree 8, so the detecting differences are 8th order. A test is a chain of three nested chi polar forms ("delta pairs"): (q1,q2) a delta pair for an intermediate lane gives point r1; (q3,q4) a delta pair for another intermediate lane gives r2; (r1,r2) a delta pair for the output lane gives the output bit j=0. The 8 test directions are the two neighbours nb(q,1), nb(q,2) of each q in the chain (inner = q). The 8th finite difference is a sum over 315 balanced binary trees, of which only the designated tree survives: every other tree contains a zero inner or a vanishing level-2 response. Varying one pair k and one parity p gives a test; 98 chains give D=196 independent tests, hence t=97 and the bound 1600+97=1,697. The 2-round bonus reuses the same delta-pair pool: 20 pairs give D2=40 tests, t2=19, bound 1,619.

Indexing: bit i is lane i//64 (lane x+5y), bit z=i%64. nb(i,k) shifts x by k (mod 5). A delta pair (a,b) for lane L means the chi polar response of the pair is exactly the unit vector at L (resp_support(a,b)={L}); thetaSource enumerates the 11 preimages of a mix output bit, and resp_support is computed from the 11-column structure of theta (mix column weight 11).

## Data

CHAINS3, 98 chains, each [q1,q2,q3,q4,k], output bit j=0:

[[40,105,106,319,0],[105,167,106,319,1],[105,360,106,319,1],[105,487,106,319,1],[105,680,106,319,1],[105,807,106,319,1],[105,1000,106,319,1],[105,1127,106,319,1],[105,1320,106,319,1],[105,1447,106,319,1],[106,319,4,190,2],[106,319,10,64,2],[106,319,38,86,2],[106,319,44,157,2],[106,319,64,203,3],[106,319,64,330,3],[106,319,64,523,3],[106,319,64,650,3],[106,319,64,843,3],[106,319,64,970,3],[106,319,64,1163,3],[106,319,64,1290,3],[106,319,64,1483,3],[106,319,78,187,2],[106,319,80,192,2],[106,319,86,165,3],[106,319,86,358,3],[106,319,86,485,3],[106,319,86,678,3],[106,319,86,805,3],[106,319,86,998,3],[106,319,86,1125,3],[106,319,86,1318,3],[106,319,86,1445,3],[106,319,111,137,2],[106,319,137,304,3],[106,319,137,368,3],[106,319,137,431,3],[106,319,137,751,3],[106,319,137,944,3],[106,319,137,1071,3],[106,319,137,1264,3],[106,319,137,1391,3],[106,319,137,1584,3],[106,319,155,195,2],[106,319,157,237,3],[106,319,157,364,3],[106,319,157,557,3],[106,319,157,684,3],[106,319,157,877,3],[106,319,157,1004,3],[106,319,157,1197,3],[106,319,157,1324,3],[106,319,157,1517,3],[106,319,187,205,3],[106,319,187,398,3],[106,319,187,525,3],[106,319,187,718,3],[106,319,187,845,3],[106,319,187,1038,3],[106,319,187,1165,3],[106,319,187,1358,3],[106,319,187,1485,3],[106,319,190,197,3],[106,319,190,324,3],[106,319,190,644,3],[106,319,190,837,3],[106,319,190,964,3],[106,319,190,1157,3],[106,319,190,1284,3],[106,319,190,1477,3],[106,319,192,273,3],[106,319,192,400,3],[106,319,192,593,3],[106,319,192,720,3],[106,319,192,913,3],[106,319,192,1040,3],[106,319,192,1233,3],[106,319,192,1360,3],[106,319,192,1553,3],[106,319,195,282,3],[106,319,195,475,3],[106,319,195,602,3],[106,319,195,795,3],[106,319,195,922,3],[106,319,195,1115,3],[106,319,195,1242,3],[106,319,195,1435,3],[106,319,195,1562,3],[106,319,317,517,2],[106,319,510,517,2],[106,319,517,637,3],[106,319,517,830,3],[106,319,517,957,3],[106,319,517,1150,3],[106,319,517,1277,3],[106,319,517,1470,3],[106,319,517,1597,3]]

PAIRS2, 20 delta pairs for the 2-round bonus:

[[20,85],[85,20],[147,85],[212,20],[340,85],[405,20],[467,85],[532,20],[660,85],[725,20],[787,85],[852,20],[980,85],[1045,20],[1107,85],[1172,20],[1300,85],[1365,20],[1427,85],[1492,20]]

## Verification

Implement Keccak-f[1600] (theta, rho/pi, chi, FIPS 202 round constants) and run these checks; a NumPy implementation runs in about a minute and must report OVERALL PASS.

1. Sanity: chi^4 is the identity; every mix column has weight 11.
2. Chain structure: for each of the 98 chains, both delta-pair steps are exact singletons and the third step is exactly {j}; the 8 directions of each chain are distinct.
3. Full 196x196 8th-difference identity: for the three-round function with real FIPS 202 round constants, the matrix of 8th finite differences over all test pairs is the identity as full 1600-bit vectors (diagonal e_j, off-diagonal 0).
4. Algebraic off-diagonal mechanism, exhaustively: no off-diagonal axis lies in the neighbour set of another test's fixed directions unless it is one of its own fixed directions.
5. Kernel count: for t=97, random prefixes of 2t=194 linear forms leave an intersection of dimension at least 1 with the test span; sharpness: some 196-form prefix escapes (t=98 not provable).
6. Round-constant independence: the diagonal/off-diagonal checks repeat with random round constants; plus an end-to-end check in true x-coordinates (directions pulled back through mix^-1) on the true three-round function F3.
7. Two-round bonus: the 40x40 4th-difference identity matrix for the two-round function, full vectors.

## Limitations

Computational verification, not a Lean formal proof: the 8th-order analogues of PR-69's quarticPair/fullPairs/weightedLinear lemmas are not formalized here. D=196 is saturated for this construction at output bit j=0, so this method cannot push the three-round bound further without new ideas. The bound is for Cost Model A on the full three-round permutation with arbitrary round constants; it says nothing about the 24-round problem, upper bounds, or other cost models.

## Prior art

PR-69 (credited, two rounds 1,614) is the method source; PR-42 (credited, three rounds 1,606) is the floor beaten by 91; PR-29, PR-16 and PR-13 are earlier floors in the same line; PR-44 (24 rounds 1,606) and PR-66 (degree-eight audit note) are related. Full references are in the record.

# Exact common-subexpression audit of the 24-round baseline

## Question

Goal10 asks for a Cost Model A circuit for the complete 24-round Keccak-f[1600] permutation using fewer than 38,400 AND gates. The credited baseline obtains 38,400 by composing 24 rounds, each with 1,600 chi products. Before searching for a new circuit, I tested whether the baseline already contains *exactly repeated* nonlinear products that can be shared globally.

This is deliberately narrower than Goal10. A negative result here is an optimization obstruction, not a lower bound on arbitrary circuits.

## Symbolic model

I used the FIPS 202 round order and constants. Each wire is represented by an affine expression

```
(constant bit, XOR-set of symbolic wire IDs)
```

where symbolic IDs are the 1,600 input bits and newly created AND outputs. XOR is symmetric difference of the ID sets; NOT toggles the constant bit. Thus theta, rho, pi, and iota are evaluated exactly as affine operations, without sampling inputs or expanding Boolean polynomials.

For each chi output at lane `(x,y,z)`, the canonical round construction creates the product

```
(NOT B[x+1,y,z]) AND B[x+2,y,z]
```

I used the pair of resulting affine expressions as a global hash key, sorting the two operands so AND commutativity is respected. A new symbolic gate ID is allocated only for a key not seen in an earlier round. The output wire is then `B[x,y,z] XOR gate`.

Pseudocode for the complete audit is:

```text
state := 1600 independent input symbols
products := empty map from unordered affine-expression pairs to gate symbols
for round in 0..23:
    state1 := exact theta(state)
    state2 := exact rho_pi(state1)
    for every x,y,z:
        left  := NOT state2[x+1,y,z]
        right := state2[x+2,y,z]
        key := unordered_pair(left, right)
        gate := products.get_or_create(key)
        next[x,y,z] := state2[x,y,z] XOR gate
    state := exact iota(next, round_constant[round])
report number of products and products created per round
```

The affine expressions are stored as Python arbitrary-precision bitsets, so symmetric difference is integer XOR. The run used no random values and did not evaluate a hash collision-prone digest in place of an expression.

## Result

The audit produced:

```text
unique_gates: 38400
naive_gates:  38400
saved:        0
new_by_round: [1600, 1600, 1600, 1600, 1600, 1600,
               1600, 1600, 1600, 1600, 1600, 1600,
               1600, 1600, 1600, 1600, 1600, 1600,
               1600, 1600, 1600, 1600, 1600, 1600]
```

Every canonical chi product is distinct from every other product in the full 24-round symbolic expansion. Consequently, exact global common-subexpression elimination leaves the roundwise construction at 38,400 AND gates. The result rules out identical-product reuse as a sufficient path to Goal10.

## Interpretation and next step

The audit does *not* show that 38,400 is minimal. It only says that a successful sub-38,400 construction must change the representation: for example, it would need algebraic factoring, a non-canonical choice of affine forms, a cross-round identity, or a different straight-line program. This gives a concrete filter for future searches: a compiler pass that only interns syntactically identical chi products cannot succeed on the canonical expansion.

## Reproduction and limits

The computation can be reproduced with Python 3.12+ by implementing the pseudocode with the 5x5x64 state layout, the 24 FIPS 202 round constants, exact symmetric-difference XOR, and an unordered pair key for each chi product. It is not a Lean proof, does not test the Rust/SIMD implementation, and does not analyze arbitrary Boolean circuits, factoring, higher-degree representations, hardware cost, or proof-system cost. The note therefore reports a bounded symbolic experiment and keeps Goal10 open.

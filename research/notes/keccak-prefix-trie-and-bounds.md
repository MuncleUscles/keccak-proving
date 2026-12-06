# Exact AND-Gate Cost Bounds for Arbitrary-Depth Keccak-256 Prefix Tries

**Track:** `keccak-proving` (Cost Model A `MCLe` / `XOR`-`AND` over `GF(2)`, non-formal `research-note`)
**Specification:** FIPS 202 `Keccak-f[1600]` (`ds = 0x01`, rate `136` B), PRs `#31`, `#57`, `#75`, `#94`, `#133`, `#146`, `#155`, `#163`, `#164`.

## 1. Exact Result & Gap Closed

PR `#163` (`ethereum_prefix_schedule`) proves that a prefix cache over `pad10*1`-padded `keccak256` streams (PR `#31`) preserves every digest and evaluates one absorption per distinct nonempty block prefix (`U = |T|` nodes in forest `T`), leaving AND-gate cost out of scope. PR `#133` shares round-0 products `(a xor u)(b xor v) = ab xor va xor ub xor uv` across `k` fixed two-block suffixes (`40,000 + 35,456k` ANDs, saving `1,600(k - 1)`), only for single-root depth-1 splits (`r = 1, U_int = 1, U_leaf = k`).

We prove the exact Cost Model A bound for **arbitrary-depth, multi-root, mixed-terminal tries `T`** with fixed non-root blocks, plus a barrier for variable branches:

1. **Fixed-Extension Trie Bound:** Let `T` have `U` distinct nonempty 136-byte prefixes, `r >= 1` depth-1 roots, `U_int` internal nodes (`>= 1` child in `T`), and `U_leaf = U - U_int` pure leaves.
   - Permutation caching alone (PR `#163` + PR `#57` readout) costs:
     $$\mathrm{MC}_{\mathrm{perm}}(T) = 38,400\,U_{\mathrm{int}} + 37,056\,U_{\mathrm{leaf}} = 37,056\,U + 1,344\,U_{\mathrm{int}}.$$
   - Sharing parent round-0 `chi` products across every internal node reduces the circuit size to:
     $$\mathrm{MC}_{\mathrm{trie}}(T) = 38,400\,U_{\mathrm{int}} + 35,456\,U_{\mathrm{leaf}} + 1,600\,r.$$
   - Subtracting gives the exact extra saving over PR `#163` + PR `#57`:
     $$\Delta \mathrm{AND} = \mathrm{MC}_{\mathrm{perm}}(T) - \mathrm{MC}_{\mathrm{trie}}(T) = 1,600\,(U_{\mathrm{leaf}} - r).$$
     Internal nodes cancel identically (`+1,600` to precompute parent `ab` minus `1,600` saved on own round 0), so the saving depends **only** on pure leaves minus roots (`U_leaf - r = sum_{u internal} (c_u - 1)`), independent of `U_int` and depth.
2. **Mixed Terminal-Internal Collisions:** Although `pad10*1` is injective on complete streams (PR `#31`), a complete `136d`-byte padded stream ending in `0x81`/`0x80` can match an internal block of a longer message. Counting it in `U_int` computes its full 1,600-bit state (`38,400` ANDs), yielding its 256-bit digest at `0` extra ANDs.
3. **Variable-Branch Separation:** If child blocks `B_c` are witnessed variables rather than fixed constants, expanding `(1 xor a xor u_c)(b xor v_c)` requires three variable products (`v_c a`, `u_c b`, `u_c v_c`) per bit (`4,800` ANDs/child vs `1,600` direct), giving zero round-0 sharing gain on arbitrary variable-block `#163` tries.

## 2. Proof

Split the `r` roots into `r_int` internal and `r_leaf` leaf roots (`r = r_int + r_leaf`), partitioning `T` into four classes:
- **Internal roots (`r_int`):** 24 rounds (`38,400`) + `1,600` shared `ab` products of `L(S)` (`L = pi o rho o theta`) = `40,000` ANDs each.
- **Leaf roots (`r_leaf`):** rounds `0..22` (`36,800`) + 256 readout ANDs in round 23 (PR `#57`) = `37,056` ANDs each.
- **Non-root internal nodes (`U_int - r_int`):** round 0 reconstructed via free affine ops from parent `L(S)` and `ab` (`L(S xor pad(B_c)) = L(S) xor L(pad(B_c))` with `L(pad(B_c))` constant); rounds `1..23` (`36,800`) + `1,600` shared `ab` for children = `38,400` ANDs each.
- **Non-root pure leaves (`U_leaf - r_leaf`):** `0` ANDs in round 0 + rounds `1..22` (`35,200`) + 256 readout ANDs = `35,456` ANDs each.

Summing gives `40,000*r_int + 37,056*r_leaf + 38,400*(U_int - r_int) + 35,456*(U_leaf - r_leaf) = 38,400*U_int + 35,456*U_leaf + 1,600*r`. Special cases: PR `#133` (`r=1, U_int=1, U_leaf=k`) gives `40,000 + 35,456k`; PR `#31`/`#75` single `L`-block chain (`r=1, U_int=L-1, U_leaf=1`) gives `38,400L - 1,344` (`0` extra saving); `k` disjoint 1-block leaves (`r=k, U_int=0, U_leaf=k`) give `37,056k`.

## 3. Interaction with `leanVM` Packed GKR & Soundness (`#94`, `#146`, `#155`, `#164`)

1. **Batch-padding cliff:** Proving `#163`'s `U` deduplicated permutations in `leanVM` `verify_keccak` (PRs `#146`, `#155`, `#164`) pads to `N(U) = max(512, 2^ceil(log2 U))` (`k_U = max(9, ceil(log2 U))`). Deduplication (`T -> U`) reduces GKR cost and `#164`'s adaptive soundness numerator `(1 + 2D)k + C_D` (`25k + 926` at `D = 12`) **iff** `k_U < k_T`, and `verify_layer`'s uniform degree-46 packed `chi` cannot exploit `#133` fixed-offset sharing, whereas Cost Model A captures every node and `1,600(U_leaf - r)` saving linearly.
2. **Soundness boundary:** Per-node errors across `#163`'s `U` trie nodes compose via PR `#94`'s product bound `1 - prod(1 - alpha_u)` (given parent state consistency), while PR `#164` composes the `D | 24` layers inside one GKR batch.

## 4. Independent Bit-for-Bit Reproduction

Run `verify_trie.cjs` with Node.js (`>= 22`) and `viem@2.45.1` to check `38,400*U_int + 35,456*U_leaf + 1,600*r` and bit-for-bit agreement with `viem` `keccak256` across 1- to 4-block, multi-root, unary, `#133`, and terminal-internal collision inputs.

```js
const assert = require('node:assert/strict');
const { keccak256 } = require('viem');

const MASK = (1n << 64n) - 1n;
const RHO = [
   0,  1, 62, 28, 27, 36, 44,  6, 55, 20,  3, 10, 43, 25, 39,
  41, 45, 15, 21,  8, 18,  2, 61, 56, 14,
];
const RC = [
  0x0000000000000001n, 0x0000000000008082n, 0x800000000000808an,
  0x8000000080008000n, 0x000000000000808bn, 0x0000000080000001n,
  0x8000000080008081n, 0x8000000000008009n, 0x000000000000008an,
  0x0000000000000088n, 0x0000000080008009n, 0x000000008000000an,
  0x000000008000808bn, 0x800000000000008bn, 0x8000000000008089n,
  0x8000000000008003n, 0x8000000000008002n, 0x8000000000000080n,
  0x000000000000800an, 0x800000008000000an, 0x8000000080008081n,
  0x8000000000008080n, 0x0000000080000001n, 0x8000000080008008n,
];

function rot(v, s) {
  const sh = BigInt(s);
  return ((v << sh) | (v >> (64n - sh))) & MASK;
}

function linear(st) {
  const c = Array.from({ length: 5 }, (_, x) =>
    st[x] ^ st[x + 5] ^ st[x + 10] ^ st[x + 15] ^ st[x + 20]
  );
  const out = Array(25);
  for (let x = 0; x < 5; x++) {
    const d = c[(x + 4) % 5] ^ rot(c[(x + 1) % 5], 1);
    for (let y = 0; y < 5; y++) {
      const i = x + 5 * y;
      out[y + 5 * ((2 * x + 3 * y) % 5)] = rot(st[i] ^ d, RHO[i]);
    }
  }
  return out;
}

function nextIdx(i, shift) {
  return i - (i % 5) + ((i % 5 + shift) % 5);
}

function pad101Blocks(msg) {
  const blocks = [];
  const full = Math.floor(msg.length / 136);
  for (let i = 0; i < full; i++) blocks.push(Buffer.from(msg.subarray(i * 136, (i + 1) * 136)));
  const tail = Buffer.alloc(136);
  msg.subarray(full * 136).copy(tail);
  tail[msg.length - full * 136] = 0x01;
  tail[135] ^= 0x80;
  blocks.push(tail);
  return blocks;
}

function blockToLanes(block) {
  return Array.from({ length: 25 }, (_, i) => (i < 17 ? block.readBigUInt64LE(i * 8) : 0n));
}

function stateToDigest(st) {
  const out = Buffer.alloc(32);
  for (let i = 0; i < 4; i++) out.writeBigUInt64LE(st[i], i * 8);
  return '0x' + out.toString('hex');
}

function evalTrie(messages) {
  let ands = 0;
  const prod = (a, b) => { ands += 64; return a & b; };
  const round = (st, r, width = 25) => {
    const b = linear(st);
    return b.slice(0, width).map((v, i) =>
      v ^ prod(MASK ^ b[nextIdx(i, 1)], b[nextIdx(i, 2)]) ^ (i === 0 ? RC[r] : 0n)
    );
  };

  const nodes = new Map();
  const roots = new Set();
  const msgKeys = [];
  for (const msg of messages) {
    let parentKey = '';
    const blocks = pad101Blocks(msg);
    for (let d = 0; d < blocks.length; d++) {
      const hex = blocks[d].toString('hex');
      const key = parentKey ? `${parentKey}|${hex}` : hex;
      if (!nodes.has(key)) {
        nodes.set(key, { block: blocks[d], parentKey, children: new Set(), isTerminal: false });
        if (parentKey === '') roots.add(key);
        else nodes.get(parentKey).children.add(key);
      }
      if (d === blocks.length - 1) { nodes.get(key).isTerminal = true; msgKeys.push(key); }
      parentKey = key;
    }
  }

  const digests = new Map();
  function visit(key, parentShare) {
    const node = nodes.get(key);
    const isInternal = node.children.size > 0;
    let st;
    if (node.parentKey === '') {
      st = round(blockToLanes(node.block), 0, 25);
    } else {
      const { parentLin, sharedAB } = parentShare;
      const dLin = linear(blockToLanes(node.block));
      st = parentLin.map((v, i) => {
        const j = nextIdx(i, 1), k = nextIdx(i, 2);
        return v ^ dLin[i] ^ parentLin[k] ^ dLin[k] ^ sharedAB[i] ^
          (parentLin[j] & dLin[k]) ^ (dLin[j] & parentLin[k]) ^ (dLin[j] & dLin[k]) ^
          (i === 0 ? RC[0] : 0n);
      });
    }
    for (let r = 1; r <= 22; r++) st = round(st, r, 25);
    if (isInternal) {
      st = round(st, 23, 25);
      if (node.isTerminal) digests.set(key, stateToDigest(st));
      const parentLin = linear(st);
      const sharedAB = parentLin.map((_, i) => prod(parentLin[nextIdx(i, 1)], parentLin[nextIdx(i, 2)]));
      for (const childKey of node.children) visit(childKey, { parentLin, sharedAB });
    } else {
      digests.set(key, stateToDigest(round(st, 23, 4)));
    }
  }
  for (const rKey of roots) visit(rKey, null);

  let uInt = 0, uLeaf = 0;
  for (const node of nodes.values()) { if (node.children.size > 0) uInt++; else uLeaf++; }
  const r = roots.size;
  assert.equal(ands, 38400 * uInt + 35456 * uLeaf + 1600 * r);
  return { ands, uInt, uLeaf, r, digests: msgKeys.map(k => digests.get(k)) };
}

let seed = 0x12345678;
const randBytes = n => Buffer.from(Array.from({ length: n }, () => {
  seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
  return seed >>> 24;
}));

const p1 = randBytes(136), p2 = randBytes(136), m1 = randBytes(136), m2 = randBytes(136);
const colPrefix = randBytes(135);
const msgs = [
  Buffer.concat([p1, randBytes(0)]), Buffer.concat([p1, randBytes(135)]),
  Buffer.concat([p1, m1, randBytes(10)]), Buffer.concat([p1, m1, randBytes(70)]),
  Buffer.concat([p1, m2, m1, randBytes(135)]), Buffer.concat([p2, randBytes(5)]),
  Buffer.concat([p2, m1, randBytes(40)]), colPrefix,
  Buffer.concat([colPrefix, Buffer.from([0x81]), randBytes(20)]), Buffer.alloc(0),
];
const res = evalTrie(msgs);
assert.deepEqual(res.digests, msgs.map(m => keccak256(m)));

// Unary chain (saving = 0) and PR #133 specialization (40000 + 35456k)
const unary = evalTrie([Buffer.concat([p1, m1, m2, randBytes(12)])]);
assert.equal(unary.ands, 38400 * 4 - 1344);
const pr133 = evalTrie([1, 2, 3, 4].map(i => Buffer.concat([p1, randBytes(i)])));
assert.equal(pr133.ands, 40000 + 35456 * 4);
console.log('PASS:', { ands: res.ands, uInt: res.uInt, uLeaf: res.uLeaf, r: res.r });
```

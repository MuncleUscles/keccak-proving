# Shared-prefix two-block Keccak-256 digests save an extra 1,600 ANDs at the split

Given one witnessed 136-byte prefix P and k >= 1 fixed suffixes T_i of 0 to 135 bytes, the k Ethereum digests Keccak-256(P || T_i) have a joint XOR-AND circuit of size at most **40,000 + 35,456k**. In particular, two digests use at most **110,912 ANDs**, saving 40,000 against two independent applications of the 75,456-AND two-block construction. The additional saving over sharing the prefix permutation alone is **1,600(k - 1)**. The suffixes and their lengths are circuit parameters, so the result covers different fixed suffix lengths without changing the circuit budget.

## Circuit and cost

Use the standard lane order, 24 round constants and round equations from the [Keccak specification](https://keccak.team/keccak_specs_summary.html), with Ethereum's byte delimiter 0x01 and rate 136 bytes as in [PR #31](https://github.com/MuncleUscles/keccak-proving/pull/31). The prefix fills the first rate block exactly. The second block B_i contains T_i plus its own padding, including the combined 0x81 byte for a 135-byte suffix. The eight capacity lanes of the block embedding are zero.

Compute the complete first permutation S = f(P || 0^512) once at a cost of 38,400 ANDs, using the [credited full-round circuit](https://github.com/MuncleUscles/keccak-proving/pull/10). In the first round of the second permutation, the linear map L = pi composed with rho and theta carries S xor B_i to L(S) xor L(B_i). The entries of L(B_i) are fixed bits.

For any output coordinate of chi, let a and b be its two nonlinear inputs in L(S), and u and v their fixed offsets in L(B_i). The product part obeys

    (a xor u)(b xor v) = ab xor va xor ub xor uv.

The last three terms are affine in the shared signals. The complement in chi adds one more linear term. Compute the 1,600 products ab once, then recover every branch's complete first-round state with free affine operations. Each branch needs rounds 1 through 22 in full and only the first 256 output coordinates in round 23, using [PR #57's readout](https://github.com/MuncleUscles/keccak-proving/pull/57). That adds 22 * 1,600 + 256 = 35,456 ANDs per suffix. The construction preserves both absorptions and every round. It counts two-input bit ANDs with affine operations free.

[PR #75](https://github.com/MuncleUscles/keccak-proving/pull/75) gives the separate-digest block ladder. [PR #101](https://github.com/MuncleUscles/keccak-proving/pull/101) demonstrates sharing across fixed Solidity mapping slots in a single absorption. Here sharing occurs after a full common absorption, with a variable 136-byte prefix and independently padded terminal blocks. The result is a circuit upper bound for this input family. It leaves open the globally minimal AND count and does not measure proof-system overhead or wall-clock time.

## Reproduction

Save the JavaScript block as `replay.cjs` and run it with Node.js and `viem@2.45.1` available. The checker compares all digest bytes with viem's independent Keccak implementation. It exercises empty and 135-byte suffixes, lane boundaries, and one-, two- and six-digest batches. It counts each variable-by-variable 64-bit lane product as 64 bit ANDs; masking and selection by fixed constants are free affine operations.

```js
const assert = require('node:assert/strict');
const {keccak256} = require('viem');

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

function rotate(value, offset) {
  const shift = BigInt(offset);
  return ((value << shift) | (value >> (64n - shift))) & MASK;
}

function linear(state) {
  const c = Array.from({length: 5}, (_, x) =>
    state[x] ^ state[x+5] ^ state[x+10] ^ state[x+15] ^ state[x+20]);
  const out = Array(25);
  for (let x = 0; x < 5; x++) {
    const d = c[(x+4)%5] ^ rotate(c[(x+1)%5], 1);
    for (let y = 0; y < 5; y++) {
      const i = x + 5*y;
      out[y + 5*((2*x + 3*y)%5)] = rotate(state[i] ^ d, RHO[i]);
    }
  }
  return out;
}

function lanes(block) {
  assert.equal(block.length, 136);
  return Array.from({length: 25}, (_, i) => i < 17 ? block.readBigUInt64LE(i*8) : 0n);
}

function terminal(suffix) {
  assert(suffix.length < 136);
  const block = Buffer.alloc(136);
  suffix.copy(block);
  block[suffix.length] = 1;
  block[135] ^= 128;
  return block;
}

function batch(prefix, suffixes) {
  let ands = 0;
  function product(a, b) {
    ands += 64;
    return a & b;
  }
  function next(i, shift) {
    return i - (i%5) + ((i%5 + shift)%5);
  }
  function round(state, r, width = 25) {
    const b = linear(state);
    return b.slice(0, width).map((v, i) =>
      v ^ product(MASK ^ b[next(i, 1)], b[next(i, 2)]) ^ (i === 0 ? RC[r] : 0n));
  }
  let state = lanes(prefix);
  for (let r = 0; r < 24; r++) state = round(state, r);
  const b = linear(state);
  const shared = b.map((_, i) => product(b[next(i, 1)], b[next(i, 2)]));
  const digests = suffixes.map(suffix => {
    const d = linear(lanes(terminal(suffix)));
    let branch = b.map((v, i) => {
      const j = next(i, 1), k = next(i, 2);
      return v ^ d[i] ^ b[k] ^ d[k] ^ shared[i] ^
        (b[j] & d[k]) ^ (d[j] & b[k]) ^ (d[j] & d[k]) ^
        (i === 0 ? RC[0] : 0n);
    });
    for (let r = 1; r <= 22; r++) branch = round(branch, r);
    const output = Buffer.alloc(32);
    round(branch, 23, 4).forEach((lane, i) => output.writeBigUInt64LE(lane, i*8));
    return '0x' + output.toString('hex');
  });
  return {ands, digests};
}

let sample = 0x45c2a7e9;
function bytes(length) {
  return Buffer.from(Array.from({length}, () => {
    sample = (Math.imul(sample, 1664525) + 1013904223) >>> 0;
    return sample >>> 24;
  }));
}
let checked = 0;
for (let trial = 0; trial < 32; trial++) {
  const prefix = trial === 0 ? Buffer.alloc(136) : bytes(136);
  const suffixes = [0, 1, 7, 8, 134, 135].map(bytes);
  for (const k of [1, 2, 6]) {
    const selected = suffixes.slice(0, k);
    const result = batch(prefix, selected);
    assert.equal(result.ands, 40000 + 35456*k);
    assert.deepEqual(result.digests, selected.map(t => keccak256(Buffer.concat([prefix, t]))));
    checked += k;
  }
}
console.log(`Verified ${checked} digests; two-branch circuit: 110912 ANDs`);
```

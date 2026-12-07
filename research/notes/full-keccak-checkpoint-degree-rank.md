# AND lower bounds for three full-round Keccak checkpoint interfaces

Let S_i be the complete 1,600-bit state after round i of FIPS 202 Keccak-p[1600,24], with all standard iota constants and arbitrary input S_0. An XOR–AND program pays one per binary AND of affine combinations of available wires. All affine operations and output readouts are free. For a segment length D, the output interface exposes S_D, S_(2D), ..., S_24. The circuit may share arbitrary intermediate gates between these outputs. In a second model, the circuit consists of independent consecutive segment programs, each of which receives only the preceding 1,600-bit boundary state, with no other carried signals. Both models return the full 24-round permutation as their last output.

| D | Required output rounds | Combined circuit lower bound | State-only segment circuit lower bound |
|---:|---|---:|---:|
| 6 | 6, 12, 18, 24 | 6,411 | 6,436 |
| 8 | 8, 16, 24 | 4,811 | 4,827 |
| 12 | 12, 24 | 3,211 | 3,218 |

The standard circuit from [credited PR #10](https://github.com/MuncleUscles/keccak-proving/pull/10) gives 38,400 ANDs in both models. Each combined bound improves the corresponding unfiltered rank lower bound of 1,600·(24/D) from the partial-output corollary of [credited PR #109](https://github.com/MuncleUscles/keccak-proving/pull/109). The latter's exact all-24-boundary result remains 38,400. [PR #144](https://github.com/MuncleUscles/keccak-proving/pull/144) supplies the motivation for D: its pinned leanVM argument schedules the 24 rounds as D rounds across 24/D segment lanes. This note models full binary boundary signals. It does not price packed GKR prover work, prescribe the verifier interface or change the protocol.

## Combined proof

Fix lane order x+5y, least-significant bit first. Restrict S_0 to lane 0 equal to an 18-bit input word, lane 1 equal to 2, and other lanes zero. For each Boolean output wire define the linear observation O(f) to be its ANF coefficients at the 12,616 masks of weight at least 13. This is a vector of XOR sums over subcubes. Let A_D have one column O(f) for each output bit in the checkpoint interface.

By the chronological degree theorem in [credited PR #44](https://github.com/MuncleUscles/keccak-proving/pull/44), AND gate j, numbered from one, has degree at most j+1 even after an affine restriction. Hence the first 11 gate outputs, all input wires and the constant have zero observation. Every observed output is a linear combination of the later gate observations. Therefore for m gates the rank is at most max(0,m-11). This allows arbitrary wiring, with no assumption of a gate ordering by rounds beyond the ordinary topological order of the circuit.

The replay computes rank 6,400, 4,800 and 3,200 respectively, giving the three combined bounds. Full column rank also means any r independent binary linear measurements of the listed intermediate checkpoint states together with the whole final state cost at least 1,611+r. The guarantee for the final state alone is already stronger in [credited PR #257](https://github.com/MuncleUscles/keccak-proving/pull/257), which gives 1,621 ANDs. The improvement here concerns the simultaneous output interface. In particular, sums of 1,600 per checkpoint, even with arbitrary sharing, are impossible.

## State-only segmentation proof

Inside each segment, use its actual slice of the 24 iota constants and apply the same observation argument at its input, now with 16 varying bits and weight threshold 11. The computed matrix has rank 1,600 separately for every segment of every listed D. Consequently the first nine gates in each segment are invisible to its observation, and each segment requires 1,609 ANDs. We can sum these bounds because the gate lists are disjoint and a prefix of Keccak rounds is a bijection, so the boundary inputs range over all states as the original input varies. Theta, rho, pi, chi and iota are bijective with the pinned geometry, as established by the inverse work in [credited PR #143](https://github.com/MuncleUscles/keccak-proving/pull/143). This argument does not apply the local bound to a segment that receives additional signals computed earlier.

## Exact replay

The implementation uses FIPS 202 lane conventions and the round tables covered by [credited PR #141](https://github.com/MuncleUscles/keccak-proving/pull/141). It checks the first four output lanes of the zero-state known answer, checks the first selected coefficient at each sampled boundary directly by subcube XOR, then performs binary elimination on packed rows. The D=6, 8 and 12 coefficient matrix SHA-256 values respectively are:

- b44e860e09681bc11a752f09e22a6ef38dd4ffd56ea16b891ae7488bc190375e
- e4b6b4ff6f3dc04f4f9292bb7b182fe085f48b785beb731795d16b6bfbd28c12
- 5e73bd8a2764b883c1ec64331824c00d6f0a96d9900ccb6fa4174aec702a3aaf

Rows are ordered by increasing mask and contain consecutive checkpoints in increasing round order, each encoded as 25 little-endian 64-bit words. Save the block as replay.py and run it with Python 3 and NumPy. The check evaluates all 24 rounds for each sample of the global restriction, and the isolated checks reevaluate each segment with fresh input. It uses integer XOR throughout. There are no imported Lean bundles. The mathematical dependencies are the degree lemma and the prefix bijections cited above.

~~~python
"""Exact GF(2) certificate for all 24 rounds with four full-state observations."""
import hashlib
import numpy as np

R = ((0,36,3,41,18),(1,44,10,45,2),(62,6,43,15,61),
     (28,55,25,21,56),(27,20,39,8,14))
RC = [int(x,16) for x in """
1 8082 800000000000808a 8000000080008000 808b 80000001
8000000080008081 8000000000008009 8a 88 80008009 8000000a
8000808b 800000000000008b 8000000000008089 8000000000008003
8000000000008002 8000000000000080 800a 800000008000000a
8000000080008081 8000000000008080 80000001 8000000080008008
""".split()]

def round_step(a, rc):
    c = [a[x]^a[x+5]^a[x+10]^a[x+15]^a[x+20] for x in range(5)]
    d = [c[(x-1)%5] ^ ((c[(x+1)%5]<<1)|(c[(x+1)%5]>>63))
         for x in range(5)]
    b = [None]*25
    for y in range(5):
        for x in range(5):
            t, r = a[x+5*y]^d[x], R[x][y]
            b[y+5*((2*x+3*y)%5)] = t if not r else (t<<r)|(t>>(64-r))
    a = [b[x+5*y]^((~b[(x+1)%5+5*y])&b[(x+2)%5+5*y])
         for y in range(5) for x in range(5)]
    a[0] ^= np.uint64(rc)
    return a

def coefficients(a, masks, n):
    a = np.stack(a,axis=1)
    for bit in range(n):
        h = 1<<bit
        chunks = a.reshape(-1,2*h,25)
        chunks[:,h:,:] ^= chunks[:,:h,:]
    return a[masks].astype('<u8',copy=False)

def binary_rank(matrix):
    pivots = {}
    for raw in matrix:
        x = int.from_bytes(raw.tobytes(),'little')
        while x:
            p = x.bit_length()-1
            if p not in pivots:
                pivots[p] = x
                break
            x ^= pivots[p]
    return len(pivots)


def main():
    n, w = 18, 13
    zero = [np.uint64(0)]*25
    for rc in RC:
        zero = round_step(zero,rc)
    assert [int(x) for x in zero[:4]] == [
        0xF1258F7940E1DDE7, 0x84D5CCF933C0478A, 0xD598261EA65AA9EE,
        0xBD1547306F80494D]
    masks = np.array([i for i in range(1<<n) if i.bit_count()>=w])
    assert len(masks)==12616
    a = [np.zeros(1<<n,dtype=np.uint64) for _ in range(25)]
    a[0][:] = np.arange(1<<n,dtype=np.uint64)
    a[1][:] = 2
    # Independent check of a selected coefficient by direct subcube XOR.
    m = int(masks[0])
    subs = np.array([i for i in range(1<<n) if i&m == i])
    blocks = {}
    for i, rc in enumerate(RC,1):
        a = round_step(a,rc)
        if i%6==0 or i%8==0:
            c = coefficients(a,masks,n)
            assert np.array_equal(c[0], np.bitwise_xor.reduce(
                np.stack(a,axis=1)[subs],axis=0))
            blocks[i]=c
    for depth in (6,8,12):
        rounds = list(range(depth,25,depth))
        matrix = np.concatenate([blocks[i] for i in rounds],axis=1)
        digest = hashlib.sha256(matrix.tobytes()).hexdigest()
        assert digest == {
            6: 'b44e860e09681bc11a752f09e22a6ef38dd4ffd56ea16b891ae7488bc190375e',
            8: 'e4b6b4ff6f3dc04f4f9292bb7b182fe085f48b785beb731795d16b6bfbd28c12',
            12: '5e73bd8a2764b883c1ec64331824c00d6f0a96d9900ccb6fa4174aec702a3aaf',
        }[depth]
        rank = binary_rank(matrix)
        print(depth,len(masks),rank,rank+w-2,digest,flush=True)
        assert rank == 1600*len(rounds)

def isolated():
    n, w = 16, 11
    masks = np.array([i for i in range(1<<n) if i.bit_count()>=w])
    for depth in (6,8,12):
        ranks = []
        for start in range(0,24,depth):
            a = [np.zeros(1<<n,dtype=np.uint64) for _ in range(25)]
            a[0][:] = np.arange(1<<n,dtype=np.uint64)
            a[1][:] = 2
            for rc in RC[start:start+depth]:
                a = round_step(a,rc)
            ranks.append(binary_rank(coefficients(a,masks,n)))
        print('isolated',depth,ranks,sum(ranks)+(w-2)*len(ranks),flush=True)
        assert ranks == [1600]*(24//depth)

if __name__ == '__main__':
    main()

    isolated()
~~~

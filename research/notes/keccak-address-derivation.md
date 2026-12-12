# Ethereum address derivation in Keccak's XOR-AND model: a 160-bit readout, exact first rounds for EOA/CREATE/CREATE2, and a 32-byte CREATE2 salt that does not saturate

Every Ethereum address is the last 20 bytes of a Keccak-256 digest:
- **EOA:** `keccak(pubkey)[12:]`, used for every ecrecover.
- **CREATE:** `keccak(rlp([sender, nonce]))[12:]`.
- **CREATE2:** `keccak(0xff‖deployer‖salt‖keccak(initcode))[12:]`. This covers counterfactual ERC-4337 and Safe accounts and Uniswap-style pools.

Circuits that prove these derivations need only 160 digest bits, and only part of the preimage is witnessed.

The model is the track's binary straight-line model, with XOR, NOT and constants free and AND cost 1. It uses the credited composition: an exact first round, then 22 full rounds of 1,600 ANDs, then the final-round readout [pr-57, pr-89, pr-106].

## 1. The 160-bit readout costs exactly 160 in the last round

The address is digest bytes 12–31. These are state bits 96–255: the upper half of lane (1,0) and all of lanes (2,0) and (3,0), all in row y=0. Theta, rho and pi are free, and iota touches lane (0,0) only. So each address bit is `b[x] ⊕ ¬b[x+1]·b[x+2]`, with exactly one AND.

With the round input unrestricted, the 160 quadratic parts are distinct monomials `b[x+1,0,z]·b[x+2,0,z]` of the chi inputs, which are an invertible linear image of the round input. By the output-span argument of pr-13 and pr-89, at least 160 ANDs are needed. pr-57's 256-product readout therefore drops to 160 for every address circuit, a saving of 96. The earlier rounds gain nothing: the needed b-bits depend through theta on all 320 column parities, the same obstruction pr-80 records.

## 2. Exact first rounds and composed upper bounds

Here `rank` is the exact first-round multiplicative complexity over the witness bytes, with the other bytes public constants. It is checked twice: by the pr-89 compiler, generalised to any witness byte set, and by word-level second differences. The total is `rank + 22·1600 + 160`, an upper bound compared with pr-57's 37,056 one-block digest bound.

| derivation (witness) | preimage B | witness bytes | first round | total ANDs | vs 37,056 |
|---|---:|---|---:|---:|---:|
| EOA (pubkey) | 64 | 0–63 | 1,600 | **36,960** | −96 |
| CREATE, nonce < 128, sender | 23 | 2–21 | 1,305 | **36,665** | −391 |
| CREATE, nonce < 128, sender + nonce | 23 | 2–22 | 1,366 | 36,726 | −330 |
| CREATE, nonce 128–255, sender + nonce | 24 | 2–21, 23 | 1,363 | 36,723 | −333 |
| CREATE2, deployer (fixed salt and initcode) | 85 | 1–20 | 1,298 | **36,658** | −398 |
| CREATE2, salt (fixed deployer and initcode) | 85 | 21–52 | **1,536** | **36,896** | −160 |
| CREATE2, initcode hash | 85 | 53–84 | 1,600 | 36,960 | −96 |

For every row, each composed circuit is evaluated on 6 witnesses (all-0xff and random). The output matches a word-level Keccak and, with `--oracle`, PyCryptodome's Keccak-256 address. The CREATE sender row agrees with pr-106's 32-byte table at offset 2 (1,305). The same code reproduces several credited values: pr-89's 1,280 for the leading 20 bytes, and pr-106's 1,566 and 1,238 (32-byte preimage) and 1,517 and 1,224 (trailing windows of a 135-byte preimage).

## 3. A 32-byte witness inside a longer preimage does not saturate

pr-106 found that every window of 29 bytes or more saturates at 1,600, inside a **32-byte** preimage. In a one-block preimage that is no longer true. The quadratic coefficients depend only on which bit positions are variable, because padding and public bytes enter affinely, so a 135-byte preimage gives the profile for every one-block length.

- **32-byte witness by start offset 0–103:** the rank is 1,600 at offsets 0–8, 32–56 and 64–88. It falls linearly to **1,536 at offsets 16–24** (and 96), 1,595 at 57–63, and **1,534 at 97–103**. 45 of the 104 offsets stay below 1,600.
- **Width needed to saturate, by start offset:** 24 bytes at offsets 0, 8, 40, 48, 56, 72, 80 and 88. For start offsets 9–40 the window must run to byte 64, which needs up to **55 bytes** (offset 9). No window starting at byte 89 or later saturates within one block.
- **20-byte windows:** from 1,168 (offset 109) to 1,320 (offset 82). pr-106 found 1,238 to 1,305 inside a 32-byte preimage.

The CREATE2 salt sits at offset 21, inside the 1,536 band. So the most common CREATE2 pattern saves 64 in the first round on top of the readout. Its salt is witnessed, either directly or as `keccak(…)` in Safe, Uniswap V3 and ERC-4337 factories. The CREATE2 initcode-hash position (offset 53) saturates.

## 4. Scope

- **Exact:** the first-round rows, for the whole 1,600-bit first-round state, and the last-round readout taken in isolation.
- **Not exact:** totals compose the credited schedule, so they are upper bounds. Whole-digest minima, Goal10, multi-block preimages, lookup or R1CS costs and EVM gas are out of scope.
- **Verification:** this is computational mathematics in Python, with two rank routines and an oracle replay. It has no Lean proof.
- **Public constants in the replay:** placeholders. The ranks do not depend on them. The circuits do, and are recompiled per constant.

## Reproduce

Save the block as `replay.py`. `python3 replay.py` checks every table row with both rank methods and the circuit replay. `--oracle` adds PyCryptodome. `--profile` prints the §3 profile (about 15 s).

```python
"""Address-derivation Keccak-256 circuits: exact first round on a witness byte set (pr-89 compiler,
generalised), 22 full rounds, 160-bit readout. python3 replay.py [--oracle] [--profile]"""
import sys
from random import Random
R=((0,36,3,41,18),(1,44,10,45,2),(62,6,43,15,61),(28,55,25,21,56),(27,20,39,8,14))
RC=tuple(int(s,16) for s in """1 8082 800000000000808a 8000000080008000 808b 80000001 8000000080008081
8000000000008009 8a 88 80008009 8000000a 8000808b 800000000000008b 8000000000008089 8000000000008003
8000000000008002 8000000000000080 800a 800000008000000a 8000000080008081 8000000000008080 80000001
8000000080008008""".split())
M=(1<<64)-1
rot=lambda v,s:((v<<s)|(v>>(64-s)))&M if s else v
def tp(a):  # theta, rho, pi
    c=[a[x]^a[x+5]^a[x+10]^a[x+15]^a[x+20] for x in range(5)];b=[0]*25
    for y in range(5):
        for x in range(5):b[y+5*((2*x+3*y)%5)]=rot(a[x+5*y]^c[(x-1)%5]^rot(c[(x+1)%5],1),R[x][y])
    return b
def rnd(a,rc):
    b=tp(a);o=[b[i]^(~b[5*(i//5)+(i+1)%5]&b[5*(i//5)+(i+2)%5]) for i in range(25)];o[0]^=rc;return o
bid=lambda x,y,z:64*(x+5*y)+z%64
def bits(v):
    while v:l=v&-v;yield l.bit_length()-1;v^=l
def block(p):
    m=bytearray(p)+bytes(136-len(p));m[len(p)]^=1;m[135]^=0x80;return int.from_bytes(m,"little")
def compile1(pre,wit):  # first round as affine forms over witness bits; bit n = constant 1
    pos=[8*o+k for o in wit for k in range(8)];n=len(pos);one=1<<n;ix={p:i for i,p in enumerate(pos)};blk=block(pre)
    inp=lambda x,y,z:1<<ix[bid(x,y,z)] if bid(x,y,z) in ix else (one if blk>>bid(x,y,z)&1 else 0)
    b=[0]*1600
    for x in range(5):
        for y in range(5):
            for z in range(64):
                v=inp(x,y,z)
                for j in range(5):v^=inp((x-1)%5,j,z)^inp((x+1)%5,j,z-1)
                b[bid(y,(2*x+3*y)%5,z+R[x][y])]=v
    piv,g,out={},[],[]
    for i,bi in enumerate(b):
        x,y,z=i//64%5,i//320,i%64;a,c=one^b[bid((x+1)%5,y,z)],b[bid((x+2)%5,y,z)];u,v=a&one-1,c&one-1
        af=(u&v)^(v if a&one else 0)^(u if c&one else 0)^(one if a&c&one else 0);q=0
        for j in bits(u):
            for k in bits(v):
                if j!=k:h,l=max(j,k),min(j,k);q^=1<<(h*(h-1)//2+l)
        cb=0
        while q:
            p=q.bit_length()-1
            if p not in piv:gg=1<<len(g);g.append((a,c,af));piv[p]=(q,cb^gg);cb=gg;break
            q^=piv[p][0];cb^=piv[p][1]
        out.append((bi^af^(one if i<64 and RC[0]>>i&1 else 0),cb))
    return pos,g,out
def rank2(pre,wit):  # independent: second differences of the word-level round
    pos=[8*o+k for o in wit for k in range(8)];blk=block(pre)
    for p in pos:blk&=~(1<<p)
    f=lambda m:sum(v<<64*j for j,v in enumerate(rnd([((blk^m)>>64*i)&M for i in range(25)],RC[0])))
    z=f(0);s=[f(1<<p) for p in pos];piv={}
    for i in range(len(pos)):
        for j in range(i):
            c=f(1<<pos[i]|1<<pos[j])^s[i]^s[j]^z
            while c:
                p=c.bit_length()-1
                if p not in piv:piv[p]=c;break
                c^=piv[p]
    return len(piv)
ADDR=range(96,256)  # digest bytes 12..31: lane1 bits 32..63, lanes 2 and 3 (row y=0)
def run(pre,wit,C,msg):  # evaluate the circuit; return (address, AND count)
    pos,g,out=C;w=int.from_bytes(msg,"little");x=1<<len(pos)
    for i,p in enumerate(pos):x|=(w>>p&1)<<i
    par=lambda m:(m&x).bit_count()&1;q=0
    for i,(a,b,c) in enumerate(g):q|=(par(a)&par(b)^par(c))<<i
    y=0
    for i,(a,c) in enumerate(out):y|=(par(a)^(q&c).bit_count()&1)<<i
    st=[y>>64*j&M for j in range(25)];n=len(g)
    for rc in RC[1:-1]:st=rnd(st,rc);n+=1600
    b=tp(st);o=0
    for t in ADDR:  # one AND per needed chi output; lanes 1..3 get no iota bit
        L,z=t//64,t%64;o|=(b[L]>>z&1^((~b[(L+1)%5]&b[(L+2)%5])>>z&1))<<(t-96);n+=1
    return o.to_bytes(20,"little"),n
S=bytes(range(0xa0,0xb4));SALT=bytes(32);IH=bytes.fromhex("c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470")
CASES=[("EOA pubkey",bytes(64),range(64),1600),("CREATE nonce<128 sender",b"\xd6\x94"+S+b"\x05",range(2,22),1305),
 ("CREATE nonce<128 sender+nonce",b"\xd6\x94"+S+b"\x05",range(2,23),1366),("CREATE nonce 128..255 sender+nonce",b"\xd7\x94"+S+b"\x81\x9a",[*range(2,22),23],1363),
 ("CREATE2 deployer",b"\xff"+S+SALT+IH,range(1,21),1298),("CREATE2 salt",b"\xff"+S+SALT+IH,range(21,53),1536),
 ("CREATE2 initcode hash",b"\xff"+S+SALT+IH,range(53,85),1600)]
if __name__=="__main__":
    rng=Random(8288)
    if "--oracle" in sys.argv:from Crypto.Hash import keccak
    for name,pre,wit,exp in CASES:
        wit=list(wit);C=compile1(pre,wit);assert len(C[1])==rank2(pre,wit)==exp,name
        for t in range(6):
            m=bytearray(pre)
            for o in wit:m[o]=rng.randrange(256) if t else 255
            a,n=run(pre,wit,C,bytes(m));st=block(bytes(m));st=[st>>64*i&M for i in range(25)]
            for rc in RC:st=rnd(st,rc)
            assert a==b"".join(v.to_bytes(8,"little") for v in st[:4])[12:]
            if "--oracle" in sys.argv:assert a==keccak.new(digest_bits=256,data=bytes(m)).digest()[12:]
        print(f"{name:36s} round1 {exp:5d} total {n:6d} ({n-37056:+d} vs 37,056)")
    if "--profile" in sys.argv:  # rank depends only on witness positions; use a 135-byte preimage
        r=lambda o,w:len(compile1(bytes(135),list(range(o,o+w)))[1])
        print("w32",[r(o,32) for o in range(104)])
        sat=[]
        for o in range(112):
            w=24
            while o+w<=135 and r(o,w)<1600:w+=1
            sat.append(w if o+w<=135 else None)
        print("saturating width",sat)
```

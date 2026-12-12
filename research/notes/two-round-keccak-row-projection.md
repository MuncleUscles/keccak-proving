# A row-projection bound for two complete Keccak-f[1600] rounds

Every XOR–AND straight-line program computing all 1,600 bits of two successive Keccak-f[1600] rounds uses at least **1669 AND gates**. The ANDs have two inputs, affine operations are free and the round constants are arbitrary. Earlier unrestricted bounds were 1,614 and 1,619. [FIPS 202](https://doi.org/10.6028/NIST.FIPS.202) · [Prefix lemma](https://github.com/MuncleUscles/keccak-proving/pull/69) · [Previous bound](https://github.com/MuncleUscles/keccak-proving/pull/84)

Let F be the output and k the gate count. Let W contain the output masks w for which w·F is in the span of affine functions and the first t gate outputs. In the quotient, the image of w↦w·F lies in the span of the remaining k−t gates, so dim W≥1600−k+t. Let K be the common kernel of the linear primary-input parts of both operands of the first t gates. Its codimension is at most 2t. By induction these gates are invariant under translation by v∈K. Hence w·F has constant first difference along v for every w∈W and its fourth differences containing v vanish.

Use the first χ input as coordinates by invertibility of the first linear layer. Write L=π∘ρ∘θ for the intervening linear map. With offsets taken along x in a fixed row, let
$$P(u,v)_a=u_{a+1}v_{a+2}+v_{a+1}u_{a+2},\qquad B(s,t)_j=(Ls)_{j+1}(Lt)_{j+2}+(Lt)_{j+1}(Ls)_{j+2}.$$
The fourth difference is the sum over the three pairings of B evaluated on paired P terms. Terms of degree below four disappear. For a coordinate p and a coordinate b outside p's (y,z) row R, use directions v, e_p, e_{b+1}, e_{b+2}. The two cross-row pairings vanish, leaving
$$T=v_{p+1}B(e_{p-1},e_b)+v_{p-1}B(e_{p-2},e_b).$$
If T=e_j, this five-bit pattern of v on R is impossible whenever some w∈W has w_j=1.

Let J be any subset of the union of supports of W. Intersect these allowed pattern sets for j∈J on each row. Let N_R be the remaining count. The projection of K on R has dimension at most ⌊log₂ N_R⌋. The row projections together are injective, so D(J)=Σ_R(5−⌊log₂ N_R⌋)≤codim K. Different j may use different masks w.

The program builds singleton exclusions from FIPS unit impulses and translates them cyclically in z. Each output occupies two distinct pairs of consecutive z positions. Each occupied z contributes at least ten to D for that output alone. Both properties are checked. Thus D(J)≤168 implies at most 16 occupied positions. The checker enumerates their exact union U by runs of length ≥2, rotating a longest gap to the end. For a partial selection, 10|U| plus the excess above ten in each selected position lower-bounds D for every completion covering U. Five-row exclusion masks are combined by bitwise union. Pair costs remove incompatible vertices. Branch on owners of an uncovered position, or partition the graph into independent classes. A clique of the required size uses a vertex outside the first size−1 classes. Each branch removes earlier choices.

The search covers 151,607,551 windows and 9,270,009,648 branch nodes. It excludes 16 outputs with D≤168. Set t=84. The union of supports of W has at most 15 coordinates, hence dim W≤15 and k≥1600+84−15=1669. A circuit with k<84 could first be padded with zero products. The 24-round map requires separate analysis.

Save the C block as cover.c. With GCC or Clang supporting unsigned 128-bit integers, run `cc -O3 -std=c99 cover.c -o cover && ./cover 16 16 168`. Exit 0 reports exclusion, 1 a witness, 2 an unsupported case. The control `./cover 10 5 108` prints 341, 730, 851, 511 and 45. Independent summation gives D=104.

```c
typedef unsigned long long Word;
extern int printf(const char *, ...);
extern int atoi(const char *);
extern void exit(int);
static const int rho[25]={0,1,62,28,27,36,44,6,55,20,3,10,43,25,39,41,45,15,21,8,18,2,61,56,14};
static int ix(int x,int y,int z){return 64*((x+5)%5+5*((y+5)%5))+((z+128)%64);}
static int near(int p,int k){return ix(p/64%5+k,p/320,p%64);}
static Word bit(int n){return 1ULL<<n;}
static int pop(Word x){return __builtin_popcountll(x);}
static int first(Word x){return __builtin_ctzll(x);}
static Word left[1600][25],right[1600][25];
static int bucket[64][64][26],count[64][64],budget,target;
static Word footprints,graphs,branches;

static void impulse(int a,int x,int y,int z){
    int l=x+5*y, p=ix(y,2*x+3*y,z+rho[l]);
    int q=near(p,-1),r=near(p,-2);
    left[a][q/64]^=bit(q%64);right[a][r/64]^=bit(r%64);
}
static void fips(void){
    for(int a=0;a<1600;a++){
        int x=a/64%5,y=a/320,z=a%64;
        impulse(a,x,y,z);
        for(int t=0;t<5;t++){
            impulse(a,(x+1)%5,t,z);impulse(a,(x+4)%5,t,z+1);
        }
    }
}

typedef unsigned __int128 VSet;
static VSet vb(int n){return (VSet)1<<n;}
static int vf(VSet a){return (Word)a?first((Word)a):64+first((Word)(a>>64));}
static int vp(VSet a){return pop((Word)a)+pop((Word)(a>>64));}
static int picked[128],ids[128],sz,npos,threshold;
typedef unsigned Mask;
struct Entry {int z,g;};
static struct Entry ent[1600][4];
static int size[1600],nstate=1,state[64],weight[1024],step[1024][64];
static Mask masks[1024][5];
static int identify(const Mask v[5]){
    for(int a=0;a<nstate;a++){
        int k=0;while(k<5 && masks[a][k]==v[k])k++;
        if(k==5)return a;
    }
    if(nstate==1024)exit(2);
    for(int k=0;k<5;k++)masks[nstate][k]=v[k];
    return nstate++;
}
static int rank(Mask set){return 5-(31-__builtin_clz(__builtin_popcount(~set)));}
static Mask table[25][320];
static void directional(void){
    for(int y=0;y<5;y++)for(int b=0;b<1600;b++){
        if(y==b/320 && b%64==0)continue;
        for(int p=0;p<5;p++){
            int a=ix(p-1,y,0),c=ix(p-2,y,0);
            for(int mode=1;mode<=3;mode++){
                int j=-1;
                for(int l=0;l<25;l++){
                    Word X=(mode&1)?((left[a][l]&right[b][l])^(right[a][l]&left[b][l])):0;
                    Word Y=(mode&2)?((left[c][l]&right[b][l])^(right[c][l]&left[b][l])):0;
                    Word v=X^Y;
                    if(!v)continue;
                    if(j!=-1 || (v&(v-1))){j=-1;break;}
                    j=64*l+first(v);
                }
                if(j<0)continue;
                Mask *veto=&table[j/64][64*y+((64-j%64)%64)];
                for(int v=1;v<32;v++){
                    int test=((v>>((p+1)%5))&1)+2*((v>>((p+4)%5))&1);
                    if(test==mode)*veto|=1u<<v;
                }
            }
        }
    }
}
static Word used[1600];
static unsigned char pairCost[1600][1600],singleCost[1600];
static void rows(void){
    for(int j=0;j<1600;j++)for(int z=0;z<64;z++){
        Mask v[5];for(int y=0;y<5;y++)v[y]=table[j/64][64*y+((z-(j%64)+64)%64)];
        int g=identify(v);if(!g)continue;
        if(size[j]>=4)exit(2);
        ent[j][size[j]++]=(struct Entry){z,g};used[j]|=bit(z);
    }
    int generators=nstate;if(generators>64)exit(2);
    for(int a=0;a<nstate;a++){
        int dim=0;for(int y=0;y<5;y++)dim+=rank(masks[a][y]);
        if(a<generators && a && dim<10)exit(2);
        weight[a]=dim>10?dim-10:0;
        for(int g=0;g<generators;g++){
            Mask v[5];for(int y=0;y<5;y++)v[y]=masks[a][y]|masks[g][y];
            step[a][g]=identify(v);
        }
    }
}
static int change(int j,int old[4]){
    int diff=0;
    for(int k=0;k<size[j];k++){
        struct Entry e=ent[j][k];int a=state[e.z],b=step[a][e.g];
        old[k]=a;state[e.z]=b;diff+=weight[b]-weight[a];
    }
    return diff;
}
static void undo(int j,const int old[4]){
    for(int k=0;k<size[j];k++)state[ent[j][k].z]=old[k];
}
static void pairs(void){
    for(int i=0;i<1600;i++){
        int first[4];int cost=change(i,first);singleCost[i]=cost;
        int found=0;
        for(int a=0;a<64 && !found;a++)for(int b=a+1;b<64 && !found;b++)
            if((bit(a)|bit((a+1)%64)|bit(b)|bit((b+1)%64))==used[i]){
                if(count[a][b]>=25)exit(2);
                bucket[a][b][count[a][b]++]=i;found=1;
            }
        if(!found)exit(2);
        for(int j=i+1;j<1600 && i%64==0;j++){
            int next[4];int joint=cost+change(j,next);
            for(int z=0;z<64;z++){
                int a=i+z,b=(j&~63)+((j+z)&63);
                pairCost[a][b]=pairCost[b][a]=joint;
            }
            undo(j,next);
        }
        undo(i,first);
    }
}
static Word Uwindow;
static VSet owners[64];
static int clique(VSet V,const VSet adj[],int need,int cost,Word have){
    if(vp(V)<need)return 0;
    int few=129;VSet choices=0;
    for(Word r=Uwindow&~have;r;r&=r-1){
        VSet hits=V&owners[first(r)];int n=vp(hits);
        if(n==0)return 0;
        if(n<few){few=n;choices=hits;}
    }
    if(few>4){
        VSet groups[128]={0};int colors=0;
        for(VSet todo=V;todo;todo&=todo-1){
            int i=vf(todo),c=0;while(c<colors && (groups[c]&adj[i]))c++;
            groups[c]|=vb(i);if(c==colors)colors++;
        }
        if(colors<need)return 0;
        choices=0;for(int c=need-1;c<colors;c++)choices|=groups[c];
    }
    branches++;
    while(choices){
        int i=vf(choices),j=ids[i];choices&=choices-1;
        int old[4];int nextcost=cost+change(j,old);Word cover=have|used[j];
        if(nextcost<=threshold && (need==1?cover==Uwindow:clique(V&adj[i],adj,need-1,nextcost,cover))){
            picked[need-1]=i;return 1;
        }
        undo(j,old);V&=~vb(i);
    }
    return 0;
}
static void check_window(Word U){
    Word S=U&((U>>1)|(U<<63));Uwindow=U;npos=pop(U);
    sz=0;for(Word a=S;a;a &= a-1){
        int p=first(a);
        for(Word b=a;b;b &= b-1){
            int q=first(b);
            for(int t=0;t<count[p][q];t++){
                if(sz==127){printf("window size unsupported\n");exit(2);}
                ids[sz++]=bucket[p][q][t];
            }
        }
    }
    footprints++;if(sz<target)return;
    int base=10*npos;VSet V=0,A[128]={0};Word cover=0;
    for(int i=0;i<sz;i++)if(base+singleCost[ids[i]]<=threshold){V|=vb(i);cover|=used[ids[i]];}
    if(cover!=U || vp(V)<target)return;
    for(Word z=U;z;z&=z-1)owners[first(z)]=0;
    for(VSet list=V;list;list&=list-1){
        int i=vf(list),j=ids[i];
        for(Word z=used[j];z;z&=z-1)owners[first(z)]|=vb(i);
        for(VSet next=list&(list-1);next;next&=next-1){
            int k=vf(next);
            if(base+pairCost[j][ids[k]]<=threshold){A[k]|=vb(i);A[i]|=vb(k);}
        }
    }
    graphs++;if(clique(V,A,target,base,0)){
        printf("witness");
        for(int i=0;i<target;i++)printf(" %d",ids[picked[i]]);
        printf("; threshold %d\n",threshold);exit(1);
    }
}
static int nr,runs[32],gap[32],s;
static void gap_lengths(int i,int remaining,int largest){
    if(i==nr-1){
        if(remaining!=largest)return;
        int z=0;Word U=0;
        for(int k=0;k<nr;k++){U|=(bit(runs[k])-1)<<z;z+=runs[k]+gap[k];}
        if(z!=64)exit(2);
        check_window(U);return;
    }
    int after=nr-i-2;
    for(int g=1;g<=largest;g++){
        int rest=remaining-largest-g;if(rest<after||rest>after*largest)continue;
        gap[i]=g;gap_lengths(i+1,remaining-g,largest);
    }
}
static void run_lengths(int i,int remaining){
    if(i==nr){
        if(remaining)return;
        for(int k=(64-s+nr-1)/nr;k<=64-s-(nr-1);k++){
            gap[nr-1]=k;gap_lengths(0,64-s,k);
        }
        return;
    }
    for(int v=2;v<=remaining-2*(nr-i-1);v++){
        runs[i]=v;run_lengths(i+1,remaining-v);
    }
}
int frontier(int B,int R,int F){
    threshold=F;
    if(B!=F/10||B<3||B>19||R<2||R>63||sizeof(Word)!=8||sizeof(Mask)!=4)return 2;
    budget=B;target=R;fips();directional();rows();pairs();
    for(s=3;s<=budget;s++)for(nr=1;nr<=s/2;nr++)run_lengths(0,s);
    printf("excluded %d outputs at rank <= %d; %llu windows, %llu graphs, %llu branch nodes\n",R,F,footprints,graphs,branches);
    return 0;
}
int main(int argc,char **argv){return argc==4?frontier(atoi(argv[1]),atoi(argv[2]),atoi(argv[3])):2;}
```

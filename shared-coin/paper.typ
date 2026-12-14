#show link: set text(fill: rgb("154e87"))
#set page(paper: "us-letter", margin: (x: 0.96in, y: 0.88in), numbering: "1")
#set text(font: "New Computer Modern", size: 10.5pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.1")
#set document(title: "The minimum probability that all return one in the PRISM shared coin", author: "Praveen Perera")
#show heading.where(level: 1): it => block(above: 1.25em, below: 0.65em, text(size: 13pt, weight: "bold", it))
#align(center)[
  #text(size: 13pt, weight: "bold")[The minimum probability that all return one in the PRISM shared coin]

  Praveen Perera #h(1em) · #h(1em) December 14, 2026 #h(1em) · #h(1em) #link("https://doi.org/10.5281/zenodo.25211451")[doi:10.5281/zenodo.25211451]
]
#v(0.45em)
*Abstract.* In the full-participation PRISM shared coin, a scheduler observes each flip and can postpone its write. We compute the minimum probability that every process returns one. For $N$ processes and barriers $plus.minus B$, with $B=K N$ and integer $K>=2$, the answer is the expected positive part of $B-T_(N-1)$ divided by $2B$, where $T_r$ counts tails before the $r$th head and $T_0=0$. We prove optimality by giving every scheduler the same sequence of flips. Whenever the minimizing schedule succeeds, every schedule succeeds on that sequence, up to a null set. We extend the argument to every reachable state, including states in which an unused flip can reverse a barrier crossing. An external checker verifies the resulting values on eight finite models with known initial probabilities.

= The question

A shared coin helps asynchronous processes agree despite a scheduler that can delay individual operations. How low can the scheduler drive the probability that *all* the processes return a specified bit? The distinction between generating a vote and writing it matters. A scheduler can observe a head, leave its writer suspended and let a different process flip.

Aspnes and Herlihy #link("https://www.cs.yale.edu/homes/aspnes/papers/jalg90.pdf")[[1, §5.1]] already describe suspending $N-1$ writers and leaving one process to walk freely. Theorem 17 in the author copy uses a conservative barrier estimate. Pogosyants, Segala and Lynch [2, §9] analyze the relationship between generated votes and the counter and prove a guarantee of $(K-1)/(2K)$ for a specified outcome under their execution assumptions. Kwiatkowska, Norman and Segala [3, Fig. 2] compute numerical estimates for this specified-bit event (C2). The eight exact initial fractions in Section 4 appeared in the #link("https://github.com/ahartmanns/qcomp/blob/25cfd7225990a9186aeb9ca30cda60b898acfe21/benchmarks/mdp/consensus/index.json")[2018 benchmark data] and again in [5].

Aspnes [7, Lemma 8] obtains the lower endpoint $(B-N+1)/(2B)$ for a related robust coin, writing $B$ for his threshold. His protocol forces outward moves at the threshold and decides farther out. This endpoint already includes the leading correction derived in Section 3. The remaining term in our model accounts for early runs of tails.

We analyze the full-participation model in [4]. Unlike the protocol in [2], this model has a single invocation with no stops or initial reads. We first characterize the sequences of flips on which a scheduler cannot prevent agreement on one. This gives both the initial probability and a rule for evaluating arbitrary intermediate states.

== Model

Initially the shared integer $x$ is zero. Each of $N>=1$ processes repeats three separate atomic operations.

+ *Flip.* Generate an independent fair sign and hold it locally.
+ *Write.* Add the sign to $x$ and discard the local sign.
+ *Read.* Return one if $x>=B$, return zero if $x<=-B$, and otherwise become ready to flip again.

A process that returns takes no further steps. Each step before termination schedules one enabled operation. All processes start ready. There are no crashes or extra idle steps. The scheduler can use the history, including pending signs, and cannot inspect future flips. C2 asks for the infimum probability that all $N$ processes finish with one. This differs from asking for agreement on either bit. The symmetric result for zero follows by reversing signs. We use $B=K N$ to match the benchmark. The two proofs below use only that $B$ is a positive integer, with the counter range extended to $plus.minus(B+N)$. The asymptotic estimate assumes $K>=2$.

#pagebreak()
= A common sequence of flips

Give each execution the same infinite sequence of independent signs in order of *generation*, irrespective of which process flips. Write $S$ for their running sum. With $h$ pending heads and $t$ pending tails, $S=x+h-t$. The counter satisfies $abs(x)<= B+N-1$. During an excursion outside $(-B,B)$ a process can write at most once, counting the crossing write. A read there retires it. Thus the outer guards in the PRISM program never prevent a write.

Every infinite execution before termination would consume infinitely many flips since each process has at most two operations left without a flip. But $abs(S)<=B+2N-1$ along any such execution, and a fair walk almost surely leaves this fixed interval. The same exceptional set works for all schedules. We may extend a finite execution's unused sequence when discussing a later walk event.

*Theorem 1.* Put $T_0=0$ and let $T_r$ count the tails before head $r$ for $r>=1$. Write $u_+=max(u,0)$. The minimum probability of all ones is
$ p_(N,K) = frac(EE[(B-T_(N-1))_+], 2B). $
A minimizing scheduler holds the first $N-1$ heads, writes and reads each tail immediately, then runs the last process alone until it returns. Release the pending heads afterward. If a zero has already occurred, any completion suffices.

*Proof.* Set $L=N-1-B$ and $U=N-1+B$. Consider the following event on the sequence.

+ The first $N-1$ heads occur with $T_(N-1)<B$.
+ From the instant of head $N-1$ (time zero for $N=1$), $S$ hits $U$ before $L$.

No schedule can return zero before the first part is complete. Fewer than $B$ tails have been generated. During the second part a read of zero would require $S<=L$, since the reader itself has no pending sign and at most $N-1$ other processes hold heads.

At $S=U$ let $f$ count processes ready to flip. If $h+f<=N-1$, then $x-t-f=S-h-f>=B$. Even if every unused flip is a tail and every tail is written, the counter remains at least $B$. No read can enable another flip. If $h+f=N$, nobody has returned and nobody awaits a read. The counter must be below $B$, since a crossing write leaves a reader who must return or see the counter back inside. Now $x=U-h=B-1+f$, forcing $f=0$. Only heads remain, and the next write ensures success. Any execution that finished before this hit already succeeded.

Conversely, the displayed schedule forces a zero if $B$ tails occur before the required heads. Otherwise the last process starts at $-T_(N-1)$ and walks between $-B$ and $B$. Its success event is exactly the second part, since the other $N-1$ heads are still pending. Once it returns one, writing the remaining heads preserves success. From distance $a$ above the lower barrier the fair walk hits the upper one first with probability $a/(2B)$, the linear solution of the two-boundary averaging equation. Conditioning on the first part proves the formula. #h(1fr) $square.stroked$

#pagebreak()
= The value at every reachable state

Suppose nobody has returned zero and $A>=1$ processes are still active. Otherwise the value is zero if any zero has occurred and one if all have returned one. Among active processes count $f$ ready to flip, $h$ holding a head, $t$ holding a tail and $c$ awaiting a read. Define
$ W=2B, quad d=x+B-t, quad m=A-h=f+t+c, quad G_(r)(a)=EE[(a-T_r)_+]/W. $
The distance $d$ charges every pending tail at once. The three arguments $d,m,f$ suffice for the value.

*Theorem 2.* At every reachable state with no zero decisions and at least one active process, the minimum probability of all ones is
$ V(d,m,f)=cases(
  0 & d<=0,
  (d+1)/W & 0<d<W "and" m=0,
  G_(m-1)(d) & 0<d<W "and" m>=1,
  1 & d>=W "and" d-f>=W,
  (V(d-1,m,f-1)+V(d,m-1,f-1))/2 & "otherwise".
) $
The recursion is finite since the last case consumes a ready flip.

*Proof.* We use the same sequence of future flips to compare continuations from a fixed state.

If $d<=0$, write all pending tails and read a zero. If there was no pending tail, a lower crossing must have left a reader since nobody has returned zero. If $m=0$ and $0<d<W$, only heads remain. Writing one is forced and leads to $m=1$ at distance $d+1$, with no ready flips. This gives the second line, including $d+1=W$.

For $0<d<W$ and $m>=1$, write all pending tails. The counter is now interior. Read all waiting processes to make them ready, keep the $h$ heads and use Theorem 1's schedule on the other $m$ processes from distance $d$. This attains $G_(m-1)(d)$.

For the reverse inequality use the original state before any tail writes. Start the walk at $S=x+h-t$. Use barriers $A-1-B$ and $A-1+B$, keeping $A$ fixed even if more processes return. Require fewer than $d$ new tails before $m-1$ new heads. A zero is impossible up to that point since even writing every tail leaves $x>-B$. The walk is then $d-T_(m-1)$ above its lower barrier. Require it to hit the upper barrier first. The read and crossing arguments of Theorem 1 apply with $A$ in place of $N$. In particular the exceptional configuration with all $A$ processes holding heads or ready to flip cannot have $x>=B$. Initially either $x<B$ or a tail is pending. In the latter case removing that tail leaves a reader, who cannot become ready outside the barriers. This proves the lower bound.

*Unused flips at the upper barrier.*

The sufficient condition below corresponds to the reserve in [2, Lemma 9.2, Eq. (20)]. If $d-f>=W$, all pending and potential tails together cannot bring the counter below $B$. Now suppose $d>=W$ and $k=d-W+1<=f$. Until $k$ new tails have appeared, the counter cannot leave the upper region. Hence no process can become ready to flip again. If the first $f$ signs contain fewer than $k$ tails, every schedule succeeds.

Otherwise let $q<=f$ be the index of the $k$th new tail. One schedule spends ready flips until this tail appears, then writes all pending tails. This brings the counter to $B-1$ with $m'=m-q+k>=1$ processes free of held heads. The interior rule attains $G_(m'-1)(W-1)$ conditionally on this prefix.
#pagebreak()

Every schedule uses at least $f$ flips since every ready process must flip before returning. Immediately after flip $q$ the walk has value
$ S=(B-1)+(h+q-k). $
There is a pending tail. Before the next $m'-1$ heads, fewer than $W-1$ additional tails cannot produce a zero, even after all older tails are written. At that head count apply the same two-barrier event with the original $A$. The walk starts this stage $W-1-T_(m'-1)$ above its lower barrier, with $T$ counted on the fresh suffix. The pending tail at flip $q$ ensures the same crossing argument applies. This proves conditional optimality. After a tail the rule continues with $(d-1,m,f-1)$ and after a head with $(d,m-1,f-1)$. In either case it applies the same optimal rule to the new state. Averaging gives the last line. #h(1fr) $square.stroked$

For example, take $N=K=2$. One process can reach $x=4$ while the other has yet to flip. The first can be awaiting its read. Then $d=W=8$, $m=f+1=2$. A tail can bring the counter back to three. The value is $(1+G_1(7))/2=1793/2048$. With both processes awaiting reads at the same counter the value is one. To reach this second state, run one process to two and let both write heads before either reads. Treating the first crossing as termination would give the wrong value.

== Evaluation and the earlier guarantee

For $N>=2$, counting the possible locations of the earlier heads gives
$ p_(N,K)=frac(1,2B) sum_(j=0)^(B-1) (B-j) binom(N+j-2,j) 2^(-(N-1+j)). $
For $N=1$ the probability is $1/2$. Since $EE[T_(N-1)]=N-1$, the excess over the earlier guarantee for a specified bit is exactly
$ p_(N,K)-frac(K-1,2K) = frac(1+EE[(T_(N-1)-B)_+],2B). $
For $K>=2$ the expectation in the numerator is at most $2(27/32)^N$. Indeed, $EE[(4/3)^(T_(N-1))]=(3/2)^(N-1)$ by the geometric series for each waiting time. Sum the Markov bounds $(3/2)^(N-1)(3/4)^j$ for $j>=B+1$. Thus the leading correction, already present in the endpoint of [7], is $1/(2 K N)$, with an exponentially small remainder for fixed $K$.

== Comparison with earlier numerical results

Figure 2 of [3] reports C2 estimates for four parameter pairs. The current PRISM case study [4] lists three of these. The final column evaluates the finite sum above to six decimal places.

#align(center)[
#table(columns: 5, align: right, stroke: none, inset: (x: 9pt,y: 2pt),
table.hline(), [$N$], [$K$], [Fig. 2 of [3]], [Case study [4]], [Theorem 1], table.hline(stroke: 0.5pt),
[2],[64],[0.493846],[0.498193],[0.496094],
[4],[32],[0.494916],[0.490379],[0.488281],
[8],[16],[0.47927],[0.474747],[0.472656],
[10],[8],[0.4463],[—],[0.443750], table.hline())
]
For the first two rows, Storm 2.0.0 in exact mode on the labelled models from [5] returns the same fractions as Theorem 1. The differences from [3] and [4] exceed rounding at the displayed precision. We have not established the cause.

The formula also gives a reference for policy evaluation. #link("https://arxiv.org/pdf/2410.18293v2#page=17")[Azeem et al. [10, Table 1]] report 0.46 for a learned policy at $N=13, K=2$ and mark their Storm run out of resources. For the shared coin defined by their #link("https://github.com/muqsit-azeem/dtstrat-123go-artifact/blob/805665e8221379164f1fd8bd04c9c69fccc3640e/create_models/create_consensus.py")[model template] and #link("https://github.com/muqsit-azeem/dtstrat-123go-artifact/blob/805665e8221379164f1fd8bd04c9c69fccc3640e/test-data/models/consensus.props")[C2 query], Theorem 1 gives $60220707505/223338299392 approx 0.269639$. This comparison uses their reported policy value.
#pagebreak()
= Finite checks

We use the established symmetry reduction [8, 9]. Both studies report 46,482 classes for the eight-process case. Two labelled states with equal counter and equal counts of the six local states differ by a permutation of processes. Within a class, choosing any process of a given type induces the same distribution on successor classes. Each enabled type has a representative. The goal and the initial state are invariant under permutation. Thus the smaller model preserves the minimum, even for schedulers that observe process identities. A class with $z$ zero and $o$ one decisions represents $N!/(f! t! h! c! z! o!)$ labelled states. Every permutation of a reachable state is reachable.

The generator evaluates Theorem 2 by recursion, using $2G_(r)(a)=G_(r)(a-1)+G_(r-1)(a)$ for $r,a>=1$, $G_(r)(0)=0$ and $G_0(a)=a/W$ for $a>=0$. It supplies the resulting rational as both bounds for each class. Its progress ranks start at zero on goals. Repeatedly rank any unranked class with a ranked successor under every action, using one plus the largest of the action-wise minimum successor ranks. The rest have infinite rank. The external checker [6] verifies the bounds and progress conditions on the quotient. The symmetry argument justifies applying these results to the labelled model.

#align(center)[
#table(columns: 5, align: right, stroke: none, inset: (x: 9pt,y: 3pt),
table.hline(), [*$N$*], [*$K$*], [*Labelled states*], [*Classes*], [*Minimum*], table.hline(stroke: 0.5pt),
[2], [2], [272], [154], [49/128],
[2], [4], [528], [298], [1793/4096],
[2], [8], [1,040], [586], [983041/2097152],
[2], [16], [2,064], [1,162], [133143986177/274877906944],
[4], [2], [22,656], [2,151], [325/1024],
[4], [4], [43,136], [4,087], [852021/2097152],
[6], [2], [1,258,240], [12,313], [462973/1572864],
[8], [2], [61,018,112], [46,482], [4744005/16777216],
table.hline())
]
All eight values agree with the published benchmark fractions [5]. #link("https://github.com/stormchecker/storm/releases/tag/2.0.0")[Storm 2.0.0] exact policy iteration on a separate count model agreed at every reachable class. For two and four processes, projecting the labelled models also reproduced the class sizes, actions and target labels. For six and eight processes we rely on symmetry. The #link("https://doi.org/10.5281/zenodo.25211451")[companion files] include the generator, eight models, certificates, hashes and reproduction instructions.

#heading(numbering: none)[References]
#set text(size: 9pt)
#set par(leading: 0.48em)
#set enum(spacing: 0.42em)
+ J. Aspnes and M. Herlihy. #link("https://doi.org/10.1016/0196-6774(90)90021-6")[Fast Randomized Consensus Using Shared Memory]. Journal of Algorithms 11 (1990), 441–461.
+ A. Pogosyants, R. Segala and N. Lynch. #link("https://groups.csail.mit.edu/tds/papers/Segala/dc.pdf")[Verification of the randomized consensus algorithm of Aspnes and Herlihy: a case study]. Distributed Computing 13 (2000), 155–186.
+ M. Kwiatkowska, G. Norman and R. Segala. #link("https://www.prismmodelchecker.org/papers/cav01.pdf")[Automated Verification of a Randomized Distributed Consensus Protocol Using Cadence SMV and PRISM]. CAV (2001).
+ PRISM. #link("https://www.prismmodelchecker.org/casestudies/consensus_prism/")[Randomised consensus case study], #link("https://www.prismmodelchecker.org/casestudies/examples/coin8.nm")[shared coin model] and #link("https://www.prismmodelchecker.org/casestudies/examples/coin8_c2.pctl")[C2 property].
+ #link("https://doi.org/10.5281/zenodo.14626586")[TACAS 2025 replication archive, doi:10.5281/zenodo.14626586], benchmark data in `qcomp/benchmarks/mdp/consensus/index.json` and the Cert checker.
+ K. Chatterjee, T. Quatmann, M. Schäffeler, M. Weininger, T. Winkler and D. Zilken. #link("https://arxiv.org/abs/2501.11467v1")[Fixed Point Certificates for Reachability and Expected Rewards in MDPs]. TACAS 2025, arXiv:2501.11467v1, Propositions 3–4 in the linked preprint.
+ J. Aspnes. #link("https://www.cs.yale.edu/homes/aspnes/papers/bounded-consensus.pdf")[Time- and Space-Efficient Randomized Consensus]. Journal of Algorithms 15 (1993), 131–160, Lemma 8.
+ M. Kwiatkowska, G. Norman and D. Parker. #link("https://www.prismmodelchecker.org/papers/cav06.pdf")[Symmetry Reduction for Probabilistic Model Checking]. CAV (2006), Fig. 4.
+ A. F. Donaldson, A. Miller and D. Parker. #link("https://www.prismmodelchecker.org/papers/qest09.pdf")[Language-level Symmetry Reduction for Probabilistic Model Checking]. QEST (2009), Fig. 5.
+ M. Azeem, D. Chakraborty, S. Kanav, J. Křetínský, M. Mohagheghi, S. Mohr and M. Weininger. #link("https://arxiv.org/abs/2410.18293v2")[1–2–3–Go! Policy Synthesis for Parameterized Markov Decision Processes via Decision-Tree Learning and Generalization]. arXiv:2410.18293v2 (2025), Table 1. #link("https://github.com/muqsit-azeem/dtstrat-123go-artifact/tree/805665e8221379164f1fd8bd04c9c69fccc3640e")[Artifact, commit 805665e8].

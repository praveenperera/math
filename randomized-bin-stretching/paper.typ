#let title = "How many deterministic policies does randomized online bin stretching need?"
#let repo = "https://github.com/praveenperera/math/tree/master/randomized-bin-stretching"
#set document(title: title, author: "Praveen Perera", date: none)
#set page(paper: "us-letter", margin: (x: 0.96in, y: 0.88in), numbering: "1")
#set text(font: "New Computer Modern", size: 10.5pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.1")
#show link: set text(fill: rgb("154e87"))
#show heading.where(level: 1): it => block(above: 1.25em, below: 0.65em, text(size: 13pt, weight: "bold", it))
#set table(stroke: none, inset: (x: 9pt, y: 4pt), align: center + horizon)
#let rule = table.hline(stroke: 0.5pt)
#let qed = [#h(1fr) $square.stroked$]
#align(center)[
  #text(size: 15pt, weight: "bold")[How many deterministic policies does randomized\
  online bin stretching need?]

  Praveen Perera #h(1em) · #h(1em) December 14, 2026 #h(1em) · #h(1em) #link(repo)[Companion code] #h(1em) · #h(1em) #link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0]
]
#v(0.45em)
*Abstract.* Items arrive one at a time and must fit offline in $m$ unit bins. We minimize the worst expected maximum load of an online packing against a fixed input. For sizes in ${1/3,2/3,1}$, let $K=floor(m/2)+1$. We prove that $K$ deterministic policies, chosen uniformly, attain the exact value $4/3-1/(3K)$. Fewer policies cannot beat $4/3$. The lower bounds extend to arbitrary sizes, giving a limit inferior of at least $4/3$ as $m$ grows. For three bins and sizes in ${1/4,1/2,3/4,1}$, a finite construction matches the known lower bound $19/16$ with three policies. Two policies give no improvement over the deterministic value $5/4$ on this grid. We also determine the optimum on each grid for any prescribed finite source of randomness.

= Model and results

For a positive integer $m$, a finite sequence $s$ of sizes in $(0,1]$ is feasible if it can be packed in $m$ bins of capacity one. An online policy sees the next size before it assigns that item irrevocably to a bin. It knows the size domain and $m$, but receives neither the offline packing nor the length. The online loads may exceed one. Write $C(P,s)$ for the maximum final load under policy $P$. The value is the infimum over algorithms of
$ sup_(s " feasible") EE[C(P,s)]. $
The input is fixed independently of the private random choices. Fixing the entire random tape yields a deterministic policy. On the grid of denominator $g$, scale sizes to $1,dots.h,g$ and offline capacity to $g$. The depth is at most $m g$, so even an algorithm that randomizes during play induces a finite mixture of deterministic policies. Its support counts distinct policies of positive probability. Divide integer loads by $g$ to recover the original cost.

Azar and Regev [1] gave the deterministic $4/3$ lower bound using $m$ ones followed by either $m$ twos or one three in capacity-three units. Gabay, Brauner and Kotov [2, §1.1] observed that equal probabilities on these inputs give $7/6$ for randomized algorithms for every $m>=2$. Lhomme, Catusse and Brauner [3, Theorem 4.1] used finite games to obtain $7/6$, $19/16$ and $11/9$ for two, three and four bins. They also studied mixtures of two policies [3, §4.2]. Lhomme [4, §3.7] asks how close mixtures of a given size can come to optimality.

On thirds, a family of incompatible continuations forces the support to grow with $m$. A matching family of policies reserves bins for pairs of complementary sizes. On quarters, the three-bin input distribution in [5] gives a different constraint on the mix. We construct three policies that respect its payoff bounds for every order on that grid. Only the lower bounds carry over by restriction to the unrestricted problem.

The change of grid matters even when the bin count is fixed. For three bins on thirds a single fair bit selects between two policies and attains $7/6$. On quarters, optimal play requires three distinct ways to place the initial three items of size $1/4$. The continuation reveals which choice was needed only after all three placements are irrevocable.

#pagebreak()
= Incompatible continuations on thirds

*Lemma 1.* Put $K=floor(m/2)+1$. There are $K$ feasible inputs of the same length and volume on which any deterministic policy can achieve maximum load three at most once.

*Proof.* In capacity-three units, with exponents denoting repetition, take
$ I_t = 1^(m+t) thin 2^(m-2t) thin 3^t, quad 0<=t<=floor(m/2). $
Each input has length $2m$ and volume $3m$. Pack $t$ triples of ones, $m-2t$ one–two pairs and $t$ single threes. Every packing of maximum load three has exactly these bin types and multiplicities, since each two needs one partner and all bins must be full. Thus just after the final one, exactly $m-t$ bins must be occupied.

For $t<u$, a policy perfect on $I_t$ already occupies $m-t$ bins after the common prefix of $m+t$ ones. It cannot reduce this number to $m-u$ as the additional ones arrive on $I_u$. This also proves the claim with known length. #qed

For example, with four bins the inputs are $11112222$, $11111223$ and $11111133$. They require four, three and two occupied bins respectively when the initial run of ones ends.

Each failure costs at least four by integrality. Under a uniform draw of the input, each fixed random tape therefore costs at least $4-1/K$ on average. Averaging over tapes gives a fixed input of at least that expected cost. With fewer than $K$ policies, some input costs at least four for every policy in the mixture.

= Reservation policies

*Theorem 2.* On thirds the optimal value with support at most $k>=1$ is
$ cases(4/3 & "if " k<K, (4-1/K)/3 & "if " k>=K.) $

*Proof.* Let $p,q,r$ count ones, twos and threes in the current prefix. Its minimum offline bin count is
$ D = max {q+r, ceil((p+2q+3r)/3)}. $
The first term separates items of size at least two. The second accounts for volume. To attain this bound, place each two and three separately, put ones with twos first and pack any remaining ones in triples. In particular $D<=m$ throughout. Write $B$ for the number of online bins with load at least two.

Choose one even $a$ from $0,2,dots.h,2 floor(m/2)$. Reserve bins $1,dots.h,a$. For $i<=a$, assign the $i$th one and the $i$th two to bin $i$, in either arrival order. Use the table below for all other items. Read each list of current loads from left to right, breaking ties by smallest bin index. On a second extra two or any failed placement, release all reservations permanently and retry the current item under the released rule.

#align(center, table(columns: 3, rule,
  table.header([*Item*], [*Unreserved bins before release*], [*All bins after release*]), rule,
  [One], [$2,1,0$], [$2,3,0,1$],
  [Two], [$1,0$ (first extra only)], [$2,1,0$],
  [Three], [$0$], [$0,1$], rule,
))

#pagebreak()
== Safety for every reservation

We prove that all loads stay at most four and $B<=D$. Before release no load exceeds three. Write $z_+=max(z,0)$, $x=(p-a)_+$ and $y=(q-a)_+<=1$. The extra ones and twos together occupy exactly $ceil((x+2y)/3)$ bins.

Indeed, before the extra two there is at most one partially filled unreserved bin. That two fills a load of one or starts a new bin. Thus the possible multisets of partial loads are $emptyset$, $(1)$, $(2)$ and $(2,2)$. A subsequent one fills a two whenever possible. These patterns persist under the rule, and in each pattern the occupied bins have less than three units of unused space in total.

If $p<a$, every bin counted by $B$ contains a two or a three, so $B=q+r$. For $p>=a$ and $q<=a$,
$ B <= q+r+ceil((p-a)/3) <= q+r+ceil((p-q)/3) <= D. $
For $p>=a$ and $q=a+1$,
$ B <= a+r+ceil((p-a+2)/3) = ceil((p+2q+3r)/3). $

After release, let $B,D$ refer to the prefix before insertion. A one or two always fits, since otherwise all bins have load at least three and the extended prefix exceeds the volume limit. A one raises $B$ only if all prior loads are one or four. A two raises $B$ only if no prior load is two. In either case each bin counted by $B$ held at least three, so the new volume exceeds $3B$ and the new offline count is at least $B+1$.

A three increases both terms defining $D$ by one. Hence $B<=D<=m-1$ before its arrival, leaving a bin of load zero or one. It increases $B$ by one. All permitted placements respect the load cap of four, and $D$ never decreases. This proves both invariants, including on the item that triggers release.

== One reservation succeeds

Let $Q$ be the final count of twos. Consider the policy with $a=2 floor(Q/2)$, which is available because $Q<=m$. There is at most one extra two. Counting even unused reserved bins, define the space requirement
$ H=a+r+ceil(((p-a)_+ + 2(q-a)_+)/3). $
It is nondecreasing in the prefix counts. At the end, if $p<a$, it equals $Q+r=D$. If $p>=a$, it equals the volume term of $D$, which is at least $Q+r$ since $Q$ is $a$ or $a+1$ and $p-Q>=-1$. Thus $H<=m$ throughout.

To see why this suffices, suppose the reservation still holds. The reserved assignments always fit. A three needs a new unreserved bin, as does an extra one when there is no partial bin. The first extra two needs a new bin only when the partial pattern is empty or $(2)$. In the last case the extra volume before insertion is zero or two modulo three, so adding two raises the ceiling by one. In every case requiring a fresh bin $H$ increases by one, so there is room. The chosen policy never releases and finishes with maximum load at most three.

A uniform choice among the $K$ policies gives expected load at most $(3+4(K-1))/K$. Any single policy guarantees four. Together with Lemma 1 these bounds prove the theorem. #qed

#pagebreak()
== Arbitrary sizes and prescribed randomness

*Corollary 3.* For arbitrary sizes, the randomized value $U_m$ satisfies
$ U_m >= 4/3-1/(3K), quad liminf_(m -> infinity) U_m >= 4/3. $
Every mixture with cost strictly below $4/3$ requires at least $K$ policies. Indeed, the inputs of Lemma 1 remain feasible. This gives $7/6$ for three bins, where quarters give a stronger bound.

Now suppose the algorithm has only a single draw from a specified finite probability distribution. Partition its outcomes into $K$ classes, allowing empty classes. Let $lambda$ be the greatest possible minimum class mass. The optimal value on thirds is $(4-lambda)/3$.

To see this, assign each outcome to the unique $I_t$ on which its policy is perfect, or arbitrarily if there is none. A smallest class has mass at most $lambda$, and only its members can be perfect on its input. Conversely, assign the classes of an optimal partition bijectively to the reservation policies. Every input has a successful class of mass at least $lambda$.

With at most $b$ independent fair bits per run, pad unused bits to give $2^b$ equally likely outcomes. Balancing class sizes gives $lambda=floor(2^b/K)/2^b$. Thus the optimum is attainable exactly when $K$ divides $2^b$. For example, with four bins $K=3$, so no fixed number of fair bits attains the optimum.

= Three bins on quarters

*Theorem 4.* On quarters with three bins the value is $19/16$. Three policies suffice and the best value with at most two policies is $5/4$.

*Proof.* Use capacity four. The following three inputs and their probabilities come from the formalization [5] of the lower bound in [3]. Columns classify deterministic policies by their decreasing load triples after the common prefix $111$. The entries are lower bounds on the final maximum load.

#align(center, table(columns: 5, rule,
  table.header([*Input*], [$A=(3,0,0)$], [$B=(2,1,0)$], [$C=(1,1,1)$], [*Probability*]), rule,
  [$111414$], [4], [5], [5], [$1/2$],
  [$111423$], [5], [4], [5], [$1/4$],
  [$111333$], [6], [5], [4], [$1/4$], rule,
))

Each input fills three bins offline. For the first, group the four ones together. For the second, pair the two with two ones and the three with the last one. For the third, pair each three with a one. These groupings force the indicated diagonal prefix for a perfect result. Any other prefix costs at least five. In column $A$ of the last row, either two threes share a bin or a three joins the three ones, forcing six.

Each weighted column sum is $19/4$. If a column is absent, the corresponding row costs at least five. Hence the lower bounds hold even for unrestricted sizes. For the converse we construct three policies whose vector of maximum loads on any input is bounded componentwise by *one common row* of the table. With policy probabilities $(1/4,1/4,1/2)$ every row has weighted sum $19/4$, and policy $B$ alone always costs at most five.

#pagebreak()
== Constructing the three policies

Let $c=(p,q,r,s)$ count sizes $1,2,3,4$. A prefix is feasible precisely when
$ p+2q+3r+4s<=12, quad s+r+ceil(q/2)<=3. $
The first condition bounds volume. Fours and threes require separate bins that cannot hold twos. Pair twos where possible, then fill gaps with ones. This proves sufficiency as well.

Keep three nondecreasing load triples $L=(L_A,L_B,L_C)$, one per policy. Call $L$ safe if the three maxima are bounded by a common row as above. For size $x$ and $j in {1,2,3}^3$, let $T(L,x,j)$ add $x$ to coordinate $j_i$ of each $L_i$ and re-sort each triple. Write $F(c)$ for the sizes keeping $c+e_x$ feasible, where $e_x$ increments count $x$. Evaluate
$ W(c,L) = "safe"(L) and and.big_(x in F(c)) or.big_(j in {1,2,3}^3) W(c+e_x,T(L,x,j)). $
An empty conjunction is true. The depth is at most twelve since volume increases. At each state the item is revealed before the action is chosen. Induction on remaining volume shows that a true entry supplies actions keeping the triple safe for every continuation, including an immediate stop.

The all-zero entry is true. To reproduce the finite calculation, cache results by $(c,L)$. Visit sizes in decreasing order and try the 27 actions in order of increasing $(j_A-1)+3(j_B-1)+9(j_C-1)$. Retain the first winning action for each size. From the root these choices reach 478 states with 797 legal state–item pairs. Traversal without merging histories gives 3,048 nonempty inputs, including 1,447 of volume twelve. The #link(repo + "/artifact")[Rust checker] independently enumerates feasible counts from offline bin contents and verifies every selected transition and bound.

Each policy simulates all three triples from the observed sequence, using its own component for actual placement. Sort physical bins by load and then index. Equal loads give the same sorted successor whichever tied bin is chosen. Thus each policy is deterministic and needs no observations from any other run. This completes the proof. #qed

== The optimal prefix probabilities

For a prescribed finite source let $(a,b,c)$ range over the masses of all ordered partitions into three possibly empty classes. The exact value is
$ 1/4 min_((a,b,c)) max {5-a, 5-b, 4+2a+b}. $
The prefix assigns each outcome to a column, giving the three row lower bounds. The same three policies attain the corresponding upper bound for every partition. Optimality requires $a,b>=1/4$ and $2a+b<=3/4$, forcing $(1/4,1/4,1/2)$. Two fair bits suffice. Only the prefix probabilities are forced by this argument.

#heading(numbering: none)[References]
#block(inset: 0pt)[
#set text(size: 9.5pt)
#set par(leading: 0.48em, spacing: 0.5em, hanging-indent: 1.35em)
[1] Y. Azar and O. Regev. #link("https://doi.org/10.1016/S0304-3975(00)00258-9")[On-line bin-stretching]. _Theoretical Computer Science_ 268 (2001), 17–41. #link("https://www.cs.tau.ac.il/~azar/binstretch.pdf")[Author version, Theorem 7.18].

[2] M. Gabay, N. Brauner and V. Kotov. #link("https://doi.org/10.1007/s10288-016-0330-2")[Improved lower bounds for the online bin stretching problem]. _4OR_ 15 (2017), 183–199. #link("https://hal.science/hal-00921663v4")[Preprint, §1.1].

[3] A. Lhomme, N. Catusse and N. Brauner. #link("https://arxiv.org/abs/2405.19071v1")[Computational bounds on randomized algorithms for online bin stretching]. arXiv:2405.19071v1 (2024).

[4] A. Lhomme. #link("https://theses.hal.science/tel-05732592v1")[Computing theoretical bounds for online problems and application to bin stretching]. Doctoral thesis, Université Grenoble Alpes (2025).

[5] Google DeepMind. #link("https://github.com/google-deepmind/formal-papers-2024/blob/ddfd8d4fc6153b3db68d4d48a269a10cba85e6a3/arxiv/2405.19071/Papers/arxiv_2405_19071/LowerBounds.lean#L1245-L1300")[Lean formalization of [3], LowerBounds.lean]. Three-bin adversarial input tree.
]

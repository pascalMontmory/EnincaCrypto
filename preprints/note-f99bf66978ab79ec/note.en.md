# Does Future Chain Stability Imply Simultaneous Agreement?

A stability property states that, after removing the last $k$ blocks from an honest chain, the resulting prefix is a prefix of every honest chain observed subsequently. If the observations under consideration occur strictly after the initial observation, is this property sufficient to guarantee agreement at the same instant as well?

In the deterministic model studied here, the answer is no. A counterexample involving two honest miners suffices, even when a subsequent observation actually occurs. An additional exact rereading assumption does, however, allow simultaneous agreement to be recovered at interior boundaries.

## Assumptions and Conventions

Fix an execution, a horizon of $H$ rounds, a population of $N$ miners, and a depth $k$. All three parameters are natural numbers and may be zero. Observations take place at boundaries $1\leq r\leq H+1$. Boundary $r$ precedes round $r$ whenever that round exists and follows round $r-1$ whenever $r>1$.

The set of honest miners is fixed. Their chains begin with a common genesis block and consist solely of that block at the initial boundary. In each round, an honest miner either adopts a chain or retains its previous chain. The model specifies no law governing block production.

Let $R_r$ denote the set of chains read by honest miners at boundary $r$. For a chain $c$ of length $|c|$, including the genesis block, let $P_k(c)$ denote its prefix of length $\max(|c|-k,0)$. The relation $a\preceq b$ means that $a$ is a prefix of $b$.

**Strict future stability** requires that, for all admissible boundaries $r<u$, every chain $c\in R_r$ and every chain $d\in R_u$ satisfy

$$P_k(c)\preceq d.$$

**Simultaneous agreement** at boundary $r$ requires the same relation to hold for every ordered pair of chains $c,d\in R_r$.

**Inclusive stability** extends the first property to boundaries $r\leq u$. It thus combines strict future stability with simultaneous agreement at every boundary.

## Analytical Proof of the Counterexample

Take $H=N=2$, $k=1$, and two miners who remain honest throughout the execution. The genesis block is $0$. The first miner adopts the chain $[0,1,2]$ during the first round. The second adopts the same chain during the second round. Each miner retains its chain during the round in which it makes no adoption.

At boundary $1$, both chains are $[0]$. At boundary $2$, they are $[0,1,2]$ and $[0]$, respectively. At boundary $3$, both are $[0,1,2]$.

All strict future comparisons hold. For the comparisons from $1$ to $2$ and from $1$ to $3$, truncating the source chain yields the empty list. For the comparison from $2$ to $3$, the short source again yields the empty list, and the long source yields $[0,1]$, a prefix of both final chains.

At boundary $2$, now choose the long chain as the source and the short chain as the target. Truncation yields

$$P_1([0,1,2])=[0,1].$$

The list $[0,1]$ cannot be a prefix of $[0]$ because it is longer than the target. Simultaneous agreement therefore fails at an interior boundary despite the existence of two honest readings at the next boundary.

This separation arises because the short target disappears. Future observations satisfy the required property without ever reproducing that target after boundary $2$.

## Comparison with a Previously Adopted Chain

Consider also a chain $c$ adopted by an honest miner during a round $t<r$ and a chain $d$ read by an honest miner at a boundary $u\geq r$ in the same execution. The adopted chain is observable at boundary $t+1$.

When $r<u$, the inequalities

$$t+1\leq r<u$$

allow strict future stability to be applied to the adopted chain and the target.

The preceding counterexample remains valid for this historical formulation. The chain $[0,1,2]$ was adopted during round $t=1$. The target $[0]$ is still read at boundary $u=r=2$. The pair therefore satisfies the temporal admissibility conditions, yet the prefix comparison fails. All admissible comparisons with $u>2$ continue to hold.

## A Sufficient Condition Based on Exact Rereading

Suppose that, at a boundary $r$, every observed honest chain can be read again, in full and without modification, at a strictly later boundary of the same execution.

Thus, for each $d\in R_r$, there exists a boundary $v$ such that $r<v\leq H+1$ and $d\in R_v$. The boundary $v$ may depend on the target $d$. The miner performing the subsequent reading may also be different.

Fix $c,d\in R_r$. The assumption provides a boundary $v>r$ at which the chain $d$ is read again. Applying strict future stability to $c$ at boundary $r$ and to $d$ at boundary $v$ directly yields

$$P_k(c)\preceq d.$$

Because the target is exactly the same list, this conclusion establishes simultaneous agreement at $r$. A subsequent observation of an extension of $d$ alone would not justify this inference. The preceding counterexample illustrates precisely this difficulty.

For the historical formulation, suppose that the comparison holds for all admissible pairs with $u>r$. When $u=r$, retain the original adoption round $t<r$ and move only the target reading to $v>r$. The resulting pair remains admissible, and the strict premise yields the desired comparison. When $u>r$, the premise applies directly.

Exact rereading is therefore a sufficient condition for both formulations. These proofs do not establish its necessity.

## The Terminal Boundary

At boundary $H+1$, no subsequent observation is admissible. The exact rereading condition therefore holds there if and only if no miner is honest. If an honest miner were present, its chain would provide a target that could not be read again beyond the horizon.

Assume strict future stability and exact rereading at every interior boundary $1\leq r<H+1$. Inclusive stability over the entire horizon is then equivalent to simultaneous agreement at the terminal boundary. For all chains $c,d\in R_{H+1}$, it remains to establish

$$P_k(c)\preceq d.$$

Necessity follows from inclusive stability by taking $r=u=H+1$. Conversely, the strict comparisons already hold, the interior simultaneous comparisons follow from rereading, and the final simultaneous comparisons are supplied by the terminal condition.

To verify that this last condition cannot generally be omitted, consider the preceding construction with $H=1$, $N=2$, and $k=1$. The initial chain $[0]$ is read again at boundary $2$ by the second miner. Strict stability and all interior rereading conditions therefore hold. Yet at the final boundary, the chains $[0,1,2]$ and $[0]$ still violate simultaneous agreement.

If $H=0$, there is no interior boundary, and the only possible temporal comparison is simultaneous. If $N=0$, there are no honest readings, and universal properties concerning such readings hold vacuously. The same observation applies to a population containing no honest miners.

## Formally Proved Results

The Lean formalization establishes ten theorems in the deterministic model described above. It proves the properties of the staggered-adoption construction, its strict future stability, the failure of simultaneous agreement, and both the interior and terminal separations.

It also establishes the transfer through exact rereading for current readings and previously adopted chains, the characterization of terminal rereading, the equivalence between inclusive stability and terminal agreement under the stated assumptions, and the separation in the historical formulation.

The formal proofs concern lists of blocks, natural-number indices, and observation relations within a single execution. They assume no probability distribution or specific block production dynamics.

## Implications for Published Results on Bitcoin

In [Li and Guo, *On Analysis of the Bitcoin and Prism Backbone Protocols*, version 2, October 20, 2019](https://arxiv.org/pdf/1907.05016v2), Definition 19 and Theorem 22, on pages 16–18, require a distinction between the initial boundary and strictly later boundaries. The definition includes boundary $r$. The proof of Theorem 22 selects a round $r_2>r$ and uses $r_2-1$.

Theorem 22 is stated under the conditions $1\leq s<r$ and $k\geq 2q(r-s)$, together with the event $G[s,r]$ defined in the paper. The deterministic construction presented here does not assume that this event occurs.

Lemma 13, on page 13, establishes that honest chains have equal lengths in every round of the published model. In the counterexample, however, the respective lengths at boundary $2$ are $3$ and $1$. This difference excludes the counterexample from the model of Li and Guo.

A further difference concerns short chains. The published convention retains the genesis block, whereas the truncation formalized here may yield the empty list. The failure of simultaneous agreement constructed above involves a source of length $3$ and a depth of $1$. It persists if the genesis block is retained for short sources, since $[0]$ is a prefix of every chain in the counterexample and truncating the long source still yields $[0,1]$.

The refutation concerns exclusively the implication between two properties of the deterministic model studied here. It does not refute Theorem 22 of Li and Guo. The simultaneous comparison under the assumptions of the paper remains to be justified by establishing the correspondence between observation times, adoptions, depth conditions, and the events under consideration.

This counterexample yields no probabilistic guarantee concerning Bitcoin confirmations and no conclusion about the security of the actual protocol.

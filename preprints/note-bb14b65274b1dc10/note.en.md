# Temporal Provenance of Honest Chains and the Common Prefix Property

## 1. Problem

Studying the stability of Bitcoin confirmations requires establishing a connection between two distinct notions. The first is that an honest miner actually holds a chain at a given time. The second is that an honest miner adopted that chain at an earlier time. Applying a property formulated in terms of historical adoption to observations requires justifying this connection.

We establish this correspondence in a finite, round-based execution model. We derive a conditional common prefix corollary that also covers simultaneous observations of two honest miners.

## 2. Model and Assumptions

Let $H,N\in\mathbb{N}$ denote the number of rounds and the number of miners, respectively. Each outcome $w\in\Omega$ determines an execution. The time boundaries represented in the model are the integers from $1$ to $H+1$. Boundary $1$ follows the creation of the genesis block. Boundary $t+1$ corresponds to the state reached after round $t$.

Each chain is a list of blocks beginning with a genesis block $g$ shared by all chains in the execution. Each miner’s honesty status remains fixed throughout the execution. For an honest miner $j$, let $C_j(r)$ denote the miner’s chain at boundary $r$, leaving the outcome implicit. Initialization requires

$$C_j(1)=[g].$$

In each round $t$ between $1$ and $H$, an honest miner either adopts a chain or retains the current state. The adopted chain is the one the miner holds at boundary $t+1$. An adoption may leave the chain unchanged. In the absence of an adoption, we require

$$C_j(t+1)=C_j(t).$$

An honest observation of $c$ at boundary $r$ means that an honest miner actually holds $c$ at that boundary within the represented horizon. Two observations may involve different miners in the same execution.

## 3. Analytical Proof of Provenance

**Proposition.** For every honest miner $j$ and every boundary $r$ satisfying $1\leq r\leq H+1$, there exists a boundary $f$ satisfying $1\leq f\leq r$ from which the observed chain is retained through the observation boundary. This boundary is either the initialization boundary, in which case $C_j(r)=[g]$, or the boundary following an adoption by the same miner during a round $t$ satisfying $1\leq t<r$, in which case $f=t+1$.

More precisely, for every boundary $v$ between $f$ and $r$, inclusive,

$$C_j(v)=C_j(r).$$

Miner $j$ makes no adoption during the rounds in the interval $[f,r)$.

**Proof.** We proceed by induction on $r$. At boundary $1$, choose $f=1$. Initialization gives the chain $[g]$, and the interval of rounds to be examined is empty.

Suppose the property holds at boundary $r$, with $r\leq H$. If the miner adopts a chain during round $r$, choose $f=r+1$. The resulting chain originates from this adoption. The required equality reduces to an identity at boundary $r+1$, and the interval of rounds without adoption is empty.

In the absence of an adoption, the retention assumption gives $C_j(r+1)=C_j(r)$. The witness $f$ supplied by the induction hypothesis remains valid. The equality of the chains extends through boundary $r+1$, and the absence of adoption extends to round $r$. These two cases exhaust the permitted transitions and complete the proof.

## 4. Construction of the Temporal Witness

Let $A(w,t,c)$ denote the existence, during a round $1\leq t\leq H$, of an adoption of $c$ by an honest miner. Let $L(w,u,d)$ denote the existence of an honest observation of $d$ at a boundary $1\leq u\leq H+1$. For a source boundary $r$, a quadruple $(t,u,c,d)$ is admissible when the following four conditions hold.

$$t<r,\qquad r\leq u,\qquad A(w,t,c),\qquad L(w,u,d).$$

Fix a target observation $L(w,u,d)$ with $r\leq u$. The existence of a round $t$ yielding an admissible witness is then equivalent to the existence of an honest adoption of $c$ strictly before $r$. This equivalence follows directly from the definition.

If a source observation $L(w,r,c)$ is also given, the preceding proposition yields either $c=[g]$ or an adoption of $c$ during a round $t<r$. In the second case, retention from $t+1$ onward identifies the adopted chain with the chain in the source observation. The target observation completes the admissible witness.

The two cases may overlap when a miner readopts the chain $[g]$. For every source chain other than $[g]$, the witness is guaranteed to exist even when $u=r$. Such simultaneous observations require no additional transition.

## 5. Conditional Common Prefix Corollary

Write $c\preceq d$ when $c$ is a prefix of $d$. For a natural number $k$ specifying the truncation depth, let $P_k(c)$ denote the list consisting of the first $\max(|c|-k,0)$ blocks of $c$. This convention permits the empty list. When truncation reaches the genesis block, the convention that retains it yields the same prefix relation for the chains under consideration, since they all share the same genesis block.

Let $E(x,y)\subseteq\Omega$ be a family of events indexed by natural numbers. Define the extended favorable event by

$$G(s,r)=\bigcap_{1\leq x\leq s}\ \bigcap_{y\geq r} E(x,y).$$

Consider an arbitrary index set $I$, natural-number parameters $a,b,s_i,r_i,k_i$, and a real number $q$. Assume $1\leq a<b$ and, for each $i\in I$,

$$1\leq s_i<r_i,\qquad s_i\leq a,\qquad b\leq r_i.$$

Also impose the following depth threshold, with the comparison taken over the real numbers.

$$2q(r_i-s_i)\leq k_i.$$

**Individual prefix assumption.** For each index satisfying the validity and depth conditions, for every outcome $w\in G(s_i,r_i)$, and for every quadruple $(t,u,c,d)$ admissible with respect to $r_i$, assume that $P_{k_i}(c)\preceq d$.

This assumption covers historical adoptions, including those for which the adopted chain was replaced before the source boundary.

**Conclusion.** For every outcome $w\in G(a,b)$, every index $i\in I$, and all honest observations of $c$ at boundary $r_i$ and of $d$ at boundary $u$, with $r_i\leq u$, we obtain

$$P_{k_i}(c)\preceq d.$$

**Proof.** The coverage inequalities imply that every index pair appearing in the definition of $G(s_i,r_i)$ also appears in the definition of $G(a,b)$. Consequently,

$$G(a,b)\subseteq G(s_i,r_i).$$

If the source chain is $[g]$, truncation leaves $[g]$ for $k_i=0$ and the empty list for $k_i\geq1$. In either case, the result is a prefix of every target chain beginning with $g$.

In the other case, provenance yields an adoption strictly before $r_i$. The target observation and the temporal ordering complete the admissible witness. Event inclusion then allows us to apply the individual prefix assumption to the same outcome. The argument holds for every index without introducing a probability distribution.

## 6. Formal Theorems Verified in Lean

The formalization comprises nine theorems. The theorem `state_origin` establishes by induction the provenance of the state and its retention since initialization or the most recent adoption.

The theorems `history_admissible`, `observed_admissible`, and `simultaneous_admissible` establish, respectively, the historical characterization of the witness, its construction from two temporally ordered observations with the genesis case handled separately, and the case of simultaneous observations when the source chain differs from the genesis chain.

The theorem `initial_prefix` handles the initial chain directly at every natural-number depth. The theorem `observed_prefix` then combines provenance with the event coverage result. Its signature explicitly retains the individual prefix assumption, the temporal conditions, and the depth threshold.

The final three theorems, `initial_without_adoption`, `single_round_shift`, and `replaced_chain`, verify the examples that delimit the scope of the temporal implications.

Formal verification establishes these statements within the specified model. Establishing that this model corresponds to an execution of the published protocol remains a separate scientific obligation.

## 7. Three Temporal Counterexamples

**Initialization without adoption.** For every horizon $H$, an execution may retain $[0]$ through boundary $H+1$ without any adoption. The final observation then exists even though there is no adoption witness. The initialization case is therefore indispensable.

**One-round offset.** Consider an execution with a single honest miner and a single round. The miner adopts $[0,1]$ during round $1$. At boundary $1$, only the chain $[0]$ is observable, and there is no earlier adoption of $[0,1]$. At boundary $2$, the chain $[0,1]$ is observable, and its adoption during round $1$ supplies an admissible witness, even for a simultaneous target observation. This example illustrates the strict inequality $t<r$.

**Chain replacement.** Consider a two-round execution with a single miner who is honest. The miner adopts $[0,1]$ during round $1$ and holds that chain at boundary $2$. The miner then adopts $[0,1,2]$ during round $2$. At boundary $3$, the adoption of $[0,1]$ during round $1$ still supplies an admissible witness for $r=u=3$ and the target chain $[0,1,2]$. Yet there is no honest observation of the exact chain $[0,1]$ at boundary $3$, since the sole miner now holds $[0,1,2]$. The earlier chain remains a prefix of the new chain. Its historical adoption is therefore insufficient to establish that a miner actually holds it at the boundary under consideration.

## 8. Scope and Limitations

When $H=0$, the provenance proof reduces to its base case. When $N=0$ or no miner is honest, there are no honest observations. An observation outside the represented horizon is likewise impossible. Implications requiring such observations are then vacuously true.

The model permits retention without explicit adoption and adoption of an unchanged chain. It does not establish longest-chain selection, the validity of cryptographic links, or block propagation in a synchronous network. Correspondence with these mechanisms requires separate justification.

The individual prefix assumption remains substantive. In particular, it covers historical adoptions of subsequently replaced chains and simultaneous observations. Constructing the temporal witness is insufficient to establish this assumption.

The finite observation horizon does not truncate the temporal extensions defining $G(s,r)$. The correspondence between the indexing and length conventions for long chains and the truncation operation remains to be established. Transferring the probabilistic assumptions, parameters, and published bound also remains to be justified within this formalization.

For Bitcoin, the contribution established here is the justification of a necessary step in passing from adoptions to honest observations. This result alone yields no reorganization probability, guarantee of absolute finality, or security guarantee for the deployed network.

## 9. References and Correspondence with the Source Literature

**Li and Guo.** [*On Analysis of the Bitcoin and Prism Backbone Protocols*, arXiv:1907.05016v2](https://arxiv.org/pdf/1907.05016v2). Page 6, the passage following equation (6) and Definitions 1 and 2, for the timing convention, chain structure, and historical adoption. Page 7, equation (10), for the model’s parameter setting. Pages 12 and 13, Definition 11, equations (73) and (74), and the subsequent proof of Lemma 13, for the extended events, their probabilistic treatment, and chain selection at the end of a round.

Pages 16–18 of the same version, specifically the final line of page 16, Definition 19 and Theorem 22 on page 17, and the continuation of the proof on page 18, for the genesis convention and prefix permanence. The permanence statement applies from the boundary under consideration, whereas the proof seeks a first disagreement strictly after that boundary. Any proof of correspondence must therefore explicitly justify the simultaneous case.

**Bitcoin context.** [Satoshi Nakamoto, *Bitcoin: A Peer-to-Peer Electronic Cash System*](https://bitcoin.org/bitcoin.pdf), Sections 4 and 11, for proof of work and the probabilistic context of confirmations.

[Juan Garay, Aggelos Kiayias, and Nikos Leonardos, *The Bitcoin Backbone Protocol: Analysis and Applications*, EUROCRYPT 2015](https://doi.org/10.1007/978-3-662-46803-6_10), for the common prefix framework. Applying these results to the formalized model requires an explicit correspondence between the assumptions and quantifiers.

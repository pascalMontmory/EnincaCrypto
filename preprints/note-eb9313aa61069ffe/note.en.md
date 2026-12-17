# Common Prefix and Preservation of the Genesis Block

## Abstract

In proof-of-work consensus models, the common prefix property compares two chains after recent blocks have been removed from the first chain. When the number of blocks to be removed reaches the length of that chain, two conventions are possible. The first yields the empty list. The second preserves the genesis block.

We prove that these conventions yield equivalent prefix relations when both chains begin with the same block and the target chain remains intact. This equivalence extends to honest observations ordered in time. A counterexample delineates the scope of the common genesis assumption.

## 1. Definitions and Assumptions

Let $B$ be a set of blocks. A chain is represented by a finite list of blocks. We write $|C|$ for the length of the chain $C$, $[]$ for the empty list, $[g]$ for the list containing only the block $g$, and $U ++ V$ for the concatenation of two lists.

The relation $U \preceq V$ means that $U$ is a prefix of $V$. It is defined by the existence of a list $W$ such that

$$V=U ++ W.$$

For every natural number $m$, let $T_m(C)$ denote the list of the first $m$ blocks of $C$. If $m$ exceeds the length of the chain, this operation preserves the entire chain.

Fix an integer pruning depth $k \geq 0$. The first convention removes the last $k$ blocks, or all available blocks if there are fewer.

$$P_k(C)=T_{\max(|C|-k,0)}(C).$$

The second convention preserves the first block when the length of the chain is less than or equal to the pruning depth.

$$G_k(C)=\begin{cases}T_1(C)&\text{if }|C|\leq k,\\P_k(C)&\text{if }|C|>k.\end{cases}$$

Admissible chains are nonempty. Their length includes the genesis block. Both depth and length are measured in blocks. Only the source chain is pruned.

Li and Guo [1] assign index zero to the genesis block on page 15 and specify the convention for short chains in the last line of page 16. The definition adopted here for chains of length greater than $k$ belongs to the local model.

## 2. Equivalence for Two Chains

**Proposition 1.** Let $g$ be a block and $U,V$ two finite lists. Consider the chains $C=[g] ++ U$ and $D=[g] ++ V$. For every natural number $k$ representing the pruning depth, we have

$$P_k(C)\preceq D\iff G_k(C)\preceq D.$$

### Analytical Proof

**First case.** Suppose that $|C|\leq k$. Pruning under the first convention yields $P_k(C)=[]$. Since the chain is nonempty and begins with $g$, the second convention yields $G_k(C)=[g]$.

The target chain admits both decompositions

$$D=[] ++ D=[g] ++ V.$$

The suffixes $D$ and $V$ serve as witnesses to the respective prefix relations. Both propositions are therefore true.

**Second case.** Suppose that $|C|>k$. By definition, $G_k(C)=P_k(C)$. The two prefix relations immediately coincide.

These two cases establish the equivalence. In the first case, the resulting lists remain distinct. The result concerns the truth values of the prefix relations with respect to the same intact target chain.

## 3. Observations Ordered in Time

Consider a finite trace comprising $H$ rounds and $N$ observers. The integers $H$ and $N$ may be zero. Let $C_{r,i}$ denote the chain of observer $i$ at round $r$, and let $A(r,i)$ denote the proposition that this observer is honest at that round.

**Common genesis assumption.** There exists a fixed block $g$ such that every honest observation has a chain of the form

$$C_{r,i}=[g] ++ U_{r,i}.$$

The lists $U_{r,i}$ may vary with the round and the observer. The block $g$ is the same for all honest observations.

For a pruning operation $F_k$, let $Q(F_k)$ denote the following property. For all rounds $r\leq s$ and all observers $i,j$ satisfying $A(r,i)$ and $A(s,j)$, we require

$$F_k(C_{r,i})\preceq C_{s,j}.$$

**Proposition 2.** Under the common genesis assumption, the two ordered properties are equivalent.

$$Q(P_k)\iff Q(G_k).$$

### Analytical Proof

Fix two rounds $r\leq s$ and two observers who are honest at the respective rounds. The common genesis assumption provides two lists $U$ and $V$ such that

$$C_{r,i}=[g] ++ U,$$

$$C_{s,j}=[g] ++ V.$$

Proposition 1 allows the relation involving $P_k$ to be replaced by the one involving $G_k$ in either direction. The indices, their ordering, and both honesty conditions remain unchanged.

Universal quantification over these same observations establishes the claimed equivalence. The non-strict ordering $r\leq s$ includes simultaneous observations. The proof assumes no particular rule governing the evolution of chains.

## 4. Counterexample Without a Common Genesis Block

**Proposition 3.** If the set of blocks contains two distinct elements, the equivalence of the prefix relations does not extend to all pairs of nonempty chains.

### Analytical Proof

Take two blocks $a\neq b$, a pruning depth $k=1$, and the chains $C=[a]$ and $D=[b]$. The two conventions yield

$$P_1([a])=[],\qquad G_1([a])=[a].$$

The empty list is a prefix of $[b]$. However, the relation $[a]\preceq[b]$ would require equality of the first blocks, contradicting $a\neq b$.

### A Two-Round Counterexample

Consider a single observer who is honest in both rounds and whose successive chains are $[0]$ and $[1]$. Fix $k=1$.

The first convention always yields the empty list. All ordered comparisons succeed, including simultaneous comparisons.

The second convention preserves the first block of each chain. The comparison from the first round to the second then requires $[0]\preceq[1]$, which is false. This trace therefore satisfies

$$Q(P_1)\land\neg Q(G_1).$$

This counterexample shows that removing the common genesis assumption in general invalidates the result. It leaves open the possibility of equivalence for particular traces without a common genesis block. It does not represent a valid execution of Bitcoin.

## 5. Boundary Cases

**Zero pruning depth.** For $k=0$, both conventions preserve every admissible chain in its entirety.

**Length equal to the pruning depth.** For $|C|=k$, the first convention yields the empty list and the second preserves the genesis block. Proposition 1 covers this boundary case.

**Only the first block remains.** For $|C|=k+1$, both conventions yield exactly $[g]$.

**Absence of observations.** If $H=0$, if $N=0$, or if no observation is honest, no admissible pair requires comparison. Both universal properties hold vacuously.

Time indices count rounds. These proofs involve no assumption relating the physical duration of a round to the number of blocks produced.

## 6. Formal Theorems in Lean

The following four theorems have been verified by the Lean kernel in the module `EnincaCrypto.Genesis` [4].

**Local equivalence.** The theorem `genesis_prefix_iff` formalizes Proposition 1 for two lists with the same first block and an intact target chain.

**Ordered equivalence.** The theorem `ordered_genesis_iff` formalizes Proposition 2. The genesis block is fixed before quantification over honest observations.

**Local separation.** The theorem `distinct_genesis` establishes the counterexample in Proposition 3 for two distinct blocks.

**Ordered separation.** The theorem `ordered_genesis_separation` constructs a two-round trace with a single observer who is always honest. This trace satisfies the property under the convention that yields the empty list and refutes the property under the convention that preserves the genesis block.

The formal proof for short chains uses `prune_short`, the prefix property of the empty list, and an explicit decomposition of the target chain. The separation proof uses `List.cons_prefix_iff`, which requires equality of the first elements of two nonempty lists related by the prefix relation.

The two equivalence theorems depend on `Classical.choice`, `propext`, and `Quot.sound`. The two separation theorems depend only on `propext`.

Formal verification establishes the statements under their respective assumptions and the definitions of the model. The fidelity of the representation to the referenced publications requires separate justification.

## 7. Implications for Bitcoin

The common prefix property plays a role in the study of confirmation stability. The work of Nakamoto [2] and that of Garay, Kiayias, and Leonardos [3] provide the context for this question.

In the abstract model, the theorem `ordered_persists` takes as a premise the ordered prefix property defined using $P_k$. Under the common genesis assumption, Proposition 2 allows this premise to be established from $Q(G_k)$. The conditions concerning reports, reads, and transaction positions remain those of the persistence theorem.

### Comparison with Li and Guo

Definition 19 and Theorem 22 of Li and Guo [1], on page 17, concern conditional persistence. The proof continues on page 18.

In the authors’ notation, the assumptions of Theorem 22 include

$$1\leq s<r,\qquad k\geq 2q(r-s).$$

The theorem also involves the event $G[s,r]$ and an honest chain adopted no later than round $r$. Here, the notation $G[s,r]$ denotes the event in the publication, which is distinct from the local pruning operation $G_k$.

For a fixed starting point, this theorem covers future observations within the scope of its assumptions. Extending the result to multiple starting points requires establishing their coverage within a single execution.

### Limits of the Transfer

A complete application to Bitcoin still requires justification of the representation of long chains, the correspondence between adoption and read times, and the interpretation of reports and transaction positions.

It is also necessary to identify the common probabilistic events, the network model, the synchrony assumptions, the honest computational power, and the time horizon under consideration. A bound that holds at a fixed time does not automatically provide a uniform bound over all observations.

The result proved here is a deterministic corollary concerning prefix relations. It provides no failure probability, no guarantee of absolute finality, and no certification of the security of the deployed Bitcoin network.

## 8. References

**[1]** Li and Guo. [arXiv:1907.05016v2](https://arxiv.org/pdf/1907.05016v2), version 2. Page 15, indexing of the genesis block in the proof of Theorem 18. Page 16, last line, convention for short chains. Page 17, Definition 19 and Theorem 22. Page 18, continuation of the proof.

**[2]** Satoshi Nakamoto. [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), 2008, Sections 4 and 11. Proof of work and probabilistic analysis of confirmations.

**[3]** Juan Garay, Aggelos Kiayias, and Nikos Leonardos. [The Bitcoin Backbone Protocol: Analysis and Applications](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, Definition 2, Theorem 1, Definition 5, and Lemma 5. Common prefix and persistence properties.

**[4]** EnincaCrypto. Lean formalization, modules `EnincaCrypto.Prefix` and `EnincaCrypto.Genesis`. Definitions `prune`, `pruneGenesis`, `OrderedPrefix`, and `OrderedGenesis`. Theorems `prune_short`, `ordered_persists`, `genesis_prefix_iff`, `ordered_genesis_iff`, `distinct_genesis`, and `ordered_genesis_separation`.

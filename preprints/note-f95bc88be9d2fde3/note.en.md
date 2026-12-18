# Removing the Last Blocks and Preserving the Prefix of a Chain

## Problem

In the study of Bitcoin confirmation stability, comparing two chains involves examining the portion of the first chain that remains after its last $k$ blocks have been removed. The exact position of the cutoff determines which blocks must be checked for inclusion in the second chain.

We establish that, when the length of the first chain is strictly greater than $k$, removing a suffix of length $k$ determines a unique prefix. We characterize its length, its positions, and its last block. This result is deterministic.

## Assumptions and Conventions

Let $C=(B_0,\ldots,B_{n-1})$ be a finite list of blocks ordered from genesis to tip. The genesis block $B_0$ is included in the length $n$. Indices start at zero. Blocks may occur more than once.

Let $k$ be a natural number such that $k<n$. Set $u=n-k$. We write $|P|$ for the length of a list $P$ and $P+S$ for the concatenation of the lists $P$ and $S$. This operation preserves the order of the elements.

A list $P$ is a prefix of a list $D$ if there exists a list $T$ such that $D=P+T$. We denote this relation by $P\preceq D$.

For every natural number $m$ less than or equal to $n$, let $T_m(C)$ denote the list of the first $m$ blocks of $C$. We define the pruned prefix $E_k(C)$ by the following formula.

$$E_k(C)=T_{n-k}(C).$$

## Statement of the Corollary

For every list $P$, the following two characterizations are equivalent.

$$(\exists S,\ C=P+S\ \land\ |S|=k)\iff P=E_k(C).$$

There is therefore a unique prefix obtained by removing exactly $k$ blocks from the end of $C$. Its length is strictly positive.

$$|P|=n-k>0.$$

For every natural number $i$, a lookup in $P$ succeeds if and only if $i<n-k$. Within this range, it returns the original block at the same index.

$$P_i=B_i.$$

The last retained index is $j=n-k-1$. It satisfies the following two equalities.

$$j+1=n-k.$$

$$j+k+1=n.$$

The block $B_j$ occurs in $P$ at index $j$. Position $j+1$ lies outside $P$.

Finally, for every target chain $D$, regardless of its length, any decomposition of $C$ into a prefix $P$ and a suffix of length $k$ yields the following equivalence.

$$P\preceq D\iff E_k(C)\preceq D.$$

The comparison uses the entire chain $D$. The equivalence remains valid when both propositions are false.

## Analytical Proof

Suppose that $C=P+S$ and $|S|=k$. The additivity of length under concatenation gives

$$n=|P|+|S|=|P|+k.$$

It follows that $|P|=n-k$. Taking the first $|P|$ elements of a concatenation beginning with $P$ yields precisely $P$. Consequently,

$$E_k(C)=T_{|P|}(P+S)=P.$$

Conversely, suppose that $P=E_k(C)$. Let $S$ be the list obtained by dropping the first $n-k$ elements of $C$. Decomposing a list into its initial segment and its remaining segment gives $C=P+S$. The length of the remaining segment is

$$|S|=n-(n-k)=k.$$

This construction establishes the existence of the desired prefix. Uniqueness follows because every admissible prefix is equal to the same list $E_k(C)$.

Since $0<n-k\leq n$, the initial segment contains exactly $n-k$ positions. It preserves the order and value of every element preceding the cutoff. Its last index is therefore $j=n-k-1$. We obtain $j+1=n-k$ and hence $j+k+1=n$. The next position lies outside the prefix.

Finally, substituting $E_k(C)$ for $P$ in the relation $P\preceq D$ establishes the stated equivalence for every target $D$.

## Boundary Cases

When $n=k+1$, the prefix contains only the genesis block $B_0$. Its last index is $0$.

When $n=k+2$, the prefix contains $B_0$ and $B_1$. Its last index is $1$.

When $k=0$, the removed suffix is empty. The entire chain is retained, and its last index is $n-1$. This combinatorial extension requires no lookup at index $n$. Its admissibility under the probabilistic assumptions of Theorem 22 of Li and Guo requires separate justification.

The distinction between an entire target chain and a target chain that is also pruned is essential. Consider $C=(B_0,B_1,B_2)$, $k=2$, and $D=(B_0)$. The retained prefix of $C$ is equal to $D$. Applying a second pruning operation to $D$ under the local convention for short chains would produce the empty list and change the outcome of the comparison.

## Formal Theorem

The Lean formalization represents chains as finite lists over an arbitrary type of blocks. It assumes a nonempty list and the inequality $k<n$. It requires neither a decision procedure for block equality nor an assumption that participants are honest.

Five theorems establish, respectively, the equivalence with the suffix decomposition, the strictly positive length of the prefix, the complete characterization of lookups, the last-index property, and the preservation of the comparison with an entire target chain.

The formal proof of the equivalence explicitly constructs the suffix in the reverse direction. The proof concerning positions distinguishes a lookup that returns a block from an out-of-range lookup. The proof concerning the last index establishes simultaneously that the same block occurs in both lists and that the next position lies outside the prefix.

The audit of axiomatic dependencies identifies `propext` for the length theorem. The other four theorems use `propext`, `Classical.choice`, and `Quot.sound`. No additional axiom or incomplete proof is reported.

## Correspondence with the Literature

Jing Li and Dongning Guo define the chain and the circumstances under which it is adopted on page 6 of their paper. In the proof of Theorem 18, on pages 15 and 16, the authors set $u=n-k$ and identify the last blocks of the chain by their indices. Figure 4 illustrates this decomposition.

For $k>0$ and $n>k$, the suffix described begins at $B_u$ and ends at $B_{n-1}$. The complementary initial segment therefore comprises blocks $B_0$ through $B_{u-1}$. Figure 5 on page 18 is consistent with this interpretation of the cutoff.

The last line of page 16 specifies the convention for short chains. The index formula presented here for long chains follows from reading the relevant passages and figures together. It constitutes a documented mathematical interpretation of the source.

Definition 19 and Theorem 22 on page 17, together with the continuation of the proof on page 18, concern conditional persistence. The comparison involves the prefix of the first chain and the entire second chain. The earlier chain denoted by $C'_2$ in the text is labeled $C'_1$ in Figure 5. This difference in notation does not affect the positions of the $k$ blocks shown at the end of the first chain.

## Scope and Limitations

The corollary determines the exact last position retained in a prefix comparison. The local condition for transaction persistence, however, requires an index $a$ to satisfy the following strict inequality.

$$a+k+1<n.$$

At the last retained index $j$, we have $j+k+1=n$. This position belongs to the prefix without satisfying the strict premise for persistence. Retaining a block through pruning is therefore insufficient to establish the persistence of its transactions.

The domain $n\leq k$ requires a separate convention. In the paper by Li and Guo, a short chain retains the genesis block. The local definition, based on natural-number subtraction truncated at zero and the extraction of an initial segment, produces an empty list. The present corollary is restricted to the domain $n>k$.

The abstract formalization represents neither protocol transitions, chain adoption conditions, network synchrony, nor the distribution of computational power. It also leaves the probability law governing observations unmodeled.

For a fixed starting point, Theorem 22 of Li and Guo addresses future observations under the event $G[s,r]$. Applying it to the formalization would require, among other things, relating observation times to the chains observed and establishing the individual prefix property at the time boundary $r$ and for subsequent observations. The probability bound given by equation (74) of Lemma 12 on page 12 remains outside the scope of the proof presented here.

This result provides no general guarantee of confirmation stability, transaction finality, or the security of the Bitcoin protocol.

## References

Jing Li and Dongning Guo, [*On Analysis of the Bitcoin and Prism Backbone Protocols*](https://arxiv.org/pdf/1907.05016v2), arXiv:1907.05016v2. See p. 6, Definitions 1 and 2, p. 12, Lemma 12 and equation (74), pp. 15–16, proof of Theorem 18 and Figure 4, p. 16, short-chain convention, p. 17, Definition 19 and Theorem 22, and p. 18, continuation of the proof and Figure 5.

For background on probabilistic consensus, see also Satoshi Nakamoto, [*Bitcoin: A Peer-to-Peer Electronic Cash System*](https://bitcoin.org/bitcoin.pdf), Sections 4 and 11, and Juan Garay, Aggelos Kiayias, and Nikos Leonardos, [*The Bitcoin Backbone Protocol: Analysis and Applications*](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, Theorem 1, Definition 5, and Lemma 5.

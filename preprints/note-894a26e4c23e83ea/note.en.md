# Presence of Spent Outputs After Two Bitcoin Cache Lookups

Two successive checks can succeed without constructing the vector of spent outputs. In a functional model of the Bitcoin Core cache, this vector is present after two lookups if and only if it was already present or at least one lookup resulted in a cache miss. When collection is necessary, the first cache miss determines which vector is retained. This result clarifies a prerequisite for constructing the Taproot signature message. Data preparation and agreement with a subsequent view require further justification.

## Background and research question

For a Taproot key-path spend using `ANYONECANPAY`, the [BIP 341 common signature message specification](https://bips.dev/341/#common-signature-message) includes the outpoint of the spent output, its amount, its serialized `scriptPubKey`, and the sequence number of the current input in the signature message. These fields occupy $36$, $8$, $35$, and $4$ bytes, respectively.

In Bitcoin Core v28.0, policy and consensus checks use precomputed data. A hit in the script execution cache permits an early return. On a cache miss, the spent outputs are collected if they are not already available.

The relevant calls appear in [validation.cpp, lines 1241–1247](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L1241-L1247), [lines 1282–1283](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L1282-L1283), and [lines 1467–1469](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L1467-L1469). The early return and conditional collection appear in [lines 2154–2170](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L2154-L2170).

The question is precisely when the vector is present after two lookups and which operation supplied its value.

## Assumptions and domain

Consider an isolated, non-coinbase transaction with $n>0$ inputs. The current index $i$ is an integer ranging from $0$ to $n-1$. Execution reaches both lookups, which operate on the same context. The first call succeeds. No external write modifies the shared field between the two calls. Every required collection succeeds and preserves input order.

Let $A$ be a set of values representing outputs. Let $V$ denote the set of vectors of length $n$ with entries in $A$.

$$V=A^n$$

We represent the absence of a vector by a symbol $E$ distinct from every element of $V$. A shared state is therefore either $E$ or a vector in $V$. Let $s$ denote the initial state and let $a$ and $b$ denote the candidate vectors for the two collection operations. These vectors may be equal.

The Boolean variables $h$ and $k$ take the value $1$ when the first and second lookups, respectively, result in cache hits, and $0$ otherwise. The Boolean variable $r$ represents the outcome of the subsequent checks in the second call when that call does not return early.

## Analytical model

Define a presence indicator $d$. Its value is zero when the vector is absent.

$$d(E)=0$$

For every vector $x$ in $V$, its value is given by

$$d(x)=1$$

The operation $P$ retains the existing vector and uses the candidate vector only when no vector is present.

$$P(s,a)=\begin{cases}s & d(s)=1 \\ a & d(s)=0\end{cases}$$

For a Boolean outcome $t$ of the subsequent checks, a call produces a pair consisting of the return value and the new shared state.

$$C(s,a,h,t)=\begin{cases}(1,s) & h=1 \\ (t,P(s,a)) & h=0\end{cases}$$

Let $Q$ denote the function that extracts the second component of a pair.

$$Q(u,v)=v$$

Since the first call succeeds, the intermediate state is given by

$$s_1=Q(C(s,a,h,1))$$

The final state is given by

$$F=Q(C(s_1,b,k,r))$$

The outcome $r$ can affect the first component of the result of the second call. It leaves the second component unchanged.

## Proposition and analytical proof

The four combinations of cache lookup outcomes completely determine the final state.

$$F=\begin{cases}s & (h,k)=(1,1) \\ P(s,b) & (h,k)=(1,0) \\ P(s,a) & (h,k)=(0,1) \\ P(s,a) & (h,k)=(0,0)\end{cases}$$

If both lookups result in cache hits, both calls preserve the initial state. If only the first lookup results in a hit, the second call applies $P(s,b)$. If only the second lookup results in a hit, it preserves the result $P(s,a)$ of the first call.

When both lookups result in cache misses, composition yields $P(P(s,a),b)$. If $d(s)=1$, both operations preserve $s$. If $d(s)=0$, the first operation installs $a$ and the second retains it. In either case, we obtain

$$P(P(s,a),b)=P(s,a)$$

This identity completes the verification of all four branches.

## Provenance and presence criterion

For every vector $x$ in $V$, the final value is $x$ if and only if one of the following three conditions holds.

- The initial state already contains $x$.

- The vector is initially absent, the first lookup results in a cache miss, and $a=x$.

- The vector is initially absent, the first lookup results in a cache hit, the second results in a cache miss, and $b=x$.

These conditions distinguish the operations that supply the final value, even when the two candidate vectors are equal.

Inspection of the four branches shows that the vector remains absent if and only if it is initially absent and both lookups result in cache hits. Since the indicators take only the values $0$ and $1$, this characterization can be written as

$$1-d(F)=(1-d(s))hk$$

Indeed, the right-hand side equals $1$ precisely when $d(s)=0$, $h=1$, and $k=1$. In every other case, it equals $0$.

We thus obtain the presence criterion in arithmetic form.

$$d(F)=1-(1-d(s))hk$$

The vector is therefore present if and only if the initial state contains a vector or at least one lookup results in a cache miss. This equivalence holds for both possible values of $r$, including the case in which the subsequent checks in the second call fail.

## Formal theorems in Lean

The formalization represents a vector as a function with domain `Fin c.inputs.length` and absence as `Option.none`. The context supplies a valid index, which excludes transactions with no inputs. The vector entries belong to an arbitrary type, with no assumption of decidable equality.

The theorem `branches` establishes the four equalities in the proposition jointly. The theorem `origin` characterizes every final value that is present. The theorems `absent` and `presence` establish necessary and sufficient conditions for absence and presence, respectively.

The formalization expresses these criteria through logical propositions about optional values and Boolean lookup outcomes. The arithmetic identities involving $d$ provide an equivalent analytical formulation of these criteria.

The provenance proof uses [Mathlib, Option.orElse_eq_some, lines 397–402](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Option/Basic.lean#L397-L402). The absence proof uses [Mathlib, Option.orElse_eq_none, lines 411–414](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Option/Basic.lean#L411-L414). These two results characterize the preferential selection of an optional value.

Three further theorems, `skipped`, `unprepared`, and `disagreement`, establish the examples below that distinguish the relevant properties. The axiom audit reports that `branches`, `skipped`, and `unprepared` have no axiomatic dependencies. The other four theorems depend solely on propositional extensionality, `propext`.

## Successful calls and presence

Take $s=E$ and $h=k=1$. Each lookup permits an immediate return. For all potential outcomes $p$ and $q$ of the subsequent checks, the two calls yield, in succession,

$$C(E,a,1,p)=(1,E)$$

$$C(E,b,1,q)=(1,E)$$

Both calls succeed and the vector remains absent. The theorem `skipped` also establishes that the preparation flag remains false in the state under consideration, even when both the forcing and detection flags are enabled. Two successful returns are therefore insufficient to establish the presence of the vector.

## Presence and Taproot preparation

Suppose that $s=E$ and $h=0$. The first successful collection installs $a$, which the second lookup preserves regardless of its outcome. When Taproot preparation is neither forced nor triggered by detection, the theorem `unprepared` simultaneously establishes the presence of $a$, the absence of preparation, and the impossibility of reading the current entry through the modeled interface.

The corresponding preparation conditions appear in [interpreter.cpp, lines 1400–1416](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1400-L1416), [lines 1442–1446](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1442-L1446), and [lines 1497–1500](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1497-L1500).

## Preparation and agreement between views

Consider two candidate vectors whose amounts at every index are $1$ and $2$, respectively. Start with no vector present and choose two cache misses. The first collection installs the vector with amount $1$. The second call retains it.

When preparation is forced, reading the current entry returns the amount $1$. A subsequent view supplying the amount $2$ agrees with the second candidate vector and disagrees with the retained vector. The theorem `disagreement` establishes this discrepancy at the current index using the fact that the integers $1$ and $2$ are distinct.

Preparing the vector is therefore insufficient to guarantee agreement with an arbitrary subsequent view. In Bitcoin Core, the indexed output is read in [interpreter.cpp, lines 1532–1535](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1535).

## Scope and limitations

The result establishes a necessary and sufficient condition for presence after two functional transitions under the stated assumptions. It also identifies the operation that supplies the retained value. The model assumes a consistent representation of the vector and its availability flag. It excludes collection failures and inconsistent states.

The cache lookup outcomes are abstract parameters. The proof establishes neither their actual independence nor the realizability of all four combinations in Bitcoin Core. It does not cover concurrent access, cache eviction, or changes of view between calls.

The three examples establish logical limitations within the model. Realizing them in a concrete execution would require further justification concerning reachable states and validation invariants. They establish no defect in Bitcoin Core.

Applying the result to the actual construction of the signature message still requires establishing that both calls use the same shared workspace, determining the provenance of the outputs, and proving that the current entry is preserved under the relevant writes and evictions. The fidelity of amount and script conversions and their serialization at the same index must also be established. Complete verification of the message, the signature, and the consensus rules remains beyond the scope of these seven theorems.

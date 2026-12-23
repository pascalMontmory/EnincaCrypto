# EC-B07 · Taproot and ANYONECANPAY — Exact Conditions for Constructing the Signature Message

[Français](EC-B07-Lookup.md) · [English](EC-B07-Lookup.en.md) · [Index](README.en.md)

In a Taproot key path spend, ANYONECANPAY requires knowledge of the amount and script of the spent output. SINGLE additionally requires a transaction output at the same index as the input being verified. We characterize exactly when a message builder succeeds when querying a provider that may return no data. The proof distinguishes two mutually exclusive causes of failure and shows that only the provider’s response for the current outpoint affects the result. These properties are formalized in Lean. The actual provenance of the data and the validity of the signature remain to be established separately.

[Read the study](../../../preprints/note-c436ad77b57fce9b/note.en.md) · [PDF](../../../preprints/note-c436ad77b57fce9b/paper.pdf)

## Lean 4 · Lookup (6)

Each link opens the full statement and its assumptions.

- [`success_iff`](../../../lean/EnincaCrypto/Lookup.lean#L14)
- [`refusal_iff`](../../../lean/EnincaCrypto/Lookup.lean#L27)
- [`disjoint`](../../../lean/EnincaCrypto/Lookup.lean#L49)
- [`agreement`](../../../lean/EnincaCrypto/Lookup.lean#L55)
- [`guard_insufficient`](../../../lean/EnincaCrypto/Lookup.lean#L61)
- [`presence_insufficient`](../../../lean/EnincaCrypto/Lookup.lean#L68)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

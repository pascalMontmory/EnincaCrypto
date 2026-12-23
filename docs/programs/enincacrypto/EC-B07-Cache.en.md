# EC-B07 · Taproot under ANYONECANPAY: Conditions for Agreement Between a Cache and a Data Provider

[Français](EC-B07-Cache.md) · [English](EC-B07-Cache.en.md) · [Index](README.en.md)

When constructing a Taproot signature message, a data provider and a cache may return different outcomes for the same input. This note establishes necessary and sufficient conditions for agreement in an abstract model of Bitcoin Core 28.0. It distinguishes ordinary failure from assertion failure and specifies the assumptions under which the amount and script can be recovered from the constructed message. Counterexamples show why data availability does not guarantee data identity.

[Read the study](../../../preprints/note-c0c7045fbf345b13/note.en.md) · [PDF](../../../preprints/note-c0c7045fbf345b13/paper.pdf)

## Lean 4 · Cache (11)

Each link opens the full statement and its assumptions.

- [`normal_form`](../../../lean/EnincaCrypto/Cache.lean#L54)
- [`fail_transfers`](../../../lean/EnincaCrypto/Cache.lean#L72)
- [`fail_iff`](../../../lean/EnincaCrypto/Cache.lean#L81)
- [`assert_iff`](../../../lean/EnincaCrypto/Cache.lean#L87)
- [`assertion_iff`](../../../lean/EnincaCrypto/Cache.lean#L93)
- [`projection`](../../../lean/EnincaCrypto/Cache.lean#L102)
- [`fields`](../../../lean/EnincaCrypto/Cache.lean#L128)
- [`availability`](../../../lean/EnincaCrypto/Cache.lean#L165)
- [`single_boundary`](../../../lean/EnincaCrypto/Cache.lean#L179)
- [`read_before_refusal`](../../../lean/EnincaCrypto/Cache.lean#L190)
- [`permutation`](../../../lean/EnincaCrypto/Cache.lean#L201)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

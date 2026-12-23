# EC-B07 · Canonical Encoding of Taproot Annex Lengths

[Français](EC-B07-CompactSize.md) · [English](EC-B07-CompactSize.en.md) · [Index](README.en.md)

In Bitcoin, a Taproot annex, when present, begins with a marker byte that counts towards its length. This length is encoded in CompactSize format before the annex bytes. We prove that reading a canonical prefix recovers its exact value and preserves all subsequent bytes. Conversely, every successful read requires the canonical encoding. We determine the three thresholds at which excluding the marker from the length calculation reduces the prefix width, together with the length bound applicable before hashing. A Lean formalization establishes these properties and their application to a model of signature message construction.

[Read the study](../../../preprints/note-cd5599ea7ea64821/note.en.md) · [PDF](../../../preprints/note-cd5599ea7ea64821/paper.pdf)

## Lean 4 · CompactSize (16)

Each link opens the full statement and its assumptions.

- [`byte_bound`](../../../lean/EnincaCrypto/CompactSize.lean#L16)
- [`byte_back`](../../../lean/EnincaCrypto/CompactSize.lean#L18)
- [`size`](../../../lean/EnincaCrypto/CompactSize.lean#L24)
- [`recover`](../../../lean/EnincaCrypto/CompactSize.lean#L27)
- [`reconstruct`](../../../lean/EnincaCrypto/CompactSize.lean#L34)
- [`body_exact`](../../../lean/EnincaCrypto/CompactSize.lean#L76)
- [`restore`](../../../lean/EnincaCrypto/CompactSize.lean#L92)
- [`read_exact`](../../../lean/EnincaCrypto/CompactSize.lean#L108)
- [`limited_exact`](../../../lean/EnincaCrypto/CompactSize.lean#L141)
- [`fe_body`](../../../lean/EnincaCrypto/CompactSize.lean#L157)
- [`width`](../../../lean/EnincaCrypto/CompactSize.lean#L168)
- [`jumps`](../../../lean/EnincaCrypto/CompactSize.lean#L173)
- [`bit_domain`](../../../lean/EnincaCrypto/CompactSize.lean#L184)
- [`marked`](../../../lean/EnincaCrypto/CompactSize.lean#L191)
- [`tables`](../../../lean/EnincaCrypto/CompactSize.lean#L202)
- [`boundaries`](../../../lean/EnincaCrypto/CompactSize.lean#L212)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

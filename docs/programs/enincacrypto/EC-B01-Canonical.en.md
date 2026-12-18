# EC-B01 · BIP 340 — When Is the x-Coordinate Sufficient to Recover a Point?

[Français](EC-B01-Canonical.md) · [English](EC-B01-Canonical.en.md) · [Index](README.en.md)

The BIP 340 specification represents a public key by the 32-byte encoding of its x-coordinate. During decoding, the `lift_x` function selects the point whose canonical y-coordinate is even. This convention is used in Schnorr signature verification and in the reconstruction of the Taproot internal key.

[Read the study](../../../preprints/note-c018ff6be3de1dba/note.en.md) · [PDF](../../../preprints/note-c018ff6be3de1dba/paper.pdf)

## Lean 4 · Canonical (12)

Each link opens the full statement and its assumptions.

- [`evenRoot_zero`](../../../lean/EnincaCrypto/Canonical.lean#L13)
- [`evenRoot_sq`](../../../lean/EnincaCrypto/Canonical.lean#L16)
- [`neg_even_iff`](../../../lean/EnincaCrypto/Canonical.lean#L22)
- [`evenRoot_even`](../../../lean/EnincaCrypto/Canonical.lean#L28)
- [`evenRoot_unique`](../../../lean/EnincaCrypto/Canonical.lean#L39)
- [`checkedLift_reject`](../../../lean/EnincaCrypto/Canonical.lean#L56)
- [`checkedLift_no_root`](../../../lean/EnincaCrypto/Canonical.lean#L62)
- [`checkedLift_restore`](../../../lean/EnincaCrypto/Canonical.lean#L67)
- [`bip_generator`](../../../lean/EnincaCrypto/Canonical.lean#L85)
- [`bip_odd`](../../../lean/EnincaCrypto/Canonical.lean#L93)
- [`bip_restore`](../../../lean/EnincaCrypto/Canonical.lean#L97)
- [`bip_opposites`](../../../lean/EnincaCrypto/Canonical.lean#L103)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

# EC-B05 · Temporal Coverage and Prefix Stability in a Blockchain Model

[Français](EC-B05-Coverage.md) · [English](EC-B05-Coverage.en.md) · [Index](README.en.md)

The note characterises when a single favourable event covers several observations. Preserving the prefixes also requires individual permanence assumptions.

[Read the study](../../../preprints/note-9244db78f0a7afc8/note.en.md) · [PDF](../../../preprints/note-9244db78f0a7afc8/paper.pdf)

These results depend on the finite model assumptions. They do not certify the security of the Bitcoin network.

## Lean 4 · Coverage (7)

Each link opens the full statement and its assumptions.

- [`intervalGood_offsets`](../../../lean/EnincaCrypto/Coverage.lean#L9)
- [`intervalGood_separate`](../../../lean/EnincaCrypto/Coverage.lean#L21)
- [`intervalGood_cover_iff`](../../../lean/EnincaCrypto/Coverage.lean#L31)
- [`intervalGood_left_gap`](../../../lean/EnincaCrypto/Coverage.lean#L45)
- [`intervalGood_right_gap`](../../../lean/EnincaCrypto/Coverage.lean#L50)
- [`intervalGood_empty`](../../../lean/EnincaCrypto/Coverage.lean#L55)
- [`covered_prefix`](../../../lean/EnincaCrypto/Coverage.lean#L68)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

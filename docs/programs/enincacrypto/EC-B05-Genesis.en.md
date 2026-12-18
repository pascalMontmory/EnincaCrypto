# EC-B05 · Common Prefix and Preservation of the Genesis Block

[Français](EC-B05-Genesis.md) · [English](EC-B05-Genesis.en.md) · [Index](README.en.md)

Keeping the genesis block or allowing an empty prefix gives the same prefix test when the chains share their genesis and the target chain remains intact.

[Read the study](../../../preprints/note-eb9313aa61069ffe/note.en.md) · [PDF](../../../preprints/note-eb9313aa61069ffe/paper.pdf)

These results depend on the finite model assumptions. They do not certify the security of the Bitcoin network.

## Lean 4 · Genesis (4)

Each link opens the full statement and its assumptions.

- [`genesis_prefix_iff`](../../../lean/EnincaCrypto/Genesis.lean#L16)
- [`ordered_genesis_iff`](../../../lean/EnincaCrypto/Genesis.lean#L25)
- [`distinct_genesis`](../../../lean/EnincaCrypto/Genesis.lean#L38)
- [`ordered_genesis_separation`](../../../lean/EnincaCrypto/Genesis.lean#L45)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

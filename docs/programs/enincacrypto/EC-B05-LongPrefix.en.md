# EC-B05 · Removing the Last Blocks and Preserving the Prefix of a Chain

[Français](EC-B05-LongPrefix.md) · [English](EC-B05-LongPrefix.en.md) · [Index](README.en.md)

For a chain longer than k blocks, removing the last k determines a unique prefix. The note identifies its last block and the positions to compare in the second chain.

[Read the study](../../../preprints/note-f95bc88be9d2fde3/note.en.md) · [PDF](../../../preprints/note-f95bc88be9d2fde3/paper.pdf)

These results depend on the finite model assumptions. They do not certify the security of the Bitcoin network.

## Lean 4 · LongPrefix (5)

Each link opens the full statement and its assumptions.

- [`long_split_iff`](../../../lean/EnincaCrypto/LongPrefix.lean#L9)
- [`long_length`](../../../lean/EnincaCrypto/LongPrefix.lean#L24)
- [`long_position`](../../../lean/EnincaCrypto/LongPrefix.lean#L31)
- [`long_last`](../../../lean/EnincaCrypto/LongPrefix.lean#L41)
- [`long_target_iff`](../../../lean/EnincaCrypto/LongPrefix.lean#L51)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

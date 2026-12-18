# EC-B05 · Does Future Chain Stability Imply Simultaneous Agreement?

[Français](EC-B05-Simultaneous.md) · [English](EC-B05-Simultaneous.en.md) · [Index](README.en.md)

A stability property states that, after removing the last $k$ blocks from an honest chain, the resulting prefix is a prefix of every honest chain observed subsequently. If the observations under consideration occur strictly after the initial observation, is this property sufficient to guarantee agreement at the same instant as well?

[Read the study](../../../preprints/note-f99bf66978ab79ec/note.en.md) · [PDF](../../../preprints/note-f99bf66978ab79ec/paper.pdf)

These results depend on the finite model assumptions. They do not certify the security of the Bitcoin network.

## Lean 4 · Simultaneous (10)

Each link opens the full statement and its assumptions.

- [`same_of_reread`](../../../lean/EnincaCrypto/Simultaneous.lean#L18)
- [`admissible_of_reread`](../../../lean/EnincaCrypto/Simultaneous.lean#L25)
- [`terminal_reread_iff`](../../../lean/EnincaCrypto/Simultaneous.lean#L36)
- [`inclusive_iff_terminal`](../../../lean/EnincaCrypto/Simultaneous.lean#L45)
- [`staggered_strict`](../../../lean/EnincaCrypto/Simultaneous.lean#L77)
- [`staggered_gap`](../../../lean/EnincaCrypto/Simultaneous.lean#L89)
- [`interior_separation`](../../../lean/EnincaCrypto/Simultaneous.lean#L98)
- [`terminal_separation`](../../../lean/EnincaCrypto/Simultaneous.lean#L111)
- [`strict_adoption`](../../../lean/EnincaCrypto/Simultaneous.lean#L124)
- [`historical_separation`](../../../lean/EnincaCrypto/Simultaneous.lean#L132)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

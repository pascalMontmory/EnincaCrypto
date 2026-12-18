# EC-B05 · Prefix Stability Under Simultaneous Reads

[Français](EC-B05-Simultaneous.md) · [English](EC-B05-Simultaneous.en.md) · [Index](README.en.md)

Does a common-prefix guarantee covering all strictly later observations suffice to ensure agreement between two honest miners at the same instant? In the finite deterministic model studied here, the answer is negative. An additional exact rereading condition nevertheless allows us to recover this agreement before the final observation.

[Read the study](../../../preprints/note-ff77bb96024e36a6/note.en.md) · [PDF](../../../preprints/note-ff77bb96024e36a6/paper.pdf)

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

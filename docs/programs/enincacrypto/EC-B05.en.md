# EC-B05 · Stability of Bitcoin Confirmations over a Finite Horizon

[Français](EC-B05.md) · [English](EC-B05.en.md) · [Index](README.en.md)

The overview compares adding per-round failure bounds with using one event covering the entire interval. Applying the full argument to the protocol remains open.

[Read the study](../../../preprints/note-47083a21bb23e5fa/note.en.md) · [PDF](../../../preprints/note-47083a21bb23e5fa/paper.pdf)

These results depend on the finite model assumptions. They do not certify the security of the Bitcoin network.

## Lean 4 · Prefix (8)

Each link opens the full statement and its assumptions.

- [`prune_short`](../../../lean/EnincaCrypto/Prefix.lean#L33)
- [`ordered_inRound`](../../../lean/EnincaCrypto/Prefix.lean#L36)
- [`ordered_persists`](../../../lean/EnincaCrypto/Prefix.lean#L40)
- [`round_separation`](../../../lean/EnincaCrypto/Prefix.lean#L51)
- [`round_failure_bound`](../../../lean/EnincaCrypto/Prefix.lean#L72)
- [`shared_event_bound`](../../../lean/EnincaCrypto/Prefix.lean#L83)
- [`intervalGood_subset`](../../../lean/EnincaCrypto/Prefix.lean#L93)
- [`two_event_loss`](../../../lean/EnincaCrypto/Prefix.lean#L100)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

# EC-B05 · Temporal Provenance of Honest Chains and the Common Prefix Property

[Français](EC-B05-Observation.md) · [English](EC-B05-Observation.en.md) · [Index](README.en.md)

The model traces an honest miner’s chain to an honest adoption at or before the observation. This also covers two observations in the same round.

[Read the study](../../../preprints/note-bb14b65274b1dc10/note.en.md) · [PDF](../../../preprints/note-bb14b65274b1dc10/paper.pdf)

These results depend on the finite model assumptions. They do not certify the security of the Bitcoin network.

## Lean 4 · Observation (9)

Each link opens the full statement and its assumptions.

- [`state_origin`](../../../lean/EnincaCrypto/Observation.lean#L28)
- [`history_admissible`](../../../lean/EnincaCrypto/Observation.lean#L67)
- [`observed_admissible`](../../../lean/EnincaCrypto/Observation.lean#L77)
- [`simultaneous_admissible`](../../../lean/EnincaCrypto/Observation.lean#L88)
- [`initial_prefix`](../../../lean/EnincaCrypto/Observation.lean#L93)
- [`observed_prefix`](../../../lean/EnincaCrypto/Observation.lean#L103)
- [`initial_without_adoption`](../../../lean/EnincaCrypto/Observation.lean#L130)
- [`single_round_shift`](../../../lean/EnincaCrypto/Observation.lean#L146)
- [`replaced_chain`](../../../lean/EnincaCrypto/Observation.lean#L162)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

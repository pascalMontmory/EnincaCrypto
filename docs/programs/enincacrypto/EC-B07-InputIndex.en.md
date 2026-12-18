# EC-B07 · Taproot — Fidelity of the Input Index in the Signature Message

[Français](EC-B07-InputIndex.md) · [English](EC-B07-InputIndex.en.md) · [Index](README.en.md)

In a Taproot key path spend, the signature message must identify the input being spent. For the four signature hash types without ANYONECANPAY, we prove that the canonical four-byte encoding of the input index allows that index to be recovered exactly from the constructed message, subject to the strict upper bound $2^{32}$. The field starts at offset 170 or 138, depending on the signature hash type. A counterexample shows why checking the field length alone cannot guarantee its fidelity. This result establishes a local serialization property in a formal model of Bitcoin.

[Read the study](../../../preprints/note-47380f7842e18eb5/note.en.md) · [PDF](../../../preprints/note-47380f7842e18eb5/paper.pdf)

## Lean 4 · InputIndex (8)

Each link opens the full statement and its assumptions.

- [`byte`](../../../lean/EnincaCrypto/InputIndex.lean#L15)
- [`width`](../../../lean/EnincaCrypto/InputIndex.lean#L17)
- [`restore`](../../../lean/EnincaCrypto/InputIndex.lean#L19)
- [`boundaries`](../../../lean/EnincaCrypto/InputIndex.lean#L24)
- [`field_slice`](../../../lean/EnincaCrypto/InputIndex.lean#L35)
- [`constructed`](../../../lean/EnincaCrypto/InputIndex.lean#L57)
- [`canonical_message`](../../../lean/EnincaCrypto/InputIndex.lean#L81)
- [`independent`](../../../lean/EnincaCrypto/InputIndex.lean#L103)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

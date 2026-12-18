# EC-B04 · Separation of Tagged Hash Inputs in Bitcoin

[Français](EC-B04-TaggedInput.md) · [English](EC-B04-TaggedInput.en.md) · [Index](README.en.md)

Tagged hashing in Bitcoin prepends two copies of a tag digest to the message. This construction allows an exact characterization of the tag–message pairs that produce the same byte sequence before the final hash operation.

[Read the study](../../../preprints/note-e2587a0b2c798901/note.en.md) · [PDF](../../../preprints/note-e2587a0b2c798901/paper.pdf)

## Lean 4 · TaggedInput (4)

Each link opens the full statement and its assumptions.

- [`tagged_input_eq_iff`](../../../lean/EnincaCrypto/TaggedInput.lean#L13)
- [`tagged_input_injective_iff`](../../../lean/EnincaCrypto/TaggedInput.lean#L27)
- [`tagged_constant_empty`](../../../lean/EnincaCrypto/TaggedInput.lean#L36)
- [`tagged_variable_width`](../../../lean/EnincaCrypto/TaggedInput.lean#L47)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

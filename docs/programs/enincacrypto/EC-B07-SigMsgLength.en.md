# EC-B07 · Exact Length of the Taproot Key-Path Signature Message

[Français](EC-B07-SigMsgLength.md) · [English](EC-B07-SigMsgLength.en.md) · [Index](README.en.md)

Bitcoin Improvement Proposal 341 specifies a maximum length of 206 bytes for the Taproot signature message. We prove in Lean an exact length formula for an abstract message constructor covering all seven permitted signature hash types, with or without an annex. We characterize the configurations that attain the maximum and establish that all fourteen configurations are realizable in the model. Two examples clarify the roles of the field width assumptions and the corresponding output in SINGLE mode. The result concerns the message length before hashing and excludes the epoch byte.

[Read the study](../../../preprints/note-46e86f8783172a86/note.en.md) · [PDF](../../../preprints/note-46e86f8783172a86/paper.pdf)

## Lean 4 · SigMsgLength (5)

Each link opens the full statement and its assumptions.

- [`length_exact`](../../../lean/EnincaCrypto/SigMsgLength.lean#L20)
- [`maximum`](../../../lean/EnincaCrypto/SigMsgLength.lean#L33)
- [`realized`](../../../lean/EnincaCrypto/SigMsgLength.lean#L55)
- [`oversized`](../../../lean/EnincaCrypto/SigMsgLength.lean#L73)
- [`single`](../../../lean/EnincaCrypto/SigMsgLength.lean#L79)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

# EC-B07 · Taproot and ANYONECANPAY — When Do Identical Messages Imply Identical Data?

[Français](EC-B07-AgreementConverse.md) · [English](EC-B07-AgreementConverse.en.md) · [Index](README.en.md)

In a Taproot key path spend, ANYONECANPAY includes the amount and script of the spent output in the signature message. For a fixed context, two providers that successfully produce the same message must have supplied identical data for the input in question. An exception arises when the comparison includes failures to construct the message. Under SINGLE, the absence of an output at the same index as the input causes both constructions to fail, even when the providers supply different amounts. This note characterizes that exception precisely in a functional model formalized in Lean.

[Read the study](../../../preprints/note-47be0cef69dafad1/note.en.md) · [PDF](../../../preprints/note-47be0cef69dafad1/paper.pdf)

## Lean 4 · AgreementConverse (3)

Each link opens the full statement and its assumptions.

- [`recover_coin`](../../../lean/EnincaCrypto/AgreementConverse.lean#L12)
- [`agreement_iff`](../../../lean/EnincaCrypto/AgreementConverse.lean#L30)
- [`masked_responses`](../../../lean/EnincaCrypto/AgreementConverse.lean#L57)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

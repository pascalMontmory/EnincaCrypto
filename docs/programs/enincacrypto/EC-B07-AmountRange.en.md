# EC-B07 · Eight-Byte Bitcoin Amounts and Monetary Validity

[Français](EC-B07-AmountRange.md) · [English](EC-B07-AmountRange.en.md) · [Index](README.en.md)

In the Taproot signature message, the `ANYONECANPAY` option requires the amount of the output spent by the current input to be represented in eight bytes. For a natural number less than $2^{64}$, signed interpretation recovers its value exactly if and only if that value is less than $2^{63}$. The monetary range check imposes a stricter inclusive upper bound of $2\,100\,000\,000\,000\,000$ satoshis. The Lean formalization establishes both equivalences and their application to the field extracted from the message under explicit assumptions concerning message construction and previous output lookup.

[Read the study](../../../preprints/note-242db7ef174601ec/note.en.md) · [PDF](../../../preprints/note-242db7ef174601ec/paper.pdf)

## Lean 4 · AmountRange (7)

Each link opens the full statement and its assumptions.

- [`signed_cases`](../../../lean/EnincaCrypto/AmountRange.lean#L16)
- [`signed_exact`](../../../lean/EnincaCrypto/AmountRange.lean#L22)
- [`monetary_iff`](../../../lean/EnincaCrypto/AmountRange.lean#L27)
- [`digit_at`](../../../lean/EnincaCrypto/AmountRange.lean#L34)
- [`wire_byte`](../../../lean/EnincaCrypto/AmountRange.lean#L46)
- [`extract_range`](../../../lean/EnincaCrypto/AmountRange.lean#L57)
- [`boundaries`](../../../lean/EnincaCrypto/AmountRange.lean#L69)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

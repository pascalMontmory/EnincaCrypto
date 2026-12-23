# EC-B03 · Preserving Values and Rejections When Decoding BIP 340 Signatures

[Français](EC-B03-GuardedDecode.md) · [English](EC-B03-GuardedDecode.en.md) · [Index](README.en.md)

Verifying a Schnorr signature under BIP 340 requires decoding two integers subject to different thresholds. Under what conditions can their decoder be replaced while preserving admissible values and rejections? For 32-byte words, preserving the observations at the higher threshold suffices. This result yields a necessary and sufficient criterion based on recovering admissible values and preserving rejections. Two examples clarify the scope of the criterion. A Lean formalization also establishes that the verification predicate is preserved when only its two numerical arguments are replaced.

[Read the study](../../../preprints/note-08ba56835a63cdd2/note.en.md) · [PDF](../../../preprints/note-08ba56835a63cdd2/paper.pdf)

## Lean 4 · GuardedDecode (7)

Each link opens the full statement and its assumptions.

- [`pointwise`](../../../lean/EnincaCrypto/GuardedDecode.lean#L14)
- [`both`](../../../lean/EnincaCrypto/GuardedDecode.lean#L28)
- [`codec_iff`](../../../lean/EnincaCrypto/GuardedDecode.lean#L46)
- [`criterion`](../../../lean/EnincaCrypto/GuardedDecode.lean#L59)
- [`saturation`](../../../lean/EnincaCrypto/GuardedDecode.lean#L69)
- [`codec_insufficient`](../../../lean/EnincaCrypto/GuardedDecode.lean#L83)
- [`checks_iff`](../../../lean/EnincaCrypto/GuardedDecode.lean#L93)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.en.md)

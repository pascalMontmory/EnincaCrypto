# EC-B03 · BIP 340 — Correction de la signature avant autovérification

[Français](EC-B03-Precheck.md) · [English](EC-B03-Precheck.en.md) · [Index](README.md)

La spécification BIP 340 — Schnorr Signatures for secp256k1 décrit un algorithme qui construit une signature de 64 octets, puis vérifie cette signature avant de la restituer. La question étudiée consiste à établir que la signature intermédiaire satisfait déjà toutes les conditions de vérification.

[Lire la note](../../../preprints/note-9550a1dc0733fe83/note.md) · [PDF](../../../preprints/note-9550a1dc0733fe83/paper.fr.pdf)

## Lean 4 · Precheck (13)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`sig_opposite`](../../../lean/EnincaCrypto/Precheck.lean#L53)
- [`sig_normalized`](../../../lean/EnincaCrypto/Precheck.lean#L58)
- [`sig_split`](../../../lean/EnincaCrypto/Precheck.lean#L72)
- [`sig_reconstruct`](../../../lean/EnincaCrypto/Precheck.lean#L79)
- [`sig_lift_challenge`](../../../lean/EnincaCrypto/Precheck.lean#L83)
- [`sig_guards`](../../../lean/EnincaCrypto/Precheck.lean#L97)
- [`sig_before_selfcheck`](../../../lean/EnincaCrypto/Precheck.lean#L118)
- [`sig_raw_nonce`](../../../lean/EnincaCrypto/Precheck.lean#L127)
- [`sig_raw_key`](../../../lean/EnincaCrypto/Precheck.lean#L132)
- [`sig_raw_key_witness`](../../../lean/EnincaCrypto/Precheck.lean#L140)
- [`sig_zero_challenge`](../../../lean/EnincaCrypto/Precheck.lean#L159)
- [`sig_zero_response`](../../../lean/EnincaCrypto/Precheck.lean#L163)
- [`sig_bad_width`](../../../lean/EnincaCrypto/Precheck.lean#L170)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

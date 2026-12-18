# EC-B01 · BIP 340 — Quand l’abscisse suffit-elle à restituer un point ?

[Français](EC-B01-Canonical.md) · [English](EC-B01-Canonical.en.md) · [Index](README.md)

La spécification BIP 340 représente une clé publique par les 32 octets de son abscisse. Lors du décodage, la fonction `lift_x` sélectionne le point dont l’ordonnée canonique est paire. Cette convention intervient dans la vérification des signatures de Schnorr et dans la reconstruction de la clé interne de Taproot.

[Lire la note](../../../preprints/note-c018ff6be3de1dba/note.md) · [PDF](../../../preprints/note-c018ff6be3de1dba/paper.fr.pdf)

## Lean 4 · Canonical (12)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`evenRoot_zero`](../../../lean/EnincaCrypto/Canonical.lean#L13)
- [`evenRoot_sq`](../../../lean/EnincaCrypto/Canonical.lean#L16)
- [`neg_even_iff`](../../../lean/EnincaCrypto/Canonical.lean#L22)
- [`evenRoot_even`](../../../lean/EnincaCrypto/Canonical.lean#L28)
- [`evenRoot_unique`](../../../lean/EnincaCrypto/Canonical.lean#L39)
- [`checkedLift_reject`](../../../lean/EnincaCrypto/Canonical.lean#L56)
- [`checkedLift_no_root`](../../../lean/EnincaCrypto/Canonical.lean#L62)
- [`checkedLift_restore`](../../../lean/EnincaCrypto/Canonical.lean#L67)
- [`bip_generator`](../../../lean/EnincaCrypto/Canonical.lean#L85)
- [`bip_odd`](../../../lean/EnincaCrypto/Canonical.lean#L93)
- [`bip_restore`](../../../lean/EnincaCrypto/Canonical.lean#L97)
- [`bip_opposites`](../../../lean/EnincaCrypto/Canonical.lean#L103)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

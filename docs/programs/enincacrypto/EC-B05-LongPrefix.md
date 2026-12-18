# EC-B05 · Retrait des derniers blocs et conservation du préfixe d’une chaîne

[Français](EC-B05-LongPrefix.md) · [English](EC-B05-LongPrefix.en.md) · [Index](README.md)

Lorsque la chaîne contient plus de k blocs, retirer les k derniers détermine un préfixe unique. La note identifie son dernier bloc et les positions à comparer dans la seconde chaîne.

[Lire la note](../../../preprints/note-f95bc88be9d2fde3/note.md) · [PDF](../../../preprints/note-f95bc88be9d2fde3/paper.fr.pdf)

Ces résultats dépendent des hypothèses du modèle fini. Ils ne certifient pas la sécurité du réseau Bitcoin.

## Lean 4 · LongPrefix (5)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`long_split_iff`](../../../lean/EnincaCrypto/LongPrefix.lean#L9)
- [`long_length`](../../../lean/EnincaCrypto/LongPrefix.lean#L24)
- [`long_position`](../../../lean/EnincaCrypto/LongPrefix.lean#L31)
- [`long_last`](../../../lean/EnincaCrypto/LongPrefix.lean#L41)
- [`long_target_iff`](../../../lean/EnincaCrypto/LongPrefix.lean#L51)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

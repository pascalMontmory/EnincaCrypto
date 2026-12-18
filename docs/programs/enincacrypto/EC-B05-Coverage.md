# EC-B05 · Couverture temporelle et stabilité des préfixes dans un modèle de blockchain

[Français](EC-B05-Coverage.md) · [English](EC-B05-Coverage.en.md) · [Index](README.md)

La note caractérise les conditions qui permettent à un événement favorable de couvrir plusieurs observations. La conservation des préfixes exige aussi des hypothèses individuelles de permanence.

[Lire la note](../../../preprints/note-9244db78f0a7afc8/note.md) · [PDF](../../../preprints/note-9244db78f0a7afc8/paper.fr.pdf)

Ces résultats dépendent des hypothèses du modèle fini. Ils ne certifient pas la sécurité du réseau Bitcoin.

## Lean 4 · Coverage (7)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`intervalGood_offsets`](../../../lean/EnincaCrypto/Coverage.lean#L9)
- [`intervalGood_separate`](../../../lean/EnincaCrypto/Coverage.lean#L21)
- [`intervalGood_cover_iff`](../../../lean/EnincaCrypto/Coverage.lean#L31)
- [`intervalGood_left_gap`](../../../lean/EnincaCrypto/Coverage.lean#L45)
- [`intervalGood_right_gap`](../../../lean/EnincaCrypto/Coverage.lean#L50)
- [`intervalGood_empty`](../../../lean/EnincaCrypto/Coverage.lean#L55)
- [`covered_prefix`](../../../lean/EnincaCrypto/Coverage.lean#L68)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

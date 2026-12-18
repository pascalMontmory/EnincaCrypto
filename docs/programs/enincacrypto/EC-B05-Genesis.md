# EC-B05 · Préfixe commun et conservation du bloc de genèse

[Français](EC-B05-Genesis.md) · [English](EC-B05-Genesis.en.md) · [Index](README.md)

Faut-il conserver la genèse lorsqu’on retire tous les blocs ? Les deux conventions donnent le même test de préfixe si les chaînes partagent leur genèse et que la cible reste entière.

[Lire la note](../../../preprints/note-eb9313aa61069ffe/note.md) · [PDF](../../../preprints/note-eb9313aa61069ffe/paper.fr.pdf)

Ces résultats dépendent des hypothèses du modèle fini. Ils ne certifient pas la sécurité du réseau Bitcoin.

## Lean 4 · Genesis (4)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`genesis_prefix_iff`](../../../lean/EnincaCrypto/Genesis.lean#L16)
- [`ordered_genesis_iff`](../../../lean/EnincaCrypto/Genesis.lean#L25)
- [`distinct_genesis`](../../../lean/EnincaCrypto/Genesis.lean#L38)
- [`ordered_genesis_separation`](../../../lean/EnincaCrypto/Genesis.lean#L45)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

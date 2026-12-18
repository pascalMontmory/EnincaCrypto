# EC-B05 · Stabilité des confirmations Bitcoin sur un horizon fini

[Français](EC-B05.md) · [English](EC-B05.en.md) · [Index](README.md)

Une garantie à chaque ronde suffit-elle pour tout un intervalle ? La synthèse distingue le cumul des risques et la garantie issue d’un événement commun. Le transfert au protocole complet reste à établir.

[Lire la note](../../../preprints/note-47083a21bb23e5fa/note.md) · [PDF](../../../preprints/note-47083a21bb23e5fa/paper.fr.pdf)

Ces résultats dépendent des hypothèses du modèle fini. Ils ne certifient pas la sécurité du réseau Bitcoin.

## Lean 4 · Prefix (8)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`prune_short`](../../../lean/EnincaCrypto/Prefix.lean#L33)
- [`ordered_inRound`](../../../lean/EnincaCrypto/Prefix.lean#L36)
- [`ordered_persists`](../../../lean/EnincaCrypto/Prefix.lean#L40)
- [`round_separation`](../../../lean/EnincaCrypto/Prefix.lean#L51)
- [`round_failure_bound`](../../../lean/EnincaCrypto/Prefix.lean#L72)
- [`shared_event_bound`](../../../lean/EnincaCrypto/Prefix.lean#L83)
- [`intervalGood_subset`](../../../lean/EnincaCrypto/Prefix.lean#L93)
- [`two_event_loss`](../../../lean/EnincaCrypto/Prefix.lean#L100)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

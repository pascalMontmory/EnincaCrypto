# EC-B05 · Stabilité des préfixes lors de lectures simultanées

[Français](EC-B05-Simultaneous.md) · [English](EC-B05-Simultaneous.en.md) · [Index](README.md)

Une garantie de préfixe commun portant sur toutes les observations strictement ultérieures suffit-elle à garantir l’accord de deux mineurs honnêtes au même instant ? Dans le modèle déterministe fini étudié ici, la réponse est négative. Une condition supplémentaire de relecture exacte permet cependant de retrouver cet accord avant la dernière observation.

[Lire la note](../../../preprints/note-ff77bb96024e36a6/note.md) · [PDF](../../../preprints/note-ff77bb96024e36a6/paper.fr.pdf)

Ces résultats dépendent des hypothèses du modèle fini. Ils ne certifient pas la sécurité du réseau Bitcoin.

## Lean 4 · Simultaneous (10)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`same_of_reread`](../../../lean/EnincaCrypto/Simultaneous.lean#L18)
- [`admissible_of_reread`](../../../lean/EnincaCrypto/Simultaneous.lean#L25)
- [`terminal_reread_iff`](../../../lean/EnincaCrypto/Simultaneous.lean#L36)
- [`inclusive_iff_terminal`](../../../lean/EnincaCrypto/Simultaneous.lean#L45)
- [`staggered_strict`](../../../lean/EnincaCrypto/Simultaneous.lean#L77)
- [`staggered_gap`](../../../lean/EnincaCrypto/Simultaneous.lean#L89)
- [`interior_separation`](../../../lean/EnincaCrypto/Simultaneous.lean#L98)
- [`terminal_separation`](../../../lean/EnincaCrypto/Simultaneous.lean#L111)
- [`strict_adoption`](../../../lean/EnincaCrypto/Simultaneous.lean#L124)
- [`historical_separation`](../../../lean/EnincaCrypto/Simultaneous.lean#L132)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

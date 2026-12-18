# EC-B05 · La stabilité future des chaînes implique-t-elle leur accord simultané ?

[Français](EC-B05-Simultaneous.md) · [English](EC-B05-Simultaneous.en.md) · [Index](README.md)

Une propriété de stabilité affirme qu'après le retrait des $k$ derniers blocs d'une chaîne honnête, le préfixe obtenu est un préfixe de toute chaîne honnête observée ultérieurement. Si les observations considérées sont strictement postérieures à l'observation initiale, cette propriété suffit-elle à garantir également l'accord au même instant ?

[Lire la note](../../../preprints/note-f99bf66978ab79ec/note.md) · [PDF](../../../preprints/note-f99bf66978ab79ec/paper.fr.pdf)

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

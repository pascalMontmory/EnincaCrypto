# EC-B05 · Provenance temporelle des chaînes honnêtes et préfixe commun

[Français](EC-B05-Observation.md) · [English](EC-B05-Observation.en.md) · [Index](README.md)

Le modèle relie la chaîne détenue par un mineur honnête à une adoption honnête antérieure ou simultanée. Cette correspondance permet de traiter aussi deux lectures à la même ronde.

[Lire la note](../../../preprints/note-bb14b65274b1dc10/note.md) · [PDF](../../../preprints/note-bb14b65274b1dc10/paper.fr.pdf)

Ces résultats dépendent des hypothèses du modèle fini. Ils ne certifient pas la sécurité du réseau Bitcoin.

## Lean 4 · Observation (9)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`state_origin`](../../../lean/EnincaCrypto/Observation.lean#L28)
- [`history_admissible`](../../../lean/EnincaCrypto/Observation.lean#L67)
- [`observed_admissible`](../../../lean/EnincaCrypto/Observation.lean#L77)
- [`simultaneous_admissible`](../../../lean/EnincaCrypto/Observation.lean#L88)
- [`initial_prefix`](../../../lean/EnincaCrypto/Observation.lean#L93)
- [`observed_prefix`](../../../lean/EnincaCrypto/Observation.lean#L103)
- [`initial_without_adoption`](../../../lean/EnincaCrypto/Observation.lean#L130)
- [`single_round_shift`](../../../lean/EnincaCrypto/Observation.lean#L146)
- [`replaced_chain`](../../../lean/EnincaCrypto/Observation.lean#L162)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

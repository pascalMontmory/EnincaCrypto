# EC-B07 · Taproot et ANYONECANPAY — Quand deux messages identiques révèlent-ils les mêmes données ?

[Français](EC-B07-AgreementConverse.md) · [English](EC-B07-AgreementConverse.en.md) · [Index](README.md)

Dans une dépense Taproot par clé, le mode ANYONECANPAY incorpore au message de signature le montant et le script de la sortie dépensée. À contexte fixé, deux fournisseurs qui produisent avec succès le même message ont nécessairement fourni les mêmes données pour cette entrée. Une exception apparaît lorsque la comparaison inclut les refus de construction. En mode SINGLE, l’absence de sortie au même indice que l’entrée entraîne un refus commun, même si les fournisseurs donnent des montants différents. Cette note caractérise exactement cette exception dans un modèle fonctionnel formalisé en Lean.

[Lire la note](../../../preprints/note-47be0cef69dafad1/note.md) · [PDF](../../../preprints/note-47be0cef69dafad1/paper.fr.pdf)

## Lean 4 · AgreementConverse (3)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`recover_coin`](../../../lean/EnincaCrypto/AgreementConverse.lean#L12)
- [`agreement_iff`](../../../lean/EnincaCrypto/AgreementConverse.lean#L30)
- [`masked_responses`](../../../lean/EnincaCrypto/AgreementConverse.lean#L57)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

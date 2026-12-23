# EC-B07 · Taproot et ANYONECANPAY — Conditions exactes de construction du message de signature

[Français](EC-B07-Lookup.md) · [English](EC-B07-Lookup.en.md) · [Index](README.md)

Dans une dépense Taproot par clé, le mode ANYONECANPAY exige de connaître le montant et le script de la sortie dépensée. Le mode SINGLE impose en outre l’existence d’une sortie de la transaction au même indice que l’entrée vérifiée. Nous caractérisons exactement le succès d’un constructeur de message qui consulte un fournisseur susceptible de ne renvoyer aucune donnée. La preuve distingue deux causes de refus incompatibles et montre que seule la réponse du fournisseur pour la référence courante influence le résultat. Ces propriétés sont formalisées en Lean. La provenance effective des données et la validité de la signature restent à établir séparément.

[Lire la note](../../../preprints/note-c436ad77b57fce9b/note.md) · [PDF](../../../preprints/note-c436ad77b57fce9b/paper.fr.pdf)

## Lean 4 · Lookup (6)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`success_iff`](../../../lean/EnincaCrypto/Lookup.lean#L14)
- [`refusal_iff`](../../../lean/EnincaCrypto/Lookup.lean#L27)
- [`disjoint`](../../../lean/EnincaCrypto/Lookup.lean#L49)
- [`agreement`](../../../lean/EnincaCrypto/Lookup.lean#L55)
- [`guard_insufficient`](../../../lean/EnincaCrypto/Lookup.lean#L61)
- [`presence_insufficient`](../../../lean/EnincaCrypto/Lookup.lean#L68)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

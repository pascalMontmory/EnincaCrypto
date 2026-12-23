# EC-B07 · Taproot sous ANYONECANPAY : conditions d’accord entre un cache et un fournisseur de données

[Français](EC-B07-Cache.md) · [English](EC-B07-Cache.en.md) · [Index](README.md)

Lors de la construction du message de signature Taproot, un fournisseur de données et un cache peuvent produire des réponses différentes pour une même entrée. Cette note établit les conditions nécessaires et suffisantes de leur accord dans un modèle abstrait de Bitcoin Core 28.0. Elle distingue le refus ordinaire du déclenchement d’une assertion et précise les hypothèses permettant de retrouver le montant et le script dans le message construit. Des contre-exemples montrent pourquoi la disponibilité des données ne garantit pas leur identité.

[Lire la note](../../../preprints/note-c0c7045fbf345b13/note.md) · [PDF](../../../preprints/note-c0c7045fbf345b13/paper.fr.pdf)

## Lean 4 · Cache (11)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`normal_form`](../../../lean/EnincaCrypto/Cache.lean#L54)
- [`fail_transfers`](../../../lean/EnincaCrypto/Cache.lean#L72)
- [`fail_iff`](../../../lean/EnincaCrypto/Cache.lean#L81)
- [`assert_iff`](../../../lean/EnincaCrypto/Cache.lean#L87)
- [`assertion_iff`](../../../lean/EnincaCrypto/Cache.lean#L93)
- [`projection`](../../../lean/EnincaCrypto/Cache.lean#L102)
- [`fields`](../../../lean/EnincaCrypto/Cache.lean#L128)
- [`availability`](../../../lean/EnincaCrypto/Cache.lean#L165)
- [`single_boundary`](../../../lean/EnincaCrypto/Cache.lean#L179)
- [`read_before_refusal`](../../../lean/EnincaCrypto/Cache.lean#L190)
- [`permutation`](../../../lean/EnincaCrypto/Cache.lean#L201)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

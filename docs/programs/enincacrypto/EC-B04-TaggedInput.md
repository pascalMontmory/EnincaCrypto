# EC-B04 · Séparation des entrées du hachage étiqueté dans Bitcoin

[Français](EC-B04-TaggedInput.md) · [English](EC-B04-TaggedInput.en.md) · [Index](README.md)

Le hachage étiqueté employé dans Bitcoin ajoute au message un préfixe constitué de deux copies de l’empreinte d’une étiquette. Cette construction permet de caractériser exactement les couples formés d’une étiquette et d’un message qui produisent la même suite d’octets avant le hachage final.

[Lire la note](../../../preprints/note-e2587a0b2c798901/note.md) · [PDF](../../../preprints/note-e2587a0b2c798901/paper.fr.pdf)

## Lean 4 · TaggedInput (4)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`tagged_input_eq_iff`](../../../lean/EnincaCrypto/TaggedInput.lean#L13)
- [`tagged_input_injective_iff`](../../../lean/EnincaCrypto/TaggedInput.lean#L27)
- [`tagged_constant_empty`](../../../lean/EnincaCrypto/TaggedInput.lean#L36)
- [`tagged_variable_width`](../../../lean/EnincaCrypto/TaggedInput.lean#L47)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

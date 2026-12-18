# EC-B07 · Taproot — Fidélité de l’index d’entrée dans le message de signature

[Français](EC-B07-InputIndex.md) · [English](EC-B07-InputIndex.en.md) · [Index](README.md)

Dans une dépense Taproot par clé, le message de signature doit identifier l’entrée concernée. Pour les quatre types de signature sans ANYONECANPAY, nous démontrons que l’encodage canonique de son index sur quatre octets permet de retrouver exactement cet index dans le message construit, sous la borne stricte $2^{32}$. Le champ commence à la position 170 ou 138 selon le type de signature. Un contre-exemple montre pourquoi la seule vérification de sa longueur ne garantit pas sa fidélité. Ce résultat établit une propriété locale de sérialisation dans un modèle formel de Bitcoin.

[Lire la note](../../../preprints/note-47380f7842e18eb5/note.md) · [PDF](../../../preprints/note-47380f7842e18eb5/paper.fr.pdf)

## Lean 4 · InputIndex (8)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`byte`](../../../lean/EnincaCrypto/InputIndex.lean#L15)
- [`width`](../../../lean/EnincaCrypto/InputIndex.lean#L17)
- [`restore`](../../../lean/EnincaCrypto/InputIndex.lean#L19)
- [`boundaries`](../../../lean/EnincaCrypto/InputIndex.lean#L24)
- [`field_slice`](../../../lean/EnincaCrypto/InputIndex.lean#L35)
- [`constructed`](../../../lean/EnincaCrypto/InputIndex.lean#L57)
- [`canonical_message`](../../../lean/EnincaCrypto/InputIndex.lean#L81)
- [`independent`](../../../lean/EnincaCrypto/InputIndex.lean#L103)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

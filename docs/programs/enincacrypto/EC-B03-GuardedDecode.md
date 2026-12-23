# EC-B03 · Conservation des valeurs et des refus lors du décodage des signatures BIP 340

[Français](EC-B03-GuardedDecode.md) · [English](EC-B03-GuardedDecode.en.md) · [Index](README.md)

La vérification d’une signature de Schnorr selon BIP 340 exige la lecture de deux entiers soumis à des seuils différents. À quelles conditions peut-on remplacer leur décodeur tout en préservant les valeurs admissibles et les refus ? Sur les mots de 32 octets, il suffit de conserver les observations au seuil le plus élevé. Ce résultat fournit un critère nécessaire et suffisant fondé sur la restitution des valeurs admissibles et le maintien des refus. Deux exemples précisent la portée de ce critère. Une formalisation Lean établit également la conservation du prédicat de vérification lorsque seuls ses deux arguments numériques sont remplacés.

[Lire la note](../../../preprints/note-08ba56835a63cdd2/note.md) · [PDF](../../../preprints/note-08ba56835a63cdd2/paper.fr.pdf)

## Lean 4 · GuardedDecode (7)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`pointwise`](../../../lean/EnincaCrypto/GuardedDecode.lean#L14)
- [`both`](../../../lean/EnincaCrypto/GuardedDecode.lean#L28)
- [`codec_iff`](../../../lean/EnincaCrypto/GuardedDecode.lean#L46)
- [`criterion`](../../../lean/EnincaCrypto/GuardedDecode.lean#L59)
- [`saturation`](../../../lean/EnincaCrypto/GuardedDecode.lean#L69)
- [`codec_insufficient`](../../../lean/EnincaCrypto/GuardedDecode.lean#L83)
- [`checks_iff`](../../../lean/EnincaCrypto/GuardedDecode.lean#L93)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

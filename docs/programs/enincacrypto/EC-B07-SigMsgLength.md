# EC-B07 · Longueur exacte du message de signature Taproot par clé

[Français](EC-B07-SigMsgLength.md) · [English](EC-B07-SigMsgLength.en.md) · [Index](README.md)

La spécification Bitcoin BIP 341 fixe à 206 octets la longueur maximale du message de signature Taproot. Nous démontrons en Lean la formule exacte de cette longueur pour un constructeur abstrait couvrant les sept types de signature autorisés, avec ou sans annexe. Nous caractérisons les configurations qui atteignent le maximum et établissons que chacune des quatorze configurations est réalisable dans le modèle. Deux exemples précisent le rôle des hypothèses de largeur et celui de la sortie correspondante en mode SINGLE. Le résultat porte sur la taille du message avant hachage et exclut l’octet d’époque.

[Lire la note](../../../preprints/note-46e86f8783172a86/note.md) · [PDF](../../../preprints/note-46e86f8783172a86/paper.fr.pdf)

## Lean 4 · SigMsgLength (5)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`length_exact`](../../../lean/EnincaCrypto/SigMsgLength.lean#L20)
- [`maximum`](../../../lean/EnincaCrypto/SigMsgLength.lean#L33)
- [`realized`](../../../lean/EnincaCrypto/SigMsgLength.lean#L55)
- [`oversized`](../../../lean/EnincaCrypto/SigMsgLength.lean#L73)
- [`single`](../../../lean/EnincaCrypto/SigMsgLength.lean#L79)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

# EC-B07 · Montants Bitcoin sur huit octets et admissibilité monétaire

[Français](EC-B07-AmountRange.md) · [English](EC-B07-AmountRange.en.md) · [Index](README.md)

Dans le message de signature Taproot, l’option `ANYONECANPAY` impose de représenter sur huit octets le montant de la sortie dépensée par l’entrée courante. Pour un entier naturel inférieur à $2^{64}$, la lecture signée restitue exactement sa valeur si et seulement si celle-ci est inférieure à $2^{63}$. Le contrôle monétaire impose une borne plus restrictive de $2\,100\,000\,000\,000\,000$ satoshis inclus. La formalisation Lean établit ces deux équivalences et leur application au champ extrait du message, sous des hypothèses explicites de construction et de consultation de la sortie antérieure.

[Lire la note](../../../preprints/note-242db7ef174601ec/note.md) · [PDF](../../../preprints/note-242db7ef174601ec/paper.fr.pdf)

## Lean 4 · AmountRange (7)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`signed_cases`](../../../lean/EnincaCrypto/AmountRange.lean#L16)
- [`signed_exact`](../../../lean/EnincaCrypto/AmountRange.lean#L22)
- [`monetary_iff`](../../../lean/EnincaCrypto/AmountRange.lean#L27)
- [`digit_at`](../../../lean/EnincaCrypto/AmountRange.lean#L34)
- [`wire_byte`](../../../lean/EnincaCrypto/AmountRange.lean#L46)
- [`extract_range`](../../../lean/EnincaCrypto/AmountRange.lean#L57)
- [`boundaries`](../../../lean/EnincaCrypto/AmountRange.lean#L69)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

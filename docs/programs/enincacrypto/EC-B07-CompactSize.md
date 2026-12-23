# EC-B07 · Codage canonique de la longueur d’une annexe Taproot

[Français](EC-B07-CompactSize.md) · [English](EC-B07-CompactSize.en.md) · [Index](README.md)

Dans Bitcoin, une annexe Taproot présente commence par un octet marqueur qui compte dans sa longueur. Cette longueur est écrite au format CompactSize avant les octets de l’annexe. Nous démontrons que la lecture d’un préfixe canonique restitue exactement sa valeur et conserve tous les octets suivants. Réciproquement, toute lecture réussie impose cette écriture canonique. Nous déterminons les trois seuils auxquels l’omission du marqueur dans le calcul de la longueur réduit la largeur du préfixe, ainsi que la borne de longueur applicable avant hachage. Une formalisation en Lean établit ces propriétés et leur application à un modèle de construction du message de signature.

[Lire la note](../../../preprints/note-cd5599ea7ea64821/note.md) · [PDF](../../../preprints/note-cd5599ea7ea64821/paper.fr.pdf)

## Lean 4 · CompactSize (16)

Chaque lien mène à l’énoncé complet avec ses hypothèses.

- [`byte_bound`](../../../lean/EnincaCrypto/CompactSize.lean#L16)
- [`byte_back`](../../../lean/EnincaCrypto/CompactSize.lean#L18)
- [`size`](../../../lean/EnincaCrypto/CompactSize.lean#L24)
- [`recover`](../../../lean/EnincaCrypto/CompactSize.lean#L27)
- [`reconstruct`](../../../lean/EnincaCrypto/CompactSize.lean#L34)
- [`body_exact`](../../../lean/EnincaCrypto/CompactSize.lean#L76)
- [`restore`](../../../lean/EnincaCrypto/CompactSize.lean#L92)
- [`read_exact`](../../../lean/EnincaCrypto/CompactSize.lean#L108)
- [`limited_exact`](../../../lean/EnincaCrypto/CompactSize.lean#L141)
- [`fe_body`](../../../lean/EnincaCrypto/CompactSize.lean#L157)
- [`width`](../../../lean/EnincaCrypto/CompactSize.lean#L168)
- [`jumps`](../../../lean/EnincaCrypto/CompactSize.lean#L173)
- [`bit_domain`](../../../lean/EnincaCrypto/CompactSize.lean#L184)
- [`marked`](../../../lean/EnincaCrypto/CompactSize.lean#L191)
- [`tables`](../../../lean/EnincaCrypto/CompactSize.lean#L202)
- [`boundaries`](../../../lean/EnincaCrypto/CompactSize.lean#L212)

[Lean](../../../verification/latest.json) · [Audit](../../../verification/axioms.txt) · [Bitcoin](../../BITCOIN.md)

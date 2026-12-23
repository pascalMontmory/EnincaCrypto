# Codage canonique de la longueur d’une annexe Taproot

Dans Bitcoin, une annexe Taproot présente commence par un octet marqueur qui compte dans sa longueur. Cette longueur est écrite au format CompactSize avant les octets de l’annexe. Nous démontrons que la lecture d’un préfixe canonique restitue exactement sa valeur et conserve tous les octets suivants. Réciproquement, toute lecture réussie impose cette écriture canonique. Nous déterminons les trois seuils auxquels l’omission du marqueur dans le calcul de la longueur réduit la largeur du préfixe, ainsi que la borne de longueur applicable avant hachage. Une formalisation en Lean établit ces propriétés et leur application à un modèle de construction du message de signature.

## Hypothèses et conventions

Les données sont des listes finies d’octets de huit bits. On note $|x|$ la longueur d’une liste $x$. La juxtaposition $xy$ désigne la concaténation des listes $x$ et $y$. La notation $(a)$ désigne une liste contenant le seul octet de valeur décimale $a$. Les suites d’octets en police à chasse fixe sont exprimées en hexadécimal.

Les longueurs à sérialiser sont des entiers naturels $n<2^{64}$. Pour un entier naturel $k$ et une valeur $n<256^k$, on note $L_k(n)$ la liste des $k$ chiffres de $n$ en base $256$, du poids faible au poids fort. Les zéros nécessaires pour atteindre la largeur prescrite sont conservés.

## Écriture canonique

La convention CompactSize de Bitcoin Core 28.0, définie dans le fichier `serialize.h`, lignes 288 à 367, distingue quatre intervalles. Le préfixe canonique est donné par

$$
C(n)=\begin{cases}
(n) & 0\leq n<253 \\
(253)L_2(n) & 253\leq n<2^{16} \\
(254)L_4(n) & 2^{16}\leq n<2^{32} \\
(255)L_8(n) & 2^{32}\leq n<2^{64}
\end{cases}
$$

Les largeurs correspondantes sont respectivement de $1$, $3$, $5$ et $9$ octets. On note $w(n)=|C(n)|$ cette largeur. La minimalité signifie que le lecteur rejette une représentation utilisant une branche plus large que celle prescrite pour la valeur obtenue.

## Caractérisation de la lecture

Soit $R$ le lecteur partiel qui vérifie la disponibilité des octets du préfixe et la minimalité de sa représentation. Une lecture réussie produit un couple formé de la valeur décodée et du suffixe restant.

Pour tout flux fini $x$, tout naturel $n<2^{64}$ et toute liste finie $t$, la caractérisation est

$$
R(x)=(n,t)\iff x=C(n)t.
$$

Toute valeur obtenue par une lecture réussie est strictement inférieure à $2^{64}$.

Le lecteur $R_1$ applique en outre le contrôle de plage activé par défaut dans la fonction `ReadCompactSize` de Bitcoin Core 28.0. Pour les mêmes données, il vérifie

$$
R_1(x)=(n,t)\iff n\leq 2^{25}\land x=C(n)t.
$$

Cette seconde borne vaut $33554432$. Elle relève du contrôle facultatif de plage. Elle ne constitue pas une condition générale de validité d’une annexe Taproot.

## Preuve analytique

Pour une liste $u$ de $k$ octets dont le chiffre de rang $j$ est $b_j$, définissons la reconstruction numérique par

$$
D_k(u)=\sum_{j=0}^{k-1}b_j256^j.
$$

La division euclidienne fournit une décomposition unique $n=b_0+256q$ avec $0\leq b_0<256$. Si $n<256^{k+1}$, alors $q<256^k$. La liste des chiffres de $n$ commence par $b_0$ et se poursuit par celle de $q$ à la largeur $k$.

À la largeur zéro, la seule valeur admissible est zéro et sa représentation est la liste vide. Une induction sur la largeur donne donc

$$
D_k(L_k(n))=n.
$$

Réciproquement, pour toute liste $u$ de longueur $k$, chaque chiffre appartient à l’intervalle de $0$ à $255$. La reconstruction est donc majorée par

$$
D_k(u)\leq\sum_{j=0}^{k-1}255\cdot256^j=256^k-1.
$$

Lorsque la liste est non vide, le reste de la division de sa reconstruction par $256$ restitue le premier octet. Le quotient restitue la valeur de la liste restante. Une seconde induction donne

$$
L_k(D_k(u))=u.
$$

Cette identité conserve notamment les zéros de poids fort imposés par la largeur.

Le premier octet sélectionne ensuite une branche unique. S’il est inférieur à $253$, il donne directement la valeur. Sinon, le lecteur prélève exactement $2$, $4$ ou $8$ octets selon le discriminant. Une liste trop courte entraîne un échec. La borne inférieure de chaque branche exclut les écritures surdimensionnées, tandis que la largeur du corps garantit sa borne supérieure.

Pour un flux construit sous la forme $C(n)t$, la première identité restitue la valeur écrite. Le découpage du flux laisse le suffixe $t$ intact.

Réciproquement, toute lecture réussie détermine une branche admissible et un corps que la seconde identité reconstruit octet par octet. Le préfixe consommé est donc exactement $C(n)$. Le contrôle supplémentaire $n\leq 2^{25}$ donne la caractérisation du lecteur limité.

Les flux `fdfc00`, `feffff0000` et `ffffffffff00000000` illustrent les trois refus pour défaut de minimalité. Ils représentent respectivement $252$, $65535$ et $4294967295$ dans une branche trop large, même lorsque le contrôle facultatif de plage est désactivé.

## Application à l’annexe Taproot

Selon [BIP 341, sections « Script validation rules » et « Common signature message »](https://bips.dev/341/), l’annexe présente comprend son marqueur initial `50`. Soit $r$ la liste des octets qui suivent ce marqueur. La longueur totale de l’annexe est $s=1+|r|$. Sous l’hypothèse $s<2^{64}$, les octets fournis au hachage de l’annexe sont

$$
M(r)=C(s)(80)r.
$$

L’entier décimal $80$ représente l’octet hexadécimal `50`. La caractérisation précédente entraîne

$$
R(M(r))=(s,(80)r).
$$

Une annexe présente dont la queue est vide produit ainsi `0150`. La suite `0050` annoncerait une longueur nulle tout en laissant le marqueur dans le suffixe. Lorsque l’annexe est absente, le champ de hachage associé est absent du message de signature.

## Effet du comptage du marqueur

Compter uniquement les octets qui suivent le marqueur revient à écrire $C(s-1)$ au lieu de $C(s)$. Ces deux préfixes sont toujours distincts, car leur lecture restitue deux entiers différents.

La largeur est constante à l’intérieur de chacun des quatre intervalles du codage. Pour $1\leq s<2^{64}$, sa variation est donc

$$
w(s)-w(s-1)=\begin{cases}
2 & s=253 \\
2 & s=65536 \\
4 & s=4294967296 \\
0 & s\notin\{253,65536,4294967296\}
\end{cases}
$$

Omettre le marqueur du calcul modifie donc toujours la valeur du préfixe. Sa largeur diminue de deux octets aux deux premiers seuils et de quatre octets au troisième. Partout ailleurs, la largeur demeure identique.

## Domaine de longueur avant hachage

La [RFC 6234, section 1, page 4](https://www.rfc-editor.org/rfc/rfc6234.txt) fixe pour SHA-256 une longueur de message strictement inférieure à $2^{64}$ bits. Le préfixe CompactSize participe lui aussi aux octets fournis au hachage. La condition applicable est donc

$$
8(s+w(s))<2^{64}.
$$

Pour $s<2^{32}$, cette condition est automatiquement satisfaite. Pour $2^{32}\leq s<2^{64}$, le préfixe occupe neuf octets. La condition devient $s+9<2^{61}$. Comme $s$ est entier, on obtient sur tout le domaine considéré

$$
8|M(r)|<2^{64}\iff s\leq 2^{61}-10.
$$

À la dernière longueur admise, le message contient $2^{61}-1$ octets. À la longueur suivante, il atteint exactement $2^{64}$ bits et sort du domaine spécifié.

## Théorèmes formels en Lean

La formalisation utilise des listes finies d’octets `UInt8`. Les théorèmes `recover` et `reconstruct` établissent les deux identités de reconstruction en base $256$. Le théorème `body_exact` caractérise la lecture du corps à largeur fixée, avec vérification de la borne inférieure et conservation du suffixe.

Les théorèmes `restore` et `read_exact` établissent la restitution avec suffixe arbitraire et la caractérisation réciproque des lectures réussies. Le théorème `limited_exact` établit la caractérisation avec contrôle de plage. Le théorème `fe_body` identifie séparément le corps de quatre octets de la branche `fe`.

Les théorèmes `width`, `jumps` et `bit_domain` établissent les largeurs, leurs variations et la borne stricte en bits. Le théorème `marked` spécialise ces résultats à l’annexe marquée, sous l’hypothèse $|r|+1<2^{64}$. Le théorème `boundaries` vérifie plusieurs cas limites de lecture et de sérialisation.

Pour chacun des sept types de signature permis dans le modèle, le théorème `tables` établit une décomposition commune aux deux constructions du message. Pour un contexte, un type de signature autorisé et une queue $r$ donnés, il existe deux listes $p$ et $i$ telles que les deux constructions donnent, en présence de l’annexe,

$$
p(1)iH(M(r)).
$$

En l’absence d’annexe, elles donnent, avec les mêmes listes $p$ et $i$,

$$
p(0)i.
$$

Le symbole $H$ désigne une fonction abstraite produisant 32 octets. La décomposition précède l’ajout éventuel du champ propre au mode `SINGLE`.

Les seize théorèmes ont été contrôlés sous Lean 4.8.0. Trois sont sans dépendance axiomatique, trois utilisent uniquement `propext` et dix utilisent `propext`, `Classical.choice` et `Quot.sound`. Aucun axiome supplémentaire n’a été introduit.

## Limites

Le lecteur du préfixe conserve un suffixe arbitraire. Il peut donc réussir même si le nombre d’octets disponibles après le préfixe est inférieur à la longueur annoncée. La vérification du contenu annoncé reste une obligation distincte.

Le théorème de composition utilise un hachage abstrait et n’impose pas lui-même la borne de longueur en bits. Son application à SHA-256 exige donc de vérifier séparément cette borne et la correspondance de la primitive.

La sélection de l’annexe dans le témoin, la reconstruction intégrale du message signé, la conformité du code exécuté de Bitcoin Core et la validité d’une transaction restent hors de ces résultats. Les propriétés démontrées ne suffisent pas à certifier le consensus Bitcoin ou la sécurité globale de Taproot.

## Références et antériorité

[BIP 341, « Taproot: SegWit version 1 spending rules »](https://bips.dev/341/), sections « Script validation rules » et « Common signature message ». Les passages relatifs à l’annexe définissent son marqueur, sa participation à la longueur et le champ `sha_annex`.

Bitcoin Core, version 28.0, fichier `serialize.h`, lignes 288 à 367, fonctions `WriteCompactSize` et `ReadCompactSize`. Ces définitions donnent les discriminants, les largeurs, les conditions de minimalité et le contrôle facultatif de plage.

[RFC 6234, « US Secure Hash Algorithms »](https://www.rfc-editor.org/rfc/rfc6234.txt), septembre 2011, section 1, page 4. Cette section précise la limite de longueur des messages pour SHA-256.

Cai et collaborateurs, [« Vest: Verified, Secure, High-Performance Parsing and Serialization for Rust »](https://www.usenix.org/system/files/usenixsecurity25-cai-yi.pdf), USENIX Security 2025, section 4.1, page 6924, et section 6.1, pages 6926–6927, figure 7. Cette publication fournit un point de comparaison pour les propriétés d’inversion des formats binaires et le traitement des entiers de longueur variable de Bitcoin. La correspondance exacte des énoncés reste à établir. La priorité scientifique de la formalisation présentée ici demeure indéterminée.

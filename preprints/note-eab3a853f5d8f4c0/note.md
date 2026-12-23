# Sérialisation de la longueur d’une annexe Taproot

Dans une dépense Taproot par clé, le calcul du message de signature tient compte de la présence éventuelle d’une annexe. Sa longueur inclut le marqueur initial et reçoit un préfixe CompactSize. La confrontation de la spécification BIP 341 avec Bitcoin Core 28.0 permet de déterminer les octets de ce préfixe, ses conditions de minimalité et ses changements de largeur. Compter uniquement les octets qui suivent le marqueur modifie toujours le préfixe. Cette étude établit également la restriction de longueur nécessaire à l’application de SHA-256. Les propriétés du codage CompactSize présentées ici sont démontrées analytiquement.

## Hypothèses et conventions

On considère des suites finies d’octets de huit bits. La notation $|x|$ désigne le nombre d’octets de la suite $x$. La juxtaposition $xy$ désigne la concaténation des suites $x$ et $y$, dans cet ordre. Les octets explicitement écrits dans les expressions de sérialisation sont représentés en hexadécimal. Les longueurs et les bornes numériques sont exprimées en décimal.

La correspondance avec Bitcoin Core 28.0 suppose un type `unsigned` de 32 bits utiles, des conversions d’ordre des octets conformes aux opérations spécifiées et un flux fournissant tous les octets demandés. Ces conventions sont documentées dans [les hypothèses de compilation de Bitcoin Core 28.0, lignes 26 à 31](https://github.com/bitcoin/bitcoin/blob/v28.0/src/compat/assumptions.h#L26-L31) et [les conversions d’ordre des octets, lignes 18 à 71](https://github.com/bitcoin/bitcoin/blob/v28.0/src/compat/endian.h#L18-L71).

## Présence et longueur de l’annexe

Selon les sections « Script validation rules » et « Common signature message » du [BIP 341](https://bips.dev/341/), une pile témoin constituée d’un seul élément $w$ ne contient aucune annexe, même lorsque cet élément commence par l’octet `50`. Dans la branche par clé, une pile de deux éléments $w,A$ comporte une annexe lorsque le second élément commence par cet octet.

Désignons par $p$ la suite réduite au marqueur `50` et par $r$ la suite des octets qui le suivent. L’annexe et sa longueur totale satisfont alors

$$A=pr.$$

$$n=|A|=1+|r|.$$

Si $C(n)$ désigne le codage CompactSize de $n$, le message destiné au calcul du champ `sha_annex` est

$$M=C(n)pr.$$

Une annexe réduite au marqueur donne ainsi le message `0150`. L’absence d’annexe entraîne l’omission du champ `sha_annex`. Une suite $r$ vide correspond donc à une situation distincte de l’absence d’annexe. Un éventuel second octet `50` appartient à $r$.

## Définition du codage CompactSize

Pour $0\leq n<256^k$, on note $L_k(n)$ la suite de $k$ octets représentant $n$ en ordre petit-boutiste. Les divisions euclidiennes successives par $256$ déterminent ses octets $b_j$, du poids faible au poids fort. Pour chaque entier $j$ compris entre $0$ et $k-1$, l’octet $b_j$ est le reste de la division par $256$ du quotient entier de $n$ par $256^j$.

Désignons par $d$, $e$ et $f$ les suites d’un octet correspondant respectivement aux valeurs hexadécimales `fd`, `fe` et `ff`. Les quatre branches de la fonction `WriteCompactSize` de [Bitcoin Core 28.0, lignes 288 à 367](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L288-L367) déterminent le codage suivant.

$$C(n)=\begin{cases}L_1(n)&0\leq n<253\\dL_2(n)&253\leq n<2^{16}\\eL_4(n)&2^{16}\leq n<2^{32}\\fL_8(n)&2^{32}\leq n<2^{64}\end{cases}$$

La largeur totale $h(n)=|C(n)|$ comprend le discriminant lorsqu’il existe. Elle vaut respectivement un, trois, cinq et neuf octets.

$$h(n)=\begin{cases}1&0\leq n<253\\3&253\leq n<2^{16}\\5&2^{16}\leq n<2^{32}\\9&2^{32}\leq n<2^{64}\end{cases}$$

## Preuve analytique de la restitution et de la minimalité

Soit $q_j$ le quotient entier de $n$ par $256^j$. La division euclidienne fournit, pour chaque rang $j$ considéré,

$$q_j=b_j+256q_{j+1}.$$

Comme $q_0=n$, les substitutions successives donnent

$$n=\sum_{j=0}^{k-1}b_j256^j+256^kq_k.$$

Dans chaque branche du codage, la borne supérieure de $n$ implique $n<256^k$ pour la largeur du corps numérique. Le quotient $q_k$ est donc nul. La lecture des octets en ordre petit-boutiste restitue exactement $n$. Les opérations de lecture et d’écriture correspondantes figurent dans [Bitcoin Core 28.0, lignes 54 à 118](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L54-L118).

Le premier octet détermine sans ambiguïté la largeur du corps à lire. Pour les discriminants `fd`, `fe` et `ff`, la fonction `ReadCompactSize` impose respectivement les bornes inférieures $253$, $2^{16}$ et $2^{32}$ à la valeur restituée. Toute représentation utilisant une branche plus large que celle prescrite pour cette valeur est rejetée.

La largeur du corps impose simultanément la borne supérieure propre à chaque branche. Les intervalles obtenus sont disjoints et couvrent tous les entiers de $0$ à $2^{64}-1$. L’unicité des chiffres en base $256$ assure alors l’unicité de la représentation canonique de chaque entier dans ce domaine.

## Effet de l’omission du marqueur dans le calcul de longueur

Considérons une annexe présente de longueur totale $s$, avec $1\leq s<2^{64}$. Compter uniquement les octets qui suivent le marqueur revient à remplacer $C(s)$ par $C(s-1)$ tout en conservant l’annexe entière dans le message.

La restitution démontrée précédemment entraîne l’injectivité du codage. Si les deux préfixes étaient égaux, leur lecture restituerait à la fois $s$ et $s-1$, ce qui est impossible. Le préfixe change donc pour toute annexe présente.

La diminution de largeur se déduit des quatre intervalles de définition. Elle vaut deux octets lorsque $s=253$ ou $s=65536$, quatre octets lorsque $s=4294967296$, et zéro dans tous les autres cas.

Au premier seuil, le préfixe `fdfd00` devient `fc`. Au deuxième seuil, `fe00000100` devient `fdffff`. Au troisième seuil, `ff0000000001000000` devient `feffffffff`. Les largeurs passent respectivement de trois à un, de cinq à trois et de neuf à cinq octets.

Pour $s=254$, le préfixe correct `fdfe00` devient `fdfd00`. Les deux représentations occupent trois octets. Cet exemple montre qu’un contrôle limité à la largeur du préfixe ne suffit pas à vérifier la longueur encodée.

## Contrôle de plage et domaine de SHA-256

Le domaine numérique de CompactSize est $0\leq n<2^{64}$. Bitcoin Core 28.0 applique en outre, lors de la lecture avec les paramètres par défaut, une borne de $33554432$ définie par [la constante MAX_SIZE, ligne 32](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L32). La désactivation de ce contrôle conserve les vérifications de minimalité. Cette borne de lecture ne permet pas de déduire une longueur maximale générale d’annexe admissible dans une transaction.

La spécification de SHA-256 impose une longueur du message avant remplissage strictement inférieure à $2^{64}$ bits, conformément à la [RFC 6234, section 1, page 4](https://www.rfc-editor.org/rfc/rfc6234.txt). Pour le message $M$, cette condition s’écrit

$$8(n+h(n))<2^{64}.$$

La quantité $n+h(n)$ est strictement croissante en $n$, puisque la largeur $h(n)$ est croissante au sens large. Les deux valeurs consécutives $2^{61}-10$ et $2^{61}-9$ appartiennent à la dernière branche du codage, où le préfixe occupe neuf octets.

La première donne

$$8(2^{61}-10+9)=2^{64}-8.$$

La seconde donne

$$8(2^{61}-9+9)=2^{64}.$$

La première longueur satisfait donc la condition stricte et la seconde atteint la valeur exclue. Par monotonie, la condition nécessaire et suffisante pour une annexe présente, dans le domaine numérique considéré, est

$$1\leq n\leq 2^{61}-10.$$

Cette borne caractérise uniquement la longueur du message soumis à SHA-256. Les contraintes de taille et de validation des transactions doivent être examinées séparément.

## Portée des théorèmes formels

Les résultats Lean considérés caractérisent la sélection abstraite du témoin pour la branche par clé et distinguent l’absence d’annexe de la présence d’une annexe dont la partie suivant le marqueur est vide. Un résultat complémentaire établit la restitution d’un entier naturel sur quatre octets sous l’hypothèse $n<2^{32}$.

Dans la formalisation de la composition du message, la fonction de sérialisation CompactSize demeure un paramètre libre. Les constructions abstraites utilisent toutes deux la longueur totale de l’annexe. Leur concordance reste possible même si la fonction fournie renvoie systématiquement une suite vide. Cette concordance ne suffit donc pas à établir la conformité du codage.

La définition par intervalles, la restitution générale, la minimalité et les variations de largeur relèvent de la preuve analytique présentée ci-dessus. Leur formalisation complète et le raccord aux suites d’octets effectivement soumises au hachage restent à établir dans le périmètre étudié.

## Limites et références complémentaires

Les quatorze vecteurs numériques examinés documentent les frontières du codage et du contrôle de plage. Les tests de Bitcoin Core 28.0 sont consultables dans [les essais de sérialisation, lignes 157 à 174](https://github.com/bitcoin/bitcoin/blob/v28.0/src/test/serialize_tests.cpp#L157-L174) et [les essais de lecture canonique, lignes 207 à 241](https://github.com/bitcoin/bitcoin/blob/v28.0/src/test/serialize_tests.cpp#L207-L241). Ces contrôles ponctuels complètent la démonstration par intervalles.

La différence entre deux préfixes établit une différence entre les messages avant hachage. Elle ne permet pas de conclure à l’inégalité de leurs empreintes. L’étude ne démontre ni la validité d’une signature, ni la conformité complète d’une transaction aux règles de consensus, ni une garantie générale de sécurité cryptographique.

Les règles de composition proviennent de Pieter Wuille, Jonas Nick et Anthony Towns, [BIP 341, Taproot – SegWit version 1 spending rules](https://bips.dev/341/), 2020. La borne de longueur du hachage provient de D. Eastlake 3rd et T. Hansen, [US Secure Hash Algorithms, RFC 6234](https://www.rfc-editor.org/rfc/rfc6234.txt), mai 2011, section 1, page 4.

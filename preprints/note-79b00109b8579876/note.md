# Conservation des sorties mémorisées dans le message de signature Taproot

Lorsqu’une transaction Bitcoin réutilise des informations mémorisées sur les sorties qu’elle dépense, à quelles conditions ces informations restent-elles fidèles à une consultation ultérieure ? Dans un modèle fonctionnel de la dépense Taproot par clé, cette fidélité dépend exactement de la stabilité des données aux références effectivement consultées. La simple disponibilité des sorties ne suffit pas. Une formalisation Lean établit ce critère et précise ses conséquences sur le montant et le script incorporés au message de signature. Elle identifie également une situation où deux refus identiques peuvent masquer une divergence des données.

## Contexte et question scientifique

La spécification [BIP 341, Common signature message](https://bips.dev/341/#common-signature-message) définit les informations incorporées au message de signature `SigMsg`. Lorsque l’option `ANYONECANPAY` est active, le message contient notamment le montant et le script de verrouillage de la sortie dépensée par l’entrée courante.

Dans Bitcoin Core v28.0, la [collecte des sorties dépensées](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L2158-L2170) et la [lecture de la sortie au rang courant](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1535) constituent deux opérations distinctes. Si les données mémorisées correspondent initialement à une vue de référence, quelles propriétés de cette vue garantissent encore leur conformité lors d’une lecture ultérieure ?

## Modèle et hypothèses

Considérons une transaction fixe comportant $n$ entrées, dont les rangs sont des entiers naturels $i$ vérifiant $0 \leq i < n$. Soit $J$ un ensemble de rangs valides observés. À chaque rang $j$, la fonction $p$ associe la référence de la sortie dépensée, appelée *outpoint* dans la spécification Bitcoin.

Le vecteur mémorisé $C$ associe à chaque rang une sortie convertie dans une représentation commune. Une telle sortie comprend un montant entier $a$ vérifiant $0 \leq a < 2^{64}$ et un script Taproot natif construit à partir d’une suite de 32 octets.

Les fonctions partielles $u$ et $v$ représentent respectivement la vue initiale et la vue ultérieure. Pour chaque référence, une consultation fournit une sortie convertie ou signale son absence. La transaction, les références et le vecteur $C$ restent fixes pendant la comparaison.

Nous supposons qu’à chaque rang $j$ de $J$, la consultation initiale réussit et fournit exactement la sortie mémorisée.

$$u(p(j))=C(j).$$

Cette égalité exprime l’alignement initial. Elle ne présuppose aucune conservation ultérieure. Dans la suite, l’égalité entre une consultation et une sortie désigne toujours une consultation réussie fournissant cette sortie.

## Critère de conservation

Notons $p(J)$ l’ensemble des références atteintes depuis les rangs observés. Sous l’hypothèse d’alignement initial, les deux propriétés suivantes sont équivalentes.

La première propriété exprime la conformité ultérieure du vecteur mémorisé. Pour chaque rang $j$ de $J$, on a

$$v(p(j))=C(j).$$

La seconde propriété exprime l’accord des vues. Pour chaque référence $x$ de $p(J)$, on a

$$u(x)=v(x).$$

Aucune égalité globale entre les vues n’est requise. Une modification limitée aux références extérieures à $p(J)$ préserve la conformité du vecteur aux rangs observés.

## Preuve analytique

Supposons d’abord que le vecteur reste conforme à la vue ultérieure. Pour toute référence $x$ de $p(J)$, il existe un rang $j$ de $J$ tel que $x=p(j)$. L’alignement initial et la conformité ultérieure donnent alors

$$u(x)=u(p(j))=C(j)=v(p(j))=v(x).$$

Les deux vues coïncident donc sur toutes les références observées.

Réciproquement, supposons que les vues coïncident sur $p(J)$. Pour tout rang $j$ de $J$, la référence $p(j)$ appartient à cet ensemble. L’accord des vues et l’alignement initial donnent

$$v(p(j))=u(p(j))=C(j).$$

Le vecteur reste donc conforme à la vue ultérieure. Les deux implications établissent l’équivalence.

La démonstration demeure valable lorsque plusieurs rangs désignent la même référence. L’alignement initial impose alors l’égalité des sorties mémorisées correspondantes. Si $J$ est vide, les deux propriétés sont vraies par vacuité.

## Théorème formel et lecture du cache

La formalisation Lean établit les deux implications du critère en appliquant le lemme [Set.eqOn_range de Mathlib](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Set/Function.lean#L249-L252) à la fonction qui associe leur référence aux rangs appartenant à $J$. Elle utilise ensuite l’alignement initial pour substituer les valeurs du vecteur mémorisé.

Pour un rang courant $i$ appartenant à $J$, la spécialisation du théorème établit que la conformité de la case courante équivaut à l’accord des deux vues sur la référence $p(i)$.

Le raccord avec la lecture du cache exige trois hypothèses supplémentaires. Le vecteur brut doit être présent, son état de préparation doit autoriser la lecture et la conversion de sa case courante doit réussir en produisant $C(i)$.

Sous ces hypothèses, Lean établit que la lecture fournit la case brute attendue et que sa conversion donne exactement la valeur de la vue initiale en $p(i)$. Cette identification concerne uniquement la consultation courante. Elle ne fournit aucune correspondance générale entre le vecteur brut et une vue complète des sorties disponibles.

## Conséquence pour le message de signature

Considérons les types de signature $t$ de valeurs 129, 130 et 131, correspondant respectivement à `ALL`, `NONE` et `SINGLE` combinés avec `ANYONECANPAY`. Le modèle suppose que les champs de version et de verrouillage temporel occupent chacun 4 octets, que la référence courante occupe 36 octets et que son numéro de séquence occupe 4 octets.

Notons $m$ le nombre de sorties de la transaction, $M_C$ le résultat optionnel de la construction du message à partir du cache et $M_v$ celui obtenu depuis la vue ultérieure. Un résultat absent représente un refus dans ce modèle.

Sous les hypothèses précédentes, le théorème formel établit que l’égalité $M_C=M_v$ est équivalente à la satisfaction d’au moins une des deux conditions suivantes.

La première condition est la conformité de la case courante à la vue ultérieure.

$$v(p(i))=C(i).$$

La seconde condition est que le type de signature soit $t=131$ et que le nombre de sorties vérifie $m \leq i$.

Cette seconde condition traduit la règle de `SINGLE` décrite dans [BIP 341](https://bips.dev/341/#common-signature-message). Lorsque la transaction ne possède aucune sortie au rang correspondant à l’entrée courante, la construction échoue. L’égalité des résultats optionnels peut alors provenir de deux refus, même lorsque les consultations divergent.

Lorsque les vues coïncident sur $p(J)$ et que la transaction possède une sortie au rang courant si $t=131$, la formalisation démontre l’existence d’un même message produit avec succès par les deux lectures. Elle identifie également les octets du montant et du script dans ce message.

## Position des champs

Le montant occupe 8 octets en ordre petit-boutiste. Le script Taproot sérialisé occupe 35 octets, préfixe de longueur compris. Les positions sont comptées depuis zéro dans `SigMsg`.

Pour $t=129$, le montant commence à l’octet 78 et le script à l’octet 86. Pour $t=130$ ou $t=131$, les positions correspondantes sont 46 et 54.

Notons $d$ la position du montant et $B$ le message commun. Désignons par $S(B,k,r)$ la suite de $r$ octets de $B$ commençant à la position $k$. Soient $a_i$ le montant et $s_i$ le script de la sortie mémorisée au rang courant.

La fonction $L$ encode un montant sur 8 octets en ordre petit-boutiste. La fonction $P$ sérialise le script avec son préfixe de longueur. Les deux identifications démontrées s’écrivent séparément.

$$S(B,d,8)=L(a_i).$$

$$S(B,d+8,35)=P(s_i).$$

## Disponibilité, disparition et refus

Un premier exemple formalisé conserve le vecteur mémorisé et le script, tout en remplaçant dans la vue ultérieure un montant de 1 par un montant de 2. La sortie reste disponible dans les deux vues. Avec $t=129$, les deux constructions réussissent et produisent des messages distincts. La disponibilité seule est donc insuffisante pour garantir la fidélité des données mémorisées.

Si la référence courante disparaît de la vue ultérieure, l’alignement est rompu. La politique de consultation partielle du modèle entraîne alors un refus pour les trois types de signature considérés.

Un autre exemple conserve la divergence des montants avec $t=131$ et sans sortie correspondante. Les deux constructions refusent malgré le désaccord des consultations. L’observation des seuls refus ne permet donc pas de déduire la fidélité du cache.

La frontière de cette condition est également vérifiée au rang $i=1$. Pour $m=0$ et $m=1$, la condition de `SINGLE` échoue. Pour $m=2$, elle est satisfaite. Une lecture réussie de la case mémorisée peut ainsi précéder un refus de construction du message.

## Portée et limites

Le critère de conservation est un corollaire fonctionnel de l’accord de deux fonctions sur une image. Sa formalisation établit la conservation conditionnelle, son raccord à une lecture préparée et ses conséquences sur deux champs du message. Elle ne revendique aucune généralisation du lemme de Mathlib employé.

La comparaison porte sur les sorties après conversion. Si cette conversion n’est pas injective, l’égalité des représentations converties ne garantit pas celle des objets bruts. La borne $2^{64}$ caractérise ici la capacité de l’encodage retenu. Elle ne constitue pas une preuve de validité monétaire au sens des règles de Bitcoin.

Pour appliquer le résultat à une exécution réelle de Bitcoin Core, il reste à identifier la vue de référence pertinente à chaque réutilisation, à démontrer sa stabilité aux références observées et à justifier la fidélité des conversions employées. Un contrôle de la taille du vecteur ne suffit pas à établir ces propriétés. Le refus local en cas de donnée absente ne décrit pas nécessairement le comportement d’une assertion du programme C++.

Les exemples démontrés appartiennent au modèle abstrait. Ils n’établissent ni la possibilité d’une transition correspondante dans Bitcoin Core, ni un défaut du logiciel. La vérification cryptographique définie dans [BIP 340, Verification](https://bips.dev/340/#verification) et l’ensemble des règles de consensus restent hors de la portée de cette démonstration.

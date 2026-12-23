# Taproot et ANYONECANPAY — Conditions exactes de construction du message de signature

Dans une dépense Taproot par clé, le mode ANYONECANPAY exige de connaître le montant et le script de la sortie dépensée. Le mode SINGLE impose en outre l’existence d’une sortie de la transaction au même indice que l’entrée vérifiée. Nous caractérisons exactement le succès d’un constructeur de message qui consulte un fournisseur susceptible de ne renvoyer aucune donnée. La preuve distingue deux causes de refus incompatibles et montre que seule la réponse du fournisseur pour la référence courante influence le résultat. Ces propriétés sont formalisées en Lean. La provenance effective des données et la validité de la signature restent à établir séparément.

## Cadre et hypothèses

La [spécification BIP 341](https://bips.dev/341/#common-signature-message) distingue deux sorties qui remplissent des fonctions différentes. La première appartient à une transaction antérieure. L’entrée courante la dépense et le constructeur utilise son montant et son script de verrouillage. La seconde appartient à la transaction en cours de vérification. Le mode SINGLE exige qu’elle occupe le même indice que l’entrée courante.

Fixons un contexte $c$ comportant une entrée courante d’indice valide $i$. Les indices commencent à zéro. Notons $n$ le nombre de sorties de la transaction et $p$ la référence de la sortie antérieure dépensée par cette entrée. La fonction de hachage du contexte produit des résultats de 32 octets.

Soit $B$ l’ensemble des listes d’octets. Une donnée de type `Coin` contient un montant naturel $a$ et un script Taproot natif associé à un programme de 32 octets. Le montant satisfait la borne

$$
a<256^8.
$$

Notons $C$ l’ensemble de ces données. Pour tout ensemble $X$, désignons par $O(X)$ l’ensemble des réponses optionnelles à valeurs dans $X$. Une réponse présente s’écrit $P(x)$ avec $x\in X$. La réponse absente s’écrit $A$. Ces deux formes sont incompatibles.

Le fournisseur $d$ est une fonction définie sur $B$ à valeurs dans $O(C)$. Pour chaque référence de sortie, il renvoie une donnée ou signale son absence.

Le modèle adopte une convention locale selon laquelle une réponse absente entraîne le refus de la construction.

Pour les équivalences de succès et de refus, l’octet de type de signature $t$ prend l’une des trois valeurs décimales suivantes.

$$
t\in\{129,130,131\}.
$$

Ces valeurs correspondent respectivement aux modes ALL, NONE et SINGLE combinés avec ANYONECANPAY.

Notons $D$ la disponibilité de la donnée pour la référence courante. Cette condition signifie qu’il existe une donnée $x\in C$ telle que

$$
d(p)=P(x).
$$

Notons $G$ la condition imposée par SINGLE. Lorsque $t=131$, elle exige que $i<n$. Pour les types 129 et 130, elle est toujours satisfaite.

## Construction du message

Notons $F(c,x)$ le contexte obtenu en renseignant le montant et le script de l’entrée courante à partir de la même donnée $x$. Le montant est encodé sur huit octets en ordre petit-boutiste. Le script est sérialisé. L’opération conserve l’indice courant et la liste des sorties.

Soit $S(c,t)$ le constructeur du message de signature sur un contexte renseigné. Il renvoie une réponse de type $O(B)$.

Le constructeur partiel $M$ consulte le fournisseur avant d’appeler $S$. Sa définition est

$$
M(c,d,t)=\begin{cases}
A & d(p)=A \\
S(F(c,x),t) & d(p)=P(x)
\end{cases}
$$

Cette opération correspond à la composition `Option.bind` de Lean. La consultation porte uniquement sur la référence $p$.

## Résultat analytique

Pour chacun des trois types de signature admis, le constructeur produit un message exactement lorsque la donnée est disponible et que la condition relative à SINGLE est satisfaite.

$$
(\exists b\in B,\ M(c,d,t)=P(b))\iff D\land G.
$$

Le refus admet également une caractérisation exacte.

$$
M(c,d,t)=A\iff d(p)=A\lor(D\land t=131\land n\le i).
$$

Dans le premier cas, le fournisseur ne renvoie aucune donnée pour la référence courante. Dans le second, il renvoie une donnée, mais le mode SINGLE exige une sortie dont l’indice atteint ou dépasse le nombre de sorties disponibles.

Ces deux causes sont incompatibles. Lorsque la donnée antérieure et la sortie correspondante manquent simultanément, le refus relève exclusivement du premier cas. Cette distinction découle de l’ordre des opérations.

Une propriété supplémentaire vaut pour tout octet $t$, y compris en dehors des trois types précédents. Considérons deux fournisseurs $d_1$ et $d_2$ qui donnent la même réponse pour la référence courante.

$$
d_1(p)=d_2(p).
$$

À contexte et type fixés, leurs résultats sont identiques.

$$
M(c,d_1,t)=M(c,d_2,t).
$$

Cette égalité porte sur la réponse complète. Lorsque la construction réussit, elle garantit notamment l’égalité des listes d’octets obtenues.

## Démonstration analytique

### Critère sur un contexte renseigné

Le résultat antérieur `AmountOrigin.success` fournit le point de départ. Supposons que le fournisseur renvoie une donnée $x$ pour la référence courante et que le type de signature soit l’un des trois types ANYONECANPAY admis. Le constructeur sur le contexte renseigné satisfait alors l’équivalence

$$
(\exists b\in B,\ S(F(c,x),t)=P(b))\iff G.
$$

Ce résultat suppose que la consultation a réussi. Il reste à déterminer le comportement du constructeur lorsque la réponse du fournisseur est quelconque.

### Caractérisation du succès

Supposons que le constructeur produise un message $b$.

$$
M(c,d,t)=P(b).
$$

La définition de la composition optionnelle implique l’existence d’une donnée $x$ vérifiant les deux égalités suivantes.

$$
d(p)=P(x).
$$

$$
S(F(c,x),t)=P(b).
$$

La première établit $D$. La seconde entraîne $G$ par le critère sur le contexte renseigné. Toute construction réussie satisfait donc les deux conditions.

Réciproquement, supposons que $D$ et $G$ soient satisfaites. Choisissons une donnée $x$ qui témoigne de $D$. Le critère précédent appliqué à cette donnée et à $G$ fournit un message $b$. La composition optionnelle conserve cette réponse présente. Le constructeur réussit donc, ce qui établit la réciproque.

### Caractérisation du refus

Examinons les deux réponses possibles du fournisseur.

Si $d(p)=A$, la définition de $M$ entraîne immédiatement le refus.

Si $d(p)=P(x)$, la condition $D$ est satisfaite. Un refus exclut alors $G$ par l’équivalence de succès. Parmi les trois types admis, cette situation se produit exactement lorsque le type est SINGLE et que la sortie correspondante manque.

$$
\neg G\iff t=131\land n\le i.
$$

Inversement, supposons que la donnée soit disponible, que $t=131$ et que $n\le i$. Le résultat `AmountOrigin.single_refused` établit le refus du constructeur sur le contexte renseigné. La composition optionnelle conserve ce refus.

Les deux causes sont disjointes puisqu’une réponse ne peut être simultanément absente et présente. Elles couvrent ainsi tous les refus pour les trois types admis.

### Accord des fournisseurs

La définition de $M$ utilise le fournisseur une seule fois, à la référence $p$. Lorsque deux fournisseurs y donnent la même réponse, la composition optionnelle reçoit la même valeur initiale et applique la même opération à toute donnée présente.

Les résultats sont donc égaux. Cet argument ne requiert aucune hypothèse sur l’octet de type de signature.

## Deux contre-exemples

Les deux conditions de succès sont nécessaires. Deux contextes finis montrent que chacune peut être satisfaite isolément sans que le constructeur produise un message.

### Une sortie correspondante ne suffit pas

Prenons le type $t=131$, une entrée d’indice $i=0$ et une transaction comportant une sortie, donc $n=1$. Le fournisseur renvoie systématiquement une réponse absente.

La condition $i<n$ est satisfaite. La consultation échoue néanmoins et le constructeur refuse le message.

### Une donnée disponible ne suffit pas

Conservons le type $t=131$ et l’indice $i=0$, puis prenons une liste de sorties vide, donc $n=0$. Le fournisseur renvoie une donnée dont le montant vaut un et dont le programme Taproot comporte 32 octets nuls.

La consultation réussit. La condition $i<n$ est cependant fausse et le constructeur refuse le message.

Ces témoins réfutent les deux affirmations de suffisance dans le modèle abstrait. Leur construction ne suppose pas que les contextes satisfassent toutes les règles de validité des transactions Bitcoin.

## Théorèmes formels en Lean

La formalisation utilise Lean 4.8.0. Dans l’espace de noms `EnincaCrypto.KeyPath.Lookup`, la définition `message` réalise la composition optionnelle étudiée. Les notations analytiques $A$ et $P(x)$ correspondent respectivement à `none` et `some x`.

### Succès et refus

Le théorème `success_iff` établit l’équivalence de succès sous l’hypothèse `ACP t`. La disponibilité de la donnée figure dans la condition nécessaire et suffisante. Elle ne constitue pas une hypothèse préalable du théorème.

Le théorème `refusal_iff` établit l’équivalence de refus sous la même hypothèse. Il distingue la consultation infructueuse du défaut de sortie correspondante après une consultation réussie.

### Incompatibilité et accord ponctuel

Le théorème `disjoint` démontre qu’une réponse absente exclut l’existence d’une réponse présente pour la même consultation.

Le théorème `agreement` démontre que l’accord de deux fournisseurs sur la référence courante suffit à garantir l’égalité du résultat complet pour tout octet de type.

### Témoins de non-suffisance

Les théorèmes `guard_insufficient` et `presence_insufficient` construisent respectivement les deux contre-exemples précédents.

### Dépendances et contrôles finis

Les démonstrations de `success_iff`, `refusal_iff` et `presence_insufficient` dépendent de `propext`, `Quot.sound` et `Classical.choice`. Les trois autres théorèmes dépendent uniquement de `propext`. Le module ne contient aucun axiome supplémentaire ni démonstration laissée en suspens.

Un contrôle complémentaire a combiné les cinq types décimaux de 128 à 132, les indices 0 et 1, les nombres de sorties de 0 à 3 et les deux états de disponibilité du fournisseur.

$$
5\times 2\times 4\times 2=80.
$$

Les 80 cas ont donné 21 succès et 59 refus. Les valeurs 128 et 132 permettent de contrôler deux types voisins exclus. La portée générale des équivalences repose sur les démonstrations formelles.

## Portée et limites

Le résultat découle du critère de construction sur contexte renseigné et des propriétés de la composition optionnelle. Il intègre la possibilité d’une consultation infructueuse, distingue les causes de refus et précise la dépendance du résultat envers le fournisseur. L’antériorité d’une formalisation spécialisée équivalente reste indéterminée.

### Disponibilité et provenance des données

BIP 341 impose les champs nécessaires à la construction du message. Le refus en cas de donnée absente relève de la définition locale du constructeur.

La présence d’une donnée ne garantit ni son authenticité ni sa correspondance avec la sortie effectivement dépensée. Une application à Bitcoin Core exige de démontrer comment la disponibilité des données dans le cache des sorties non dépensées et la politique de traitement des données manquantes correspondent à la fonction $d$. La provenance des valeurs renvoyées doit également être vérifiée.

### Représentation des montants

La borne $a<256^8$ garantit que le montant naturel peut être encodé sur huit octets. Elle ne certifie pas les contraintes monétaires de Bitcoin. La correspondance avec `CAmount` et `MoneyRange` exige une restriction du domaine et une preuve de représentation.

### Fidélité du contexte et vérification de la signature

Le contexte impose un indice d’entrée valide et une largeur de 32 octets pour les résultats de hachage. Ces conditions ne garantissent pas la fidélité des condensats ni celle de toutes les sérialisations. Les équivalences établies ne requièrent pas l’ensemble des contraintes de longueur des autres champs.

La construction étudiée précède le hachage final du message de signature. La conformité des condensats, la validité de la transaction, la vérification Schnorr et l’ensemble des règles de consensus restent hors du domaine démontré.

La question générale des préconditions de la vérification cryptographique garanties par la règle de dépense Taproot par clé demeure ouverte dans cette formalisation.

## Références

1. Pieter Wuille, Jonas Nick et Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), sections « Common signature message » et « Taproot key path spending signature validation ». Les clauses pertinentes définissent les types admis, la condition relative à SINGLE, les champs de l’entrée courante sous ANYONECANPAY et l’appel à la vérification par clé.

2. Pieter Wuille, Jonas Nick et Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), section « Verification ». Cette référence situe la vérification cryptographique qui intervient après la construction et le hachage du message.

3. Mathlib, [Data.Option.Basic, lignes 92 à 115](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Option/Basic.lean#L92-L115). Les règles de composition utilisées sont `bind_eq_some'`, `some_bind'`, `none_bind'` et `bind_congr'`.

4. Formalisation Lean EnincaCrypto, `Composition.lean`, lignes 18 à 28 et 87 à 91, et `ScriptPubKey.lean`, ligne 80. Ces passages définissent le contexte, le constructeur du message et les types ANYONECANPAY admissibles.

5. Formalisation Lean EnincaCrypto, `AmountOrigin.lean`, lignes 10 à 24 et 116 à 141. Ces passages définissent les données consultées, le renseignement du contexte et les critères de succès et de refus après une consultation réussie.

6. Formalisation Lean EnincaCrypto, `SigMsgLength.lean`, lignes 41 à 52, et `Lookup.lean`, lignes 9 à 74. Ces passages donnent le contexte des contre-exemples, le constructeur partiel et les six théorèmes étudiés.

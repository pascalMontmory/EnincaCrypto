# Restitution exacte des mots de 32 octets dans le BIP 340

La vérification des signatures Schnorr de Bitcoin utilise une conversion des suites d’octets en entiers naturels. Deux lecteurs peuvent refuser exactement les mêmes entrées tout en leur attribuant des valeurs différentes. Cette note caractérise les conditions nécessaires et suffisantes pour restituer la valeur canonique de chaque mot de 32 octets. Le résultat combine un contrat de garde, une borne de largeur et une propriété de conservation des restes. Deux contre-exemples établissent séparément la nécessité des deux dernières conditions.

## Conventions et hypothèses

Les conventions de conversion et les constantes proviennent de la section *Specification* du [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/#specification). On note $p$ le nombre premier définissant le corps de secp256k1 et $n$ l’ordre du groupe engendré par le générateur spécifié.

Le nombre de valeurs représentables sur 32 octets vaut

$$B=256^{32}=2^{256}.$$

Le nombre premier publié vérifie

$$p=2^{256}-2^{32}-977.$$

Les valeurs numériques de ces constantes donnent l’inégalité décisive pour la démonstration.

$$B-p=4294968273<n.$$

Soit $X$ l’ensemble des suites de 32 octets. Pour chaque mot $x$ de $X$, on note $u(x)$ sa valeur entière non signée, l’octet de poids fort étant placé en premier. La conversion canonique vérifie

$$0\leq u(x)<B.$$

On considère un lecteur total $d$ qui associe un entier naturel à toute suite d’octets. Les propriétés étudiées portent exclusivement sur les mots de $X$. Aucune borne supérieure sur les sorties du lecteur n’est présupposée.

Pour tout entier naturel $a$, on note $r(a)$ le reste de sa division euclidienne par $n$.

## Contrat de garde

Une garde au seuil $p$ restitue la valeur calculée lorsqu’elle est strictement inférieure à $p$. Elle refuse toute valeur supérieure ou égale à ce seuil.

Le lecteur $d$ respecte le contrat de garde lorsque l’application de cette garde à ses sorties donne les mêmes valeurs acceptées et les mêmes refus que son application aux valeurs canoniques.

Ce contrat équivaut aux deux propriétés suivantes pour chaque mot $x$ de $X$.

Lorsque $u(x)<p$, le lecteur restitue la valeur canonique.

$$d(x)=u(x).$$

Lorsque $p\leq u(x)$, la valeur calculée entraîne également un refus.

$$p\leq d(x).$$

Dans ce second cas, le contrat laisse indéterminée la valeur exacte produite avant le refus. Cette distinction intervient lorsque la même conversion entière sert également au calcul d’un reste modulo $n$.

## Critère de restitution exacte

Le lecteur restitue exactement tous les mots de 32 octets lorsque, pour chaque mot $x$ de $X$, on a

$$d(x)=u(x).$$

Cette propriété équivaut à la satisfaction simultanée des trois conditions suivantes.

**Garde.** Le lecteur respecte le contrat de garde au seuil $p$.

**Largeur.** Pour chaque mot $x$ de $X$, la valeur produite reste représentable sur 32 octets.

$$d(x)<B.$$

**Congruence à partir du seuil.** Pour chaque mot $x$ de $X$ tel que $p\leq u(x)$, le lecteur conserve le reste de la division par $n$.

$$r(d(x))=r(u(x)).$$

## Preuve analytique

Supposons d’abord que le lecteur restitue la valeur canonique de chaque mot. Les deux lectures donnent alors le même résultat après application de la garde. La borne canonique fournit la largeur et l’égalité des valeurs entraîne celle de leurs restes.

Réciproquement, supposons les trois conditions satisfaites et fixons un mot $x$ de $X$.

Lorsque $u(x)<p$, le contrat de garde donne directement $d(x)=u(x)$.

Lorsque $p\leq u(x)$, le contrat de garde et les bornes de largeur donnent simultanément

$$p\leq u(x)<B.$$

$$p\leq d(x)<B.$$

La différence des deux valeurs, calculée dans les entiers relatifs, satisfait donc

$$|d(x)-u(x)|<B-p<n.$$

L’égalité des restes implique que cette différence est un multiple entier de $n$. Le seul multiple de $n$ dont la valeur absolue est strictement inférieure à $n$ est zéro. Il s’ensuit que

$$d(x)=u(x).$$

Les deux cas couvrent tous les mots de 32 octets, y compris ceux dont la valeur canonique est exactement $p$. L’équivalence est démontrée.

## Nécessité de la congruence à partir du seuil

Considérons le lecteur saturé défini par

$$s(x)=\begin{cases}u(x)&u(x)<p\\p&p\leq u(x)\end{cases}$$

Ce lecteur conserve toutes les valeurs strictement inférieures à $p$ et renvoie $p$ pour les autres entrées. Il respecte donc le contrat de garde. Comme $p<B$, il respecte également la largeur.

L’égalité $B-p=4294968273$ assure que $p+1<B$. L’écriture en base 256 de $p+1$, complétée si nécessaire par des octets nuls en tête, fournit un mot de 32 octets $x_1$ tel que

$$u(x_1)=p+1.$$

La saturation donne

$$s(x_1)=p.$$

Les deux valeurs diffèrent d’une unité. Puisque $n>1$, leurs restes dans la division par $n$ sont distincts.

$$r(s(x_1))\neq r(u(x_1)).$$

La garde et la largeur peuvent donc être satisfaites simultanément alors que la restitution exacte échoue.

## Nécessité de la largeur

Considérons maintenant le lecteur qui ajoute $n$ aux valeurs canoniques atteignant ou dépassant le seuil $p$.

$$t(x)=\begin{cases}u(x)&u(x)<p\\u(x)+n&p\leq u(x)\end{cases}$$

Les valeurs acceptées par la garde restent inchangées. Les valeurs refusées restent supérieures ou égales à $p$. L’addition de $n$ conserve le reste de la division par $n$.

Comme $p<B$, il existe un mot de 32 octets $x_0$ représentant exactement $p$. Pour ce mot, les deux lectures donnent

$$u(x_0)=p.$$

$$t(x_0)=p+n.$$

L’inégalité $B-p<n$ entraîne

$$B<p+n.$$

La sortie dépasse donc strictement la capacité de représentation sur 32 octets. Ce lecteur satisfait la garde et la congruence à partir du seuil tout en échouant à restituer la valeur canonique.

## Théorème formel en Lean

La formalisation distingue quatre déclarations dans l’espace de noms `EnincaCrypto.ReaderExact`.

**`gap`** établit par décision exacte l’inégalité $256^{32}-p<n$ sur les constantes numériques retenues.

**`criterion`** démontre les deux implications du critère pour tout lecteur total à valeurs naturelles, avec une restriction explicite aux entrées de longueur 32. La preuve utilise la borne de la conversion canonique établie par `Order.canonical`, la caractérisation ponctuelle du contrat de garde donnée par `GuardedDecode.pointwise` et le lemme [Nat.ModEq.eq_of_abs_lt de Mathlib](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Nat/ModEq.lean#L270-L274).

**`without_congruence`** établit que le lecteur saturé respecte la garde et la largeur pour tous les mots de 32 octets. Le mot représentant $p+1$ fournit un témoin explicite de la différence des valeurs et de leurs restes. Sa représentabilité est établie par `ChallengeDecode.witness`.

**`without_width`** établit que le lecteur décalé respecte la garde et conserve les restes à partir du seuil. Le mot représentant $p$ fournit un témoin explicite du dépassement de largeur. La conservation du reste repose sur l’identité `Nat.add_mod_right`.

Les deux constructions vérifient la longueur et la valeur canonique des mots employés.

Le relevé des dépendances axiomatiques indique `propext` pour `gap`. Les trois autres déclarations utilisent `propext`, `Classical.choice` et `Quot.sound`.

## Portée pour Bitcoin

Les sections [Default Signing](https://bips.dev/340/#default-signing) et [Verification](https://bips.dev/340/#verification) du BIP 340 précisent les usages de la conversion entière dans les algorithmes de signature et de vérification. La vérification interprète notamment la clé publique, les deux composantes de la signature et la sortie du calcul du défi. Les contrôles de domaine et la réduction modulo $n$ donnent à ces conversions des usages distincts.

Le critère fournit une condition nécessaire et suffisante pour identifier un lecteur abstrait à la conversion canonique sur tous les mots de 32 octets. Son application à une réalisation particulière exige de vérifier que les constantes utilisées coïncident avec $p$ et $n$ et que les trois propriétés portent sur le même lecteur.

La correction fonctionnelle complète exige encore de démontrer que la vérification accepte une signature honnêtement produite sous les hypothèses relatives à la validité de la clé, à l’identité du message, au succès de la signature et aux conventions de parité.

La démonstration présentée ici ne couvre pas les autres longueurs, le relèvement concret des coordonnées sur la courbe, le calcul SHA-256, la vérification complète des signatures, Taproot ou la conformité d’un logiciel Bitcoin. Elle ne fournit aucune conclusion d’inforgeabilité.

L’antériorité spécialisée de cette combinaison de propriétés reste indéterminée. Le résultat constitue un corollaire du principe d’unicité des représentants congruents dans un intervalle suffisamment court.

## Références

- Pieter Wuille, Jonas Nick et Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), sections *Specification*, *Default Signing* et *Verification*. Constantes du corps et du groupe, conversion entière non signée et emploi des conversions dans les algorithmes de signature et de vérification.
- Mathlib, [Data.Nat.ModEq, lignes 270 à 274](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Nat/ModEq.lean#L270-L274), lemme `Nat.ModEq.eq_of_abs_lt` sur l’égalité de deux naturels congruents dont la différence absolue est strictement inférieure au module.
- Lean 4.8.0, [Init.Data.Nat.Div, ligne 256](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/Nat/Div.lean#L256), identité `Nat.add_mod_right` utilisée pour la conservation du reste après addition du module.

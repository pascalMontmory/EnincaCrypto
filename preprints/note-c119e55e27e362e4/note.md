# BIP 340 — Préserver les lectures partielles et le résidu du défi

Dans la vérification des signatures Schnorr de Bitcoin, deux conversions numériques rejettent les valeurs qui atteignent ou dépassent leur seuil respectif. Une troisième conversion utilise le reste de la division d’un entier par l’ordre du groupe pour obtenir le défi. Un même décodeur peut préserver les deux premières opérations tout en modifiant la troisième. Cette note caractérise la condition supplémentaire nécessaire et suffisante pour conserver les trois opérations sur tous les mots de 32 octets. La caractérisation est un corollaire de propriétés antérieures de lecture partielle et de reconstruction. Un exemple de saturation déjà connu est complété par la démonstration que les résidus diffèrent.

**Auteur — Pascal Montmory**

## Cadre et hypothèses

La [spécification BIP 340](https://bips.dev/340/), rédigée par Pieter Wuille, Jonas Nick et Tim Ruffing, fixe le nombre premier $p$ du corps de coordonnées de secp256k1 et l’ordre $n$ du groupe engendré par le point de base. Ces constantes satisfont

$$1<n<p<256^{32}.$$

Soit $W$ l’ensemble des mots de 32 octets. On note $D(x)$ la valeur entière naturelle du mot $x$ interprété en ordre grand-boutiste. En numérotant ses octets de zéro à trente et un, on obtient

$$D(x)=\sum_{i=0}^{31}x_i 256^{31-i}.$$

On considère un même décodeur total $d$ à valeurs dans les entiers naturels pour les trois opérations. Aucune borne supérieure supplémentaire sur $d(x)$ n’est supposée.

Pour tout entier naturel $a$, on note $r_n(a)$ le reste de sa division euclidienne par $n$. Il existe un unique couple d’entiers naturels $q$ et $r_n(a)$ satisfaisant les deux relations suivantes.

$$a=qn+r_n(a).$$

$$0\leq r_n(a)<n.$$

## Les trois observations numériques

Pour un seuil naturel $t$ et un lecteur $f$, la lecture partielle restitue la valeur entière lorsqu’elle est strictement inférieure au seuil. Dans les autres cas, elle produit un refus. On représente ici ce refus par la valeur conventionnelle $-1$, distincte de toute valeur naturelle acceptée.

$$R_t(f,x)=\begin{cases}f(x)&f(x)<t\\-1&f(x)\geq t\end{cases}$$

Le contrat $C_t(d)$ signifie que, pour tout mot $x$ de $W$, les lectures partielles du décodeur et du lecteur canonique coïncident, refus compris.

$$R_t(d,x)=R_t(D,x).$$

Dans la procédure de vérification de BIP 340, les deux composantes numériques de la signature sont soumises respectivement aux seuils $p$ et $n$. La conversion du hachage du défi donne lieu à une troisième observation, définie sur tous les mots de $W$.

$$E(f,x)=r_n(f(x)).$$

## Caractérisation nécessaire et suffisante

La conservation simultanée des trois observations signifie que les contrats $C_p(d)$ et $C_n(d)$ sont satisfaits et que, pour tout mot $x$ de $W$, on a

$$E(d,x)=E(D,x).$$

Cette propriété est équivalente à la conjonction du contrat $C_p(d)$ et de la condition suivante. Pour tout mot $x$ de $W$ tel que $D(x)\geq p$, le décodeur doit satisfaire

$$r_n(d(x))=r_n(D(x)).$$

Cette égalité exprime la congruence des deux entiers modulo $n$. La condition supplémentaire porte précisément sur le domaine où la lecture au seuil $p$ autorise une variation de la valeur entière.

Cette caractérisation découle de la description ponctuelle des lectures partielles et de l’implication entre les deux contrats de lecture. Ces deux propriétés ont été établies antérieurement.

## Preuve analytique

Fixons un mot $x$ et un seuil $t$. Lorsque $D(x)<t$, la lecture canonique restitue un entier naturel. L’égalité des lectures impose alors

$$d(x)=D(x).$$

Lorsque $D(x)\geq t$, la lecture canonique produit un refus. L’égalité des lectures impose alors

$$d(x)\geq t.$$

Réciproquement, ces deux conditions assurent l’égalité des valeurs acceptées et la concordance des refus. Elles caractérisent donc le contrat point par point.

Supposons $C_p(d)$. Lorsque $D(x)<p$, l’égalité entière entraîne immédiatement l’égalité des lectures au seuil $n$. Lorsque $D(x)\geq p$, on a également $d(x)\geq p$. Comme $n<p$, les deux lecteurs refusent alors le mot au seuil $n$. On en déduit

$$C_p(d)\Rightarrow C_n(d).$$

Supposons maintenant que les trois observations soient conservées. Le contrat $C_p(d)$ est satisfait par hypothèse. L’égalité des restes sur tous les mots entraîne en particulier l’égalité demandée pour ceux qui vérifient $D(x)\geq p$.

Inversement, supposons $C_p(d)$ et l’égalité des restes sur ce dernier domaine. Pour $D(x)<p$, le contrat impose une égalité entière, donc une égalité des restes. Pour $D(x)\geq p$, cette égalité résulte directement de la condition supplémentaire. Les deux domaines recouvrent $W$. Le contrat au seuil $n$ découle déjà de celui au seuil $p$. Les trois observations sont donc conservées.

## Reformulation sur les entiers représentables

Notons $B(u)$ l’encodage grand-boutiste de l’entier naturel $u$ sur exactement 32 octets, pour $u<256^{32}$. La propriété antérieure de restitution entière donne

$$D(B(u))=u.$$

Pour tout mot $x$ de $W$, la propriété de reconstruction à largeur fixe donne

$$B(D(x))=x.$$

Cette seconde identité conserve les éventuels octets nuls initiaux. La condition de congruence sur les mots est donc équivalente à la propriété suivante. Pour tout entier naturel $u$ satisfaisant $p\leq u<256^{32}$, on a

$$r_n(d(B(u)))=r_n(u).$$

Dans un sens, il suffit d’appliquer la condition sur les mots à $B(u)$ et d’utiliser la restitution entière. Dans l’autre, on prend $u=D(x)$ et on utilise la reconstruction. La borne supérieure stricte garantit que l’entier est représentable sur la largeur imposée.

Pour les constantes de BIP 340, le nombre d’entiers de cet intervalle vaut

$$256^{32}-p=4294968273.$$

## Contre-exemple par saturation

Reprenons le décodeur saturé déjà utilisé pour montrer que les deux contrats de lecture partielle permettent une différence entre les valeurs entières.

$$S(x)=\begin{cases}D(x)&D(x)<p\\p&D(x)\geq p\end{cases}$$

Il conserve exactement les valeurs strictement inférieures à $p$ et ramène toutes les autres à $p$. Il satisfait donc $C_p(S)$ et, par l’implication précédente, $C_n(S)$.

Le témoin antérieur est le mot $x_0=B(p+1)$, qui existe puisque $p+1<256^{32}$. Pour ce mot, la lecture canonique donne

$$D(x_0)=p+1.$$

La saturation donne

$$S(x_0)=p.$$

Les deux lecteurs refusent ce mot à chacun des seuils $p$ et $n$. L’extension examinée ici consiste à établir que leurs restes modulo $n$ diffèrent également.

Si les deux entiers avaient le même reste dans la division par $n$, leur différence serait divisible par $n$. Or cette différence vaut

$$(p+1)-p=1.$$

Comme $n>1$, cette divisibilité est impossible. On obtient donc

$$r_n(S(x_0))\neq r_n(D(x_0)).$$

Avec les constantes de BIP 340, les deux restes valent respectivement

$$r_n(S(x_0))=432420386565659656852420866390673177326.$$

$$r_n(D(x_0))=432420386565659656852420866390673177327.$$

Au seuil $p$ lui-même, la saturation conserve encore la valeur entière. Le mot représentant $p+1$ suffit à montrer que les deux contrats de lecture partielle ne garantissent pas la conservation du résidu du défi.

## Application conditionnelle au calcul du défi

Soit $h$ la sortie du calcul de hachage du défi pour une entrée sérialisée identique dans les deux expressions comparées. Supposons que $h$ comporte exactement 32 octets et que le module employé par le modèle soit $n$.

Si le décodeur $d$ du modèle satisfait $C_p(d)$ et la condition supplémentaire sur les mots vérifiant $D(x)\geq p$, la caractérisation précédente donne

$$r_n(d(h))=r_n(D(h)).$$

Cette spécialisation conserve la conversion numérique finale du défi pour l’entrée considérée. Elle ne demande aucune égalité supplémentaire entre le paramètre de corps du modèle et $p$, puisque ce paramètre n’intervient pas dans cette dernière opération.

## Théorèmes formels

La formalisation Lean utilise un type optionnel sur les entiers naturels pour distinguer une valeur acceptée d’un refus. La représentation analytique du refus par $-1$ donne le même critère d’égalité des lectures, puisque les valeurs acceptées sont naturelles et que tous les refus ont une représentation commune distincte.

Le théorème `criterion` établit les deux implications de la caractérisation pour un décodeur total. Il compose les propriétés antérieures `pointwise` et `both` avec la définition de la congruence sur les entiers naturels.

Le théorème `upper_iff` transporte la condition de congruence des mots de 32 octets aux entiers représentables de l’intervalle supérieur. Il utilise les résultats antérieurs `canonical` et `threshold` de reconstruction et de restitution.

Le théorème `witness` reprend le décodeur et le témoin du résultat antérieur `saturation`. Il établit simultanément les deux contrats du décodeur saturé, la largeur du mot représentant $p+1$, sa restitution canonique, sa saturation à $p$ et la différence des restes modulo $n$.

Le théorème `sigE_eq` applique la caractérisation au décodeur du modèle de signature. Il conserve l’entrée du calcul du défi et rend explicites les hypothèses relatives au contrat du décodeur, à la congruence sur le domaine supérieur, au module et à la longueur de sortie.

Les dépendances axiomatiques relevées pour les quatre théorèmes sont `propext`, `Classical.choice` et `Quot.sound`.

## Portée et limites

La caractérisation et sa reformulation constituent des corollaires des propriétés antérieures de lecture partielle et de reconstruction. Le témoin de saturation préexistait à cette étude. La démonstration complémentaire concerne la différence des résidus. Aucune originalité scientifique n’est établie.

La caractérisation porte sur tous les mots de 32 octets. Le contre-exemple est un mot abstrait de cette largeur. La preuve ne montre pas que ce mot appartient à l’image effective du hachage du défi. Une réciproque portant uniquement sur les sorties effectivement atteintes demanderait de préciser cette image ou de fournir une hypothèse de couverture.

Les propriétés générales d’encodage et de décodage du modèle ne suffisent pas à établir le contrat renforcé ni la longueur de sortie du hachage. Leur vérification reste nécessaire pour chaque instanciation.

Les trois observations sont comparées indépendamment de l’ordre des refus dans une exécution concrète. La fidélité de la sérialisation, la validation de la clé publique, le relèvement des coordonnées et les autres étapes de vérification restent en dehors de ce résultat.

La conservation de ces conversions numériques constitue une propriété de correction fonctionnelle. Elle ne démontre ni la correction complète de la vérification des signatures honnêtes, ni leur inforgeabilité, ni une défaillance de Bitcoin.

## Références

Pieter Wuille, Jonas Nick et Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), sections « Notation », « Specification » et « Verification ». Les passages pertinents définissent les constantes du corps et du groupe, les conversions entre octets et entiers, la largeur du hachage et les opérations numériques de vérification.

Mathlib, [définition de la congruence sur les entiers naturels](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Nat/ModEq.lean#L34-L35). La définition `Nat.ModEq` identifie la congruence à l’égalité des restes.

Mathlib, [caractérisation de la congruence par divisibilité](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Nat/ModEq.lean#L99-L100). Le lemme `Nat.modEq_iff_dvd'` justifie le passage à la divisibilité de la différence naturelle sous l’hypothèse d’ordre appropriée.

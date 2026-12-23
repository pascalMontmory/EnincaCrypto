# Conservation des valeurs et des refus lors du décodage des signatures BIP 340

La vérification d’une signature de Schnorr selon BIP 340 exige la lecture de deux entiers soumis à des seuils différents. À quelles conditions peut-on remplacer leur décodeur tout en préservant les valeurs admissibles et les refus ? Sur les mots de 32 octets, il suffit de conserver les observations au seuil le plus élevé. Ce résultat fournit un critère nécessaire et suffisant fondé sur la restitution des valeurs admissibles et le maintien des refus. Deux exemples précisent la portée de ce critère. Une formalisation Lean établit également la conservation du prédicat de vérification lorsque seuls ses deux arguments numériques sont remplacés.

## Spécification et hypothèses

La spécification [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/) distingue le cardinal $p$ du corps des coordonnées et l’ordre $n$ du groupe engendré par le point de base de secp256k1. Ces constantes satisfont les inégalités suivantes.

$$0<n<p<p+1<256^{32}$$

Une signature de 64 octets se décompose en deux mots de 32 octets. Le premier représente un entier $r$ soumis à la condition $r<p$. Le second représente un entier $s$ soumis à la condition $s<n$. La procédure de vérification refuse la signature dès que l’une de ces conditions échoue.

Notons $D$ le décodage de référence en entier naturel, avec l’octet de poids fort en premier. Notons $E$ l’encodage canonique sur 32 octets, avec les éventuels zéros initiaux.

Pour tout entier naturel $u<256^{32}$, le décodage restitue la valeur encodée.

$$D(E(u))=u$$

Pour tout mot $x$ de 32 octets, le réencodage restitue exactement le mot initial.

$$E(D(x))=x$$

Le décodeur de remplacement $d$ est une fonction totale des listes d’octets vers les entiers naturels. Les conditions de conservation étudiées portent exclusivement sur les mots de 32 octets.

## Observation d’une lecture

Soit $t$ un seuil naturel. Une lecture réussie fournit une valeur entière. Une lecture refusée fournit un symbole $R$ distinct de tout entier naturel. L’observation associée au décodeur $d$ est définie par

$$O_t(d,x)=\begin{cases}d(x)&d(x)<t\\R&t\le d(x)\end{cases}$$

Notons $C_t(d)$ la propriété selon laquelle, pour tout mot $x$ de 32 octets, les deux décodeurs produisent la même observation.

$$O_t(d,x)=O_t(D,x)$$

Cette propriété impose l’égalité des valeurs lorsque la lecture de référence réussit. Lorsque celle-ci échoue, elle exige uniquement que la lecture de remplacement échoue également.

## Critère nécessaire et suffisant

La conservation simultanée des observations aux deux seuils équivaut à leur conservation au seuil supérieur.

$$C_p(d)\land C_n(d)\iff C_p(d)$$

Cette propriété est elle-même équivalente à la conjonction des deux conditions suivantes.

La première est une loi de restitution. Pour tout entier naturel $u<p$, le décodeur de remplacement doit restituer la valeur de son encodage canonique.

$$d(E(u))=u$$

La seconde impose la conservation des refus. Pour tout mot $x$ de 32 octets, on doit avoir

$$p\le D(x)\Rightarrow p\le d(x)$$

La première condition porte sur les valeurs admissibles au seuil $p$. La seconde complète la caractérisation sur les mots restants.

## Preuve analytique

### Caractérisation à un seuil quelconque

Fixons une liste d’octets $x$ et un seuil naturel $t$. L’égalité des observations équivaut à la conjonction de deux implications.

$$D(x)<t\Rightarrow d(x)=D(x)$$

$$t\le D(x)\Rightarrow t\le d(x)$$

En effet, si $D(x)<t$, la lecture de référence réussit. L’égalité des observations exige alors que la seconde lecture réussisse avec la même valeur. Réciproquement, l’égalité des entiers garantit ce succès commun.

Si $t\le D(x)$, la lecture de référence est refusée. Les observations coïncident exactement lorsque $d(x)$ atteint ou dépasse également le seuil.

Cette caractérisation ponctuelle vaut indépendamment de la longueur de la liste.

### Réduction au seuil supérieur

Supposons $C_p(d)$ et considérons un mot $x$ de 32 octets.

Lorsque $D(x)<n$, l’inégalité $n<p$ entraîne $D(x)<p$. La conservation au seuil $p$ impose donc $d(x)=D(x)$. Les deux lectures réussissent au seuil $n$ avec la même valeur.

Lorsque $n\le D(x)<p$, la conservation au seuil $p$ impose encore $d(x)=D(x)$. Cette valeur atteint ou dépasse $n$. Les deux lectures au seuil $n$ sont donc refusées.

Lorsque $p\le D(x)$, la conservation au seuil $p$ impose $p\le d(x)$. Les deux valeurs atteignent également le seuil $n$, ce qui entraîne un refus commun.

Ces trois situations couvrent tous les mots considérés. Elles établissent $C_n(d)$. L’implication réciproque résulte immédiatement de la présence de $C_p(d)$ dans la conjonction des deux propriétés.

### Passage à l’encodage canonique

Supposons que la loi de restitution soit satisfaite pour tout entier naturel inférieur à $p$. Considérons un mot $x$ de 32 octets tel que $D(x)<p$.

La canonicité de l’encodage permet de remplacer $x$ par $E(D(x))$. La loi de restitution donne alors

$$d(x)=d(E(D(x)))=D(x)$$

Réciproquement, supposons que les décodeurs coïncident sur tous les mots de 32 octets dont la valeur de référence est inférieure à $p$.

Pour tout entier naturel $u<p$, l’inégalité $p<256^{32}$ garantit que $u$ est représentable sur 32 octets. La propriété de restitution du décodeur de référence donne

$$d(E(u))=D(E(u))=u$$

La loi de restitution équivaut donc à l’accord des décodeurs sur les mots admissibles au seuil $p$. En lui ajoutant la conservation des refus, on retrouve exactement les deux implications de la caractérisation ponctuelle. La réduction au seuil supérieur achève la preuve du critère.

## Deux exemples délimitant le résultat

### L’égalité de tous les entiers décodés est superflue

Considérons le décodeur qui plafonne la valeur obtenue au seuil $p$.

$$d_1(x)=\min(D(x),p)$$

Pour toute valeur strictement inférieure à $p$, ce décodeur restitue la valeur de référence. Pour toute valeur supérieure ou égale à $p$, il fournit exactement $p$, ce qui maintient le refus.

Le critère précédent garantit donc la conservation des observations aux deux seuils.

Cependant, l’entier $p+1$ possède une représentation sur 32 octets. Sur ce mot, les deux décodeurs fournissent des entiers différents.

$$d_1(E(p+1))=p$$

$$D(E(p+1))=p+1$$

Les deux lectures sont refusées à chacun des seuils. Cet exemple établit que l’accord sur toutes les observations peut subsister malgré une différence entre les valeurs entières décodées.

### La restitution des valeurs admissibles est insuffisante

Considérons maintenant un décodeur qui remplace par zéro toute valeur atteignant ou dépassant $p$.

$$d_2(x)=\begin{cases}D(x)&D(x)<p\\0&p\le D(x)\end{cases}$$

Ce décodeur satisfait la loi de restitution pour tout entier naturel $u<p$.

Examinons toutefois le mot canonique $E(p)$. Sa valeur de référence est $p$, tandis que le décodeur de remplacement fournit zéro.

Pour chacun des seuils $t=p$ et $t=n$, la positivité de $t$ entraîne

$$O_t(d_2,E(p))=0$$

La valeur de référence atteint ou dépasse chacun de ces seuils. On obtient donc

$$O_t(D,E(p))=R$$

La loi de restitution laisse ainsi ouverte la possibilité qu’une entrée refusée devienne numériquement admissible. La condition complémentaire sur les refus est indispensable.

## Conservation du prédicat de vérification

Fixons un modèle de signature $C$ dont les deux seuils sont respectivement $p$ et $n$. Fixons également une clé publique représentée par le point $Q$ et un message $m$.

Notons $S_C(r,s,Q,m)$ le prédicat de vérification du modèle appliqué aux deux entiers déjà décodés. Les autres composantes du modèle, notamment le calcul du défi, restent inchangées.

Soient $x$ et $y$ deux mots de 32 octets. Sous l’hypothèse $C_p(d)$, on obtient l’équivalence suivante.

$$S_C(d(x),d(y),Q,m)\iff S_C(D(x),D(y),Q,m)$$

Si la première valeur de référence atteint ou dépasse $p$, les deux évaluations échouent au premier contrôle numérique.

Si la première valeur est admissible, les deux décodeurs la restituent à l’identique. Lorsque la seconde valeur atteint ou dépasse $n$, la conservation au seuil inférieur garantit un refus commun.

Enfin, lorsque les deux valeurs sont admissibles, les deux arguments numériques coïncident exactement. Les autres paramètres étant fixés, les deux évaluations du prédicat sont identiques.

## Théorèmes formels en Lean

La formalisation représente une lecture réussie par le constructeur `some` appliqué à un entier naturel et un refus par le constructeur `none` du type `Option`. La distinction entre ces constructeurs et l’injectivité de `some` permettent de traduire l’égalité des observations en conditions arithmétiques.

Sept théorèmes établissent les résultats précédents dans l’espace de noms `EnincaCrypto.GuardedDecode`.

Le théorème `pointwise` caractérise l’égalité des observations pour une liste d’octets et un seuil naturel quelconques, dans les deux sens.

Le théorème `both` établit la réduction des deux propriétés de conservation à celle du seuil $p$, en utilisant l’inégalité vérifiée $n<p$.

Le théorème `codec_iff` établit l’équivalence entre la restitution des encodages canoniques admissibles et l’accord des décodeurs sur les mots admissibles de 32 octets.

Le théorème `criterion` réunit cette loi de restitution et la conservation des refus pour caractériser exactement la conservation simultanée aux deux seuils.

Le théorème `saturation` démontre que le décodeur plafonné conserve les deux observations et construit un mot de 32 octets sur lequel sa valeur entière diffère de celle du décodeur de référence.

Le théorème `codec_insufficient` démontre que le décodeur qui remet à zéro les valeurs hors domaine satisfait la loi de restitution, tout en transformant le refus du mot canonique représentant $p$ en une lecture réussie de zéro aux deux seuils.

Le théorème `checks_iff` établit l’équivalence du prédicat de vérification sous les hypothèses explicites de largeur des deux mots, d’identification des seuils et de conservation au seuil $p$. Le modèle est paramétré par un groupe commutatif additif.

Les dépendances axiomatiques relevées pour chacun de ces sept théorèmes sont `propext`, `Classical.choice` et `Quot.sound`.

## Contrôles aux frontières

Des contrôles complémentaires portent sur huit entiers représentables sur 32 octets.

Les quatre premières valeurs sont $0$, $n-1$, $n$ et $n+1$.

Les quatre suivantes sont $p-1$, $p$, $p+1$ et $256^{32}-1$.

Pour chacun de ces entiers, les trois décodeurs ont été examinés avant application des seuils, puis aux deux seuils. Les 24 valeurs entières et les 48 observations contrôlées concordent avec les résultats attendus.

Ces vérifications illustrent notamment le caractère strict des comparaisons. La démonstration générale repose sur les théorèmes précédents.

## Portée et limites

Le critère concerne les mots de 32 octets, les deux seuils de BIP 340 et l’encodage canonique fixé. La caractérisation ponctuelle possède une portée plus générale, puisqu’elle accepte un seuil naturel et une liste d’octets quelconques.

L’application du critère à une implémentation concrète exige de vérifier la correspondance de son encodage avec l’encodage canonique ainsi que l’extraction effective des deux mots de 32 octets.

Le second exemple concerne exclusivement la loi de restitution. Il ne constitue pas un modèle complet de signature.

L’équivalence du prédicat de vérification concerne le remplacement de ses deux arguments numériques. Elle ne justifie aucun remplacement global du décodeur utilisé dans les autres composantes du modèle, notamment pour la clé publique ou le calcul du défi. La réciproque qui déduirait la conservation des observations de la seule égalité des verdicts globaux n’est pas établie.

Une lecture numériquement admissible ne garantit pas l’acceptation d’une signature. Les autres conditions de vérification continuent de s’appliquer.

La formalisation établit une propriété de correction fonctionnelle du décodage sous des hypothèses déterminées. Elle ne démontre ni la correction complète de la chaîne de signature et de vérification sur secp256k1, ni l’inforgeabilité du schéma, ni la conformité d’une implémentation particulière.

## Références

1. Pieter Wuille, Jonas Nick et Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), section « Specification », sous-section « Verification ». Spécification des constantes, des conversions et des contrôles numériques des signatures.

2. BIP 340, source de la spécification, [lignes 98 à 111](https://github.com/bitcoin/bips/blob/master/bip-0340.mediawiki#L98-L111), pour les constantes et les conventions de conversion, puis [lignes 177 à 185](https://github.com/bitcoin/bips/blob/master/bip-0340.mediawiki#L177-L185), pour les entrées de la vérification, l’extraction des deux champs, leurs bornes et le calcul du défi.

3. Mathlib, [Data.Option.Basic, ligne 77](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Option/Basic.lean#L77), théorème `some_injective` relatif à l’injectivité du constructeur représentant une lecture réussie.

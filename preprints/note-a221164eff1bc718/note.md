# Profondeur de confirmation et dispersion des longueurs de chaînes

Lorsque plusieurs participants honnêtes observent simultanément des chaînes de longueurs différentes, combien de blocs récents faut-il retirer de chacune pour que la partie conservée soit un préfixe de toutes les autres ? La profondeur minimale est exactement la différence entre la longueur maximale et celle du plus long préfixe commun. Une garantie temporelle de profondeur $k$, associée à une observation honnête ultérieure commune, permet de majorer cette profondeur en fonction de la dispersion des longueurs. Deux contre-exemples précisent le rôle des hypothèses. Ces résultats portent sur un modèle déterministe de lectures de chaînes.

## Cadre et hypothèses

Fixons une exécution et une frontière temporelle $r$. Soit $\mathcal C_r$ la famille finie non vide de toutes les chaînes lues par les participants honnêtes à cette frontière. Les répétitions sont sans incidence. Toutes les chaînes commencent par le même bloc de genèse, inclus dans leur longueur.

Écrivons $A\preceq B$ lorsque $A$ est un préfixe de $B$. Pour une profondeur naturelle $h$, notons $T_h(C)$ le préfixe obtenu en retirant les $h$ derniers blocs de $C$. Si $h$ atteint ou dépasse la longueur de la chaîne, le résultat est la chaîne vide. Toutes les soustractions entre entiers naturels sont tronquées à zéro.

$$|T_h(C)|=|C|-h$$

La propriété simultanée à profondeur $h$ porte sur toutes les paires ordonnées de lectures courantes. Seule la chaîne source est raccourcie. La chaîne cible reste entière.

$$S_r(h)\iff\forall A,B\in\mathcal C_r,\quad T_h(A)\preceq B$$

Notons $m$ et $M$ les longueurs minimale et maximale de la famille.

$$m=\min_{C\in\mathcal C_r}|C|$$

$$M=\max_{C\in\mathcal C_r}|C|$$

Notons $L$ la longueur du plus long préfixe commun.

$$L=\max\{|P|\mid\forall C\in\mathcal C_r,\ P\preceq C\}$$

La dispersion des longueurs vaut $\Delta=M-m$. La profondeur simultanée minimale est définie indépendamment de la formule que nous allons démontrer.

$$K_{\mathrm{sim}}=\min\{h\in\mathbb N\mid S_r(h)\}$$

## Résultat exact

Pour toute profondeur naturelle $h$, la propriété simultanée admet la caractérisation suivante.

$$S_r(h)\iff M-h\leq L$$

La profondeur minimale se décompose alors en deux termes.

$$K_{\mathrm{sim}}=M-L=\Delta+(m-L)$$

Le premier terme mesure l'écart entre les longueurs extrêmes. Le second mesure la longueur de la partie de la chaîne la plus courte qui dépasse le préfixe commun. Même lorsque toutes les chaînes ont la même longueur, ce second terme peut être strictement positif.

## Preuve analytique

La famille étant finie et non vide, ses longueurs extrêmes sont atteintes. Le préfixe vide est commun et toute longueur de préfixe commun est majorée par $m$. Il existe donc un préfixe commun de longueur maximale $L$. La genèse commune donne en outre

$$1\leq L\leq m\leq M.$$

Supposons $S_r(h)$ et choisissons une chaîne $A$ de longueur $M$. Son préfixe $T_h(A)$ est commun à toutes les chaînes de la famille. Sa longueur $M-h$ est donc inférieure ou égale à $L$.

Réciproquement, supposons $M-h\leq L$. Soit $P$ un préfixe commun de longueur $L$. Pour toute source $A$, les chaînes $T_h(A)$ et $P$ sont deux préfixes de $A$. La longueur de $T_h(A)$ ne dépasse pas celle de $P$. La comparaison des préfixes d'une même chaîne donne donc $T_h(A)\preceq P$. Par transitivité, $T_h(A)$ est un préfixe de toute cible $B$.

La profondeur $M$ convient puisque toutes les sources raccourcies sont alors vides. Le minimum existe. En arithmétique naturelle, la condition $M-h\leq L$ équivaut à $M-L\leq h$. Le minimum vaut donc $M-L$. Comme $L\leq m\leq M$, on obtient la décomposition annoncée.

## Borne sous une garantie temporelle

Fixons une profondeur naturelle $k$. Supposons que, dans la même exécution, pour toute lecture honnête $A$ à une frontière $s$ et toute lecture honnête $B$ à une frontière $t>s$, la relation suivante soit satisfaite.

$$T_k(A)\preceq B$$

Supposons également qu'il existe au moins une lecture honnête $D$ à une frontière $u>r$. Cette lecture sert de cible commune à toutes les sources observées à $r$.

Sous ces hypothèses, la longueur du préfixe commun satisfait

$$m-k\leq L.$$

La profondeur simultanée minimale vérifie alors

$$\Delta\leq K_{\mathrm{sim}}\leq\Delta+\min(k,m)\leq\Delta+k.$$

Pour le démontrer, choisissons une source $A_0$ de longueur minimale $m$. Pour chaque source $A$ observée à la frontière $r$, les chaînes $T_k(A_0)$ et $T_k(A)$ sont des préfixes de la même chaîne $D$. La monotonie de la soustraction naturelle donne

$$|T_k(A_0)|=m-k\leq |A|-k=|T_k(A)|.$$

La comparaison des préfixes de $D$ implique que $T_k(A_0)$ est un préfixe de $T_k(A)$, donc de $A$. Il est ainsi commun à toute la famille. Sa longueur fournit la borne $m-k\leq L$.

On en déduit $m-L\leq k$. Comme $m-L\leq m$, on obtient également

$$m-L\leq\min(k,m).$$

La décomposition exacte de $K_{\mathrm{sim}}$ donne les inégalités annoncées. Le minimum avec $m$ tient compte des situations où la profondeur temporelle dépasse la longueur de la chaîne la plus courte.

## Cas limites

Lorsque $\Delta=0$, la borne donne $K_{\mathrm{sim}}\leq k$. Sous la garantie temporelle et en présence d'une lecture ultérieure commune, la propriété simultanée vaut donc à profondeur $k$. Il est inutile de supposer que chacune des chaînes courantes sera relue à l'identique.

Lorsque $k\geq M$, toutes les sources raccourcies sont vides. La propriété simultanée est alors satisfaite indépendamment de toute garantie temporelle.

Lorsque la famille ne contient qu'une seule chaîne distincte, on a $L=m=M$ et $K_{\mathrm{sim}}=0$.

À profondeur nulle, la propriété simultanée exige que chaque chaîne entière soit un préfixe de toutes les autres. L'ordre des paires impose leur égalité.

La famille vide est exclue. À une frontière terminale, la formule exacte reste valable pour toute famille non vide. La borne conditionnelle exige une lecture strictement ultérieure, qui peut alors manquer.

## Deux contre-exemples

### Une frontière intérieure où la dispersion intervient

Considérons deux participants honnêtes et trois frontières successives. Notons $g$ la genèse et choisissons deux blocs distincts $a$ et $b$. À la première frontière, les deux participants lisent la chaîne $(g)$. À la deuxième, ils lisent respectivement $(g,a)$ et $(g,b,c)$. À la troisième, ils lisent tous deux $(g,b,c)$.

La garantie temporelle stricte est satisfaite à profondeur $k=1$. Les lectures initiales raccourcies donnent la chaîne vide. À la frontière intermédiaire, les préfixes conservés sont $(g)$ et $(g,b)$. Tous deux sont des préfixes de la chaîne ultérieure.

À cette frontière intermédiaire, les paramètres valent

$$M=3,\quad m=2,\quad L=1,\quad\Delta=1.$$

La formule exacte donne

$$K_{\mathrm{sim}}=2=k+\Delta.$$

La profondeur $1$ échoue simultanément puisque $(g,b)$ n'est pas un préfixe de $(g,a)$. La borne supérieure est atteinte. La chaîne $(g,a)$ ne réapparaît jamais. Cet exemple exclut une garantie générale à profondeur inchangée lorsque les longueurs divergent.

### Une frontière terminale sans lecture ultérieure

Considérons deux frontières et deux blocs distincts $a$ et $b$. Les deux participants lisent initialement $(g)$, puis respectivement $(g,a)$ et $(g,b)$ à la dernière frontière.

La garantie temporelle stricte vaut à profondeur $k=0$, car la chaîne initiale est un préfixe des deux chaînes finales. À la dernière frontière, les paramètres valent pourtant

$$M=m=2,\quad L=1,\quad\Delta=0.$$

Il en résulte

$$K_{\mathrm{sim}}=1>k.$$

Aucune lecture ultérieure ne permet de comparer les préfixes finaux dans une cible commune. L'égalité des longueurs et la garantie temporelle stricte ne suffisent donc pas à établir la propriété simultanée à la dernière frontière.

## Théorèmes formels en Lean

La formalisation représente les lectures honnêtes d'une exécution à partir d'un ensemble fini de participants. Elle distingue la propriété simultanée, la garantie temporelle entre frontières strictement ordonnées et la réapparition exacte des chaînes.

Dix théorèmes formalisent la dérivation. Les quatre premiers établissent l'existence des extrema, la caractérisation à toute profondeur, l'identification du minimum avec sa décomposition et la borne conditionnelle complète. La propriété de minimalité est définie indépendamment de la formule démontrée.

Trois autres théorèmes traitent la dispersion nulle, le raccourcissement jusqu'à la chaîne vide et l'unicité de la chaîne lue. Les trois derniers calculent les extrema des familles témoins et vérifient les deux exécutions abstraites qui délimitent la portée de la borne.

Le théorème relatif aux chaînes entièrement raccourcies dépend uniquement de `propext`. Les neuf autres dépendent de `propext`, `Classical.choice` et `Quot.sound`.

Les extrema sont caractérisés par leurs propriétés mathématiques et leur existence est démontrée. La formalisation ne certifie aucun algorithme exécutable de calcul des confirmations.

## Portée pour le consensus de Bitcoin

La distinction entre une garantie temporelle stricte et une garantie simultanée intervient dans l'interprétation des résultats de Li et Guo. Leur lemme 13 repose sur des hypothèses de visibilité commune et d'adoption d'une chaîne maximale. Leur définition 19 inclut la frontière initiale $r$, tandis que la démonstration du théorème 22 introduit un premier désaccord strictement ultérieur.

Pour appliquer directement cette démonstration à la propriété simultanée, il reste à établir la correspondance entre l'adoption historique d'une chaîne et sa lecture courante, puis à justifier la couverture de la frontière initiale sous les hypothèses publiées. La borne conditionnelle démontrée ici précise ce que permet une garantie strictement temporelle lorsque les longueurs divergent.

Le résultat est déterministe. Il ne fournit aucune estimation de la probabilité d'une réorganisation, aucune loi de propagation des blocs et aucune profondeur universelle de confirmation. Une conclusion valable à une frontière fixée ne suffit pas à établir une garantie uniforme sur tout un horizon.

Toute comparaison avec un modèle probabiliste de consensus doit préciser les hypothèses de synchronie, la puissance de calcul honnête, les paramètres de production des blocs, l'horizon considéré et l'ordre des quantificateurs portant sur les observations.

La validité des blocs, leur production, leur propagation et la sélection effective des chaînes restent extérieures à la formalisation. Les deux contre-exemples sont des exécutions du modèle abstrait. Leur réalisation dans le protocole Bitcoin n'est pas établie.

## Références

Li et Guo, [analyse du consensus de Nakamoto, version 2](https://arxiv.org/pdf/1907.05016v2), lemme 13 p. 13, conventions relatives aux chaînes courtes p. 16, définition 19 et théorème 22 p. 17, suite de la démonstration et figure 5 p. 18.

Garay, Kiayias et Leonardos, [The Bitcoin Backbone Protocol: Analysis and Applications](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, théorème 1, pour le cadre probabiliste du préfixe commun.

Satoshi Nakamoto, [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), sections 4 et 11, pour la preuve de travail et l'analyse probabiliste des confirmations.

Mathlib, [extrema des ensembles finis, lignes 1525–1555](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Finset/Lattice.lean#L1525-L1555) et [propriétés des préfixes de listes, ligne 297](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/List/Infix.lean#L297).

Batteries, *Data.List.Lemmas*, lignes 845 et 2268, pour les propriétés des listes et la comparaison de leurs préfixes.

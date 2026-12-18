# Retrait des derniers blocs et conservation du préfixe d’une chaîne

## Problème

Dans l’étude de la stabilité des confirmations de Bitcoin, la comparaison de deux chaînes fait intervenir la partie de la première chaîne qui subsiste après le retrait de ses $k$ derniers blocs. La position exacte de la coupure détermine les blocs dont la présence doit être vérifiée dans la seconde chaîne.

Nous établissons que, lorsque la longueur de la première chaîne dépasse strictement $k$, le retrait d’un suffixe de longueur $k$ détermine un unique préfixe. Nous caractérisons sa longueur, ses positions et son dernier bloc. Ce résultat est déterministe.

## Hypothèses et conventions

Soit $C=(B_0,\ldots,B_{n-1})$ une liste finie de blocs, ordonnée de la genèse vers la pointe. Le bloc de genèse $B_0$ est compris dans la longueur $n$. Les indices commencent à zéro. Les blocs peuvent se répéter.

Soit $k$ un entier naturel tel que $k<n$. On pose $u=n-k$. On note $|P|$ la longueur d’une liste $P$ et $P+S$ la concaténation des listes $P$ et $S$. Cette opération conserve l’ordre des éléments.

Une liste $P$ est un préfixe d’une liste $D$ lorsqu’il existe une liste $T$ telle que $D=P+T$. Nous notons cette relation $P\preceq D$.

Pour tout entier naturel $m$ inférieur ou égal à $n$, on note $T_m(C)$ la liste des $m$ premiers blocs de $C$. On définit le préfixe élagué $E_k(C)$ par la formule suivante.

$$E_k(C)=T_{n-k}(C).$$

## Énoncé du corollaire

Pour toute liste $P$, les deux caractérisations suivantes sont équivalentes.

$$(\exists S,\ C=P+S\ \land\ |S|=k)\iff P=E_k(C).$$

Il existe donc un unique préfixe obtenu en retirant exactement $k$ blocs à la fin de $C$. Sa longueur est strictement positive.

$$|P|=n-k>0.$$

Pour tout indice naturel $i$, la lecture de $P$ existe exactement lorsque $i<n-k$. Dans ce domaine, elle restitue le bloc initial situé au même indice.

$$P_i=B_i.$$

Le dernier indice conservé est $j=n-k-1$. Il satisfait les deux égalités suivantes.

$$j+1=n-k.$$

$$j+k+1=n.$$

Le bloc $B_j$ est présent dans $P$ à l’indice $j$. La position $j+1$ est absente de $P$.

Enfin, pour toute chaîne cible $D$, sans condition sur sa longueur, toute décomposition de $C$ en un préfixe $P$ et un suffixe de longueur $k$ donne l’équivalence suivante.

$$P\preceq D\iff E_k(C)\preceq D.$$

La comparaison porte sur la totalité de $D$. L’équivalence reste valable lorsque les deux propositions sont fausses.

## Preuve analytique

Supposons que $C=P+S$ et que $|S|=k$. L’additivité de la longueur sous concaténation donne

$$n=|P|+|S|=|P|+k.$$

Il en résulte $|P|=n-k$. Prendre les $|P|$ premiers éléments d’une concaténation commençant par $P$ restitue exactement $P$. Par conséquent,

$$E_k(C)=T_{|P|}(P+S)=P.$$

Réciproquement, supposons $P=E_k(C)$. Soit $S$ la liste obtenue en supprimant les $n-k$ premiers éléments de $C$. La décomposition d’une liste en son segment initial et son segment restant donne $C=P+S$. La longueur du segment restant vaut

$$|S|=n-(n-k)=k.$$

Cette construction établit l’existence du préfixe recherché. Son unicité résulte de l’égalité de tout préfixe admissible avec la même liste $E_k(C)$.

Puisque $0<n-k\leq n$, le segment initial possède exactement $n-k$ positions. Il conserve l’ordre et la valeur de chaque élément avant la coupure. Son dernier indice est donc $j=n-k-1$. On obtient $j+1=n-k$, puis $j+k+1=n$. La position suivante se situe hors du préfixe.

Enfin, la substitution de $E_k(C)$ à $P$ dans la relation $P\preceq D$ établit l’équivalence annoncée pour toute cible $D$.

## Cas limites

Lorsque $n=k+1$, le préfixe contient uniquement la genèse $B_0$. Son dernier indice est $0$.

Lorsque $n=k+2$, le préfixe contient $B_0$ et $B_1$. Son dernier indice est $1$.

Lorsque $k=0$, le suffixe retiré est vide. La chaîne entière est conservée et son dernier indice est $n-1$. Cette extension combinatoire ne nécessite aucune lecture à l’indice $n$. Son admissibilité dans les hypothèses probabilistes du théorème 22 de Li et Guo demande une justification distincte.

La distinction entre une cible entière et une cible également élaguée est essentielle. Prenons $C=(B_0,B_1,B_2)$, $k=2$ et $D=(B_0)$. Le préfixe conservé de $C$ est égal à $D$. Un second élagage appliqué à $D$ selon la convention locale des chaînes courtes produirait la liste vide et changerait le résultat de la comparaison.

## Théorème formel

La formalisation en Lean représente les chaînes par des listes finies sur un type arbitraire de blocs. Elle prend pour hypothèses une liste non vide et l’inégalité $k<n$. Elle ne requiert ni procédure de décision de l’égalité des blocs, ni hypothèse d’honnêteté des participants.

Cinq théorèmes établissent respectivement l’équivalence avec la décomposition par suffixe, la longueur strictement positive du préfixe, la caractérisation complète des lectures, la propriété du dernier indice et le transport de la comparaison à une cible entière.

La preuve formelle de l’équivalence construit explicitement le suffixe dans le sens réciproque. La preuve relative aux positions distingue une lecture qui restitue un bloc d’une lecture hors domaine. La preuve du dernier indice établit simultanément la présence du même bloc dans les deux listes et l’absence de la position suivante dans le préfixe.

Le contrôle des dépendances axiomatiques relève `propext` pour le théorème de longueur. Les quatre autres théorèmes utilisent `propext`, `Classical.choice` et `Quot.sound`. Aucun axiome supplémentaire ni preuve incomplète n’est signalé.

## Correspondance avec la littérature

Jing Li et Dongning Guo définissent la chaîne et son contexte d’adoption à la page 6 de leur article. Dans la preuve du théorème 18, pages 15 et 16, les auteurs posent $u=n-k$ et identifient les derniers blocs de la chaîne par leurs indices. La figure 4 illustre cette décomposition.

Pour $k>0$ et $n>k$, le suffixe décrit commence à $B_u$ et se termine à $B_{n-1}$. Son complément initial comprend donc les blocs $B_0$ à $B_{u-1}$. La figure 5, page 18, concorde avec cette interprétation de la coupure.

La dernière ligne de la page 16 précise la convention applicable aux chaînes courtes. La formule indicielle de la branche longue présentée ici résulte du rapprochement des passages et des figures. Elle constitue une interprétation mathématique documentée de la source.

La définition 19 et le théorème 22, page 17, puis la suite de la preuve page 18, concernent la permanence conditionnelle. La comparaison porte sur le préfixe de la première chaîne et sur la seconde chaîne entière. La chaîne antérieure désignée par $C'_2$ dans le texte apparaît sous la notation $C'_1$ dans la figure 5. Cette différence de notation ne modifie pas la position des $k$ blocs représentés à la fin de la première chaîne.

## Portée et limites

Le corollaire fixe exactement la dernière position retenue dans une comparaison de préfixes. La condition locale de permanence transactionnelle impose toutefois à un indice $a$ l’inégalité stricte suivante.

$$a+k+1<n.$$

Au dernier indice conservé $j$, on a $j+k+1=n$. Cette position appartient au préfixe sans satisfaire la prémisse stricte de permanence. La conservation d’un bloc par l’opération de coupure ne suffit donc pas à établir la permanence de ses transactions.

Le domaine $n\leq k$ exige une convention distincte. Dans l’article de Li et Guo, la chaîne courte conserve la genèse. La définition locale fondée sur la soustraction naturelle tronquée à zéro et la prise d’un segment initial produit une liste vide. Le présent corollaire se limite au domaine $n>k$.

La formalisation abstraite ne représente ni les transitions du protocole, ni les conditions d’adoption des chaînes, ni la synchronie du réseau, ni la répartition de la puissance de calcul. Elle ne modélise pas davantage la loi probabiliste des observations.

Pour un départ fixé, le théorème 22 de Li et Guo traite les observations futures sous l’événement $G[s,r]$. Son application à la formalisation demanderait notamment de relier les instants de lecture aux chaînes observées et de justifier la propriété individuelle de préfixe dès la frontière temporelle $r$, puis pour les observations ultérieures. La borne probabiliste donnée par l’équation (74) du lemme 12, page 12, demeure extérieure à la preuve présentée ici.

Ce résultat ne fournit aucune garantie générale de stabilité des confirmations, de finalité des transactions ou de sécurité du protocole Bitcoin.

## Références

Jing Li et Dongning Guo, [*On Analysis of the Bitcoin and Prism Backbone Protocols*](https://arxiv.org/pdf/1907.05016v2), arXiv:1907.05016v2. Voir p. 6, définitions 1 et 2, p. 12, lemme 12 et équation (74), p. 15–16, preuve du théorème 18 et figure 4, p. 16, convention des chaînes courtes, p. 17, définition 19 et théorème 22, et p. 18, suite de la preuve et figure 5.

Pour le contexte du consensus probabiliste, voir également Satoshi Nakamoto, [*Bitcoin: A Peer-to-Peer Electronic Cash System*](https://bitcoin.org/bitcoin.pdf), sections 4 et 11, et Juan Garay, Aggelos Kiayias et Nikos Leonardos, [*The Bitcoin Backbone Protocol: Analysis and Applications*](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, théorème 1, définition 5 et lemme 5.

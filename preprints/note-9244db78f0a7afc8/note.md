# Couverture temporelle et stabilité des préfixes dans un modèle de blockchain

## 1. Problème et motivation

La stabilité des confirmations dans une blockchain dépend de la conservation des blocs suffisamment anciens lorsque les participants honnêtes poursuivent leur activité. Une formulation mathématique consiste à demander que la chaîne obtenue après retrait des derniers blocs demeure un préfixe des chaînes honnêtes observées ultérieurement.

Dans leur analyse des protocoles Bitcoin et Prism, Li et Guo introduisent un événement favorable associé à un intervalle de rondes. Leur théorème 22 établit, sous les hypothèses de leur modèle, une propriété de permanence à partir d'une frontière temporelle donnée.

La question étudiée ici concerne plusieurs frontières temporelles. À quelles conditions un seul événement favorable implique-t-il simultanément les événements nécessaires à chacune des observations considérées ?

Nous établissons une caractérisation exacte de cette couverture pour des familles abstraites d'événements. Nous en déduisons une propriété conditionnelle de conservation simultanée des préfixes. La démonstration distingue les contraintes temporelles, les seuils de profondeur et les hypothèses individuelles de permanence.

## 2. Définition des événements

Soit $\Omega$ un ensemble d'issues. À chaque couple d'entiers naturels $(u,v)$, associons un événement élémentaire $E(u,v)\subseteq\Omega$. Aucune loi de probabilité ni hypothèse d'indépendance n'est requise.

Pour $1\leq s<r$, définissons l'événement favorable par

$$
G_E[s,r]=\bigcap_{1\leq u\leq s}\bigcap_{v\geq r}E(u,v).
$$

Cet événement exige la réalisation de tous les événements élémentaires associés aux intervalles qui englobent $[s,r]$. Les extensions vers la droite ne sont soumises à aucune borne supérieure.

Cette écriture correspond à une réindexation de la définition 11, équation (73), de Li et Guo, p. 12. Dans les notations de la présente note, leur construction prend la forme suivante, où $m$ et $n$ sont des entiers naturels.

$$
G_E[s,r]=\bigcap_{0\leq m<s}\bigcap_{n\geq 0}E(s-m,r+n).
$$

Les deux expressions coïncident. Les substitutions $u=s-m$ et $v=r+n$ donnent $1\leq u\leq s$ et $r\leq v$. Réciproquement, les substitutions $m=s-u$ et $n=v-r$ donnent $0\leq m<s$ et $n\geq 0$. Les conditions sur les indices assurent la validité des soustractions dans les entiers naturels.

## 3. Théorème de couverture simultanée

Soit $\Omega$ un ensemble non vide et soit $I$ un ensemble d'indices quelconque. Fixons des entiers naturels $a,b$ tels que $1\leq a<b$. Pour chaque $i\in I$, choisissons des entiers naturels $s_i,r_i$ tels que $1\leq s_i<r_i$.

**Théorème.** Les deux propriétés suivantes sont équivalentes.

**Première propriété.** Pour toute famille d'événements élémentaires $E$ sur $\Omega$, l'inclusion suivante est satisfaite.

$$
G_E[a,b]\subseteq\bigcap_{i\in I}G_E[s_i,r_i].
$$

**Deuxième propriété.** Pour chaque indice $i\in I$, les bornes des intervalles satisfont les inégalités suivantes.

$$
s_i\leq a<b\leq r_i.
$$

La première propriété quantifie sur toutes les applications qui associent à chaque couple d'entiers naturels une partie de $\Omega$. Cette quantification universelle fait partie de la propriété dont on caractérise la validité.

Ainsi, un événement commun implique uniformément tous les événements individuels exactement lorsque chaque intervalle individuel contient l'intervalle commun $[a,b]$. Aucune hypothèse de finitude sur $I$ n'est nécessaire.

## 4. Preuve analytique

### 4.1. Suffisance

Supposons que $s_i\leq a$ et $b\leq r_i$ pour tout $i\in I$. Fixons une famille $E$ et une issue $w\in G_E[a,b]$.

Pour un indice $i$ quelconque, considérons deux entiers naturels $u,v$ satisfaisant $1\leq u\leq s_i$ et $r_i\leq v$. Les hypothèses donnent séparément

$$
1\leq u\leq s_i\leq a.
$$

$$
b\leq r_i\leq v.
$$

Le couple $(u,v)$ intervient donc dans l'intersection qui définit $G_E[a,b]$. Il en résulte que $w\in E(u,v)$.

Comme ce raisonnement vaut pour tous les couples intervenant dans la définition de $G_E[s_i,r_i]$, nous obtenons $w\in G_E[s_i,r_i]$.

L'indice $i$ étant arbitraire, nous concluons que

$$
w\in\bigcap_{i\in I}G_E[s_i,r_i].
$$

Cette implication reste valable lorsque $\Omega$ est vide.

### 4.2. Nécessité

Supposons que l'inclusion simultanée soit vraie pour toute famille $E$. Raisonnons par contradiction et supposons qu'il existe un indice $j\in I$ tel que $a<s_j$ ou $r_j<b$.

Choisissons une issue $w\in\Omega$, ce qui est possible par hypothèse. Construisons une famille d'événements dont un seul élément est vide.

$$
E(u,v)=\begin{cases}
\varnothing & (u,v)=(s_j,r_j)\\
\Omega & (u,v)\neq(s_j,r_j)
\end{cases}
$$

Le couple $(s_j,r_j)$ ne satisfait pas simultanément les contraintes $s_j\leq a$ et $b\leq r_j$. Il ne figure donc pas parmi les couples intervenant dans l'intersection qui définit $G_E[a,b]$. Tous les événements de cette intersection sont égaux à $\Omega$.

Nous obtenons ainsi

$$
G_E[a,b]=\Omega.
$$

En revanche, le couple $(s_j,r_j)$ intervient dans la définition de $G_E[s_j,r_j]$, puisque $1\leq s_j$. L'un des termes de cette intersection est vide. Par conséquent,

$$
G_E[s_j,r_j]=\varnothing.
$$

L'issue $w$ appartient donc à l'événement commun et n'appartient pas à l'événement individuel d'indice $j$. Cette contradiction établit la nécessité des deux inégalités pour chaque indice.

### 4.3. Indépendance des deux conditions

Les deux conditions temporelles sont indispensables à l'inclusion universelle. Prenons $\Omega$ réduit à un élément et choisissons l'intervalle commun $[2,5]$.

Pour l'intervalle individuel $[3,6]$, la condition $5\leq 6$ est satisfaite, tandis que $3\leq 2$ est fausse. Prenons $E(3,6)=\varnothing$ et tous les autres événements égaux à $\Omega$. L'événement commun est alors égal à $\Omega$, tandis que $G_E[3,6]=\varnothing$.

Pour l'intervalle individuel $[1,4]$, la condition $1\leq 2$ est satisfaite, tandis que $5\leq 4$ est fausse. Prenons cette fois $E(1,4)=\varnothing$ et tous les autres événements égaux à $\Omega$. L'événement commun est encore égal à $\Omega$, tandis que $G_E[1,4]=\varnothing$.

Le premier exemple isole la nécessité de la condition sur la borne gauche. Le second isole celle de la condition sur la borne droite.

### 4.4. Cas limites et portée des quantificateurs

Lorsque $I=\varnothing$, l'intersection des événements individuels est égale à $\Omega$. L'inclusion et les conditions de couverture sont alors simultanément vraies, même si $\Omega$ est vide.

Lorsque $\Omega=\varnothing$, tous les événements sont vides. L'inclusion est automatiquement satisfaite, y compris en présence d'un intervalle individuel qui ne contient pas $[a,b]$. La non-vacuité de $\Omega$ intervient donc dans la preuve de nécessité.

Enfin, pour une famille fixée telle que $E(u,v)=\Omega$ pour tous les couples, toutes les inclusions sont vraies indépendamment des intervalles. La nécessité démontrée porte précisément sur l'inclusion universelle pour toutes les familles $E$. Elle ne caractérise pas nécessairement les événements réalisables dans un protocole particulier.

## 5. Application conditionnelle à la conservation des préfixes

Représentons une chaîne par une liste finie de blocs. Pour une chaîne $c$ de longueur $|c|$ et un entier naturel $k$, notons $P_k(c)$ la liste constituée de ses $\max(|c|-k,0)$ premiers blocs.

Une liste $x$ est un préfixe d'une liste $y$ lorsque les premiers éléments de $y$, pris dans leur ordre et en nombre égal à la longueur de $x$, constituent exactement $x$. La liste vide est un préfixe de toute liste.

Considérons deux prédicats abstraits. Le prédicat $A(w,t,c)$ exprime l'adoption honnête de la chaîne $c$ pendant la ronde $t$ de l'exécution $w$. Le prédicat $L(w,u,d)$ exprime la lecture d'une chaîne honnête $d$ à la frontière temporelle $u$ de cette même exécution.

Une paire d'observations est admissible pour l'indice $i$ lorsque les deux prédicats $A(w,t,c)$ et $L(w,u,d)$ sont satisfaits et que les instants vérifient

$$
t<r_i\leq u.
$$

La frontière $r_i$ est située après la ronde $r_i-1$. Cette convention inclut le cas $t=r_i-1$ et $u=r_i$. Elle exclut une adoption en ronde $r_i$ et une lecture à la frontière $r_i-1$. Elle reprend la convention temporelle exposée par Li et Guo, p. 6, après l'équation (6).

### 5.1. Hypothèses individuelles

Soit $q$ un nombre réel. Pour chaque indice $i\in I$, fixons une profondeur entière naturelle $k_i$. Conservons les hypothèses de validité et de couverture des intervalles et supposons que chaque profondeur satisfait

$$
k_i\geq 2q(r_i-s_i).
$$

Les profondeurs comptent des blocs. Les différences $r_i-s_i$ comptent des rondes. La comparaison numérique est effectuée dans les réels, sans arrondi intermédiaire.

**Hypothèse de permanence individuelle.** Pour chaque indice $i$ satisfaisant les conditions de validité et de profondeur, supposons que toute issue $w\in G_E[s_i,r_i]$ et toute paire d'observations admissible pour cet indice possèdent la propriété suivante. La liste $P_{k_i}(c)$ est un préfixe de $d$.

Cette propriété individuelle constitue une hypothèse explicite de la composition. Sa justification dans un modèle de consensus demande une démonstration distincte.

### 5.2. Corollaire de permanence simultanée

**Corollaire.** Sous les hypothèses précédentes, pour toute issue $w\in G_E[a,b]$, tout indice $i\in I$ et toute paire d'observations admissible pour cet indice, la liste $P_{k_i}(c)$ est un préfixe de $d$.

**Preuve analytique.** Fixons $w\in G_E[a,b]$. La suffisance du théorème de couverture donne, pour chaque indice $i$,

$$
w\in G_E[s_i,r_i].
$$

La condition de profondeur permet alors d'appliquer l'hypothèse individuelle à cette même issue $w$. La propriété de préfixe en résulte pour toutes les observations admissibles de l'indice considéré. Comme le raisonnement vaut pour chaque indice, la conclusion est simultanée.

La conservation de la même issue dans toutes les applications est essentielle. Elle permet de comparer les observations d'une seule exécution. La famille d'événements élémentaires $E$ est également commune à tous les indices.

### 5.3. Famille finie et profondeur commune

Pour une famille de $n$ intervalles et une profondeur entière naturelle commune $K$, le corollaire s'applique en prenant $k_i=K$ pour chaque indice.

Pour chaque entier naturel $i<n$, il faut conserver la condition individuelle

$$
K\geq 2q(r_i-s_i).
$$

Lorsque $n=0$, l'ensemble d'indices est vide et la conclusion est vraie par vacuité. Lorsque $n>0$, chaque observation admissible bénéficie de la propriété de préfixe à profondeur $K$ sous le même événement commun.

La couverture temporelle ne dispense donc pas de vérifier les seuils de profondeur propres à chaque intervalle.

## 6. Théorèmes formels vérifiés en Lean

La formalisation distingue la réindexation des événements, la caractérisation universelle de la couverture et la composition des propriétés individuelles de préfixe.

Sept théorèmes ont été contrôlés. Ils établissent respectivement l'équivalence des deux indexations, la construction d'une famille séparatrice, l'équivalence de couverture sur un espace non vide, les deux contre-exemples indépendants, le cas d'une famille vide et la conservation conditionnelle des préfixes.

La preuve formelle de suffisance réutilise la monotonie de l'événement favorable par inclusion des intervalles et le lemme `Set.subset_iInter_iff` de Mathlib. Ce dernier permet de passer des inclusions individuelles à une inclusion dans leur intersection indexée.

La spécialisation aux familles finies de profondeur commune est une instance de l'énoncé général. Elle conserve chaque condition individuelle de profondeur et couvre également la famille vide.

Les dépendances axiomatiques contrôlées se limitent à `propext`, `Classical.choice` et `Quot.sound`.

Le théorème formel de composition reçoit la permanence individuelle parmi ses hypothèses. Il établit que ces implications individuelles peuvent être appliquées simultanément sous l'événement commun lorsque les conditions de couverture et de profondeur sont satisfaites. La démonstration de la permanence individuelle dans le protocole reste extérieure à ce théorème.

## 7. Limites du transfert au consensus Bitcoin

Le théorème de couverture est un résultat ensembliste. Il ne fait intervenir ni distribution des exécutions, ni puissance de calcul des participants, ni hypothèse de synchronie. Les familles séparatrices utilisées dans la preuve de nécessité sont des constructions abstraites. Leur réalisation par les processus aléatoires d'un protocole de consensus n'est pas établie.

Le modèle de Li et Guo comporte notamment des hypothèses de synchronie, une fraction adverse $\beta<1/2$ et la condition $q\leq\xi/6$ donnée par l'équation (10), p. 7. Dans la composition formelle présentée ici, $q$ est un paramètre réel libre. La correspondance avec le paramètre de production de blocs du modèle publié reste à justifier.

Le théorème 22 de Li et Guo couvre déjà les observations futures considérées pour un départ fixé, sous leur événement favorable. La question supplémentaire traitée ici concerne la possibilité de partager un événement commun entre plusieurs départs.

Le lemme 12, équation (74), de Li et Guo fournit une borne probabiliste dans leur modèle. Cette borne demeure extérieure au présent résultat. La couverture ensembliste ne fournit à elle seule aucune estimation de la probabilité de permanence. Toute reprise de cette borne exige d'identifier les événements, les paramètres et la loi de probabilité correspondants.

La représentation des chaînes courtes demande également une attention particulière. La convention publiée p. 16 conserve le bloc de genèse, tandis que le retrait formalisé sur les listes produit la liste vide lorsque $k\geq |c|$. Une correspondance exacte exige de traiter explicitement cette différence et de justifier la présence d'une genèse commune.

Enfin, les prédicats d'adoption et de lecture ne garantissent pas l'existence d'observations admissibles. Leur réalisation par les états honnêtes du protocole, la représentation des chaînes longues et le traitement de la frontière temporelle initiale restent à établir.

Ces limites excluent toute conclusion de finalité absolue, toute certification générale du consensus Bitcoin et toute extrapolation empirique à partir du seul corollaire.

## 8. Conclusion

Sur un espace d'issues non vide, un événement favorable commun implique universellement tous les événements individuels exactement lorsque chaque intervalle individuel contient l'intervalle commun.

Cette caractérisation permet de composer des garanties individuelles de permanence sur une même exécution. Elle distingue trois obligations mathématiques qui doivent rester explicites dans toute application au consensus, à savoir la couverture des intervalles, le respect des profondeurs et la validité des implications individuelles de permanence.

La contribution établie concerne la première obligation et la composition conditionnelle des trois. Le transfert complet aux observations effectives du protocole demeure ouvert.

## Références

1. Jing Li et Dongning Guo, [*On Analysis of the Bitcoin and Prism Backbone Protocols*](https://arxiv.org/pdf/1907.05016v2), arXiv:1907.05016v2, 20 octobre 2019. Voir p. 6, définitions 1 et 2 et convention suivant (6), p. 7, équation (10), p. 12, définition 11 (73) et lemme 12 (74), p. 16, convention relative aux chaînes courtes, p. 17, définition 19 et théorème 22, et p. 18, suite de la démonstration.

2. The Mathlib Community, [*Mathlib, Data.Set.Lattice*](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Set/Lattice.lean#L268), lemme `Set.subset_iInter_iff`, ligne 268. Ce lemme caractérise l'inclusion dans une intersection indexée par les inclusions dans chacun de ses termes.

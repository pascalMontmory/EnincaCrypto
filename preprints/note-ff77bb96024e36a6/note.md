# Stabilité des préfixes lors de lectures simultanées

Une garantie de préfixe commun portant sur toutes les observations strictement ultérieures suffit-elle à garantir l’accord de deux mineurs honnêtes au même instant ? Dans le modèle déterministe fini étudié ici, la réponse est négative. Une condition supplémentaire de relecture exacte permet cependant de retrouver cet accord avant la dernière observation.

## Question et contexte scientifique

La stabilité des confirmations dans Bitcoin dépend notamment de la manière dont on compare les chaînes observées par les mineurs honnêtes après le retrait des blocs les plus récents. L’inclusion de l’instant initial dans cette comparaison constitue une obligation mathématique distincte.

Dans leur analyse des protocoles Bitcoin et Prism, Li et Guo définissent la permanence dès la ronde $r$. Leur théorème 22 considère des entiers $1\le s<r$, une profondeur $k\ge 2q(r-s)$ et l’événement $G[s,r]$. Le raisonnement par premier désaccord de leur démonstration choisit une ronde $r_2>r$ et fait intervenir la ronde $r_2-1$. Cette différence entre les quantificateurs motive l’étude séparée du cas simultané [1, p. 16–18, définition 19 et théorème 22].

## Hypothèses et notations

On fixe une exécution finie comportant $N$ mineurs et $H$ transitions. Les instants de lecture, appelés frontières, sont les entiers $1\le r\le H+1$. Les mineurs honnêtes partagent un même bloc de genèse et leur statut d’honnêteté reste constant. À la première frontière, leur chaîne se réduit à la genèse. À chaque transition, ils adoptent une chaîne ou conservent leur chaîne précédente. Aucune loi de production des blocs n’est imposée.

On note $L_r$ l’ensemble des chaînes entières observées par les mineurs honnêtes à la frontière $r$. Pour une chaîne $C$ de longueur $|C|$ et une profondeur naturelle $k$, on note $P_k(C)$ le préfixe constitué des premiers $\max(|C|-k,0)$ blocs. La relation $A\preceq B$ signifie que $A$ est un préfixe de $B$.

Lorsque $|C|\le k$, cette convention produit la liste vide. Li et Guo conservent la genèse dans ce cas [1, p. 16]. Avec une genèse commune, les deux conventions donnent la même réponse à la question de savoir si le préfixe obtenu est un préfixe d’une chaîne honnête entière. Les listes obtenues peuvent néanmoins différer.

## Trois propriétés de comparaison

Toutes les quantifications temporelles portent sur les frontières admissibles de l’exécution fixée.

La propriété stricte $S_k$ exige que le préfixe obtenu à partir de chaque chaîne observée soit un préfixe de toute chaîne honnête observée strictement plus tard.

$$
S_k\iff\forall r,u,\quad r<u\Rightarrow\forall C\in L_r,\ \forall D\in L_u,\quad P_k(C)\preceq D.
$$

La propriété simultanée $A_k(r)$ porte sur tous les couples ordonnés de chaînes observées à la même frontière.

$$
A_k(r)\iff\forall C,D\in L_r,\quad P_k(C)\preceq D.
$$

La propriété inclusive $I_k$ autorise également l’égalité des instants de lecture.

$$
I_k\iff\forall r,u,\quad r\le u\Rightarrow\forall C\in L_r,\ \forall D\in L_u,\quad P_k(C)\preceq D.
$$

## Contre-exemple à une frontière intérieure

Prenons $H=2$, $N=2$ et $k=1$. Les deux mineurs sont honnêtes et le bloc de genèse est $0$. Notons $C_r^{(0)}$ et $C_r^{(1)}$ les chaînes respectives des mineurs $0$ et $1$ à la frontière $r$.

À la première frontière, les deux mineurs détiennent uniquement la genèse.

$$
C_1^{(0)}=[0],\qquad C_1^{(1)}=[0].
$$

À la deuxième frontière, le mineur $0$ vient d’adopter la chaîne longue. Le mineur $1$ conserve sa chaîne initiale.

$$
C_2^{(0)}=[0,1,2],\qquad C_2^{(1)}=[0].
$$

À la troisième frontière, le mineur $1$ a adopté à son tour la chaîne longue. Le mineur $0$ a conservé la sienne.

$$
C_3^{(0)}=[0,1,2],\qquad C_3^{(1)}=[0,1,2].
$$

Cette exécution satisfait les conditions d’initialisation et de transition. Chaque chaîne individuelle évolue uniquement par extension.

### Preuve analytique

Pour les comparaisons de la frontière $1$ aux frontières $2$ et $3$, le retrait du dernier bloc de la chaîne initiale donne la liste vide, qui est préfixe de toute chaîne.

Pour les comparaisons de la frontière $2$ à la frontière $3$, les deux préfixes possibles sont $[0,1]$ et la liste vide. Tous deux sont préfixes de $[0,1,2]$, chaîne détenue par chacun des mineurs à la troisième frontière. La propriété $S_1$ est donc satisfaite.

À la frontière $2$, choisissons comme source $C=[0,1,2]$ et comme cible $D=[0]$. On obtient

$$
P_1(C)=[0,1].
$$

Si ce préfixe était un préfixe de $D$, sa longueur serait inférieure ou égale à celle de $D$. Il faudrait donc avoir $2\le 1$, ce qui est impossible. Ainsi,

$$
S_1\land\neg A_1(2).
$$

L’échec se produit avant la dernière frontière, alors que les deux mineurs fournissent effectivement une lecture ultérieure. La simple croissance des chaînes par extension ne suffit donc pas à établir l’implication recherchée.

## Comparaison avec une adoption antérieure

La même séparation subsiste lorsque la source est définie par son adoption historique. Supposons qu’un mineur honnête ait adopté une chaîne $C$ à une transition $t<r$. Cette chaîne est alors observée à la frontière $t+1$. Pour toute lecture cible à une frontière $u>r$, on dispose de

$$
t+1\le r<u.
$$

La propriété stricte appliquée aux frontières $t+1$ et $u$ fournit la comparaison requise, même si la chaîne adoptée a depuis été remplacée. Lorsque la source se réduit à la genèse, la comparaison découle directement de la genèse commune.

Dans le contre-exemple, la chaîne longue a été adoptée à $t=1$. La comparaison avec la chaîne courte à $r=u=2$ est donc admissible au sens historique. Elle échoue pour la même raison de longueur. La provenance de la source ne suffit pas à rétablir la comparaison simultanée.

## Condition suffisante de relecture exacte

À une frontière $r$, introduisons la propriété $R(r)$ selon laquelle chaque chaîne cible observée possède une lecture ultérieure identique dans la même exécution.

$$
R(r)\iff\forall D\in L_r,\ \exists v,\quad r<v\le H+1\land D\in L_v.
$$

La date $v$ et le mineur qui fournit cette nouvelle lecture peuvent dépendre de $D$. Aucune conservation continue de la chaîne par un mineur déterminé n’est exigée.

### Proposition

Pour toute profondeur naturelle $k$ et toute frontière admissible $r$,

$$
S_k\land R(r)\Rightarrow A_k(r).
$$

### Preuve analytique

Soient $C,D\in L_r$. Par $R(r)$, il existe une frontière $v>r$ à laquelle la chaîne $D$ est observée exactement. En appliquant $S_k$ à la source $C$ observée à $r$ et à la cible $D$ observée à $v$, on obtient $P_k(C)\preceq D$. Cette conclusion concerne bien la cible initiale, puisque la liste relue lui est identique.

Le même raisonnement s’applique à une source adoptée antérieurement. On conserve son adoption initiale et on déplace uniquement la lecture de la cible. La condition de relecture exacte est suffisante. Sa nécessité n’est pas établie par cette démonstration.

## La dernière frontière

À la frontière $H+1$, aucune lecture strictement ultérieure n’est possible. La condition $R(H+1)$ est donc satisfaite exactement lorsqu’il n’existe aucun mineur honnête.

Supposons désormais $S_k$ et la relecture exacte à toutes les frontières $1\le r<H+1$. Sous ces hypothèses, on a l’équivalence

$$
I_k\iff A_k(H+1).
$$

### Preuve analytique

La propriété inclusive implique immédiatement la comparaison simultanée terminale. Réciproquement, les couples vérifiant $r<u$ sont couverts par $S_k$. Les couples vérifiant $r=u<H+1$ sont couverts par la proposition de relecture. Le seul cas restant est $r=u=H+1$, précisément couvert par l’hypothèse terminale.

Pour montrer que cette dernière hypothèse ne découle pas des autres, tronquons le contre-exemple après sa première transition. On a alors $H=1$. La chaîne $[0]$ observée à la première frontière est relue à la deuxième par le second mineur. Toutes les comparaisons strictes et toutes les relectures intérieures sont satisfaites. Pourtant, la comparaison simultanée échoue à la deuxième frontière.

Si $H=0$, la frontière initiale est aussi la frontière terminale. Si $N=0$, aucune lecture honnête n’existe et les propriétés universelles de comparaison sont satisfaites par vacuité.

## Résultats formellement démontrés en Lean

Les dix théorèmes formalisés établissent les propriétés de comparaison dans le modèle fini décrit ci-dessus. La preuve du contre-exemple intérieur comprend la vérification des transitions, de toutes les comparaisons strictes, de l’existence de lectures ultérieures et de l’échec simultané. Elle couvre également la formulation par adoption historique.

Les résultats généraux établissent le transfert par relecture exacte, sa variante historique, la caractérisation de la relecture terminale et l’équivalence entre propriété inclusive et comparaison terminale sous les hypothèses indiquées. Une exécution tronquée démontre l’indépendance de cette dernière obligation.

La correspondance entre les exécutions du modèle fini et celles du protocole publié reste à établir. Elle ne figure pas parmi les conclusions formellement démontrées.

## Complément analytique fondé sur l’égalité des longueurs

Le lemme 13 de Li et Guo impose l’égalité des longueurs des chaînes honnêtes à une même ronde dans leur modèle [1, p. 13]. À la deuxième frontière du contre-exemple, les longueurs valent respectivement $3$ et $1$. Sous la correspondance directe entre ces lectures et celles du modèle publié, cette exécution est donc exclue.

Cette observation permet une autre déduction analytique. Supposons $S_k$, deux chaînes $C,D\in L_r$ de même longueur et l’existence d’une chaîne honnête $E\in L_v$ à une frontière $v>r$. La propriété stricte donne séparément

$$
P_k(C)\preceq E.
$$

$$
P_k(D)\preceq E.
$$

Comme $|C|=|D|$, les deux préfixes tronqués ont la même longueur. Deux préfixes de même longueur d’une même liste sont égaux. Il vient donc

$$
P_k(C)=P_k(D)\preceq D.
$$

Si ces hypothèses valent pour toutes les chaînes honnêtes d’une frontière intérieure, elles permettent d’y établir la comparaison simultanée sans imposer la relecture exacte de chaque cible.

Cette déduction est analytique. Elle ne fait pas partie des dix théorèmes Lean examinés. Elle exige une lecture future effective et laisse subsister la question de la dernière frontière.

## Portée et limites

Le contre-exemple réfute une implication déterministe dans un modèle fini qui autorise des transitions sans loi de production des blocs. Il ne réfute ni le théorème 22 de Li et Guo ni la sécurité du consensus Bitcoin.

Le transfert au modèle publié exige encore de justifier la correspondance des instants de lecture, des chaînes, des hypothèses de synchronie et de production, de la profondeur et de l’événement probabiliste considéré. L’égalité des longueurs apporte une information supplémentaire pertinente pour cette comparaison.

Aucune estimation de probabilité de réorganisation, aucune garantie de finalité absolue et aucune validation d’une implémentation de Bitcoin ne découlent de ces résultats.

## Référence

[1] Jing Li et Dongning Guo, On Analysis of the Bitcoin and Prism Backbone Protocols, [arXiv:1907.05016v2](https://arxiv.org/pdf/1907.05016v2), 22 octobre 2019. Voir le [lemme 13, p. 13](https://arxiv.org/pdf/1907.05016v2#page=13), la [convention de troncature, p. 16](https://arxiv.org/pdf/1907.05016v2#page=16), la [définition 19 et le théorème 22, p. 17](https://arxiv.org/pdf/1907.05016v2#page=17), ainsi que la [suite de la démonstration et la figure 5, p. 18](https://arxiv.org/pdf/1907.05016v2#page=18).

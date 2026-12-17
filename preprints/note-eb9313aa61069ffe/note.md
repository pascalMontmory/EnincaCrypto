# Préfixe commun et conservation du bloc de genèse

## Résumé

Dans les modèles de consensus par preuve de travail, la propriété de préfixe commun compare deux chaînes après retrait de blocs récents de la première. Lorsque le nombre de blocs à retirer atteint la longueur de cette chaîne, deux conventions sont possibles. La première produit la liste vide. La seconde conserve le bloc de genèse.

Nous démontrons que ces conventions donnent des relations de préfixe équivalentes lorsque les deux chaînes commencent par le même bloc et que la chaîne cible reste entière. Cette équivalence s'étend aux observations honnêtes ordonnées dans le temps. Un contre-exemple délimite la portée de l'hypothèse de genèse commune.

## 1. Définitions et hypothèses

Soit $B$ un ensemble de blocs. Une chaîne est représentée par une liste finie de blocs. On note $|C|$ la longueur de la chaîne $C$, $[]$ la liste vide, $[g]$ la liste contenant uniquement le bloc $g$ et $U ++ V$ la concaténation de deux listes.

La relation $U \preceq V$ signifie que $U$ est un préfixe de $V$. Elle est définie par l'existence d'une liste $W$ telle que

$$V=U ++ W.$$

Pour tout entier naturel $m$, on note $T_m(C)$ la liste des $m$ premiers blocs de $C$. Si $m$ dépasse la longueur de la chaîne, cette opération conserve la chaîne entière.

Fixons une profondeur $k \geq 0$ entière. La première convention retire les $k$ derniers blocs, dans la limite de la longueur disponible.

$$P_k(C)=T_{\max(|C|-k,0)}(C).$$

La seconde convention conserve le premier bloc lorsque la longueur de la chaîne est inférieure ou égale à la profondeur de retrait.

$$G_k(C)=\begin{cases}T_1(C)&\text{si }|C|\leq k,\\P_k(C)&\text{si }|C|>k.\end{cases}$$

Les chaînes admissibles sont non vides. Leur longueur inclut le bloc de genèse. La profondeur et la longueur comptent des blocs. Seule la chaîne source subit le retrait.

Li et Guo [1] indexent le bloc de genèse à partir de zéro, page 15, et précisent la convention applicable aux chaînes courtes à la dernière ligne de la page 16. La définition retenue ici pour les chaînes de longueur supérieure à $k$ appartient au modèle local.

## 2. Équivalence pour deux chaînes

**Proposition 1.** Soient $g$ un bloc et $U,V$ deux listes finies. Considérons les chaînes $C=[g] ++ U$ et $D=[g] ++ V$. Pour toute profondeur naturelle $k$, on a

$$P_k(C)\preceq D\iff G_k(C)\preceq D.$$

### Preuve analytique

**Premier cas.** Supposons $|C|\leq k$. Le retrait selon la première convention donne $P_k(C)=[]$. La chaîne étant non vide et commençant par $g$, la seconde convention donne $G_k(C)=[g]$.

La chaîne cible admet les deux décompositions

$$D=[] ++ D=[g] ++ V.$$

Les suffixes $D$ et $V$ sont les témoins respectifs des deux relations de préfixe. Les deux propositions sont donc vraies.

**Second cas.** Supposons $|C|>k$. Par définition, $G_k(C)=P_k(C)$. Les deux relations de préfixe coïncident immédiatement.

Ces deux cas établissent l'équivalence. Dans le premier cas, les listes obtenues restent distinctes. Le résultat concerne la valeur de vérité des relations de préfixe devant une même cible entière.

## 3. Observations ordonnées dans le temps

Considérons une trace finie comportant $H$ rondes et $N$ observateurs. Les entiers $H$ et $N$ peuvent être nuls. On note $C_{r,i}$ la chaîne de l'observateur $i$ à la ronde $r$ et $A(r,i)$ la proposition selon laquelle cet observateur est honnête à cette ronde.

**Hypothèse de genèse commune.** Il existe un bloc fixe $g$ tel que chaque observation honnête possède une chaîne de la forme

$$C_{r,i}=[g] ++ U_{r,i}.$$

Les listes $U_{r,i}$ peuvent varier avec la ronde et l'observateur. Le bloc $g$ reste identique pour toutes les observations honnêtes.

Pour une opération de retrait $F_k$, notons $Q(F_k)$ la propriété suivante. Pour toutes les rondes $r\leq s$ et tous les observateurs $i,j$ satisfaisant $A(r,i)$ et $A(s,j)$, on exige

$$F_k(C_{r,i})\preceq C_{s,j}.$$

**Proposition 2.** Sous l'hypothèse de genèse commune, les deux propriétés ordonnées sont équivalentes.

$$Q(P_k)\iff Q(G_k).$$

### Preuve analytique

Fixons deux rondes $r\leq s$ et deux observateurs honnêtes aux rondes correspondantes. L'hypothèse de genèse commune fournit deux listes $U$ et $V$ telles que

$$C_{r,i}=[g] ++ U,$$

$$C_{s,j}=[g] ++ V.$$

La proposition 1 permet de remplacer, dans les deux sens, la relation utilisant $P_k$ par celle utilisant $G_k$. Les indices, leur ordre et les deux conditions d'honnêteté restent inchangés.

La quantification universelle sur ces mêmes observations établit l'équivalence annoncée. L'ordre large $r\leq s$ inclut les observations simultanées. La preuve ne suppose aucune règle particulière d'évolution des chaînes.

## 4. Contre-exemple sans genèse commune

**Proposition 3.** Si l'ensemble des blocs contient deux éléments distincts, l'équivalence des relations de préfixe ne s'étend pas à toutes les paires de chaînes non vides.

### Preuve analytique

Prenons deux blocs $a\neq b$, une profondeur $k=1$ et les chaînes $C=[a]$ et $D=[b]$. Les deux conventions donnent

$$P_1([a])=[],\qquad G_1([a])=[a].$$

La liste vide est un préfixe de $[b]$. En revanche, la relation $[a]\preceq[b]$ imposerait l'égalité des deux premiers blocs, en contradiction avec $a\neq b$.

### Contre-exemple sur deux rondes

Considérons un unique observateur, honnête aux deux rondes, dont les chaînes successives sont $[0]$ et $[1]$. Fixons $k=1$.

La première convention produit toujours la liste vide. Toutes les comparaisons ordonnées réussissent, y compris les comparaisons simultanées.

La seconde convention conserve chaque premier bloc. La comparaison de la première ronde à la seconde exige alors $[0]\preceq[1]$, ce qui est faux. Cette trace vérifie donc

$$Q(P_1)\land\neg Q(G_1).$$

Ce contre-exemple montre que la suppression générale de l'hypothèse de genèse commune invalide le résultat. Il laisse ouverte la possibilité d'une équivalence sur certaines traces particulières dépourvues de genèse commune. Il ne représente pas une exécution valide de Bitcoin.

## 5. Cas limites

**Profondeur nulle.** Pour $k=0$, les deux conventions conservent intégralement toute chaîne admissible.

**Longueur égale à la profondeur.** Pour $|C|=k$, la première convention donne la liste vide et la seconde conserve le bloc de genèse. La proposition 1 couvre cette frontière.

**Premier bloc restant.** Pour $|C|=k+1$, les deux conventions donnent exactement $[g]$.

**Absence d'observations.** Si $H=0$, si $N=0$ ou si aucune observation n'est honnête, aucune paire admissible ne requiert de comparaison. Les deux propriétés universelles sont vraies par vacuité.

Les indices temporels comptent des rondes. Aucune hypothèse reliant la durée physique d'une ronde au nombre de blocs produits n'intervient dans ces démonstrations.

## 6. Théorèmes formels en Lean

Les quatre théorèmes suivants ont été vérifiés par le noyau Lean dans le module `EnincaCrypto.Genesis` [4].

**Équivalence locale.** Le théorème `genesis_prefix_iff` formalise la proposition 1 pour deux listes ayant le même premier bloc et une cible entière.

**Équivalence ordonnée.** Le théorème `ordered_genesis_iff` formalise la proposition 2. Le bloc de genèse est fixé avant la quantification sur les observations honnêtes.

**Séparation locale.** Le théorème `distinct_genesis` établit le contre-exemple de la proposition 3 pour deux blocs distincts.

**Séparation ordonnée.** Le théorème `ordered_genesis_separation` construit une trace de deux rondes avec un observateur toujours honnête. Cette trace satisfait la propriété utilisant le retrait vide et réfute celle conservant la genèse.

La preuve formelle du cas court utilise `prune_short`, la propriété de préfixe de la liste vide et une décomposition explicite de la cible. La preuve de séparation utilise `List.cons_prefix_iff`, qui impose l'égalité des premiers éléments de deux listes non vides en relation de préfixe.

Les deux théorèmes d'équivalence dépendent de `Classical.choice`, `propext` et `Quot.sound`. Les deux théorèmes de séparation dépendent uniquement de `propext`.

La vérification formelle établit les énoncés sous leurs hypothèses et selon les définitions du modèle. La fidélité de la représentation aux publications de référence demande une justification distincte.

## 7. Portée pour Bitcoin

La propriété de préfixe commun intervient dans l'étude de la stabilité des confirmations. Les travaux de Nakamoto [2] et de Garay, Kiayias et Leonardos [3] fournissent le contexte de cette question.

Dans le modèle abstrait, le théorème `ordered_persists` utilise comme prémisse la propriété de préfixe ordonné définie avec $P_k$. Sous l'hypothèse de genèse commune, la proposition 2 permet de fournir cette prémisse à partir de $Q(G_k)$. Les conditions relatives aux signalements, aux lectures et aux positions des transactions restent celles du théorème de permanence.

### Comparaison avec Li et Guo

La définition 19 et le théorème 22 de Li et Guo [1], page 17, portent sur une permanence conditionnelle. La démonstration se poursuit page 18.

Dans les notations des auteurs, le théorème 22 suppose notamment

$$1\leq s<r,\qquad k\geq 2q(r-s).$$

Il fait également intervenir l'événement $G[s,r]$ et une chaîne honnête adoptée au plus tard à la ronde $r$. La notation $G[s,r]$ désigne ici l'événement de la publication, distinct de l'opération locale de retrait $G_k$.

Pour un départ fixé, ce théorème couvre les observations futures relevant de ses hypothèses. Le passage à plusieurs départs exige de justifier leur couverture sur une même exécution.

### Limites du transfert

Une application complète à Bitcoin exige encore de justifier la représentation des chaînes longues, la correspondance des instants d'adoption et de lecture, ainsi que l'interprétation des signalements et des positions de transactions.

Il faut également identifier les événements probabilistes communs, le modèle de réseau, les hypothèses de synchronie, la puissance honnête et l'horizon considéré. Une borne valable à un instant fixé ne fournit pas automatiquement une borne uniforme sur toutes les observations.

Le résultat démontré est un corollaire déterministe sur les relations de préfixe. Il ne fournit aucune probabilité de défaillance, aucune garantie de finalité absolue et aucune certification de la sécurité du réseau Bitcoin déployé.

## 8. Références

**[1]** Li et Guo. [arXiv:1907.05016v2](https://arxiv.org/pdf/1907.05016v2), version 2. Page 15, indexation de la genèse dans la preuve du théorème 18. Page 16, dernière ligne, convention applicable aux chaînes courtes. Page 17, définition 19 et théorème 22. Page 18, suite de la démonstration.

**[2]** Satoshi Nakamoto. [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), 2008, sections 4 et 11. Preuve de travail et analyse probabiliste des confirmations.

**[3]** Juan Garay, Aggelos Kiayias et Nikos Leonardos. [The Bitcoin Backbone Protocol: Analysis and Applications](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, définition 2, théorème 1, définition 5 et lemme 5. Propriétés de préfixe commun et de permanence.

**[4]** EnincaCrypto. Formalisation Lean, modules `EnincaCrypto.Prefix` et `EnincaCrypto.Genesis`. Définitions `prune`, `pruneGenesis`, `OrderedPrefix` et `OrderedGenesis`. Théorèmes `prune_short`, `ordered_persists`, `genesis_prefix_iff`, `ordered_genesis_iff`, `distinct_genesis` et `ordered_genesis_separation`.

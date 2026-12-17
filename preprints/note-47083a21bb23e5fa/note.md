# Stabilité des confirmations Bitcoin sur un horizon fini

Une transaction observée dans un bloc suffisamment profond conservera-t-elle sa position lors des observations ultérieures ? Pour répondre à cette question, il faut distinguer trois propriétés. Les observateurs peuvent s’accorder à une ronde donnée, les chaînes peuvent conserver leurs préfixes au fil des rondes et les transactions peuvent conserver leur position dans le registre.

Cette note établit les relations entre ces propriétés dans un modèle abstrait d’observations finies. Elle examine ensuite les conditions nécessaires pour appliquer les garanties publiées sur le consensus Bitcoin.

## 1. Hypothèses et définitions

Fixons trois entiers naturels $k$, $H$ et $N$, représentant respectivement la profondeur considérée, le nombre de rondes et le nombre d’observateurs. Chaque observation associe une chaîne finie de blocs à un observateur et à une ronde. On distingue les observations honnêtes et, parmi elles, celles qui donnent lieu à un signalement.

Pour une chaîne $C$ de longueur $L$, désignons par $P_k(C)$ la chaîne obtenue en supprimant ses $k$ derniers blocs. Sa longueur vaut $L-k$ lorsque $L>k$ et zéro dans les autres cas. Notons $C\preceq D$ la relation indiquant que $C$ est un préfixe de $D$.

L’accord à une ronde exige que, pour toutes les chaînes honnêtes $C$ et $D$ observées à cette ronde, on ait simultanément

$$P_k(C)\preceq D,\qquad P_k(D)\preceq C.$$

La propriété de préfixe ordonné exige que, pour toute chaîne honnête $C$ observée à une ronde $r$ et toute chaîne honnête $D$ observée à une ronde $s$ telle que $r\leq s$, on ait

$$P_k(C)\preceq D.$$

Pour définir la persistance locale, fixons une fonction déterministe qui associe à chaque bloc une liste ordonnée de transactions. Les indices des blocs et des transactions commencent à zéro. Lorsque deux observations honnêtes donnent lieu à un signalement, toute transaction suffisamment profonde dans la première doit apparaître à la même position dans la seconde, si celle-ci intervient à la même ronde ou ultérieurement.

Pour un bloc d’indice valide $a$ dans une chaîne de longueur $L$, la distance à la fin vaut $L-1-a$. Une profondeur strictement supérieure à $k$ correspond donc à la condition

$$a+k+1<L.$$

Lorsque $a+k+1=L$, le bloc survit à la suppression des $k$ derniers blocs, mais sa distance à la fin vaut exactement $k$. La condition de persistance locale ne porte pas sur ce bloc.

## 2. Du préfixe ordonné à la persistance

Deux théorèmes vérifiés en Lean établissent que le préfixe ordonné implique l’accord à chaque ronde et la persistance locale pour toute fonction de lecture déterministe fixe.

Pour démontrer la première implication, choisissons $r=s$ dans la définition du préfixe ordonné. En permutant les deux observateurs, on obtient les deux relations de préfixe exigées pour l’accord à cette ronde.

Pour démontrer la seconde, considérons une transaction de rang interne $b$ dans un bloc d’indice $a$ satisfaisant $a+k+1<L$. Cette inégalité entraîne $a<L-k$. Le bloc appartient donc au préfixe conservé. Comme ce préfixe est également celui de la chaîne ultérieure, le bloc d’indice $a$ y est identique. La fonction de lecture lui associe la même liste de transactions. La transaction de rang $b$ conserve ainsi sa position $(a,b)$.

Un contre-exemple vérifié en Lean montre que la réciproque échoue, même lorsque l’accord et la persistance locale sont réunis. Prenons $k=1$, deux rondes et un seul observateur honnête qui signale systématiquement sa chaîne. Considérons les observations successives

$$C=[0,0,0],\qquad D=[0,1,1].$$

Chaque bloc $z$ contient la seule transaction $z$. L’accord est satisfait à chaque ronde puisqu’il n’y a qu’un observateur. Seul le premier bloc se trouve à une distance strictement supérieure à $1$ de la fin. Il reste inchangé, ce qui assure la persistance locale.

Pourtant, $P_1(C)=[0,0]$, tandis que les deux premiers blocs de $D$ sont $[0,1]$. Le préfixe ordonné échoue.

Ce contre-exemple concerne des observations abstraites. La possibilité d’une telle transition dans une exécution valide du protocole Bitcoin reste à établir.

## 3. D’une garantie ponctuelle à une garantie simultanée

Soit $F_r$ l’événement d’échec de l’accord entre observateurs honnêtes à la ronde $r$. Supposons que toutes les observations soient définies sur un même espace d’exécutions, muni d’une mesure extérieure normalisée $M$. Pour chaque ronde $r$, supposons que $M(F_r)\leq e_r$.

Désignons par $F$ l’événement selon lequel l’accord échoue à au moins une ronde, et par $S$ la somme des bornes individuelles.

$$F=\bigcup_{0\leq r<H}F_r,\qquad S=\sum_{0\leq r<H}e_r.$$

Pour $H=0$, la réunion est vide et la somme vaut zéro.

Le théorème formel de réunion finie donne

$$M(F)\leq\min(1,S).$$

La preuve utilise la sous-additivité finie, qui majore la mesure extérieure de la réunion par la somme des mesures extérieures des événements $F_r$. Les hypothèses individuelles majorent cette somme par $S$. La monotonie et la normalisation donnent également la borne $1$. Aucune hypothèse d’indépendance n’intervient.

Lorsque chaque borne individuelle est majorée par une même valeur $e$, on obtient $M(F)\leq\min(1,He)$. Pour interpréter ces expressions comme des probabilités, il faut disposer d’une loi de probabilité commune et établir la mesurabilité des événements concernés.

Un calcul exact vérifié en Lean illustre la perte possible. Sur un espace à deux issues équiprobables, considérons les événements complémentaires constitués chacun d’une seule issue. Leurs probabilités individuelles valent $1/2$ et celle de leur réunion vaut $1$. Une borne ponctuelle peut donc perdre sa validité lorsque l’on exige simultanément plusieurs garanties.

Même si l’accord est obtenu simultanément à toutes les rondes, le contre-exemple de la section 2 montre que la conservation des préfixes entre les rondes exige une justification supplémentaire.

## 4. Quand un événement commun suffit

Supposons qu’un événement $G$ garantisse le préfixe ordonné pour toutes les observations honnêtes retenues dans une même exécution. Désignons par $A$ l’accord à toutes les rondes et par $P$ la persistance locale. Soit $B$ l’événement selon lequel au moins une de ces deux propriétés échoue.

Le théorème formel relatif à un événement commun établit la borne

$$M(B)\leq M(G^c).$$

En effet, d’après la section 2, toute exécution appartenant à $G$ satisfait simultanément $A$ et $P$. On a donc

$$G\subseteq A\cap P,\qquad B=(A\cap P)^c\subseteq G^c.$$

La monotonie de la mesure extérieure donne la borne annoncée.

Cette implication permet de conserver la borne d’échec d’un événement qui couvre déjà toutes les observations requises. Pour appliquer ce raisonnement à un protocole, il reste à identifier un tel événement et à démontrer qu’il fournit effectivement la propriété de préfixe ordonné recherchée.

## 5. Portée des résultats de Garay, Kiayias et Leonardos

Dans [The Bitcoin Backbone Protocol: Analysis and Applications, EUROCRYPT 2015](https://doi.org/10.1007/978-3-662-46803-6_10), Garay, Kiayias et Leonardos étudient un modèle synchrone avec oracle aléatoire. La définition 2, p. 297, précise la propriété de préfixe commun. Le théorème 1, p. 300, considère l’ensemble des parties honnêtes à une ronde fixée.

Le modèle comporte $n$ parties, dont $t$ corruptibles, avec $q$ requêtes par ronde et une probabilité de succès $p$ par requête. Les paramètres des auteurs satisfont les relations

$$\alpha=pq(n-t),\qquad \beta=pqt,$$

$$\gamma=\alpha-\alpha^2,\qquad f=\alpha+\beta.$$

Les hypothèses pertinentes comprennent les conditions suivantes, données aux pages 298 et 300.

$$f<1,\qquad 0<\delta<1,\qquad \lambda\geq1,$$

$$\gamma\geq(1+\delta)\lambda\beta,\qquad \lambda^2-f\lambda-1\geq0.$$

L’analyse de sécurité exige également un temps total polynomial en fonction du paramètre de sécurité $\kappa$, comme le précise la page 296. La finitude de l’horizon ne suffit pas à garantir cette condition.

En notant $Q$ le nombre total de requêtes, il faut conserver l’hypothèse relative aux entrées distinctes de l’oracle et le terme exceptionnel associé aux nonces, majoré par $Q^2 2^{-\kappa}$ dans l’analyse applicable.

Le théorème 1 publié annonce une borne d’échec exponentiellement décroissante en fonction de $\delta^3k$, sous les conditions du modèle. Il couvre déjà toutes les paires honnêtes de la ronde considérée.

Sous une même loi d’exécution et avec des bornes applicables aux rondes retenues, la section 3 permet de majorer l’échec de l’accord simultané sur l’horizon. Aucun facteur supplémentaire lié au nombre de paires honnêtes n’est nécessaire.

Cette conséquence analytique laisse ouverte la conservation des préfixes entre les rondes. Une évaluation numérique de la sécurité demanderait en outre de justifier les constantes de la borne exponentielle et leur uniformité sur le domaine considéré.

La définition 5 et le lemme 5, p. 303, traitent directement de la persistance des transactions. Une transaction signalée à une distance strictement supérieure à $k$ doit être restituée à la même position par toute partie honnête dès la ronde concernée et lors des lectures ultérieures prévues par la définition.

Le lemme annonce une probabilité d’échec de la persistance exponentiellement décroissante en fonction de $\delta^3k$. Les restitutions futures figurent déjà dans cette propriété. Sa restriction à un horizon fini ne justifie donc aucune nouvelle sommation sur ces restitutions.

La persistance locale de la section 1 suppose deux signalements. Si le second manque, l’implication est satisfaite sans garantir qu’une demande de lecture ait reçu une réponse.

Pour rejoindre la propriété publiée, il reste à établir que chaque demande admissible produit une restitution valide et que la lecture conserve exactement l’ordre des transactions dans chaque bloc. La représentation du registre et les règles de restitution sont décrites dans l’algorithme 4, p. 297, et au paragraphe 5.1, pp. 301–303.

## 6. Un événement commun pour plusieurs observations chez Li et Guo

Dans leur [article, version 2, arXiv:1907.05016](https://arxiv.org/abs/1907.05016v2), Li et Guo étudient un modèle synchrone avec production binomiale stationnaire et indépendance temporelle. Les puissances de calcul sont égales ou décomposées en unités égales. Les paramètres de cet article ont leur propre signification.

Les pages 5–7, équations (1)–(5) et (10), ainsi que la page 9, équation (39), donnent notamment les relations suivantes.

$$\beta=\frac{t}{n}<\frac12,\qquad 0<p<1,$$

$$q=1-(1-p)^{n-t},\qquad \xi=\frac{1-2\beta}{1-\beta},$$

$$q\leq\frac{\xi}{6},\qquad \eta=\frac{\xi^2q}{180}.$$

Pour deux entiers positifs $s$ et $r$ tels que $s<r$, la définition 11, équation (73), p. 12, introduit un événement $G[s,r]$. Celui-ci exige que tous les événements $E[u,v]$ de la définition publiée soient réalisés lorsque $1\leq u\leq s$ et $v\geq r$.

La réindexation se justifie analytiquement. Les décalages de la définition publiée sont des entiers $m$ et $n$ avec $0\leq m<s$ et $n\geq0$. En posant $u=s-m$ et $v=r+n$, on retrouve exactement les indices précédents. Réciproquement, tout couple admissible donne $m=s-u$ et $n=v-r$. Ainsi,

$$G[s,r]=\bigcap_{1\leq u\leq s}\ \bigcap_{v\geq r} E[u,v].$$

L’indice $v$ reste sans borne supérieure, même lorsque les observations retenues sont en nombre fini.

Le lemme 12, équation (74), pp. 12–13, donne la borne publiée

$$\Pr(G[s,r])>1-5\eta^{-2}e^{-\eta(r-s)}.$$

Les définitions 19 et 20 et le théorème 22, pp. 16–18, établissent une propriété de conservation du préfixe sous $G[s,r]$ lorsque $k\geq2q(r-s)$, pour une chaîne honnête adoptée au plus tard à la fin de la ronde $r-1$. Les observations futures couvertes par ce théorème relèvent du même événement.

La convention temporelle des pages 5–6 est importante pour appliquer ce résultat. À la frontière $r$, les rondes achevées vont jusqu’à $r-1$. Une observation prise après traitement de la ronde $i$ correspond donc à la frontière $r=i+1$. À la frontière $r=1$, aucun entier positif $s$ ne satisfait $s<r$.

Une autre différence concerne les chaînes de longueur au plus égale à $k$. Li et Guo conservent le bloc de genèse, p. 16. Dans le modèle formel présenté ici, la suppression donne la liste vide. Celle-ci est préfixe de toute liste. Le résultat formel correspondant ne garantit donc aucune identité des blocs de genèse.

### 6.1. Inclusion des événements

Le théorème vérifié en Lean porte sur deux intervalles $[s,r]$ et $[a,b]$ satisfaisant

$$1\leq s\leq a<b\leq r.$$

Sous ces hypothèses, on a

$$G[a,b]\subseteq G[s,r].$$

Pour le démontrer, observons que tout indice $u$ compris entre $1$ et $s$ est également compris entre $1$ et $a$. Tout indice $v$ au moins égal à $r$ est également au moins égal à $b$. Toutes les conditions imposées par $G[s,r]$ figurent donc parmi celles de $G[a,b]$.

### 6.2. Conséquence analytique pour une famille de départs

Considérons une famille d’intervalles $[s_i,r_i]$ contenant tous un même intervalle $[a,b]$ de longueur strictement positive. Supposons que, pour chaque départ $i$, les conditions suivantes soient satisfaites.

$$1\leq s_i\leq a<b\leq r_i,\qquad k\geq2q(r_i-s_i).$$

L’inclusion précédente montre que $G[a,b]$ entraîne simultanément tous les événements $G[s_i,r_i]$. Sous les autres hypothèses du théorème 22, chacune des conclusions individuelles correspondantes est alors disponible sur ce même événement.

Si ces conclusions couvrent effectivement toutes les observations requises, l’événement d’échec $F$ de leur conjonction satisfait

$$\Pr(F)<5\eta^{-2}e^{-\eta(b-a)}.$$

Pour établir cette conséquence analytique, remarquons que chaque conclusion individuelle est vraie sur $G[a,b]$. Leur conjonction y est donc vraie. Tout échec appartient au complémentaire de cet événement commun. Le lemme 12, appliqué à $[a,b]$, fournit alors

$$\Pr(F)\leq1-\Pr(G[a,b])<5\eta^{-2}e^{-\eta(b-a)}.$$

Cette déduction ne comporte aucun facteur supplémentaire lié au nombre de départs ou d’observations futures ainsi couverts. Elle reste conditionnée à la vérification des hypothèses individuelles et à la correspondance entre les observations et les conclusions du théorème publié.

Le seuil de profondeur doit être vérifié pour chaque intervalle. Une profondeur satisfaisant seulement $k\geq2q(b-a)$ peut être insuffisante lorsque certains intervalles sont plus longs. Des intervalles décalés de même longueur peuvent également ne posséder aucun intervalle commun de longueur positive. Dans ce cas, cet argument ne donne pas une garantie unique pour toute la famille.

Il faut encore vérifier que les instants d’adoption et de lecture correspondent aux observations formalisées, notamment lorsque deux observateurs sont considérés au même indice temporel.

## 7. Périmètre de la vérification formelle

Les huit résultats vérifiés en Lean portent sur la suppression des blocs dans les chaînes courtes, les deux implications issues du préfixe ordonné, le contre-exemple séparant les propriétés, la borne de réunion sur les rondes, la borne issue d’un événement commun, l’inclusion des événements définis par intervalles et le calcul exact du contre-exemple probabiliste à deux issues.

La réindexation de l’équation (73) et la déduction d’une borne commune pour plusieurs départs constituent ici des arguments analytiques. La vérification formelle de l’inclusion entre événements fournit une étape de ce raisonnement.

Les démonstrations probabilistes des publications citées constituent des résultats externes. Leur application aux observations du modèle abstrait demande encore de justifier la loi des exécutions, la mesurabilité des événements, les conventions de profondeur, les instants de lecture, la validité des réponses et la couverture de chaque départ admissible.

Lorsque $H=0$ ou $N=0$, certaines propriétés universelles sont satisfaites par vacuité. Lorsque la chaîne est trop courte ou qu’un signalement manque, la persistance locale peut également être satisfaite sans qu’une transaction suffisamment profonde ait effectivement été restituée.

La version longue datée du 11 juin 2020 de l’article de Garay, Kiayias et Leonardos est exclue de cette analyse, faute d’authentification de l’exemplaire considéré.

## Conclusion

Une garantie obtenue séparément à chaque ronde peut nécessiter une sommation des probabilités d’échec. Un événement commun qui implique déjà toutes les propriétés recherchées permet de conserver sa propre borne d’échec. Le choix du raisonnement dépend des quantificateurs de l’énoncé et de la couverture effective des observations.

Pour les confirmations Bitcoin, les résultats formels établissent des implications précises entre propriétés abstraites. Le transfert complet aux lectures du protocole demeure ouvert. Aucune finalité absolue des transactions ni certification de la sécurité du réseau Bitcoin déployé n’en découle.

## Références

1. Satoshi Nakamoto, [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), 2008, sections 4 et 11. Contexte de la preuve de travail et du calcul des confirmations.

2. Juan Garay, Aggelos Kiayias et Nikos Leonardos, [The Bitcoin Backbone Protocol: Analysis and Applications](https://doi.org/10.1007/978-3-662-46803-6_10), EUROCRYPT 2015, pp. 281–310. Passages utilisés aux pp. 292, 296–298 et 300–304, algorithme 4, définition 2, théorème 1, définition 5 et lemme 5.

3. Li et Guo, [arXiv:1907.05016v2, texte intégral](https://arxiv.org/pdf/1907.05016v2), pp. 5–7, 9, 12–13 et 16–18, équations (1)–(5), (10), (39), (73) et (74), définition 11, lemme 12, définitions 19–20 et théorème 22.

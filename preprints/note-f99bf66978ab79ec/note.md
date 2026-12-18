# La stabilité future des chaînes implique-t-elle leur accord simultané ?

Une propriété de stabilité affirme qu'après le retrait des $k$ derniers blocs d'une chaîne honnête, le préfixe obtenu est un préfixe de toute chaîne honnête observée ultérieurement. Si les observations considérées sont strictement postérieures à l'observation initiale, cette propriété suffit-elle à garantir également l'accord au même instant ?

Dans le modèle déterministe étudié ici, la réponse est négative. Un contre-exemple à deux mineurs honnêtes suffit, même lorsqu'une observation ultérieure existe effectivement. Une hypothèse supplémentaire de relecture exacte permet toutefois de retrouver l'accord simultané aux frontières intérieures.

## Hypothèses et conventions

Fixons une exécution, un horizon de $H$ rondes, une population de $N$ mineurs et une profondeur $k$. Ces trois paramètres sont des entiers naturels, éventuellement nuls. Les observations ont lieu aux frontières $1\leq r\leq H+1$. La frontière $r$ précède la ronde $r$ lorsque celle-ci existe et suit la ronde $r-1$ lorsque $r>1$.

L'ensemble des mineurs honnêtes est fixe. Leurs chaînes commencent par un même bloc de genèse et se réduisent à ce bloc à la frontière initiale. À chaque ronde, un mineur honnête adopte une chaîne ou conserve sa chaîne précédente. Le modèle ne prescrit aucune loi de production des blocs.

Notons $R_r$ l'ensemble des chaînes lues par les mineurs honnêtes à la frontière $r$. Pour une chaîne $c$ de longueur $|c|$, genèse comprise, notons $P_k(c)$ son préfixe de longueur $\max(|c|-k,0)$. La relation $a\preceq b$ signifie que $a$ est un préfixe de $b$.

La **stabilité strictement future** exige que, pour toutes les frontières admissibles $r<u$, toute chaîne $c\in R_r$ et toute chaîne $d\in R_u$ vérifient

$$P_k(c)\preceq d.$$

L'**accord simultané** à la frontière $r$ exige la même relation pour toute paire ordonnée de chaînes $c,d\in R_r$.

La **stabilité inclusive** étend la première propriété aux frontières $r\leq u$. Elle réunit donc la stabilité strictement future et l'accord simultané à chaque frontière.

## Preuve analytique du contre-exemple

Prenons $H=N=2$, $k=1$ et deux mineurs constamment honnêtes. Le bloc de genèse est $0$. Le premier mineur adopte la chaîne $[0,1,2]$ pendant la première ronde. Le second adopte cette même chaîne pendant la deuxième ronde. Chacun conserve sa chaîne pendant la ronde où il n'adopte rien.

À la frontière $1$, les deux chaînes valent $[0]$. À la frontière $2$, elles valent respectivement $[0,1,2]$ et $[0]$. À la frontière $3$, elles valent toutes deux $[0,1,2]$.

Toutes les comparaisons strictement futures sont satisfaites. Pour les comparaisons de $1$ à $2$ et de $1$ à $3$, la chaîne source se réduit après troncature à la liste vide. Pour la comparaison de $2$ à $3$, la source courte donne encore la liste vide et la source longue donne $[0,1]$, préfixe des deux chaînes finales.

À la frontière $2$, choisissons maintenant la chaîne longue comme source et la chaîne courte comme cible. La troncature donne

$$P_1([0,1,2])=[0,1].$$

La liste $[0,1]$ ne peut être un préfixe de $[0]$, puisque sa longueur est supérieure à celle de la cible. L'accord simultané échoue donc à une frontière intérieure, malgré l'existence de deux lectures honnêtes à la frontière suivante.

Le mécanisme de cette séparation tient à la disparition de la cible courte. Les observations futures vérifient la propriété demandée sans jamais reproduire cette cible après la frontière $2$.

## Comparaison avec une chaîne adoptée antérieurement

Considérons également une chaîne $c$ adoptée par un mineur honnête pendant une ronde $t<r$ et une chaîne $d$ lue par un mineur honnête à une frontière $u\geq r$, sur la même exécution. La chaîne adoptée est observable à la frontière $t+1$.

Lorsque $r<u$, les inégalités

$$t+1\leq r<u$$

permettent d'appliquer la stabilité strictement future à la chaîne adoptée et à la cible.

Le contre-exemple précédent reste valable pour cette formulation historique. La chaîne $[0,1,2]$ a été adoptée pendant la ronde $t=1$. La cible $[0]$ est encore lue à la frontière $u=r=2$. La paire respecte donc les conditions temporelles d'admissibilité, tandis que la comparaison des préfixes échoue. Toutes les comparaisons admissibles avec $u>2$ restent satisfaites.

## Une condition suffisante de relecture exacte

Supposons qu'à une frontière $r$, toute chaîne honnête observée puisse être lue de nouveau, intégralement et sans modification, à une frontière strictement ultérieure de la même exécution.

Pour chaque $d\in R_r$, il existe donc une frontière $v$ telle que $r<v\leq H+1$ et $d\in R_v$. La frontière $v$ peut dépendre de la cible $d$. Le mineur qui effectue la nouvelle lecture peut également être différent.

Fixons $c,d\in R_r$. L'hypothèse fournit une frontière $v>r$ à laquelle la chaîne $d$ est de nouveau lue. La stabilité strictement future appliquée à $c$ à la frontière $r$ et à $d$ à la frontière $v$ donne directement

$$P_k(c)\preceq d.$$

Comme la cible est exactement la même liste, cette conclusion établit l'accord simultané à $r$. La seule observation ultérieure d'une extension de $d$ ne permettrait pas cette déduction. Le contre-exemple précédent illustre précisément cette difficulté.

Pour la formulation historique, supposons que la comparaison soit acquise pour toutes les paires admissibles avec $u>r$. Lorsque $u=r$, conservons la ronde d'adoption initiale $t<r$ et déplaçons uniquement la lecture de la cible vers $v>r$. La paire ainsi obtenue reste admissible et la prémisse stricte donne la comparaison recherchée. Lorsque $u>r$, cette prémisse s'applique directement.

La relecture exacte constitue ainsi une condition suffisante pour les deux formulations. Ces démonstrations n'établissent pas sa nécessité.

## La frontière terminale

À la frontière $H+1$, aucune observation ultérieure n'est admissible. La condition de relecture exacte y est donc satisfaite si et seulement si aucun mineur n'est honnête. En présence d'un mineur honnête, sa chaîne fournirait une cible impossible à relire au-delà de l'horizon.

Supposons la stabilité strictement future et la relecture exacte à chaque frontière intérieure $1\leq r<H+1$. La stabilité inclusive sur tout l'horizon équivaut alors à l'accord simultané terminal. Pour toutes les chaînes $c,d\in R_{H+1}$, il reste à établir

$$P_k(c)\preceq d.$$

La nécessité découle de la stabilité inclusive en prenant $r=u=H+1$. Pour la réciproque, les comparaisons strictes sont déjà acquises, les comparaisons simultanées intérieures suivent de la relecture et les comparaisons simultanées finales sont données par la condition terminale.

Pour vérifier que cette dernière condition ne peut être supprimée en général, reprenons la construction précédente avec $H=1$, $N=2$ et $k=1$. La chaîne initiale $[0]$ est relue à la frontière $2$ par le second mineur. La stabilité stricte et toutes les relectures intérieures sont donc satisfaites. Pourtant, à la frontière finale, les chaînes $[0,1,2]$ et $[0]$ violent encore l'accord simultané.

Si $H=0$, il n'existe aucune frontière intérieure et la seule comparaison temporelle possible est simultanée. Si $N=0$, aucune lecture honnête n'existe et les propriétés universelles portant sur ces lectures sont satisfaites par vacuité. La même observation vaut pour une population dépourvue de mineurs honnêtes.

## Résultats formellement démontrés

La formalisation Lean établit dix théorèmes dans le modèle déterministe décrit ci-dessus. Elle démontre les propriétés de la construction à adoptions décalées, sa stabilité strictement future, l'échec de l'accord simultané et les deux séparations, intérieure et terminale.

Elle établit également le transfert par relecture exacte pour les lectures courantes et pour les chaînes adoptées antérieurement, la caractérisation de la relecture terminale, l'équivalence entre stabilité inclusive et accord terminal sous les hypothèses indiquées, ainsi que la séparation dans la formulation historique.

Les preuves formelles portent sur des listes de blocs, des indices naturels et des relations d'observation sur une même exécution. Elles ne supposent aucune distribution de probabilité ni aucune dynamique particulière de production des blocs.

## Portée pour les résultats publiés sur Bitcoin

Dans [Li et Guo, *On Analysis of the Bitcoin and Prism Backbone Protocols*, version 2 du 20 octobre 2019](https://arxiv.org/pdf/1907.05016v2), la définition 19 et le théorème 22, pages 16 à 18, demandent de distinguer la frontière initiale des frontières strictement ultérieures. La définition inclut la frontière $r$. La démonstration du théorème 22 choisit une ronde $r_2>r$ et fait intervenir $r_2-1$.

Le théorème 22 est formulé sous les conditions $1\leq s<r$ et $k\geq 2q(r-s)$, ainsi que sous l'événement $G[s,r]$ défini dans l'article. La construction déterministe présentée ici ne suppose pas la réalisation de cet événement.

Le lemme 13, page 13, établit dans le modèle publié l'égalité des longueurs des chaînes honnêtes à chaque ronde. Or le contre-exemple présente à la frontière $2$ des longueurs respectives de $3$ et $1$. Cette différence exclut le témoin du modèle de Li et Guo.

Une autre différence concerne les chaînes courtes. La convention publiée conserve la genèse, tandis que la troncature formalisée ici peut produire la liste vide. L'échec simultané construit ci-dessus concerne une source de longueur $3$ et une profondeur $1$. Il subsiste si la genèse est conservée pour les sources courtes, puisque $[0]$ est un préfixe de toutes les chaînes du témoin et que la troncature de la source longue reste $[0,1]$.

La réfutation obtenue concerne exclusivement l'implication entre deux propriétés du modèle déterministe étudié. Elle ne réfute pas le théorème 22 de Li et Guo. La comparaison simultanée sous les hypothèses de l'article reste à justifier en établissant la correspondance des instants d'observation, des adoptions, des conditions de profondeur et des événements considérés.

Aucune garantie probabiliste sur les confirmations de Bitcoin ni aucune conclusion sur la sécurité du protocole réel ne découle de ce contre-exemple.

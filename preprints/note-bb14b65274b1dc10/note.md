# Provenance temporelle des chaînes honnêtes et préfixe commun

## 1. Problème

L'étude de la stabilité des confirmations dans Bitcoin exige de relier deux notions distinctes. La première est la détention effective d'une chaîne par un mineur honnête à une date donnée. La seconde est l'existence d'une adoption honnête de cette chaîne à une date antérieure. L'application aux observations d'une propriété formulée en termes d'adoption historique exige de justifier ce lien.

Nous établissons cette correspondance dans un modèle fini d'exécution par rondes. Nous en déduisons un corollaire conditionnel de préfixe commun, y compris lorsque deux mineurs honnêtes sont observés simultanément.

## 2. Modèle et hypothèses

Soient $H,N\in\mathbb{N}$ le nombre de rondes et le nombre de mineurs. Chaque issue $w\in\Omega$ détermine une exécution. Les frontières temporelles représentées sont les entiers de $1$ à $H+1$. La frontière $1$ suit la création du bloc de genèse. La frontière $t+1$ correspond à l'état obtenu après la ronde $t$.

Chaque chaîne est une liste de blocs commençant par une genèse $g$ commune à l'exécution. L'honnêteté de chaque mineur est fixe au cours de cette exécution. Pour un mineur honnête $j$, notons $C_j(r)$ sa chaîne à la frontière $r$, en laissant l'issue implicite. L'initialisation impose

$$C_j(1)=[g].$$

À chaque ronde $t$ comprise entre $1$ et $H$, un mineur honnête adopte une chaîne ou conserve son état. La chaîne adoptée est celle qu'il détient à la frontière $t+1$. Une adoption peut laisser la chaîne inchangée. En l'absence d'adoption, on exige

$$C_j(t+1)=C_j(t).$$

Une lecture honnête de $c$ à la frontière $r$ signifie qu'un mineur honnête détient effectivement $c$ à cette frontière, dans l'horizon représenté. Deux lectures peuvent concerner des mineurs distincts de la même exécution.

## 3. Preuve analytique de la provenance

**Proposition.** Pour tout mineur honnête $j$ et toute frontière $r$ telle que $1\leq r\leq H+1$, il existe une frontière $f$ vérifiant $1\leq f\leq r$ à partir de laquelle la chaîne observée est conservée. Cette frontière est celle de l'initialisation, avec $C_j(r)=[g]$, ou celle qui suit une adoption du même mineur pendant une ronde $t$ telle que $1\leq t<r$, avec $f=t+1$.

Plus précisément, pour toute frontière $v$ comprise entre $f$ et $r$,

$$C_j(v)=C_j(r).$$

Aucune adoption du mineur $j$ ne survient pendant les rondes de l'intervalle $[f,r)$.

**Démonstration.** Raisonnons par induction sur $r$. À la frontière $1$, choisissons $f=1$. L'initialisation donne la chaîne $[g]$ et l'intervalle des rondes à examiner est vide.

Supposons la propriété établie à la frontière $r$, avec $r\leq H$. Si le mineur adopte une chaîne pendant la ronde $r$, choisissons $f=r+1$. La chaîne obtenue provient de cette adoption. L'égalité demandée se réduit à l'identité à la frontière $r+1$ et l'intervalle des rondes sans adoption est vide.

En l'absence d'adoption, l'hypothèse de conservation donne $C_j(r+1)=C_j(r)$. Le témoin $f$ fourni par l'hypothèse d'induction reste valable. L'égalité des chaînes se prolonge jusqu'à la frontière $r+1$ et l'absence d'adoption s'étend à la ronde $r$. Les deux possibilités épuisent les transitions autorisées, ce qui achève la preuve.

## 4. Construction du témoin temporel

Notons $A(w,t,c)$ l'existence, pendant une ronde $1\leq t\leq H$, d'une adoption de $c$ par un mineur honnête. Notons $L(w,u,d)$ l'existence d'une lecture honnête de $d$ à une frontière $1\leq u\leq H+1$. Pour une frontière source $r$, un quadruplet $(t,u,c,d)$ est admissible lorsque les quatre conditions suivantes sont satisfaites.

$$t<r,\qquad r\leq u,\qquad A(w,t,c),\qquad L(w,u,d).$$

Fixons une lecture cible $L(w,u,d)$ avec $r\leq u$. L'existence d'une ronde $t$ fournissant un témoin admissible équivaut alors à l'existence d'une adoption honnête de $c$ strictement antérieure à $r$. Cette équivalence découle directement de la définition.

Si une lecture source $L(w,r,c)$ est également donnée, la proposition précédente fournit soit $c=[g]$, soit une adoption de $c$ pendant une ronde $t<r$. Dans le second cas, la conservation depuis $t+1$ identifie la chaîne adoptée à celle de la lecture source. La lecture cible complète le témoin admissible.

Les deux possibilités peuvent se recouper lorsqu'un mineur adopte de nouveau la chaîne $[g]$. Pour toute chaîne source différente de $[g]$, l'existence du témoin est assurée même lorsque $u=r$. Cette simultanéité ne requiert aucune transition supplémentaire.

## 5. Corollaire conditionnel de préfixe commun

Écrivons $c\preceq d$ lorsque $c$ est un préfixe de $d$. Pour une profondeur naturelle $k$, notons $P_k(c)$ la liste des $\max(|c|-k,0)$ premiers blocs de $c$. Cette convention autorise la liste vide. Lorsque le retrait atteint la genèse, la convention qui conserve celle-ci donne la même relation de préfixe pour les chaînes considérées, puisqu'elles ont toutes la même genèse.

Soit $E(x,y)\subseteq\Omega$ une famille d'événements indexés par des entiers naturels. Définissons l'événement favorable étendu par

$$G(s,r)=\bigcap_{1\leq x\leq s}\ \bigcap_{y\geq r} E(x,y).$$

Considérons un ensemble quelconque d'indices $I$, des paramètres naturels $a,b,s_i,r_i,k_i$ et un réel $q$. Supposons $1\leq a<b$ et, pour chaque $i\in I$,

$$1\leq s_i<r_i,\qquad s_i\leq a,\qquad b\leq r_i.$$

Imposons également le seuil de profondeur suivant, avec comparaison dans les réels.

$$2q(r_i-s_i)\leq k_i.$$

**Hypothèse individuelle de préfixe.** Pour chaque indice satisfaisant les conditions de validité et de profondeur, pour toute issue $w\in G(s_i,r_i)$ et pour tout quadruplet $(t,u,c,d)$ admissible relativement à $r_i$, supposons que $P_{k_i}(c)\preceq d$.

Cette hypothèse porte sur les adoptions historiques, y compris celles dont la chaîne a été remplacée avant la frontière source.

**Conclusion.** Pour toute issue $w\in G(a,b)$, tout indice $i\in I$ et toutes lectures honnêtes de $c$ à la frontière $r_i$ et de $d$ à la frontière $u$, avec $r_i\leq u$, on obtient

$$P_{k_i}(c)\preceq d.$$

**Démonstration.** Les inégalités de couverture impliquent que chaque couple d'indices intervenant dans la définition de $G(s_i,r_i)$ intervient aussi dans celle de $G(a,b)$. Par conséquent,

$$G(a,b)\subseteq G(s_i,r_i).$$

Si la chaîne source est $[g]$, le retrait laisse $[g]$ pour $k_i=0$ et la liste vide pour $k_i\geq1$. Dans les deux cas, le résultat est un préfixe de toute chaîne cible commençant par $g$.

Dans l'autre cas, la provenance fournit une adoption strictement antérieure à $r_i$. La lecture cible et l'ordre temporel complètent le témoin admissible. L'inclusion des événements permet alors d'appliquer l'hypothèse individuelle de préfixe à la même issue. Le raisonnement vaut pour chaque indice, sans introduire de distribution de probabilité.

## 6. Théorèmes formels vérifiés en Lean

La formalisation comprend neuf théorèmes. `state_origin` établit par induction la provenance de l'état et sa conservation depuis l'initialisation ou la dernière adoption.

Les théorèmes `history_admissible`, `observed_admissible` et `simultaneous_admissible` établissent respectivement la caractérisation historique du témoin, sa construction à partir de deux lectures ordonnées avec traitement séparé de la genèse, et le cas des lectures simultanées pour une chaîne source différente de la genèse.

Le théorème `initial_prefix` traite directement la chaîne initiale à toute profondeur naturelle. Le théorème `observed_prefix` combine ensuite la provenance avec le résultat de couverture des événements. Sa signature conserve explicitement l'hypothèse individuelle de préfixe, les conditions temporelles et le seuil de profondeur.

Les trois derniers théorèmes, `initial_without_adoption`, `single_round_shift` et `replaced_chain`, vérifient les exemples qui délimitent la portée des implications temporelles.

La vérification formelle établit ces énoncés dans le modèle défini. L'identification de ce modèle avec une exécution du protocole publié demeure une obligation scientifique distincte.

## 7. Trois contre-exemples temporels

**Initialisation sans adoption.** Pour tout horizon $H$, une exécution peut conserver $[0]$ jusqu'à la frontière $H+1$ sans aucune adoption. La lecture finale existe alors que tout témoin d'adoption fait défaut. La branche initiale est donc indispensable.

**Décalage d'une ronde.** Considérons une exécution à un seul mineur honnête et une seule ronde. Le mineur adopte $[0,1]$ pendant la ronde $1$. À la frontière $1$, seule la chaîne $[0]$ est observable et aucune adoption antérieure de $[0,1]$ n'existe. À la frontière $2$, la chaîne $[0,1]$ est observable et son adoption pendant la ronde $1$ fournit un témoin admissible, y compris pour une lecture cible simultanée. Cet exemple illustre l'inégalité stricte $t<r$.

**Remplacement d'une chaîne.** Considérons une exécution de deux rondes comportant un seul mineur, qui est honnête. Il adopte $[0,1]$ pendant la ronde $1$ et détient cette chaîne à la frontière $2$. Il adopte ensuite $[0,1,2]$ pendant la ronde $2$. À la frontière $3$, l'adoption de $[0,1]$ pendant la ronde $1$ fournit toujours un témoin admissible pour $r=u=3$ et la chaîne cible $[0,1,2]$. Pourtant, aucune lecture honnête de la chaîne exacte $[0,1]$ n'existe à la frontière $3$, puisque l'unique mineur détient désormais $[0,1,2]$. La chaîne antérieure subsiste comme préfixe de la nouvelle chaîne. Son adoption historique ne suffit donc pas à établir sa détention effective à la frontière considérée.

## 8. Domaines et limites

Lorsque $H=0$, la preuve de provenance se réduit à son cas de base. Lorsque $N=0$ ou qu'aucun mineur n'est honnête, aucune lecture honnête n'existe. Une lecture hors de l'horizon représenté est également impossible. Les implications exigeant de telles lectures sont alors vacuement satisfaites.

Le modèle autorise la conservation sans adoption explicite et l'adoption d'une chaîne inchangée. Il ne démontre ni la sélection de la chaîne la plus longue, ni la validité des liens cryptographiques, ni la diffusion des blocs dans un réseau synchrone. La correspondance avec ces mécanismes doit être justifiée séparément.

L'hypothèse individuelle de préfixe reste substantielle. Elle couvre notamment les adoptions historiques remplacées et les lectures simultanées. La construction du témoin temporel ne suffit pas à démontrer cette hypothèse.

L'horizon fini des lectures ne tronque pas les extensions temporelles qui définissent $G(s,r)$. La correspondance des indices et des longueurs des chaînes longues avec l'opération de retrait reste à établir. Le transfert des hypothèses probabilistes, des paramètres et de la borne publiée reste également à justifier dans cette formalisation.

Pour Bitcoin, l'apport démontré est la justification d'une étape nécessaire au passage des adoptions aux observations honnêtes. Aucune probabilité de réorganisation, garantie de finalité absolue ou garantie de sécurité du réseau déployé ne découle de ce seul résultat.

## 9. Références et correspondance documentaire

**Li et Guo.** [*On Analysis of the Bitcoin and Prism Backbone Protocols*, arXiv:1907.05016v2](https://arxiv.org/pdf/1907.05016v2). Page 6, passage suivant l'équation (6) et définitions 1 et 2, pour la convention temporelle, la structure des chaînes et l'adoption historique. Page 7, équation (10), pour le contexte paramétrique du modèle. Pages 12 et 13, définition 11, équations (73) et (74), puis preuve du lemme 13, pour les événements étendus, leur traitement probabiliste et la sélection des chaînes en fin de ronde.

Pages 16 à 18 de la même version, dernière ligne de la page 16, définition 19 et théorème 22 page 17, puis continuation de la preuve page 18, pour la convention relative à la genèse et la permanence du préfixe. L'énoncé de permanence commence à la frontière considérée, tandis que la preuve recherche un premier désaccord strictement ultérieur. La justification du cas simultané doit donc rester explicite dans toute démonstration de correspondance.

**Contexte Bitcoin.** [Satoshi Nakamoto, *Bitcoin: A Peer-to-Peer Electronic Cash System*](https://bitcoin.org/bitcoin.pdf), sections 4 et 11, pour la preuve de travail et le contexte probabiliste des confirmations.

[Juan Garay, Aggelos Kiayias et Nikos Leonardos, *The Bitcoin Backbone Protocol: Analysis and Applications*, EUROCRYPT 2015](https://doi.org/10.1007/978-3-662-46803-6_10), pour le cadre de référence du préfixe commun. L'application de ces travaux au modèle formalisé exige une correspondance explicite des hypothèses et des quantificateurs.

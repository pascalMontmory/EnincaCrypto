# Présence des sorties dépensées après deux consultations du cache Bitcoin

Deux contrôles successifs peuvent réussir sans que le vecteur des sorties dépensées soit construit. Dans un modèle fonctionnel du cache de Bitcoin Core, ce vecteur est présent après deux consultations si et seulement s’il était déjà présent ou si au moins une consultation a donné une réponse négative. Lorsqu’une collecte est nécessaire, la première réponse négative détermine le vecteur conservé. Ce résultat précise une condition préalable à la construction du message de signature Taproot. La préparation des données et leur concordance avec une vue ultérieure exigent des justifications supplémentaires.

## Contexte et question

Pour une dépense Taproot par clé utilisant `ANYONECANPAY`, la spécification [BIP 341, Common signature message](https://bips.dev/341/#common-signature-message) inclut dans le message de signature la référence de la sortie dépensée, son montant, son `scriptPubKey` sérialisé et la séquence de l’entrée courante. Ces champs occupent respectivement $36$, $8$, $35$ et $4$ octets.

Dans Bitcoin Core v28.0, les contrôles de politique et de consensus utilisent des données précalculées. Une réponse positive du cache d’exécution des scripts permet un retour anticipé. En cas de réponse négative, les sorties dépensées sont collectées si elles ne sont pas déjà disponibles.

Les appels concernés figurent dans [validation.cpp, lignes 1241–1247](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L1241-L1247), [lignes 1282–1283](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L1282-L1283) et [lignes 1467–1469](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L1467-L1469). Le retour anticipé et la collecte conditionnelle apparaissent aux [lignes 2154–2170](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L2154-L2170).

La question étudiée est de déterminer exactement quand le vecteur est présent après deux consultations et quelle opération a fourni sa valeur.

## Hypothèses et domaine

On considère une transaction isolée, distincte d’une transaction coinbase, comportant $n>0$ entrées. L’indice courant $i$ appartient aux entiers de $0$ à $n-1$. Les deux consultations sont effectivement atteintes et portent sur le même contexte. Le premier appel réussit. Aucune écriture extérieure ne modifie le champ partagé entre les deux appels. Toute collecte nécessaire réussit et respecte l’ordre des entrées.

Soit $A$ un ensemble de valeurs représentant les sorties. On note $V$ l’ensemble des vecteurs de longueur $n$ à valeurs dans $A$.

$$V=A^n$$

On représente l’absence de vecteur par un symbole $E$ distinct de tout élément de $V$. Un état partagé est donc soit $E$, soit un vecteur de $V$. On note $s$ l’état initial et $a$ et $b$ les vecteurs candidats des deux collectes. Ces vecteurs peuvent être égaux.

Les booléens $h$ et $k$ valent $1$ lorsque la première et la seconde consultation trouvent respectivement une entrée dans le cache, et $0$ sinon. Le booléen $r$ représente le résultat des contrôles ultérieurs du second appel lorsque celui-ci ne bénéficie pas du retour anticipé.

## Modèle analytique

On définit un indicateur de présence $d$. Sa valeur est nulle pour l’état absent.

$$d(E)=0$$

Pour tout vecteur $x$ appartenant à $V$, sa valeur est donnée par

$$d(x)=1$$

L’opération $P$ conserve le vecteur existant et utilise le vecteur candidat uniquement en cas d’absence.

$$P(s,a)=\begin{cases}s & d(s)=1 \\ a & d(s)=0\end{cases}$$

Pour un résultat ultérieur booléen $t$, un appel produit un couple formé du résultat de l’appel et du nouvel état partagé.

$$C(s,a,h,t)=\begin{cases}(1,s) & h=1 \\ (t,P(s,a)) & h=0\end{cases}$$

On note $Q$ la fonction qui extrait la seconde composante d’un couple.

$$Q(u,v)=v$$

Puisque le premier appel réussit, l’état intermédiaire est donné par

$$s_1=Q(C(s,a,h,1))$$

L’état final est donné par

$$F=Q(C(s_1,b,k,r))$$

Le résultat $r$ peut modifier la première composante du second appel. Il ne modifie pas la seconde.

## Proposition et preuve analytique

Les quatre combinaisons de réponses du cache déterminent entièrement l’état final.

$$F=\begin{cases}s & (h,k)=(1,1) \\ P(s,b) & (h,k)=(1,0) \\ P(s,a) & (h,k)=(0,1) \\ P(s,a) & (h,k)=(0,0)\end{cases}$$

Si les deux consultations sont positives, les deux appels conservent l’état initial. Si seule la première est positive, la seconde applique $P(s,b)$. Si seule la seconde est positive, elle conserve le résultat $P(s,a)$ du premier appel.

Lorsque les deux consultations sont négatives, la composition donne $P(P(s,a),b)$. Si $d(s)=1$, les deux opérations conservent $s$. Si $d(s)=0$, la première installe $a$ et la seconde le conserve. Dans les deux cas, on obtient

$$P(P(s,a),b)=P(s,a)$$

Cette identité achève la vérification des quatre branches.

## Provenance et critère de présence

Pour tout vecteur $x$ de $V$, la valeur finale est $x$ exactement lorsque l’une des trois conditions suivantes est satisfaite.

- L’état initial contient déjà $x$.
- L’état initial est absent, la première consultation est négative et $a=x$.
- L’état initial est absent, la première consultation est positive, la seconde est négative et $b=x$.

Ces conditions distinguent les opérations qui fournissent la valeur finale, même lorsque les deux vecteurs candidats sont égaux.

L’examen des quatre branches montre que le vecteur reste absent si et seulement si l’état initial est absent et les deux consultations sont positives. Comme les indicateurs prennent uniquement les valeurs $0$ et $1$, cette caractérisation s’écrit

$$1-d(F)=(1-d(s))hk$$

En effet, le membre de droite vaut $1$ exactement lorsque $d(s)=0$, $h=1$ et $k=1$. Dans tous les autres cas, il vaut $0$.

On obtient ainsi le critère de présence sous forme arithmétique.

$$d(F)=1-(1-d(s))hk$$

Le vecteur est donc présent si et seulement si l’état initial contient un vecteur ou si au moins une consultation est négative. Cette équivalence vaut pour les deux valeurs possibles de $r$, y compris lorsque les contrôles ultérieurs du second appel échouent.

## Théorèmes formels en Lean

La formalisation représente un vecteur par une fonction de domaine `Fin c.inputs.length` et l’absence par `Option.none`. Le contexte fournit un indice valide, ce qui exclut le cas d’une transaction sans entrée. Les éléments du vecteur appartiennent à un type arbitraire, sans hypothèse d’égalité décidable.

Le théorème `branches` établit conjointement les quatre égalités de la proposition. Le théorème `origin` caractérise toute valeur finale présente. Les théorèmes `absent` et `presence` établissent respectivement les critères nécessaires et suffisants d’absence et de présence.

La formalisation exprime ces critères au moyen de propositions logiques sur les valeurs optionnelles et les réponses booléennes. Les identités arithmétiques utilisant $d$ constituent une présentation analytique équivalente de ces critères.

La preuve de provenance utilise [Mathlib, Option.orElse_eq_some, lignes 397–402](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Option/Basic.lean#L397-L402). La preuve d’absence utilise [Mathlib, Option.orElse_eq_none, lignes 411–414](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/Option/Basic.lean#L411-L414). Ces deux résultats caractérisent la sélection prioritaire d’une valeur optionnelle.

Trois autres théorèmes, `skipped`, `unprepared` et `disagreement`, établissent les exemples de séparation présentés ci-dessous. Le contrôle axiomatique indique que `branches`, `skipped` et `unprepared` sont sans dépendance axiomatique. Les quatre autres théorèmes dépendent uniquement de l’extensionnalité propositionnelle `propext`.

## Succès des appels et présence

Prenons $s=E$ et $h=k=1$. Chaque consultation permet un retour immédiat. Pour tous les résultats ultérieurs potentiels $p$ et $q$, les deux appels donnent successivement

$$C(E,a,1,p)=(1,E)$$

$$C(E,b,1,q)=(1,E)$$

Les deux appels réussissent et le vecteur demeure absent. Le théorème `skipped` établit également que la préparation reste fausse dans l’état considéré, même lorsque les deux indicateurs de forçage et de détection sont activés. Deux retours positifs ne suffisent donc pas à établir la présence du vecteur.

## Présence et préparation Taproot

Supposons $s=E$ et $h=0$. La première collecte réussie installe $a$, que la seconde consultation conserve indépendamment de sa réponse. Lorsque le forçage et la détection de Taproot sont tous deux absents, le théorème `unprepared` établit simultanément la présence de $a$, l’absence de préparation et l’impossibilité de lire la case courante par l’interface modélisée.

Les conditions de préparation correspondantes apparaissent dans [interpreter.cpp, lignes 1400–1416](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1400-L1416), [lignes 1442–1446](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1442-L1446) et [lignes 1497–1500](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1497-L1500).

## Préparation et concordance des vues

Considérons deux vecteurs candidats dont les montants valent respectivement $1$ et $2$ à chaque indice. Partons d’un état absent et choisissons deux consultations négatives. La première collecte installe le vecteur de montant $1$. La seconde le conserve.

Avec une préparation forcée, la lecture de la case courante restitue le montant $1$. Une vue ultérieure qui fournit le montant $2$ concorde avec le second vecteur candidat et diverge du vecteur conservé. Le théorème `disagreement` établit ce désaccord au rang courant en utilisant le fait que les entiers $1$ et $2$ sont distincts.

La préparation du vecteur ne suffit donc pas à garantir sa concordance avec une vue ultérieure arbitraire. Dans Bitcoin Core, la lecture de la sortie indexée intervient dans [interpreter.cpp, lignes 1532–1535](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1535).

## Portée et limites

Le résultat établit une condition nécessaire et suffisante de présence pour deux transitions fonctionnelles sous les hypothèses indiquées. Il précise également quelle opération fournit la valeur conservée. Le modèle suppose une représentation cohérente du vecteur et de son indicateur de disponibilité. Il laisse de côté les échecs de collecte et les états incohérents.

Les réponses du cache sont des paramètres abstraits. La preuve ne démontre ni leur indépendance effective ni la réalisabilité des quatre combinaisons dans Bitcoin Core. Elle ne couvre pas les accès concurrents, les évictions du cache ou les changements de vue entre les appels.

Les trois exemples établissent des insuffisances logiques dans le modèle. Leur réalisation dans une exécution concrète demanderait une justification supplémentaire des états accessibles et des invariants de validation. Ils ne démontrent aucun défaut de Bitcoin Core.

Le transfert à la construction effective du message de signature exige encore de justifier l’identité de l’espace de travail partagé, la provenance des sorties et la conservation de la case courante face aux écritures et aux évictions pertinentes. Il faut également établir la fidélité des conversions de montant et de script ainsi que leur sérialisation au même indice. La vérification complète du message, de la signature et des règles de consensus demeure hors de la portée de ces sept théorèmes.

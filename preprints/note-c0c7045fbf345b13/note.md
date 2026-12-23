# Taproot sous ANYONECANPAY : conditions d’accord entre un cache et un fournisseur de données

Lors de la construction du message de signature Taproot, un fournisseur de données et un cache peuvent produire des réponses différentes pour une même entrée. Cette note établit les conditions nécessaires et suffisantes de leur accord dans un modèle abstrait de Bitcoin Core 28.0. Elle distingue le refus ordinaire du déclenchement d’une assertion et précise les hypothèses permettant de retrouver le montant et le script dans le message construit. Des contre-exemples montrent pourquoi la disponibilité des données ne garantit pas leur identité.

## Cadre et hypothèses

La spécification [BIP 341, Common signature message](https://bips.dev/341/#common-signature-message) décrit les champs du message `SigMsg`. Sous `ANYONECANPAY`, le message contient notamment la référence de la sortie dépensée, son montant, son script et le numéro de séquence de l’entrée courante.

On considère une dépense Taproot par clé, une transaction stable comportant $n$ entrées et $m$ sorties, et un indice courant $i$ vérifiant $0 \le i < n$. Le type de signature $t$ vaut 129, 130 ou 131. Ces trois valeurs correspondent respectivement aux combinaisons de `ANYONECANPAY` avec `ALL`, `NONE` et `SINGLE`.

Le rapprochement avec Bitcoin Core suppose un indice représentable sur 32 bits non signés, des assertions actives, des données auxiliaires cohérentes et un cache initialement neuf. Le vecteur des sorties dépensées est absent ou complet. Le modèle reçoit sous forme booléenne le résultat de la détection du besoin de préparation Taproot.

## Disponibilité et préparation

On représente chaque condition logique par un nombre égal à 1 lorsqu’elle est satisfaite et à 0 dans le cas contraire. Les produits et les soustractions qui suivent sont des opérations arithmétiques sur ces valeurs.

On note $D$ la disponibilité de la donnée demandée au fournisseur pour la référence courante et $R$ la préparation du cache pour cette consultation.

Soient $V$ la présence du vecteur complet, $F$ la demande de préparation forcée et $T$ la détection du besoin de préparation Taproot. La préparation exige la présence du vecteur et au moins l’une des deux conditions de préparation.

$$R=V(1-(1-F)(1-T)).$$

On note $G$ la satisfaction de la condition relative à la sortie correspondante. Pour $t=131$, elle vaut 1 exactement lorsque $i<m$. Pour les deux autres types considérés, elle vaut toujours 1.

Ces conditions correspondent aux distinctions introduites dans [Bitcoin Core 28.0, préparation des données](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1400-L1453) et [construction du message de signature](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1497-L1564).

## Théorème analytique d’accord

Le fournisseur abstrait possède deux issues, le succès et le refus. Le modèle du cache distingue également le déclenchement d’une assertion. On appelle accord l’égalité des issues obtenues dans un même contexte.

Le succès du fournisseur a pour indicateur $DG$. Celui du cache a pour indicateur $RG$ sous chacune des deux politiques étudiées.

Sous la politique `FAIL`, un défaut de préparation produit un refus ordinaire. L’accord a lieu exactement lorsque $G=0$ ou lorsque $D=R$. Son indicateur $A_F$ est donné par

$$A_F=1-G(D-R)^2.$$

Sous la politique `ASSERT_FAIL`, un défaut de préparation déclenche une assertion. L’accord exige que le cache soit prêt et que le fournisseur dispose de la donnée chaque fois que la condition relative à la sortie est satisfaite. Son indicateur $A_A$ est donné par

$$A_A=R(1-G(1-D)).$$

Les deux politiques sont décrites dans [Bitcoin Core 28.0, gestion des données manquantes](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1465-L1475).

## Preuve analytique

Sous `FAIL`, les deux modèles possèdent uniquement les issues succès et refus. Leur accord équivaut donc à l’égalité de leurs indicateurs de succès.

$$DG=RG.$$

Lorsque $G=0$, les deux consultations se terminent par un refus. Lorsque $G=1$, elles s’accordent exactement lorsque $D=R$.

Comme $D$ et $R$ valent chacun 0 ou 1, le carré $(D-R)^2$ vaut 1 exactement lorsqu’ils diffèrent. Le produit $G(D-R)^2$ indique donc un désaccord. Son complément donne la formule annoncée pour $A_F$.

Sous `ASSERT_FAIL`, lorsque $R=0$, le cache déclenche une assertion que le fournisseur abstrait ne peut produire. La préparation est donc nécessaire.

Lorsque $R=1$, le cache réussit exactement lorsque $G=1$. Si $G=0$, les deux modèles refusent. Si $G=1$, le fournisseur doit disposer de la donnée courante. Le désaccord entre les deux issues pour un cache prêt a ainsi pour indicateur $G(1-D)$. La multiplication du complément de cet indicateur par $R$ donne la formule annoncée pour $A_A$.

Parmi les huit combinaisons booléennes de $R$, $G$ et $D$, six satisfont le critère d’accord sous `FAIL` et trois le satisfont sous `ASSERT_FAIL`. Ce dénombrement concerne les états logiques du modèle. Leur réalisation par le processus concret d’initialisation demanderait une justification supplémentaire.

## Transferts de succès

Sous `FAIL`, les deux sens du transfert de succès peuvent être étudiés séparément.

Le transfert du succès du fournisseur vers le cache échoue exactement lorsque le fournisseur réussit et que le cache manque de préparation. Sa condition nécessaire et suffisante est donc

$$DG(1-R)=0.$$

Dans le sens inverse, le transfert échoue exactement lorsque le cache réussit et que le fournisseur ne dispose pas de la donnée demandée. Sa condition nécessaire et suffisante est

$$RG(1-D)=0.$$

Lorsque $G=1$, la première condition exige la préparation du cache dès que la donnée est disponible. La seconde exige la disponibilité de la donnée dès que le cache est prêt. Lorsque $G=0$, les deux transferts sont satisfaits puisque les deux modèles refusent.

## Projection du cache vers un fournisseur

Soit $L$ le résultat éventuel de la lecture du cache au rang courant. Lorsque le cache est prêt, cette lecture retourne la valeur contenue au rang $i$ du vecteur. Dans le cas contraire, elle ne retourne aucune valeur.

Le fournisseur projeté associe à la référence courante le résultat de la conversion de la valeur lue. On suppose que cette conversion est définie pour toute valeur effectivement lue. La projection représente uniquement la consultation courante.

La complétude du vecteur et la validité de l’indice assurent une lecture lorsque $R=1$. L’hypothèse de conversion assure alors la présence de la donnée projetée. Réciproquement, une donnée projetée présente provient nécessairement d’une lecture réussie, laquelle exige la préparation.

En désignant par $D_P$ la disponibilité du fournisseur projeté, on obtient

$$D_P=R.$$

En substituant cette égalité dans les deux critères d’accord, on obtient sous `FAIL`

$$A_F=1.$$

Sous `ASSERT_FAIL`, la même substitution donne

$$A_A=R.$$

La projection préserve donc toutes les issues sous `FAIL` dans les hypothèses indiquées. Sous `ASSERT_FAIL`, elle les préserve exactement lorsque le cache est prêt.

## Identité des données et des champs sérialisés

L’accord des issues ne suffit pas à établir l’identité des messages. Pour étudier cette propriété, supposons que la version et le temps de verrouillage occupent chacun quatre octets, que la référence de la sortie dépensée occupe trente-six octets et que le numéro de séquence occupe quatre octets.

Supposons également que la lecture courante retourne $y$, que sa conversion retourne $x$ et que le fournisseur initial construise avec succès un message $b$. On note $o$ le décalage du montant dans ce message, $a$ le montant de $x$ et $s$ son script.

Dans le modèle formel, l’égalité des messages du fournisseur initial et du fournisseur projeté équivaut à la conjonction de trois conditions. Le fournisseur initial retourne exactement $x$ pour la référence courante. Les huit octets du montant correspondent à son encodage en petit-boutiste. Les trente-cinq octets suivants correspondent à la sérialisation du script Taproot natif.

On note $B(b,u,k)$ la tranche de longueur $k$ commençant au décalage $u$ dans le message $b$, $E(a)$ l’encodage du montant sur huit octets en petit-boutiste et $S(s)$ la sérialisation du script. Les deux conditions relatives aux tranches s’écrivent séparément

$$B(b,o,8)=E(a).$$

$$B(b,o+8,35)=S(s).$$

Le succès du fournisseur initial établit que $G=1$. Le critère d’accord des messages au rang courant permet alors de déduire l’identité de la donnée fournie à partir de l’égalité des messages. L’extraction des champs fournit les deux égalités de tranches. Réciproquement, l’identité de la donnée fournie permet de retrouver l’égalité des messages construits.

## Contre-exemples et cas limites

Considérons deux entrées, l’indice courant zéro, une sortie et le type $t=129$. La condition $G=1$ est satisfaite. Un fournisseur disposant de la donnée courante peut réussir alors que le cache est absent. Un cache préparé peut également réussir alors que le fournisseur ne possède aucune donnée pour la référence demandée. Ces deux configurations réfutent les transferts de succès dépourvus de relation de disponibilité.

Prenons maintenant deux entrées, l’indice $i=1$, le type $t=131$, un fournisseur disposant de la donnée et un cache non préparé. Avec une seule sortie, le fournisseur refuse faute de sortie correspondante. Sous `FAIL`, le cache refuse faute de préparation. Les issues coïncident malgré la différence de leurs causes. Avec deux sorties, le fournisseur réussit tandis que le cache refuse toujours. Sous `ASSERT_FAIL`, le défaut de préparation déclenche une assertion dans les deux configurations.

Un autre témoin associe une lecture réussie du rang courant à un refus dû à `SINGLE`. L’ordre effectif des opérations apparaît dans [Bitcoin Core 28.0, lecture des champs courants et contrôle de SINGLE](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1545).

Enfin, une permutation des montants 1 et 2 dans un vecteur dont les scripts sont identiques conserve la préparation forcée et les succès sous les deux politiques. Les messages projetés diffèrent pourtant. Cette construction retire volontairement l’hypothèse d’ordre imposée par [Bitcoin Core 28.0, contrat du vecteur des sorties dépensées](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.h#L179). Elle illustre la nécessité de contrôler l’alignement des données pour justifier l’identité des messages.

## Théorèmes formels en Lean

La formalisation comprend onze théorèmes dans l’espace de noms `EnincaCrypto.KeyPath.Cache`. Les formules arithmétiques précédentes constituent une présentation analytique des conditions logiques démontrées en Lean.

`normal_form` caractérise le succès et le refus du fournisseur. `fail_transfers` établit les deux conditions directionnelles. `fail_iff` et `assert_iff` démontrent les équivalences d’accord. `assertion_iff` caractérise exactement le déclenchement d’une assertion par la conjonction de la politique `ASSERT_FAIL` et du défaut de préparation.

`projection` établit les propriétés du fournisseur dérivé du cache sous l’hypothèse de conversion définie au rang lu. `fields` démontre le critère d’égalité des messages et la restitution des deux tranches sérialisées sous les hypothèses de largeur, de lecture, de conversion et de succès indiquées précédemment.

`availability`, `single_boundary`, `read_before_refusal` et `permutation` fournissent les témoins finis. Le théorème relatif à la lecture établit conjointement la valeur lue et l’issue du modèle. La chronologie du programme C++ relève de l’examen documentaire.

Les preuves procèdent par analyse des valeurs optionnelles, des états de préparation et de la condition associée à `SINGLE`, puis par composition avec les résultats antérieurs sur la construction et l’extraction des messages.

Les dépendances axiomatiques relevées sont `propext` seul pour quatre théorèmes et `propext`, `Quot.sound` et `Classical.choice` pour les sept autres. Les 384 contrôles finis complémentaires sont distincts des preuves générales.

## Limites de la correspondance avec Bitcoin Core

Le type d’indice borné utilisé en Lean garantit que le rang appartient à la liste des entrées. Sa représentation machine reste à justifier. Le modèle reçoit le résultat de la détection comme un booléen et exclut les vecteurs non vides de taille incorrecte. Il ne formalise pas intégralement le parcours d’initialisation de Bitcoin Core.

Une conversion définie au rang lu garantit la disponibilité de son résultat. Elle peut néanmoins modifier la donnée. La conservation du montant signé non négatif, du script réel et de leur sérialisation effective exige une preuve supplémentaire. Le type abstrait de donnée impose un montant naturel strictement inférieur à $2^{64}$ et la forme native du script étudié.

La réutilisation d’un cache exige également de conserver, à chaque rang admissible, la transaction, la référence de la sortie dépensée et la donnée issue de la même vue des sorties non dépensées. Le passage relatif à cette réutilisation figure dans [Bitcoin Core 28.0, validation des entrées](https://github.com/bitcoin/bitcoin/blob/v28.0/src/validation.cpp#L2158-L2170). La conservation de la taille du vecteur ne suffit pas à établir cette propriété.

Les témoins construits utilisent des contextes synthétiques. Ils ne constituent pas des observations d’un nœud Bitcoin ni des transactions validées. Le résultat porte sur les issues et les champs du modèle étudié. La certification de l’exécutable C++, la reconstruction complète de `SigMsg`, la vérification des signatures, les règles de consensus et les garanties de sécurité cryptographique restent hors de sa portée.

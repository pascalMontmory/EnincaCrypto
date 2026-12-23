# Longueur exacte du message de signature Taproot par clé

La spécification Bitcoin BIP 341 fixe à 206 octets la longueur maximale du message de signature Taproot. Nous démontrons en Lean la formule exacte de cette longueur pour un constructeur abstrait couvrant les sept types de signature autorisés, avec ou sans annexe. Nous caractérisons les configurations qui atteignent le maximum et établissons que chacune des quatorze configurations est réalisable dans le modèle. Deux exemples précisent le rôle des hypothèses de largeur et celui de la sortie correspondante en mode SINGLE. Le résultat porte sur la taille du message avant hachage et exclut l’octet d’époque.

## Objet et hypothèses

La section Common signature message de [BIP 341](https://bips.dev/341/#common-signature-message) décrit la construction de `SigMsg`. Nous considérons une dépense Taproot par clé, avec un indicateur d’extension nul. Le message étudié comprend les champs prescrits pour cette branche, y compris le hachage éventuel de la sortie correspondant à l’entrée courante.

Le type de signature $t$ prend l’une des sept valeurs hexadécimales autorisées, soit `00`, `01`, `02`, `03`, `81`, `82` ou `83`.

Nous supposons que la construction du message réussit. En particulier, les modes SINGLE, de codes `03` et `83`, exigent une sortie dont l’indice coïncide avec celui de l’entrée courante. Chaque appel à la fonction de hachage abstraite produit exactement 32 octets.

La version de la transaction et son temps de verrouillage occupent chacun 4 octets. En l’absence de l’option ANYONECANPAY, abrégée ACP, l’indice sérialisé de l’entrée courante occupe 4 octets. Avec ACP, les largeurs respectives de la référence à la sortie dépensée, du montant, du script de verrouillage sérialisé et du numéro de séquence sont de 36, 8, 35 et 4 octets.

## Formule de longueur

Introduisons trois indicateurs $A$, $N$ et $X$, chacun à valeurs zéro ou un. L’indicateur $A$ vaut un lorsque l’option ACP est active. L’indicateur $N$ vaut un lorsque le mode de signature est NONE. L’indicateur $X$ vaut un lorsqu’une annexe est présente. Chacun vaut zéro dans le cas contraire.

La longueur $L$ du message complet, exprimée en octets, satisfait

$$
L=174-49A-32N+32X.
$$

Sa valeur maximale est de 206 octets. Elle est atteinte si et seulement si les trois conditions $X=1$, $A=0$ et $N=0$ sont réunies.

Les seuls types qui atteignent cette borne sont donc `00`, `01` et `03`, chacun en présence d’une annexe.

## Preuve analytique

Le type de signature, la version, le temps de verrouillage et l’octet décrivant la dépense constituent une contribution fixe de 10 octets.

$$
1+4+4+1=10.
$$

Sans ACP, le message contient quatre hachages portant sur les entrées, ainsi que l’indice de l’entrée courante. Leur contribution totale vaut 132 octets.

$$
4\times 32+4=132.
$$

Avec ACP, le constructeur incorpore directement les quatre champs sérialisés de l’entrée courante. Leur contribution vaut 83 octets.

$$
36+8+35+4=83.
$$

L’activation de cette option réduit donc la longueur de $132-83=49$ octets.

Les modes DEFAULT et ALL incorporent un hachage de l’ensemble des sorties. Le mode SINGLE incorpore le hachage de la seule sortie correspondante, à la fin du message. Dans ces trois modes, les sorties contribuent à hauteur de 32 octets. Le mode NONE supprime cette contribution.

Enfin, la présence d’une annexe ajoute son hachage de 32 octets, indépendamment de la longueur de son contenu. L’addition des contributions donne

$$
L=10+(132-49A)+32(1-N)+32X.
$$

Le développement fournit la formule annoncée. Pour caractériser le maximum, calculons l’écart à 206 octets.

$$
206-L=49A+32N+32(1-X).
$$

Les trois termes du membre de droite sont positifs ou nuls. Leur somme s’annule exactement lorsque $A=N=0$ et $X=1$. Cette identité établit simultanément la borne et sa condition d’égalité.

## Les quatorze configurations

Pour chaque groupe de types, les deux longueurs indiquées correspondent respectivement à l’absence et à la présence d’une annexe.

Les types `00`, `01` et `03` donnent 174 et 206 octets.

Le type `02` donne 142 et 174 octets.

Les types `81` et `83` donnent 125 et 157 octets.

Le type `82` donne 93 et 125 octets.

Ces valeurs couvrent les sept types autorisés dans les deux états possibles de l’annexe. La longueur minimale est de 93 octets. Elle correspond au mode NONE avec ACP, sans annexe.

## Théorèmes formels en Lean

La formalisation distingue le constructeur `buildSigMsg` et une description des champs indexée directement par les sept types autorisés. Le théorème `build_exact` caractérise la réussite du constructeur par cette description, qui inclut la condition d’existence de la sortie en mode SINGLE. Le théorème `payload_exact` identifie la partie du message précédant l’ajout éventuel du hachage de cette sortie.

Dans l’espace de noms `EnincaCrypto.KeyPath.SigMsgLength`, le prédicat `Widths` rassemble les contraintes de largeur propres à chaque branche. La largeur des résultats de hachage appartient au contexte du constructeur.

Le théorème `length_exact` établit que, pour tout contexte $c$, tout type $t$ et toute liste d’octets $b$, si `Widths c t` est satisfait et si `buildSigMsg c t` renvoie `some b`, alors la longueur de $b$ est exactement celle donnée par la formule. La preuve utilise `build_exact`, distingue les sept types admissibles et traite les deux états de l’annexe.

Le théorème `maximum` déduit de cette égalité la borne de 206 octets et l’équivalence caractérisant les cas d’égalité.

Le théorème `realized` construit un contexte témoin pour chaque type autorisé et pour toute valeur optionnelle du contenu suivant le marqueur d’annexe. Il couvre notamment une annexe présente dont le contenu après le marqueur est vide. Ces témoins satisfont les contraintes de largeur et permettent au constructeur de produire un message de la longueur annoncée.

Les théorèmes `oversized` et `single` établissent les deux exemples particuliers examinés ci-dessous.

## Deux exemples délimitant la portée du résultat

### La largeur de la version

Pour le type `00` avec annexe, conservons tous les autres champs du contexte témoin et faisons varier la largeur $v$ de la version. Le décompte donne

$$
L=202+v.
$$

Des largeurs de version de 3, 4 et 5 octets produisent ainsi des messages de 205, 206 et 207 octets. Le théorème `oversized` formalise le troisième cas. Le constructeur réussit alors même que la version dépasse la largeur prescrite.

Cet exemple établit que la réussite du constructeur abstrait ne suffit pas à garantir la borne. La contrainte de largeur de la version intervient effectivement dans cette garantie. Le témoin de 207 octets se situe hors du domaine de sérialisation prescrit par BIP 341. Il ne démontre pas séparément la nécessité de chacune des autres contraintes de largeur.

### La sortie en mode SINGLE

Pour le type `03` sans annexe, les champs précédant le hachage de la sortie correspondante occupent 142 octets. Le message complet atteint 174 octets.

$$
142+32=174.
$$

Le théorème `single` établit ces deux longueurs pour le contexte témoin et démontre que le message produit diffère de la liste des champs précédant l’ajout final. Pour le type `83` sans annexe, le même décompte donne $93+32=125$ octets. Cette seconde valeur découle de la formule générale.

Les modes SINGLE et ALL consacrent chacun 32 octets au hachage des sorties. Les règles de sélection des sorties et la position du hachage diffèrent. ALL sélectionne toutes les sorties et place leur hachage avant l’octet décrivant la dépense. SINGLE sélectionne la sortie correspondant à l’entrée courante et place son hachage à la fin du message.

Lorsque la transaction possède une seule sortie et que celle-ci correspond à l’entrée courante, les deux règles sélectionnent les mêmes octets à hacher. La différence de position dans le message demeure.

## Limites et correspondance avec Bitcoin

La formule de longueur et la borne maximale figurent déjà dans BIP 341. L’apport de la formalisation consiste à les démontrer pour le constructeur étudié, à caractériser les cas d’égalité et à fournir des témoins pour les branches et les limites du modèle.

Les champs sérialisés sont fournis au constructeur sous forme de listes d’octets. La preuve suppose leurs largeurs conditionnelles. Il reste notamment à établir, à partir de la sérialisation concrète de l’entrée Taproot, la largeur de 35 octets du script de verrouillage courant avec ACP.

Le modèle impose une largeur de 32 octets aux résultats de hachage. Il ne vérifie ni le calcul de SHA-256, ni le contenu des champs, ni la correction générale de leur encodage. Les exemples de réalisation sont des contextes abstraits et ne constituent pas des transactions Bitcoin validées.

La preuve s’arrête au message `SigMsg`. L’octet d’époque, le hachage étiqueté, la vérification de la signature Schnorr et les autres règles de consensus exigent des justifications distinctes. Aucune conclusion de sécurité cryptographique générale ou de priorité bibliographique ne découle de ce résultat.

## Références

[BIP 341 — Taproot, Common signature message](https://bips.dev/341/#common-signature-message). Les lignes 93 à 95 de la version examinée précisent les types admissibles et la condition relative à SINGLE. Les lignes 99 à 126 décrivent les champs et leur ordre. La ligne 128 donne la formule de longueur et la borne de 206 octets.

[BIP 341 — Taproot, Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation). Les lignes 142 et 143 de la version examinée décrivent la construction du message soumis au hachage étiqueté, notamment l’ajout de l’octet d’époque.

[BIP 340 — Schnorr Signatures for secp256k1, Verification](https://bips.dev/340/#verification). Cette section définit la vérification de signature, extérieure au théorème de longueur.

# Séparation des entrées du hachage étiqueté dans Bitcoin

Le hachage étiqueté employé dans Bitcoin ajoute au message un préfixe constitué de deux copies de l’empreinte d’une étiquette. Cette construction permet de caractériser exactement les couples formés d’une étiquette et d’un message qui produisent la même suite d’octets avant le hachage final.

## Construction et hypothèses

Soit $B$ l’ensemble des entiers compris entre $0$ et $255$, représentant les octets. On note $B^*$ l’ensemble des suites finies d’octets et $e$ la suite vide. Soit $T$ un ensemble quelconque d’étiquettes.

On considère une fonction $D$ qui associe à chaque étiquette une suite de 32 octets. Pour toute étiquette $t$ de $T$, on suppose donc que

$$
|D(t)|=32.
$$

Le signe $+$ entre deux suites désigne leur concaténation dans l’ordre indiqué. Pour toute étiquette $t$ et tout message $m$ appartenant à $B^*$, on définit l’entrée du hachage final par

$$
E(t,m)=D(t)+D(t)+m.
$$

Aucune hypothèse d’injectivité de $D$ n’est requise. Les messages peuvent avoir des longueurs différentes et peuvent être vides.

## Caractérisation de l’égalité des entrées

**Proposition.** Pour toutes les étiquettes $t$ et $u$ et tous les messages $m$ et $n$, on a l’équivalence suivante.

$$
E(t,m)=E(u,n)\iff D(t)=D(u)\land m=n.
$$

En particulier, lorsque les empreintes des deux étiquettes sont différentes, les entrées du hachage final sont différentes quels que soient les messages choisis.

### Preuve analytique

Supposons que $E(t,m)=E(u,n)$. Les préfixes obtenus par duplication ont chacun une longueur de 64 octets. L’égalité des deux suites entraîne celle de leurs 64 premiers octets.

$$
D(t)+D(t)=D(u)+D(u).
$$

Les suites restantes sont également égales.

$$
m=n.
$$

Les 32 premiers octets du premier préfixe constituent exactement $D(t)$. Ceux du second constituent exactement $D(u)$. L’égalité des préfixes entraîne ainsi

$$
D(t)=D(u).
$$

Réciproquement, supposons que $D(t)=D(u)$ et que $m=n$. En substituant ces égalités dans la définition de $E$, on obtient

$$
E(t,m)=E(u,n).
$$

Les deux implications sont établies.

## Critère exact d’injectivité

**Corollaire.** Sur le produit complet $T\times B^*$, la fonction $E$ est injective si et seulement si $D$ est injective.

### Preuve analytique

Supposons $D$ injective. Si deux entrées sont égales, la proposition fournit $D(t)=D(u)$ et $m=n$. L’injectivité de $D$ entraîne $t=u$. Les deux couples sont donc égaux.

Réciproquement, supposons $E$ injective et considérons deux étiquettes telles que $D(t)=D(u)$. En associant à chacune le message vide, on obtient

$$
E(t,e)=E(u,e).
$$

L’injectivité de $E$ entraîne alors

$$
(t,e)=(u,e).
$$

L’égalité des premières composantes donne $t=u$, ce qui établit l’injectivité de $D$.

Si l’ensemble des étiquettes est vide, les deux propriétés d’injectivité sont satisfaites puisque les domaines correspondants sont vides.

## Deux contre-exemples délimitant le résultat

### Des étiquettes distinctes peuvent avoir la même empreinte

Considérons un ensemble constitué de deux étiquettes distinctes $a$ et $b$. Choisissons pour $D$ la fonction constante dont la valeur est la suite de 32 octets nuls.

La condition de longueur est satisfaite. Pourtant, en choisissant deux messages vides, on obtient

$$
E(a,e)=E(b,e).
$$

Les deux entrées sont constituées de 64 octets nuls. La distinction des étiquettes à elle seule ne garantit donc pas la distinction des entrées. Cet exemple porte sur une fonction abstraite et ne constitue pas une collision observée de SHA-256.

### Une largeur variable peut rendre la décomposition ambiguë

Considérons de nouveau deux étiquettes distinctes $a$ et $b$. Abandonnons l’hypothèse de longueur uniforme. Prenons pour empreinte de $a$ une suite d’un seul octet nul et pour empreinte de $b$ une suite de deux octets nuls.

$$
D(a)=[0].
$$

$$
D(b)=[0,0].
$$

La fonction $D$ est injective sur cet ensemble puisque ses deux valeurs ont des longueurs différentes.

Prenons pour premier message $m=[0,0]$ et pour second message $n=e$. La duplication des empreintes suivie de la concaténation des messages donne

$$
E(a,m)=[0,0,0,0].
$$

$$
E(b,n)=[0,0,0,0].
$$

Les empreintes diffèrent et les messages diffèrent, alors que les entrées sont identiques. L’injectivité de $D$ ne suffit donc plus à garantir celle de $E$ lorsque les longueurs des empreintes peuvent varier librement.

Ce contre-exemple réfute une généralisation à toutes les fonctions injectives de longueur variable. Il ne démontre pas qu’une longueur uniforme soit nécessaire dans chaque famille particulière d’empreintes.

## Théorèmes formels en Lean

La formalisation sous Lean 4.8.0 représente les messages par des listes finies d’octets de type `List UInt8`. La fonction `taggedInput` prend pour argument un couple constitué d’une étiquette et d’un message.

Le théorème `tagged_input_eq_iff` établit la caractérisation de l’égalité des entrées sous l’hypothèse que chaque empreinte comporte exactement 32 octets. Sa preuve utilise deux fois le lemme `List.append_inj`, d’abord à la frontière des 64 octets, puis à celle des 32 octets.

Le théorème `tagged_input_injective_iff` établit, sous la même hypothèse de longueur uniforme de 32 octets, l’équivalence entre l’injectivité de l’encodage sur le produit complet et celle de la fonction associant les empreintes aux étiquettes.

Les théorèmes `tagged_constant_empty` et `tagged_variable_width` formalisent respectivement le contre-exemple à empreinte constante de 32 octets et le contre-exemple à empreintes de longueurs différentes. Les deux étiquettes y sont représentées par les deux valeurs du type booléen.

Les quatre déclarations ont été contrôlées par le noyau de Lean. Les deux équivalences dépendent uniquement de l’axiome d’extensionnalité propositionnelle `propext`. Les deux contre-exemples sont établis sans dépendance axiomatique.

Le résultat constitue un corollaire du lemme de décomposition des concaténations de listes, spécialisé à la construction étudiée.

## Correspondance avec les spécifications Bitcoin

### Hachage étiqueté du BIP 340

Le [BIP 340](https://bips.dev/340/), dans les sections « Tagged Hashes » et « Specification », définit l’empreinte d’une étiquette par application de SHA-256 à son encodage UTF-8.

En notant $U$ l’encodage UTF-8 et $S$ la fonction SHA-256, cette construction s’écrit

$$
D(t)=S(U(t)).
$$

Le hachage étiqueté applique ensuite SHA-256 à la suite d’octets étudiée dans cette note.

$$
H_t(m)=S(E(t,m)).
$$

La procédure de signature par défaut du BIP 340 utilise les trois étiquettes `BIP0340/aux`, `BIP0340/nonce` et `BIP0340/challenge`. Elles interviennent respectivement dans le traitement des données aléatoires auxiliaires, la génération du nonce et le calcul du défi.

La vérification individuelle et la vérification par lot utilisent l’étiquette `BIP0340/challenge` pour recalculer le défi associé à chaque signature. Les messages fournis aux différents hachages sont déterminés par les règles de sérialisation de la spécification.

Pour établir la séparation effective des entrées associées à ces noms, il reste à vérifier que leurs empreintes sont distinctes deux à deux et que les suites d’octets considérées correspondent effectivement aux sérialisations prescrites.

### Message de signature du BIP 341

Le [BIP 341](https://bips.dev/341/), dans les sections « Common signature message » et « Taproot key path spending signature validation », emploie l’étiquette `TapSighash` pour la validation des signatures par clé.

Notons $M(h,0)$ la suite d’octets produite par `SigMsg` pour le type de hachage $h$ et pour `ext_flag` égal à zéro, les autres données nécessaires à sa construction étant fixées. Le message soumis au hachage étiqueté commence par l’octet d’époque `0x00`.

$$
m=[0]+M(h,0).
$$

Pour une signature de 64 octets, le type de hachage implicite est `SIGHASH_DEFAULT`, de valeur `0x00`. Pour une signature de 65 octets, le dernier octet indique explicitement le type de hachage et doit être différent de `0x00`. La vérification porte alors sur les 64 premiers octets de la signature. Toute autre longueur entraîne un échec.

L’octet d’époque reste égal à `0x00` dans les deux branches. Il est distinct du paramètre qui détermine le type de hachage.

La construction de `SigMsg` reste soumise aux conditions du BIP 341, notamment celles qui concernent le type de hachage, la présence éventuelle d’une annexe et les données de transaction à sérialiser.

## Portée et limites

Le critère d’injectivité a été démontré sur le produit complet des étiquettes et des messages. Si les messages admissibles dépendent de l’étiquette, la preuve de nécessité fondée sur le message vide peut perdre sa prémisse. Une application à un domaine restreint exige donc une justification supplémentaire.

Lorsque deux empreintes sont égales, les entrées correspondantes coïncident exactement lorsque les messages sont égaux. Lorsque les empreintes sont distinctes, les entrées sont séparées pour tous les messages.

Le rapprochement avec les BIP 340 et 341 est documentaire. La distinction effective des empreintes SHA-256 des noms retenus, la fidélité des sérialisations et la conformité d’une implémentation de validation des transactions restent à établir.

Le résultat concerne exclusivement les suites d’octets fournies au hachage final. Deux entrées différentes peuvent en principe produire la même sortie. La démonstration ne fournit donc aucune garantie sur la distinction des sorties, la résistance aux collisions, l’indépendance d’oracles idéaux ou l’inforgeabilité des signatures.

## Références

1. Pieter Wuille, Jonas Nick et Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), sections « Tagged Hashes », « Specification », « Default Signing », « Verification » et « Batch Verification ». Version consultée le 18 décembre 2026.

2. Pieter Wuille, Jonas Nick et Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), sections « Common signature message » et « Taproot key path spending signature validation ». Version consultée le 18 décembre 2026.

3. Lean 4.8.0, [lemme `List.append_inj`, lignes 77–81](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/List/Lemmas.lean#L77-L81). Ce lemme permet de décomposer une égalité de concaténations lorsque les deux premières listes ont la même longueur.

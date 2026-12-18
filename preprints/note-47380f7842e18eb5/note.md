# Taproot — Fidélité de l’index d’entrée dans le message de signature

Dans une dépense Taproot par clé, le message de signature doit identifier l’entrée concernée. Pour les quatre types de signature sans ANYONECANPAY, nous démontrons que l’encodage canonique de son index sur quatre octets permet de retrouver exactement cet index dans le message construit, sous la borne stricte $2^{32}$. Le champ commence à la position 170 ou 138 selon le type de signature. Un contre-exemple montre pourquoi la seule vérification de sa longueur ne garantit pas sa fidélité. Ce résultat établit une propriété locale de sérialisation dans un modèle formel de Bitcoin.

## Question et spécification

Le [BIP 341, section Common signature message](https://bips.dev/341/#common-signature-message) définit le message `SigMsg` par concaténation de champs ordonnés. En l’absence du drapeau `SIGHASH_ANYONECANPAY`, le champ `input_index` représente sur quatre octets l’indice de l’entrée dans le vecteur des entrées de la transaction. La première entrée porte l’indice zéro.

La convention numérique prescrite est le petit-boutisme. L’octet de poids faible apparaît en premier. La question étudiée consiste à établir conjointement la restitution de la valeur numérique, la position exacte du champ et le succès de la construction du message.

## Hypothèses et domaine

Soit $i$ l’indice naturel d’une entrée existante. Si $N$ désigne le nombre d’entrées, cet indice satisfait les deux conditions suivantes.

$$
0 \le i < N
$$

$$
i < 2^{32}
$$

Le type de signature $t$ prend l’une des quatre valeurs entières de zéro à trois. Elles correspondent respectivement à `DEFAULT`, `ALL`, `NONE` et `SINGLE`. Le modèle considère la dépense par clé avec un indicateur d’extension nul.

La version de la transaction et son temps de verrouillage occupent chacun quatre octets. La fonction de hachage abstraite produit toujours 32 octets. Pour `SINGLE`, une sortie de même indice doit exister. Si $M$ désigne le nombre de sorties, cette condition supplémentaire est $i<M$ lorsque $t=3$.

Une annexe peut être présente ou absente. Aucune hypothèse de fidélité ni de largeur n’est imposée à la représentation initiale de l’index avant son remplacement par l’encodage canonique.

## Preuve analytique de la restitution

Posons $q_0=i$. Pour chaque entier $k$ compris entre zéro et trois, la division euclidienne de $q_k$ par 256 détermine un quotient naturel $q_{k+1}$ et un reste naturel $b_k$.

$$
q_k=256q_{k+1}+b_k
$$

$$
0 \le b_k < 256
$$

Chaque reste tient dans un octet. L’encodage canonique est la suite ordonnée de ces quatre octets.

$$
E(i)=(b_0,b_1,b_2,b_3)
$$

Le décodeur en convention petit-boutiste associe à cette suite la valeur suivante.

$$
D(E(i))=b_0+256b_1+256^2b_2+256^3b_3
$$

En substituant successivement les quotients dans les identités de division euclidienne, on obtient

$$
i=b_0+256b_1+256^2b_2+256^3b_3+256^4q_4.
$$

Puisque $i<2^{32}=256^4$, le quotient $q_4$ est nul. Il en résulte

$$
D(E(i))=i.
$$

La borne est essentielle. Pour $i=2^{32}$, les quatre restes sont nuls et l’encodage coïncide avec celui de zéro. Au-delà du domaine représentable, les quatre octets ne suffisent donc plus à distinguer tous les entiers naturels.

## Valeurs frontières

Les quatre égalités suivantes contrôlent le cas nul, le passage du premier au deuxième octet et la valeur maximale représentable.

$$
E(0)=(0,0,0,0)
$$

$$
E(255)=(255,0,0,0)
$$

$$
E(256)=(0,1,0,0)
$$

$$
E(2^{32}-1)=(255,255,255,255)
$$

Ces égalités concernent directement l’encodeur. Leur vérification ne requiert aucune construction d’une transaction contenant plusieurs milliards d’entrées.

## Preuve analytique du placement

Les positions sont comptées depuis zéro dans `SigMsg`. Avant le champ d’index figurent le type de signature, la version, le temps de verrouillage, quatre condensats relatifs aux entrées et le champ `spend_type`. La somme de leurs largeurs en octets vaut

$$
1+4+4+32+32+32+32+1=138.
$$

Pour `DEFAULT` et `ALL`, le condensat de toutes les sorties ajoute 32 octets avant `spend_type`. La longueur du préfixe atteint alors $138+32=170$ octets. Sur le domaine des quatre types considérés, la position initiale du champ est donc donnée par

$$
p(t)=\begin{cases}
170 & t<2 \\
138 & t\ge 2
\end{cases}
$$

La présence de l’annexe modifie la valeur de `spend_type`, dont la largeur demeure égale à un octet. Le condensat éventuel de l’annexe et celui de la sortie correspondante pour `SINGLE` apparaissent après l’index. Ils ne déplacent donc pas le champ étudié.

L’octet d’époque utilisé pour le calcul du condensat de signature est extérieur à `SigMsg`, conformément au [BIP 341, section Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation). Il est exclu du calcul des positions précédentes.

## Construction et extraction

Soit $C$ un contexte admissible et $C'$ le contexte obtenu en remplaçant uniquement son champ d’index sérialisé par $E(i)$. L’encodage possède exactement quatre octets. Les autres contraintes de largeur restent satisfaites puisque les autres champs sont inchangés. Pour `SINGLE`, l’hypothèse portant sur la sortie correspondante assure la dernière condition requise par le constructeur.

La construction réussit donc pour chacun des quatre types considérés. Le message obtenu $B$ est constitué, dans cet ordre, d’un préfixe de $p(t)$ octets, des quatre octets de $E(i)$ et d’un suffixe.

Définissons $X(B,p)$ comme la suite obtenue en supprimant les $p$ premiers octets de $B$, puis en conservant les quatre suivants. La décomposition du message entraîne

$$
X(B,p(t))=E(i).
$$

La restitution arithmétique établie précédemment fournit alors

$$
D(X(B,p(t)))=i.
$$

L’existence du message fait partie du résultat. La preuve établit le succès du constructeur avant d’utiliser la décomposition du message produit.

## Théorème formel en Lean

La formalisation distingue huit théorèmes. Les déclarations `byte` et `width` établissent respectivement la conversion modulo 256 et la longueur constante de l’encodage. `restore` démontre la restitution sous la borne stricte. `boundaries` vérifie les quatre valeurs frontières.

La déclaration `field_slice` établit l’extraction du champ fourni pour toute continuation du message, sous les contraintes de largeur. La déclaration `constructed` démontre l’existence d’un message construit avec succès et l’extraction exacte de ce champ.

Le théorème `canonical_message` réunit les résultats précédents. Pour tout contexte satisfaisant les hypothèses indiquées, le remplacement du seul champ `indexLE` par l’encodage canonique garantit l’existence d’un message dont les quatre octets extraits à la position prescrite sont exactement ceux de l’encodage. Leur décodage réussit et restitue l’indice naturel de l’entrée.

Enfin, `independent` formalise le contre-exemple présenté ci-dessous.

Les huit déclarations ont été vérifiées par le noyau de Lean 4.8.0. Les théorèmes `byte` et `width` ne dépendent d’aucun axiome. `boundaries` utilise `propext`, tandis que `field_slice` utilise `propext` et `Quot.sound`. Les quatre autres théorèmes dépendent de `propext`, `Classical.choice` et `Quot.sound`. Aucun axiome supplémentaire n’a été introduit.

## Contre-exemple à la fidélité automatique

Considérons deux contextes comportant chacun une seule entrée d’indice zéro, sans sortie et sans annexe. Ils diffèrent uniquement par les quatre octets fournis pour l’index.

$$
u=(0,0,0,0)
$$

$$
v=(1,0,0,0)
$$

Pour le type `NONE`, les deux constructions réussissent. Les champs extraits à la position 138 sont respectivement $u$ et $v$. Leurs décodages vérifient

$$
D(u)=0.
$$

$$
D(v)=1.
$$

Les messages sont distincts malgré l’égalité des indices naturels. Le second champ désigne même un indice extérieur au vecteur des entrées. Ce témoin justifie la nécessité d’établir le lien entre l’indice et ses octets. Il concerne les possibilités du contexte abstrait et ne décrit aucune transaction Bitcoin dont la validité aurait été établie.

## Portée et limites

Le résultat établit la fidélité du champ d’index du message de signature Taproot lorsque sa représentation est produite par l’encodeur canonique. Il couvre les deux états de présence de l’annexe et les quatre types de signature sans `ANYONECANPAY`.

La sérialisation des autres champs, le contrat de `CompactSize`, la sélection du témoin et les primitives cryptographiques concrètes demeurent à justifier. Les types comportant `ANYONECANPAY` suivent une autre disposition du message et restent hors du domaine démontré.

La preuve ne fournit aucune borne d’inforgeabilité, aucune garantie de sécurité à long terme et aucune certification d’une implémentation ou du consensus Bitcoin. Le raccord complet entre une transaction concrète et la vérification de sa signature reste à établir dans cette formalisation.

## Références

- Pieter Wuille, Jonas Nick et Anthony Towns, [BIP 341 — Taproot, Common signature message](https://bips.dev/341/#common-signature-message), définition de `SigMsg`, ordre des champs, contraintes de `SINGLE` et encodage de `input_index`. Version documentaire contrôlée le 18 décembre 2026, lignes 94 à 126.

- Pieter Wuille, Jonas Nick et Anthony Towns, [BIP 341 — Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation), construction du message soumis au hachage de signature, lignes 139 à 144 de la même version documentaire.

- [Lean 4.8.0, entiers non signés](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/UInt/Basic.lean#L12-L15), conversion en octets.

- [Lean 4.8.0, division euclidienne des naturels](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/Nat/Div.lean#L119-L189), propriétés du reste et du quotient.

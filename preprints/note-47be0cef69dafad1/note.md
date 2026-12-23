# Taproot et ANYONECANPAY — Quand deux messages identiques révèlent-ils les mêmes données ?

Dans une dépense Taproot par clé, le mode ANYONECANPAY incorpore au message de signature le montant et le script de la sortie dépensée. À contexte fixé, deux fournisseurs qui produisent avec succès le même message ont nécessairement fourni les mêmes données pour cette entrée. Une exception apparaît lorsque la comparaison inclut les refus de construction. En mode SINGLE, l’absence de sortie au même indice que l’entrée entraîne un refus commun, même si les fournisseurs donnent des montants différents. Cette note caractérise exactement cette exception dans un modèle fonctionnel formalisé en Lean.

## Cadre et hypothèses

La spécification [BIP 341, Common signature message](https://bips.dev/341/#common-signature-message) définit la construction du message commun `SigMsg`. Sous ANYONECANPAY, elle prévoit notamment un montant sur huit octets et un script sérialisé sur trente-cinq octets. En mode SINGLE, la transaction doit posséder une sortie au même indice que l’entrée examinée.

Fixons un contexte de transaction $c$, un indice d’entrée valide $i$, un nombre de sorties $n$ et la référence $p$ de la sortie dépensée par cette entrée. Les indices commencent à zéro. Le contexte satisfait la condition `Frame`, qui impose respectivement quatre, quatre, trente-six et quatre octets pour la version, le temps de verrouillage, la référence de sortie et le numéro de séquence.

Le type de signature $t$ appartient à l’ensemble suivant.

$$
t\in\{129,130,131\}.
$$

Ces trois valeurs correspondent respectivement aux combinaisons de ANYONECANPAY avec ALL, NONE et SINGLE.

Chaque fournisseur $f$ associe à une référence une réponse optionnelle. Une réponse présente contient un montant entier naturel $a$ et un script Taproot construit à partir d’un programme de trente-deux octets. Le montant satisfait la borne suivante.

$$
0\leq a<256^8.
$$

Notons $M(f)$ le résultat optionnel de la construction du message pour le contexte et le type fixés. Une construction réussie produit une suite d’octets. Un refus est représenté par une absence de résultat. Le refus en cas de donnée manquante constitue une convention du modèle local.

## Résultat analytique

Pour tous fournisseurs $d$ et $e$ du modèle, l’égalité des résultats optionnels est caractérisée par l’équivalence suivante.

$$
M(d)=M(e)\iff d(p)=e(p)\lor(t=131\land n\leq i).
$$

Lorsque la condition exceptionnelle est fausse, l’égalité des résultats équivaut exactement à l’accord des fournisseurs sur la référence courante. Leurs réponses aux autres références peuvent différer.

## Preuve analytique

Supposons d’abord que les deux constructions réussissent et produisent la même suite d’octets $b$. Chaque fournisseur a nécessairement fourni une réponse présente. Les longueurs imposées par le contexte permettent de retrouver dans $b$ les champs du montant et du script sérialisé aux mêmes positions pour les deux constructions.

La restitution du montant donne l’égalité des deux montants. Pour les scripts, désignons par $q$ et $s$ les programmes Taproot et par $F$ la fonction qui construit leur champ sérialisé dans le message. L’égalité des champs extraits donne

$$
F(q)=F(s).
$$

L’unicité du décodage sur les programmes de trente-deux octets entraîne $q=s$. Les scripts bruts sont donc égaux. Les deux réponses présentes possèdent les mêmes données, ce qui établit $d(p)=e(p)$.

Supposons maintenant que les deux constructions soient refusées. Si les deux fournisseurs répondent par une absence, leurs réponses coïncident. Si au moins une réponse est présente, le refus de la construction correspondante impose simultanément $t=131$ et $n\leq i$. Ces deux possibilités établissent la première implication.

Réciproquement, si $d(p)=e(p)$, la construction déterministe utilise la même réponse dans le même contexte et produit le même résultat optionnel. Enfin, si $t=131$ et $n\leq i$, une construction réussie exigerait $i<n$, ce qui est impossible. Les deux constructions sont donc refusées, indépendamment des réponses fournies. L’équivalence est démontrée.

## Contre-exemple à la réciproque sans exception

Considérons un contexte satisfaisant les quatre contraintes de longueur, avec une entrée d’indice $i=0$ et aucune sortie, soit $n=0$. Fixons $t=131$. Les deux fournisseurs donnent chacun une réponse présente, avec le même script Taproot et des montants respectifs de $1$ et $2$.

Les réponses sont distinctes puisque leurs montants diffèrent. La sortie d’indice zéro manque. Les deux constructions sont donc refusées et donnent néanmoins le même résultat optionnel.

$$
M(d)=M(e).
$$

Ce témoin établit que la présence des deux réponses ne suffit pas à supprimer l’exception SINGLE. Il s’agit d’un contexte du modèle abstrait, sans prétention de validité globale comme transaction Bitcoin.

## Théorèmes formels

La formalisation Lean établit trois résultats complémentaires.

Le théorème `recover_coin` démontre l’égalité des données de deux réponses présentes lorsque les constructions correspondantes réussissent avec la même suite d’octets. Sa preuve compose la restitution du montant et l’unicité du programme Taproot.

Le théorème `agreement_iff` établit les deux implications de la caractérisation pour tous les fournisseurs du modèle, sous les hypothèses `Frame` et `ACP`. Sa preuve distingue les résultats présents et absents de la construction optionnelle.

Le théorème `masked_responses` construit explicitement le contexte sans sortie, les deux réponses présentes de montants distincts et les deux refus communs.

L’audit axiomatique de ces trois déclarations recense `propext`, `Quot.sound` et `Classical.choice`. Les théorèmes portent sur les définitions et les hypothèses du modèle formalisé.

## Contrôles finis

Une vérification complémentaire examine cinq types de signature allant de $128$ à $132$, deux indices d’entrée, quatre nombres de sorties allant de zéro à trois et seize couples ordonnés de réponses. Les quatre réponses possibles sont une absence, une réponse de montant un, une variante de montant deux et une variante de programme Taproot à montant inchangé.

Les $640$ comparaisons réalisées donnent $388$ égalités et $252$ différences. Pour le type $131$ et l’indice $1$, les nombres d’égalités sur seize couples sont successivement $16$, $16$, $4$ et $4$ lorsque le nombre de sorties passe de zéro à trois. Les deux premiers cas correspondent exactement à l’absence de sortie à l’indice requis.

Les types $128$ et $132$ sont rejetés dans le modèle et se situent hors du domaine du théorème. Ces calculs illustrent les frontières de l’énoncé. La démonstration formelle établit le résultat général.

## Portée et limites

L’équivalence concerne les octets du message commun avant son hachage final. Elle ne permet aucune conclusion sur l’égalité des condensats, la validité des signatures, l’inforgeabilité ou la conformité globale aux règles de consensus.

L’accord démontré est ponctuel. Il ne garantit ni l’identité complète des fournisseurs, ni la fidélité de leurs réponses à l’ensemble des sorties effectivement disponibles, ni la conformité du comportement d’un cache logiciel.

La borne sur huit octets autorise des montants qui dépassent le domaine monétaire admissible de Bitcoin. Une correspondance avec `CAmount` et `MoneyRange` demanderait des restrictions et une preuve supplémentaires.

La correspondance avec Bitcoin Core exige également de préciser la relation entre la référence de sortie, l’indice de l’entrée, les données disponibles dans le cache et le comportement adopté lorsque ces données manquent.

Le résultat précise les conditions de reconstruction du message pour une dépense Taproot par clé. La vérification complète de la signature reste hors de son périmètre. Aucune priorité bibliographique particulière n’est revendiquée.

## Références

- [BIP 341, Common signature message](https://bips.dev/341/#common-signature-message), définition des types admissibles, refus de SINGLE sans sortie correspondante, champs propres à ANYONECANPAY et engagement sur la sortie correspondante.
- [BIP 341, Taproot key path spending signature validation](https://bips.dev/341/#taproot-key-path-spending-signature-validation), articulation entre la construction du message et la validation par clé.
- [BIP 340, Verification](https://bips.dev/340/#verification), procédure de vérification Schnorr dont les garanties restent extérieures au présent résultat.
- [Bitcoin Core 28.0, SignatureHashSchnorr](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1478), référence d’implémentation pour l’étude de correspondance avec la construction du message.

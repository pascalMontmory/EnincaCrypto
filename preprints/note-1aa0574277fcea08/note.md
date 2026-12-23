# Identité des références de sortie Bitcoin et accord des consultations

Une référence de sortie Bitcoin associe un identifiant de transaction à un indice de sortie. Lorsque l’identifiant comporte 32 octets dans l’ordre de transmission et que l’indice tient sur 32 bits non signés, deux références ont les mêmes champs si et seulement si toutes les fonctions de consultation donnent le même résultat sur leurs représentations sérialisées. La preuve repose sur la restitution des champs et sur une fonction capable de distinguer deux représentations différentes. Elle explique pourquoi une consultation particulière ne suffit pas et pourquoi la borne numérique intervient. L’application de ce résultat abstrait au message de signature Taproot reste conditionnelle.

## Contexte et hypothèses

La [spécification BIP 341, section « Common signature message »](https://bips.dev/341/#common-signature-message) prévoit, lorsque le drapeau `ANYONECANPAY` est actif, un champ `outpoint` de 36 octets pour l’entrée courante. Il comprend 32 octets d’identifiant de transaction et quatre octets d’indice en ordre petit-boutiste.

La définition de [`COutPoint` dans Bitcoin Core v28.0, lignes 27 à 52](https://github.com/bitcoin/bitcoin/blob/v28.0/src/primitives/transaction.h#L27-L52) associe les champs `hash` et `n`. Le second désigne la position de la sortie dans le vecteur `vout` de la transaction référencée. Cette position se distingue du rang de l’entrée courante dans la transaction qui dépense cette sortie.

Soit $B$ l’ensemble des listes finies d’octets. On considère deux identifiants $h$ et $g$ appartenant à $B$, déjà exprimés dans l’ordre de transmission, et deux indices naturels $i$ et $j$.

Les identifiants ont chacun une longueur de 32 octets.

$$|h|=|g|=32.$$

Les indices satisfont les deux bornes suivantes.

$$i<2^{32}.$$

$$j<2^{32}.$$

Pour tout entier naturel $n$, on note $E(n)$ la liste de ses quatre octets de poids faible, ordonnés du moins significatif au plus significatif. Pour chaque entier $k$ compris entre 0 et 3 inclus, l’octet de rang $k$ est le reste de la division par 256 du quotient entier de $n$ par $256^k$.

On définit $K(h,i)$ comme la liste obtenue en plaçant les quatre octets de $E(i)$ à la suite des octets de $h$.

$$|K(h,i)|=32+4=36.$$

Cette propriété de longueur reste vraie pour tout indice naturel, y compris au-delà du domaine de restitution exacte.

## Énoncé analytique

Une consultation est une fonction totale de $B$ vers un ensemble de réponses comprenant une valeur d’absence et au moins une valeur de présence. Dans le modèle formel, le type des réponses est `Option Coin`. Une réponse présente contient un montant borné et un script de la forme prévue par le modèle.

On désigne par $D$ l’ensemble de toutes ces fonctions. Sous les hypothèses précédentes, les trois propositions suivantes sont équivalentes.

1. Les identifiants sont égaux, $h=g$, et les indices sont égaux, $i=j$.
2. Les représentations sont égales, $K(h,i)=K(g,j)$.
3. Pour toute consultation $d$ appartenant à $D$, les réponses sont égales, $d(K(h,i))=d(K(g,j))$.

La troisième proposition compare les réponses d’une même fonction aux deux arguments, pour chaque fonction possible. L’absence de résultat fait partie des réponses comparées.

## Preuve analytique

L’égalité des champs entraîne celle des représentations par substitution.

Réciproquement, supposons les deux représentations égales. L’extraction de leurs 32 premiers octets donne $h=g$. La suppression de ces mêmes octets donne $E(i)=E(j)$.

Pour une liste de quatre octets $b$, dont les positions sont numérotées à partir de zéro, la lecture petit-boutiste est donnée par

$$L(b)=b_0+256b_1+256^2b_2+256^3b_3.$$

La décomposition en base 256 assure, pour tout naturel $n<2^{32}$, que

$$L(E(n))=n.$$

En effet, les quatre chiffres de poids faible suffisent à représenter tout naturel strictement inférieur à $256^4=2^{32}$. En appliquant cette identité aux deux suffixes égaux, on obtient $i=j$. Les deux premières propositions sont donc équivalentes.

Considérons maintenant deux listes arbitraires $x$ et $y$ appartenant à $B$. Si $x=y$, toute fonction de consultation donne la même réponse sur ces deux arguments.

Pour établir la réciproque, fixons une réponse présente $c$ et désignons par $a$ la réponse d’absence. Ces deux valeurs sont distinctes. On définit la consultation ponctuelle associée à $x$ par

$$p_x(z)=\begin{cases}c&z=x\\a&z\neq x\end{cases}$$

Lorsque les listes $x$ et $y$ sont distinctes, cette fonction satisfait $p_x(x)=c$ et $p_x(y)=a$. Elle appartient à $D$ et distingue donc les deux listes. L’accord de toutes les consultations impose ainsi $x=y$.

Cette équivalence vaut pour toutes les listes d’octets. Son application aux deux représentations de sortie établit l’équivalence entre les deuxième et troisième propositions. Avec la restitution des champs démontrée précédemment, elle achève la preuve.

## Théorèmes formels en Lean

La formalisation comprend huit théorèmes dans l’espace de noms `EnincaCrypto.KeyPath.OutpointKey`.

`width` établit la longueur de 36 octets à partir de la seule hypothèse de longueur de l’identifiant.

`fields` démontre l’équivalence entre égalité des représentations et égalité des champs sous les deux hypothèses de longueur et les deux bornes numériques. La preuve utilise les projections de listes et le théorème `InputIndex.restore` de restitution de l’encodage petit-boutiste.

`observations` établit, pour deux listes quelconques, l’équivalence entre leur égalité et l’accord universel des consultations. La fonction ponctuelle formelle renvoie `some unitCoin` sur la liste choisie et `none` ailleurs.

`criterion` compose les deux équivalences précédentes. Sous les hypothèses de longueur et de borne numérique, il établit que l’accord de toutes les fonctions de type `AmountOrigin.Lookup` sur les deux clés équivaut à l’égalité simultanée des identifiants et des indices.

Les quatre autres théorèmes, `outputs`, `identifiers`, `exchanged` et `boundary`, établissent les témoins et les cas limites détaillés ci-dessous.

L’audit des dépendances indique que `exchanged` ne dépend d’aucun axiome. Les théorèmes `width`, `observations` et `identifiers` utilisent `propext`. Les théorèmes `fields`, `criterion`, `outputs` et `boundary` utilisent `propext`, `Classical.choice` et `Quot.sound`.

## Témoins de séparation et cas limites

À identifiant admissible fixé, les indices 1 et 256 produisent les suffixes suivants, écrits dans l’ordre de transmission.

$$E(1)=(1,0,0,0).$$

$$E(256)=(0,1,0,0).$$

Le théorème `outputs` établit qu’une consultation ponctuelle distingue les deux représentations. La consultation constante `fixed` donne la même réponse pour les deux. L’accord d’une seule consultation ne permet donc pas, en général, de retrouver l’identité des champs.

Le théorème `exchanged` vérifie que la permutation des deux premiers octets échange ces deux suffixes. Après cette permutation, la lecture petit-boutiste du premier suffixe donne 256 et celle du second donne 1. Cet exemple montre que l’ordre des octets intervient dans la restitution de l’indice.

Le théorème `identifiers` considère deux identifiants distincts de 32 octets associés au même indice naturel. Une consultation ponctuelle distingue leurs représentations. Cette séparation repose entièrement sur les préfixes et reste valable sans borne supérieure sur l’indice commun.

Le théorème `boundary` établit la restitution exacte du plus grand indice admissible.

$$L(E(2^{32}-1))=2^{32}-1.$$

La valeur correspondante est $4294967295$. Sa représentabilité arithmétique demeure compatible avec l’emploi de cette même valeur dans la convention `NULL_INDEX` de Bitcoin Core. La représentabilité seule ne détermine pas la validité d’une référence de sortie.

Au premier dépassement de la borne, les quatre octets de poids faible sont nuls.

$$E(2^{32})=E(0)=(0,0,0,0).$$

La lecture petit-boutiste restitue alors zéro.

$$L(E(2^{32}))=0.$$

Par conséquent, pour tout préfixe $h$,

$$K(h,2^{32})=K(h,0).$$

Toutes les consultations donnent alors la même réponse pour deux indices naturels distincts. Ce témoin montre pourquoi la restitution exacte exige une restriction du domaine numérique. Il décrit la troncature du modèle défini sur les naturels. Dans Bitcoin Core v28.0, le champ `n` est déclaré de type `uint32_t`.

## Portée pour le message de signature Taproot

L’application à BIP 341 exige d’établir que les octets du champ `outpoint` de l’entrée courante correspondent effectivement à $K(h,i)$ pour l’identifiant et l’indice de la sortie considérée. Sous cette hypothèse et lorsque `ANYONECANPAY` est actif, le critère démontré s’applique à la clé utilisée pour la consultation.

La vérification de la longueur du champ ne suffit pas à établir cette correspondance. Il reste à justifier l’origine des octets, leur ordre et la fidélité de la consultation à la sortie référencée.

Lorsque `ANYONECANPAY` est inactif, le champ `input_index` désigne le rang de l’entrée courante. Le critère portant sur l’indice de sortie ne se transpose pas directement à ce champ.

Pour une famille restreinte de consultations, la réciproque exige une propriété de séparation. Toute paire de clés distinctes doit pouvoir être distinguée par au moins un membre de cette famille. Une vue concrète des sorties non dépensées exige une justification indépendante de cette propriété.

Le résultat est un corollaire de la restitution de l’encodage borné, des propriétés de projection des listes et de la séparation par une fonction ponctuelle. Aucune priorité scientifique particulière n’est revendiquée.

La démonstration ne certifie ni la provenance des sorties non dépensées, ni la fidélité d’un cache, ni la validité monétaire des réponses, ni la conformité du sérialiseur C++, ni l’égalité des messages de signature complets. La vérification des signatures, les garanties cryptographiques et la validation globale des règles de consensus restent hors de son périmètre.

## Références

[BIP 341 — Taproot, section « Common signature message »](https://bips.dev/341/#common-signature-message), passages relatifs à la représentation des entiers, à `ANYONECANPAY`, au champ `outpoint` et à `input_index`.

[Bitcoin Core v28.0 — `COutPoint`, lignes 27 à 52](https://github.com/bitcoin/bitcoin/blob/v28.0/src/primitives/transaction.h#L27-L52), définition des champs, ordre de sérialisation, comparaison et convention de nullité.

[BIP 340 — Schnorr Signatures for secp256k1, section « Verification »](https://bips.dev/340/#verification), pour situer la vérification de signature en aval de la construction du message.

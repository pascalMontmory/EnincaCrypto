# Publications · EnincaCrypto

[Accueil](../README.md) · [English home](../README.en.md) · [Catalogue Lean](../docs/CATALOGUE.md) · [Lean catalogue](../docs/CATALOGUE.en.md)

**Ordre de lecture conseillé.** Commencer par la synthèse sur les confirmations. Les quatre notes suivantes précisent les hypothèses de cette synthèse. Les études sur les coûts et les probabilités peuvent se lire indépendamment.

**Suggested reading order.** Start with the overview of confirmations. The next four notes explain the assumptions behind it. The cost and probability studies can be read independently.

## Bitcoin · Consensus

### [Stabilité des confirmations Bitcoin sur un horizon fini](note-47083a21bb23e5fa/note.md)

Une garantie à chaque ronde suffit-elle pour tout un intervalle ? La synthèse distingue le cumul des risques et la garantie issue d’un événement commun. Le transfert au protocole complet reste à établir.

**[Stability of Bitcoin Confirmations over a Finite Horizon](note-47083a21bb23e5fa/note.en.md)**

The overview compares adding per-round failure bounds with using one event covering the entire interval. Applying the full argument to the protocol remains open.

[PDF français](note-47083a21bb23e5fa/paper.fr.pdf) · [English PDF](note-47083a21bb23e5fa/paper.pdf) · [Lean](../lean/EnincaCrypto/Prefix.lean)

### [Retrait des derniers blocs et conservation du préfixe d’une chaîne](note-f95bc88be9d2fde3/note.md)

Lorsque la chaîne contient plus de k blocs, retirer les k derniers détermine un préfixe unique. La note identifie son dernier bloc et les positions à comparer dans la seconde chaîne.

**[Removing the Last Blocks and Preserving the Prefix of a Chain](note-f95bc88be9d2fde3/note.en.md)**

For a chain longer than k blocks, removing the last k determines a unique prefix. The note identifies its last block and the positions to compare in the second chain.

[PDF français](note-f95bc88be9d2fde3/paper.fr.pdf) · [English PDF](note-f95bc88be9d2fde3/paper.pdf) · [Lean](../lean/EnincaCrypto/LongPrefix.lean)

### [Préfixe commun et conservation du bloc de genèse](note-eb9313aa61069ffe/note.md)

Faut-il conserver la genèse lorsqu’on retire tous les blocs ? Les deux conventions donnent le même test de préfixe si les chaînes partagent leur genèse et que la cible reste entière.

**[Common Prefix and Preservation of the Genesis Block](note-eb9313aa61069ffe/note.en.md)**

Keeping the genesis block or allowing an empty prefix gives the same prefix test when the chains share their genesis and the target chain remains intact.

[PDF français](note-eb9313aa61069ffe/paper.fr.pdf) · [English PDF](note-eb9313aa61069ffe/paper.pdf) · [Lean](../lean/EnincaCrypto/Genesis.lean)

### [Provenance temporelle des chaînes honnêtes et préfixe commun](note-bb14b65274b1dc10/note.md)

Le modèle relie la chaîne détenue par un mineur honnête à une adoption honnête antérieure ou simultanée. Cette correspondance permet de traiter aussi deux lectures à la même ronde.

**[Temporal Provenance of Honest Chains and the Common Prefix Property](note-bb14b65274b1dc10/note.en.md)**

The model traces an honest miner’s chain to an honest adoption at or before the observation. This also covers two observations in the same round.

[PDF français](note-bb14b65274b1dc10/paper.fr.pdf) · [English PDF](note-bb14b65274b1dc10/paper.pdf) · [Lean](../lean/EnincaCrypto/Observation.lean)

### [Couverture temporelle et stabilité des préfixes dans un modèle de blockchain](note-9244db78f0a7afc8/note.md)

La note caractérise les conditions qui permettent à un événement favorable de couvrir plusieurs observations. La conservation des préfixes exige aussi des hypothèses individuelles de permanence.

**[Temporal Coverage and Prefix Stability in a Blockchain Model](note-9244db78f0a7afc8/note.en.md)**

The note characterises when a single favourable event covers several observations. Preserving the prefixes also requires individual permanence assumptions.

[PDF français](note-9244db78f0a7afc8/paper.fr.pdf) · [English PDF](note-9244db78f0a7afc8/paper.pdf) · [Lean](../lean/EnincaCrypto/Coverage.lean)

### [Stabilité des préfixes lors de lectures simultanées](note-ff77bb96024e36a6/note.md)

Une garantie de préfixe commun portant sur toutes les observations strictement ultérieures suffit-elle à garantir l’accord de deux mineurs honnêtes au même instant ? Dans le modèle déterministe fini étudié ici, la réponse est négative. Une condition supplémentaire de relecture exacte permet cependant de retrouver cet accord avant la dernière observation.

**[Prefix Stability Under Simultaneous Reads](note-ff77bb96024e36a6/note.en.md)**

Does a common-prefix guarantee covering all strictly later observations suffice to ensure agreement between two honest miners at the same instant? In the finite deterministic model studied here, the answer is negative. An additional exact rereading condition nevertheless allows us to recover this agreement before the final observation.

[PDF français](note-ff77bb96024e36a6/paper.fr.pdf) · [English PDF](note-ff77bb96024e36a6/paper.pdf) · [Lean](../lean/EnincaCrypto/Simultaneous.lean)

### [La stabilité future des chaînes implique-t-elle leur accord simultané ?](note-f99bf66978ab79ec/note.md)

Une propriété de stabilité affirme qu'après le retrait des $k$ derniers blocs d'une chaîne honnête, le préfixe obtenu est un préfixe de toute chaîne honnête observée ultérieurement. Si les observations considérées sont strictement postérieures à l'observation initiale, cette propriété suffit-elle à garantir également l'accord au même instant ?

**[Does Future Chain Stability Imply Simultaneous Agreement?](note-f99bf66978ab79ec/note.en.md)**

A stability property states that, after removing the last $k$ blocks from an honest chain, the resulting prefix is a prefix of every honest chain observed subsequently. If the observations under consideration occur strictly after the initial observation, is this property sufficient to guarantee agreement at the same instant as well?

[PDF français](note-f99bf66978ab79ec/paper.fr.pdf) · [English PDF](note-f99bf66978ab79ec/paper.pdf) · [Lean](../lean/EnincaCrypto/Simultaneous.lean)

## Coûts et probabilités · Costs and probability

### EC-01 – EC-04 · Seuils uniformes et coût moyen dans les familles finies

*17 décembre 2026 · 17 December 2026*

Pour une famille finie fixée, le maximum des seuils individuels fournit un seuil commun. Lorsque la famille varie, la note précise les contrôles supplémentaires et explique pourquoi la fréquence des coûts élevés ne suffit pas à borner la moyenne.

**Uniform thresholds and mean cost in finite families**

Taking the largest individual threshold works for a fixed finite family. The study examines changing families and explains why the frequency of high costs alone cannot bound the mean.

[PDF français](uniform-thresholds-and-mean-cost/paper.fr.pdf) · [English PDF](uniform-thresholds-and-mean-cost/paper.pdf) · [9 preuves Lean / proofs](uniform-thresholds-and-mean-cost/proof-guide.md)

### EC-05 · [Variation totale et stabilité du coût moyen](../docs/programs/enincacrypto/EC-05.md)

*17 décembre 2026 · 17 December 2026*

Pour un même coût non négatif, si les deux seconds moments sont au plus M et la variation totale vaut δ, l’écart des moyennes est au plus √(Mδ). La constante 1 est optimale. La preuve est analytique.

**[Total variation and stability of mean cost](../docs/programs/enincacrypto/EC-05.en.md)**

For the same nonnegative cost, if both second moments are at most M and total variation is δ, the means differ by at most √(Mδ). The constant 1 is sharp. The proof is analytical.

[PDF français](total-variation/paper.fr.pdf) · [English PDF](total-variation/paper.pdf)

### [Maximum de variables de Bernoulli et probabilité d’une réunion](note-e0352545be7edafd/note.md)

Sans hypothèse d’indépendance, la probabilité d’au moins un succès peut prendre toute valeur entre la plus grande probabilité individuelle et la somme des probabilités plafonnée à 1. La note donne une construction pour chaque valeur. Cette construction reste à formaliser en Lean.

**[The Maximum of Bernoulli Random Variables and the Probability of a Union](note-e0352545be7edafd/note.en.md)**

Without independence, the probability of at least one success ranges from the largest individual probability to the sum capped at one. The note constructs a joint distribution for each value. The construction still awaits Lean formalisation.

[PDF français](note-e0352545be7edafd/paper.fr.pdf) · [English PDF](note-e0352545be7edafd/paper.pdf)

## Autres études · Other studies

### [Séparation des entrées du hachage étiqueté dans Bitcoin](note-e2587a0b2c798901/note.md)

Le hachage étiqueté employé dans Bitcoin ajoute au message un préfixe constitué de deux copies de l’empreinte d’une étiquette. Cette construction permet de caractériser exactement les couples formés d’une étiquette et d’un message qui produisent la même suite d’octets avant le hachage final.

**[Separation of Tagged Hash Inputs in Bitcoin](note-e2587a0b2c798901/note.en.md)**

Tagged hashing in Bitcoin prepends two copies of a tag digest to the message. This construction allows an exact characterization of the tag–message pairs that produce the same byte sequence before the final hash operation.

[PDF français](note-e2587a0b2c798901/paper.fr.pdf) · [English PDF](note-e2587a0b2c798901/paper.pdf) · [Lean](../lean/EnincaCrypto/TaggedInput.lean)

### [BIP 340 — Correction de la signature avant autovérification](note-9550a1dc0733fe83/note.md)

La spécification BIP 340 — Schnorr Signatures for secp256k1 décrit un algorithme qui construit une signature de 64 octets, puis vérifie cette signature avant de la restituer. La question étudiée consiste à établir que la signature intermédiaire satisfait déjà toutes les conditions de vérification.

**[BIP 340 — Signature Correctness Before Self-Verification](note-9550a1dc0733fe83/note.en.md)**

The BIP 340 — Schnorr Signatures for secp256k1 specification describes an algorithm that constructs a 64-byte signature and then verifies it before returning it. The question addressed here is whether the intermediate signature already satisfies all verification conditions.

[PDF français](note-9550a1dc0733fe83/paper.fr.pdf) · [English PDF](note-9550a1dc0733fe83/paper.pdf) · [Lean](../lean/EnincaCrypto/Precheck.lean)

### [BIP 340 — Quand l’abscisse suffit-elle à restituer un point ?](note-c018ff6be3de1dba/note.md)

La spécification BIP 340 représente une clé publique par les 32 octets de son abscisse. Lors du décodage, la fonction `lift_x` sélectionne le point dont l’ordonnée canonique est paire. Cette convention intervient dans la vérification des signatures de Schnorr et dans la reconstruction de la clé interne de Taproot.

**[BIP 340 — When Is the x-Coordinate Sufficient to Recover a Point?](note-c018ff6be3de1dba/note.en.md)**

The BIP 340 specification represents a public key by the 32-byte encoding of its x-coordinate. During decoding, the `lift_x` function selects the point whose canonical y-coordinate is even. This convention is used in Schnorr signature verification and in the reconstruction of the Taproot internal key.

[PDF français](note-c018ff6be3de1dba/paper.fr.pdf) · [English PDF](note-c018ff6be3de1dba/paper.pdf) · [Lean](../lean/EnincaCrypto/Canonical.lean)

### [Taproot — Fidélité de l’index d’entrée dans le message de signature](note-47380f7842e18eb5/note.md)

Dans une dépense Taproot par clé, le message de signature doit identifier l’entrée concernée. Pour les quatre types de signature sans ANYONECANPAY, nous démontrons que l’encodage canonique de son index sur quatre octets permet de retrouver exactement cet index dans le message construit, sous la borne stricte $2^{32}$. Le champ commence à la position 170 ou 138 selon le type de signature. Un contre-exemple montre pourquoi la seule vérification de sa longueur ne garantit pas sa fidélité. Ce résultat établit une propriété locale de sérialisation dans un modèle formel de Bitcoin.

**[Taproot — Fidelity of the Input Index in the Signature Message](note-47380f7842e18eb5/note.en.md)**

In a Taproot key path spend, the signature message must identify the input being spent. For the four signature hash types without ANYONECANPAY, we prove that the canonical four-byte encoding of the input index allows that index to be recovered exactly from the constructed message, subject to the strict upper bound $2^{32}$. The field starts at offset 170 or 138, depending on the signature hash type. A counterexample shows why checking the field length alone cannot guarantee its fidelity. This result establishes a local serialization property in a formal model of Bitcoin.

[PDF français](note-47380f7842e18eb5/paper.fr.pdf) · [English PDF](note-47380f7842e18eb5/paper.pdf) · [Lean](../lean/EnincaCrypto/InputIndex.lean)

### [Sérialisation de la longueur d’une annexe Taproot](note-eab3a853f5d8f4c0/note.md)

Dans une dépense Taproot par clé, le calcul du message de signature tient compte de la présence éventuelle d’une annexe. Sa longueur inclut le marqueur initial et reçoit un préfixe CompactSize. La confrontation de la spécification BIP 341 avec Bitcoin Core 28.0 permet de déterminer les octets de ce préfixe, ses conditions de minimalité et ses changements de largeur. Compter uniquement les octets qui suivent le marqueur modifie toujours le préfixe. Cette étude établit également la restriction de longueur nécessaire à l’application de SHA-256. Les propriétés du codage CompactSize présentées ici sont démontrées analytiquement.

**[Serializing the Length of a Taproot Annex](note-eab3a853f5d8f4c0/note.en.md)**

In a Taproot key path spend, the construction of the signature message accounts for the possible presence of an annex. Its length includes the initial marker and is encoded as a CompactSize prefix. Comparing the BIP 341 specification with Bitcoin Core 28.0 establishes the exact bytes of this prefix, its minimality requirements, and the thresholds at which its width changes. Counting only the bytes following the marker always changes the prefix. This study also establishes the message length restriction required by SHA-256. The CompactSize encoding properties presented here are proved analytically.

[PDF français](note-eab3a853f5d8f4c0/paper.fr.pdf) · [English PDF](note-eab3a853f5d8f4c0/paper.pdf)

### [Codage canonique de la longueur d’une annexe Taproot](note-cd5599ea7ea64821/note.md)

Dans Bitcoin, une annexe Taproot présente commence par un octet marqueur qui compte dans sa longueur. Cette longueur est écrite au format CompactSize avant les octets de l’annexe. Nous démontrons que la lecture d’un préfixe canonique restitue exactement sa valeur et conserve tous les octets suivants. Réciproquement, toute lecture réussie impose cette écriture canonique. Nous déterminons les trois seuils auxquels l’omission du marqueur dans le calcul de la longueur réduit la largeur du préfixe, ainsi que la borne de longueur applicable avant hachage. Une formalisation en Lean établit ces propriétés et leur application à un modèle de construction du message de signature.

**[Canonical Encoding of Taproot Annex Lengths](note-cd5599ea7ea64821/note.en.md)**

In Bitcoin, a Taproot annex, when present, begins with a marker byte that counts towards its length. This length is encoded in CompactSize format before the annex bytes. We prove that reading a canonical prefix recovers its exact value and preserves all subsequent bytes. Conversely, every successful read requires the canonical encoding. We determine the three thresholds at which excluding the marker from the length calculation reduces the prefix width, together with the length bound applicable before hashing. A Lean formalization establishes these properties and their application to a model of signature message construction.

[PDF français](note-cd5599ea7ea64821/paper.fr.pdf) · [English PDF](note-cd5599ea7ea64821/paper.pdf) · [Lean](../lean/EnincaCrypto/CompactSize.lean)

### [Longueur exacte du message de signature Taproot par clé](note-46e86f8783172a86/note.md)

La spécification Bitcoin BIP 341 fixe à 206 octets la longueur maximale du message de signature Taproot. Nous démontrons en Lean la formule exacte de cette longueur pour un constructeur abstrait couvrant les sept types de signature autorisés, avec ou sans annexe. Nous caractérisons les configurations qui atteignent le maximum et établissons que chacune des quatorze configurations est réalisable dans le modèle. Deux exemples précisent le rôle des hypothèses de largeur et celui de la sortie correspondante en mode SINGLE. Le résultat porte sur la taille du message avant hachage et exclut l’octet d’époque.

**[Exact Length of the Taproot Key-Path Signature Message](note-46e86f8783172a86/note.en.md)**

Bitcoin Improvement Proposal 341 specifies a maximum length of 206 bytes for the Taproot signature message. We prove in Lean an exact length formula for an abstract message constructor covering all seven permitted signature hash types, with or without an annex. We characterize the configurations that attain the maximum and establish that all fourteen configurations are realizable in the model. Two examples clarify the roles of the field width assumptions and the corresponding output in SINGLE mode. The result concerns the message length before hashing and excludes the epoch byte.

[PDF français](note-46e86f8783172a86/paper.fr.pdf) · [English PDF](note-46e86f8783172a86/paper.pdf) · [Lean](../lean/EnincaCrypto/SigMsgLength.lean)

### [Taproot et ANYONECANPAY — Conditions exactes de construction du message de signature](note-c436ad77b57fce9b/note.md)

Dans une dépense Taproot par clé, le mode ANYONECANPAY exige de connaître le montant et le script de la sortie dépensée. Le mode SINGLE impose en outre l’existence d’une sortie de la transaction au même indice que l’entrée vérifiée. Nous caractérisons exactement le succès d’un constructeur de message qui consulte un fournisseur susceptible de ne renvoyer aucune donnée. La preuve distingue deux causes de refus incompatibles et montre que seule la réponse du fournisseur pour la référence courante influence le résultat. Ces propriétés sont formalisées en Lean. La provenance effective des données et la validité de la signature restent à établir séparément.

**[Taproot and ANYONECANPAY — Exact Conditions for Constructing the Signature Message](note-c436ad77b57fce9b/note.en.md)**

In a Taproot key path spend, ANYONECANPAY requires knowledge of the amount and script of the spent output. SINGLE additionally requires a transaction output at the same index as the input being verified. We characterize exactly when a message builder succeeds when querying a provider that may return no data. The proof distinguishes two mutually exclusive causes of failure and shows that only the provider’s response for the current outpoint affects the result. These properties are formalized in Lean. The actual provenance of the data and the validity of the signature remain to be established separately.

[PDF français](note-c436ad77b57fce9b/paper.fr.pdf) · [English PDF](note-c436ad77b57fce9b/paper.pdf) · [Lean](../lean/EnincaCrypto/Lookup.lean)

### [Taproot et ANYONECANPAY — Quand deux messages identiques révèlent-ils les mêmes données ?](note-47be0cef69dafad1/note.md)

Dans une dépense Taproot par clé, le mode ANYONECANPAY incorpore au message de signature le montant et le script de la sortie dépensée. À contexte fixé, deux fournisseurs qui produisent avec succès le même message ont nécessairement fourni les mêmes données pour cette entrée. Une exception apparaît lorsque la comparaison inclut les refus de construction. En mode SINGLE, l’absence de sortie au même indice que l’entrée entraîne un refus commun, même si les fournisseurs donnent des montants différents. Cette note caractérise exactement cette exception dans un modèle fonctionnel formalisé en Lean.

**[Taproot and ANYONECANPAY — When Do Identical Messages Imply Identical Data?](note-47be0cef69dafad1/note.en.md)**

In a Taproot key path spend, ANYONECANPAY includes the amount and script of the spent output in the signature message. For a fixed context, two providers that successfully produce the same message must have supplied identical data for the input in question. An exception arises when the comparison includes failures to construct the message. Under SINGLE, the absence of an output at the same index as the input causes both constructions to fail, even when the providers supply different amounts. This note characterizes that exception precisely in a functional model formalized in Lean.

[PDF français](note-47be0cef69dafad1/paper.fr.pdf) · [English PDF](note-47be0cef69dafad1/paper.pdf) · [Lean](../lean/EnincaCrypto/AgreementConverse.lean)

### [Montants Bitcoin sur huit octets et admissibilité monétaire](note-242db7ef174601ec/note.md)

Dans le message de signature Taproot, l’option `ANYONECANPAY` impose de représenter sur huit octets le montant de la sortie dépensée par l’entrée courante. Pour un entier naturel inférieur à $2^{64}$, la lecture signée restitue exactement sa valeur si et seulement si celle-ci est inférieure à $2^{63}$. Le contrôle monétaire impose une borne plus restrictive de $2\,100\,000\,000\,000\,000$ satoshis inclus. La formalisation Lean établit ces deux équivalences et leur application au champ extrait du message, sous des hypothèses explicites de construction et de consultation de la sortie antérieure.

**[Eight-Byte Bitcoin Amounts and Monetary Validity](note-242db7ef174601ec/note.en.md)**

In the Taproot signature message, the `ANYONECANPAY` option requires the amount of the output spent by the current input to be represented in eight bytes. For a natural number less than $2^{64}$, signed interpretation recovers its value exactly if and only if that value is less than $2^{63}$. The monetary range check imposes a stricter inclusive upper bound of $2\,100\,000\,000\,000\,000$ satoshis. The Lean formalization establishes both equivalences and their application to the field extracted from the message under explicit assumptions concerning message construction and previous output lookup.

[PDF français](note-242db7ef174601ec/paper.fr.pdf) · [English PDF](note-242db7ef174601ec/paper.pdf) · [Lean](../lean/EnincaCrypto/AmountRange.lean)

### [Taproot sous ANYONECANPAY : conditions d’accord entre un cache et un fournisseur de données](note-c0c7045fbf345b13/note.md)

Lors de la construction du message de signature Taproot, un fournisseur de données et un cache peuvent produire des réponses différentes pour une même entrée. Cette note établit les conditions nécessaires et suffisantes de leur accord dans un modèle abstrait de Bitcoin Core 28.0. Elle distingue le refus ordinaire du déclenchement d’une assertion et précise les hypothèses permettant de retrouver le montant et le script dans le message construit. Des contre-exemples montrent pourquoi la disponibilité des données ne garantit pas leur identité.

**[Taproot under ANYONECANPAY: Conditions for Agreement Between a Cache and a Data Provider](note-c0c7045fbf345b13/note.en.md)**

When constructing a Taproot signature message, a data provider and a cache may return different outcomes for the same input. This note establishes necessary and sufficient conditions for agreement in an abstract model of Bitcoin Core 28.0. It distinguishes ordinary failure from assertion failure and specifies the assumptions under which the amount and script can be recovered from the constructed message. Counterexamples show why data availability does not guarantee data identity.

[PDF français](note-c0c7045fbf345b13/paper.fr.pdf) · [English PDF](note-c0c7045fbf345b13/paper.pdf) · [Lean](../lean/EnincaCrypto/Cache.lean)

### [Conservation des valeurs et des refus lors du décodage des signatures BIP 340](note-08ba56835a63cdd2/note.md)

La vérification d’une signature de Schnorr selon BIP 340 exige la lecture de deux entiers soumis à des seuils différents. À quelles conditions peut-on remplacer leur décodeur tout en préservant les valeurs admissibles et les refus ? Sur les mots de 32 octets, il suffit de conserver les observations au seuil le plus élevé. Ce résultat fournit un critère nécessaire et suffisant fondé sur la restitution des valeurs admissibles et le maintien des refus. Deux exemples précisent la portée de ce critère. Une formalisation Lean établit également la conservation du prédicat de vérification lorsque seuls ses deux arguments numériques sont remplacés.

**[Preserving Values and Rejections When Decoding BIP 340 Signatures](note-08ba56835a63cdd2/note.en.md)**

Verifying a Schnorr signature under BIP 340 requires decoding two integers subject to different thresholds. Under what conditions can their decoder be replaced while preserving admissible values and rejections? For 32-byte words, preserving the observations at the higher threshold suffices. This result yields a necessary and sufficient criterion based on recovering admissible values and preserving rejections. Two examples clarify the scope of the criterion. A Lean formalization also establishes that the verification predicate is preserved when only its two numerical arguments are replaced.

[PDF français](note-08ba56835a63cdd2/paper.fr.pdf) · [English PDF](note-08ba56835a63cdd2/paper.pdf) · [Lean](../lean/EnincaCrypto/GuardedDecode.lean)

- [Français](note-79b00109b8579876/note.md) · [PDF](note-79b00109b8579876/paper.fr.pdf) · [English](note-79b00109b8579876/note.en.md) · [PDF](note-79b00109b8579876/paper.pdf)

- [Français](note-894a26e4c23e83ea/note.md) · [PDF](note-894a26e4c23e83ea/paper.fr.pdf) · [English](note-894a26e4c23e83ea/note.en.md) · [PDF](note-894a26e4c23e83ea/paper.pdf)

- [Français](note-c119e55e27e362e4/note.md) · [PDF](note-c119e55e27e362e4/paper.fr.pdf) · [English](note-c119e55e27e362e4/note.en.md) · [PDF](note-c119e55e27e362e4/paper.pdf)

- [Français](note-d08e2f013fb4fa29/note.md) · [PDF](note-d08e2f013fb4fa29/paper.fr.pdf) · [English](note-d08e2f013fb4fa29/note.en.md) · [PDF](note-d08e2f013fb4fa29/paper.pdf)

- [Français](note-d86beb2c01f1141f/note.md) · [PDF](note-d86beb2c01f1141f/paper.fr.pdf) · [English](note-d86beb2c01f1141f/note.en.md) · [PDF](note-d86beb2c01f1141f/paper.pdf)

- [Français](note-1aa0574277fcea08/note.md) · [PDF](note-1aa0574277fcea08/paper.fr.pdf) · [English](note-1aa0574277fcea08/note.en.md) · [PDF](note-1aa0574277fcea08/paper.pdf)

- [Français](note-a221164eff1bc718/note.md) · [PDF](note-a221164eff1bc718/paper.fr.pdf) · [English](note-a221164eff1bc718/note.en.md) · [PDF](note-a221164eff1bc718/paper.pdf)

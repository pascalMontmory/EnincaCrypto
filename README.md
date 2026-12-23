# EnincaCrypto

**Français** · [English](README.en.md) · [Publications et résumés](preprints/) · [329 théorèmes](docs/CATALOGUE.md) · [Programme](docs/PROGRAMME.md) · [Graphes de recherche](docs/GRAPHES.md)

**Que peut-on déduire d’une garantie mathématique sur Bitcoin ?** EnincaCrypto étudie deux situations où la réponse dépend des hypothèses. Une transaction peut sembler stable à un instant donné. Un calcul peut être peu coûteux en moyenne. Dans chaque cas, que faut-il de plus pour que la garantie tienne dans toutes les situations considérées ?

## Bitcoin · Quand une confirmation reste-t-elle acquise ?

Alice voit une transaction dans un bloc suivi de six autres blocs. Plus tard, Bob consulte sa propre chaîne. Retrouvera-t-il le bloc d’Alice à la même position ?

1. **Définir ce qui doit rester.** En retirant les six derniers blocs de la chaîne d’Alice, on obtient la partie à comparer au début de la chaîne de Bob. C’est le [préfixe à conserver](preprints/note-f95bc88be9d2fde3/note.md).
2. **Relier les observations.** Le modèle explique comment [retracer l’adoption d’une chaîne](preprints/note-bb14b65274b1dc10/note.md) par un participant honnête. Cette étape permet de vérifier si une garantie sur les adoptions s’applique aux chaînes observées.
3. **Passer à plusieurs observations.** Si un même événement garantit la stabilité pour toutes les observations visées, sa borne d’échec vaut pour l’ensemble. Des garanties séparées peuvent imposer de cumuler les risques. [Lire la synthèse](preprints/note-47083a21bb23e5fa/note.md) · [Voir les conditions de couverture](preprints/note-9244db78f0a7afc8/note.md)

**Portée du résultat.** Les preuves établissent des implications dans un modèle fini. Le nombre six illustre la comparaison. Ces travaux ne chiffrent pas le risque de réorganisation après six confirmations sur le réseau Bitcoin.

## Coût des calculs · Une moyenne suffit-elle ?

Un calcul coûte 100 unités dans 1 % des cas et zéro ailleurs. Sa moyenne vaut 1. En multipliant le coût rare par dix et en divisant sa probabilité par dix, on conserve la moyenne tandis que le pire cas passe à 1 000.

Cette séparation motive trois questions. [Quand la moyenne contrôle-t-elle le pire cas ?](docs/MEAN-WORST.md) [Quand un même seuil convient-il à toutes les entrées ?](preprints/uniform-thresholds-and-mean-cost/) [Que devient la moyenne si la loi de probabilité change ?](docs/programs/enincacrypto/EC-05.md)

Les travaux sur le [logarithme discret elliptique](docs/CATALOGUE.md#obstructions-9) examinent les limites de certaines projections. Ils ne démontrent aucune attaque contre les clés Bitcoin.

## Lire et vérifier

[Résumés et PDF](preprints/) · [Hypothèses sur Bitcoin](docs/BITCOIN.md) · [Relectures](docs/REVUE.md) · [Sources](ATTRIBUTION.md) · [Licences](LICENSING.md)

Le [catalogue](docs/CATALOGUE.md) relie chaque théorème à son code Lean. Les notes précisent les hypothèses et les étapes encore analytiques. Les [horodatages historiques](evidence/README.md) couvrent les 44 premiers théorèmes, dont 17 horodatés via Bitcoin le 12 décembre 2026.

<details>
<summary>Reproduire les vérifications Lean</summary>

## Reproduire

Avec Git, Python 3.11 et Elan, depuis la racine du dépôt, exécuter les commandes suivantes. Le manifeste fige les dépendances de Lean 4.8.0.

```sh
(cd lean && lake exe cache get)
python3 scripts/verify.py
```

Le vérificateur reconstruit les modules dans un espace séparé et produit [le rapport](verification/latest.json), [le journal](verification/build.log) et [l'audit des axiomes](verification/axioms.txt). Une nouvelle exécution modifie les horodatages locaux.

Pour approfondir, lire [le transfert des bornes](docs/TRANSFER.md) puis [la distinction entre moyenne et pire cas](docs/MEAN-WORST.md). Voir les [licences](LICENSING.md).

</details>

<details>
<summary>Détail mathématique des seuils et des coûts</summary>

## [Seuils uniformes et coût moyen dans les familles finies](preprints/uniform-thresholds-and-mean-cost/)

[PDF français](preprints/uniform-thresholds-and-mean-cost/paper.fr.pdf) · [English PDF](preprints/uniform-thresholds-and-mean-cost/paper.pdf) · [Guide des 9 preuves](preprints/uniform-thresholds-and-mean-cost/proof-guide.md) · [Prépublications](preprints/)

**Quand une estimation du coût pour chaque entrée vaut-elle pour toutes les entrées à la fois ?** Ce dépôt étudie la question en Lean 4, à partir de modèles mathématiques de coût issus des discussions sur le logarithme discret elliptique.



## Que dit un quantile sur la moyenne ?

Avec deux issues équiprobables de coûts $0$ et $2t$, la moitié des coûts dépasse zéro pour tout $t>0$. Pourtant la moyenne vaut $t$, qui peut être arbitrairement grand.

[EC-03](docs/programs/enincacrypto/EC-03.md) montre comment contrôler la moyenne $\mu$. Au-dessus d’un seuil $q$, supposons que la masse $m$ soit au plus $\delta$ et que la contribution $R$ de ces issues soit au plus $mB$, avec $B\ge q$. Alors

$$
\mu\le (1-m)q+R\le q+\delta(B-q).
$$

## Quand les moyennes convergent-elles uniformément vers zéro ?

[EC-04](docs/programs/enincacrypto/EC-04.md) sépare les coûts inférieurs ou égaux à une coupure $K$ et ceux qui la dépassent.

$$
\mu=H_K+R_K,\qquad
H_K=\sum_{c_i\le K} w_ic_i,\qquad
R_K=\sum_{c_i>K} w_ic_i.
$$

La moyenne converge uniformément vers zéro exactement lorsque la partie tronquée converge uniformément vers zéro à chaque coupure fixe positive et que le reste devient uniformément petit pour toutes les coupures assez grandes.

## Quand la famille change avec le rang

### Famille finie fixée

Pour chaque indice $i$ d’un ensemble fini $S$, supposons que la propriété $P(i,n)$ devienne vraie à partir d’un rang $N_i$. Le [théorème EC-01](docs/programs/enincacrypto/EC-01.md) garantit un seuil commun à toute la famille.

$$
\begin{aligned}
&\forall i\in S,\ \exists N_i\in\mathbb{N},\ \forall n\ge N_i,\ P(i,n)\\
&\qquad\Downarrow\\
&\exists N\in\mathbb{N},\ \forall n\ge N,\ \forall i\in S,\ P(i,n).
\end{aligned}
$$

Par exemple, pour deux seuils $2$ et $7$, le rang $N=\max(2,7)=7$ suffit.

### Famille variable

Quand la famille $S_n$ change avec le rang, [EC-02](docs/programs/enincacrypto/EC-02.md) donne un test suffisant. Si $t_i$ est un seuil valide pour chaque indice, il suffit qu’à partir d’un certain rang tous les indices présents aient atteint leur seuil.

$$
\exists N\in\mathbb{N},\quad \forall n\ge N,\quad \sup_{i\in S_n} t_i\le n.
$$

**Un seuil trop prudent peut faire échouer le test alors que la propriété est vraie.** Prenons $S_n=\{n\}$ et $P(i,n)\iff i\le n$. La propriété vaut à chaque rang pour l’unique indice présent. Pourtant, le choix valide $t_i=i+1$ donne

$$
\sup_{i\in S_n}t_i=t_n=n+1>n.
$$

Ce contre-exemple laisse ouverte la question générale des seuils minimaux.

## Résultat sur les seuils communs

Les quatre théorèmes de [Uniformity.lean](lean/EnincaCrypto/Uniformity.lean) complètent les 44 résultats repris du dépôt initial. Pour une échelle $s_n$ et un coût $f(i,n)$, la garantie uniforme de taux supérieur $p$ s’écrit

$$
\begin{aligned}
&\forall r>p,\ \exists N\in\mathbb{N},\ \forall n\ge N,\ \forall i\in\mathbb{N},\\
&\qquad f(i,n)>0\quad\land\quad \frac{\log f(i,n)}{s_n}<r.
\end{aligned}
$$

Le seuil $N$ peut dépendre de $r$, mais il doit convenir à tous les indices $i$.

* [uniform_selection](lean/EnincaCrypto/Uniformity.lean#L10) transfère cette garantie à toute suite d’entrées $i(n)$.
* [uniform_iff_selections](lean/EnincaCrypto/Uniformity.lean#L18) établit la réciproque. Si une entrée échoue à un rang donné, le choix classique permet de la sélectionner. La suite ainsi construite contredirait la garantie pour toutes les sélections. Ce choix peut être non calculable.

### Pourquoi une entrée fixe ne suffit pas

Les théorèmes [fixed_input](lean/EnincaCrypto/Uniformity.lean#L35) et [moving_input](lean/EnincaCrypto/Uniformity.lean#L43) étudient la famille suivante.

$$
f(i,n)=
\begin{cases}
\exp(p\,s_n) & \text{si } i=n,\\
1 & \text{si } i\ne n.
\end{cases}
$$

Pour chaque $i$ fixé, le coût vaut $1$ dès que $n>i$. En revanche, si $p>0$ et $s_n\to+\infty$, le taux sur la diagonale reste strictement positif à partir d’un certain rang.

$$
\frac{\log f(n,n)}{s_n}=p>0.
$$

Une borne de taux zéro pour chaque entrée fixe ne suffit donc pas à garantir une borne uniforme de taux zéro.

Pour interpréter le quotient comme un taux de croissance, on utilise une échelle finalement positive. L'équivalence formelle elle-même ne demande aucune croissance de s. Elle ne démontre ni borne de complexité pour un algorithme concret ni résolution de l'ECDLP.

</details>

## Notes de recherche

- [Profondeur de confirmation et dispersion des longueurs de chaînes](preprints/note-a221164eff1bc718/note.md) · [PDF](preprints/note-a221164eff1bc718/paper.fr.pdf)

- [Identité des références de sortie Bitcoin et accord des consultations](preprints/note-1aa0574277fcea08/note.md) · [PDF](preprints/note-1aa0574277fcea08/paper.fr.pdf)

- [Restitution exacte des mots de 32 octets dans le BIP 340](preprints/note-d86beb2c01f1141f/note.md) · [PDF](preprints/note-d86beb2c01f1141f/paper.fr.pdf)

- [Lecture de la clé publique avant le relèvement dans BIP 340](preprints/note-d08e2f013fb4fa29/note.md) · [PDF](preprints/note-d08e2f013fb4fa29/paper.fr.pdf)

- [BIP 340 — Préserver les lectures partielles et le résidu du défi](preprints/note-c119e55e27e362e4/note.md) · [PDF](preprints/note-c119e55e27e362e4/paper.fr.pdf)

- [Présence des sorties dépensées après deux consultations du cache Bitcoin](preprints/note-894a26e4c23e83ea/note.md) · [PDF](preprints/note-894a26e4c23e83ea/paper.fr.pdf)

- [Conservation des sorties mémorisées dans le message de signature Taproot](preprints/note-79b00109b8579876/note.md) · [PDF](preprints/note-79b00109b8579876/paper.fr.pdf)

- [Conservation des valeurs et des refus lors du décodage des signatures BIP 340](preprints/note-08ba56835a63cdd2/note.md) · [PDF](preprints/note-08ba56835a63cdd2/paper.fr.pdf)

- [Taproot sous ANYONECANPAY : conditions d’accord entre un cache et un fournisseur de données](preprints/note-c0c7045fbf345b13/note.md) · [PDF](preprints/note-c0c7045fbf345b13/paper.fr.pdf)

- [Montants Bitcoin sur huit octets et admissibilité monétaire](preprints/note-242db7ef174601ec/note.md) · [PDF](preprints/note-242db7ef174601ec/paper.fr.pdf)

- [Taproot et ANYONECANPAY — Quand deux messages identiques révèlent-ils les mêmes données ?](preprints/note-47be0cef69dafad1/note.md) · [PDF](preprints/note-47be0cef69dafad1/paper.fr.pdf)

- [Taproot et ANYONECANPAY — Conditions exactes de construction du message de signature](preprints/note-c436ad77b57fce9b/note.md) · [PDF](preprints/note-c436ad77b57fce9b/paper.fr.pdf)

- [Longueur exacte du message de signature Taproot par clé](preprints/note-46e86f8783172a86/note.md) · [PDF](preprints/note-46e86f8783172a86/paper.fr.pdf)

- [Codage canonique de la longueur d’une annexe Taproot](preprints/note-cd5599ea7ea64821/note.md) · [PDF](preprints/note-cd5599ea7ea64821/paper.fr.pdf)

- [Sérialisation de la longueur d’une annexe Taproot](preprints/note-eab3a853f5d8f4c0/note.md) · [PDF](preprints/note-eab3a853f5d8f4c0/paper.fr.pdf)

- [Taproot — Fidélité de l’index d’entrée dans le message de signature](preprints/note-47380f7842e18eb5/note.md) · [PDF](preprints/note-47380f7842e18eb5/paper.fr.pdf)

- [BIP 340 — Quand l’abscisse suffit-elle à restituer un point ?](preprints/note-c018ff6be3de1dba/note.md) · [PDF](preprints/note-c018ff6be3de1dba/paper.fr.pdf)

- [BIP 340 — Correction de la signature avant autovérification](preprints/note-9550a1dc0733fe83/note.md) · [PDF](preprints/note-9550a1dc0733fe83/paper.fr.pdf)

- [Séparation des entrées du hachage étiqueté dans Bitcoin](preprints/note-e2587a0b2c798901/note.md) · [PDF](preprints/note-e2587a0b2c798901/paper.fr.pdf)

- [La stabilité future des chaînes implique-t-elle leur accord simultané ?](preprints/note-f99bf66978ab79ec/note.md) · [PDF](preprints/note-f99bf66978ab79ec/paper.fr.pdf)

- [Stabilité des préfixes lors de lectures simultanées](preprints/note-ff77bb96024e36a6/note.md) · [PDF](preprints/note-ff77bb96024e36a6/paper.fr.pdf)

- [Retrait des derniers blocs et conservation du préfixe d’une chaîne](preprints/note-f95bc88be9d2fde3/note.md) · [PDF](preprints/note-f95bc88be9d2fde3/paper.fr.pdf)

- [Provenance temporelle des chaînes honnêtes et préfixe commun](preprints/note-bb14b65274b1dc10/note.md) · [PDF](preprints/note-bb14b65274b1dc10/paper.fr.pdf)

- [Couverture temporelle et stabilité des préfixes dans un modèle de blockchain](preprints/note-9244db78f0a7afc8/note.md) · [PDF](preprints/note-9244db78f0a7afc8/paper.fr.pdf)

- [Préfixe commun et conservation du bloc de genèse](preprints/note-eb9313aa61069ffe/note.md) · [PDF](preprints/note-eb9313aa61069ffe/paper.fr.pdf)

- [Stabilité des confirmations Bitcoin sur un horizon fini](preprints/note-47083a21bb23e5fa/note.md) · [PDF](preprints/note-47083a21bb23e5fa/paper.fr.pdf)

- [Maximum de variables de Bernoulli et probabilité d’une réunion](preprints/note-e0352545be7edafd/note.md) · [PDF](preprints/note-e0352545be7edafd/paper.fr.pdf)

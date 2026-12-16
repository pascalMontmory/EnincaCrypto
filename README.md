# EnincaCrypto

**Quand une estimation du coût pour chaque entrée vaut-elle pour toutes les entrées à la fois ?** Ce dépôt étudie la question en Lean 4, à partir de modèles mathématiques de coût issus des discussions sur le logarithme discret elliptique.

[48 théorèmes](docs/CATALOGUE.md) · [Programme et initiatives](docs/PROGRAMME.md) · [Relectures et preuves](docs/REVUE.md) · [Sources](ATTRIBUTION.md)

## Résultat sur les seuils communs

Les quatre théorèmes de [Uniformity.lean](lean/EnincaCrypto/Uniformity.lean) complètent les 44 résultats repris du dépôt initial. Pour tout réel r supérieur à p, on veut que le coût soit positif et que son logarithme divisé par l'échelle s(n) soit strictement inférieur à r à partir d'un rang commun à toutes les entrées.

* `uniform_selection` transfère cette garantie à toute suite d'entrées i(n).
* `uniform_iff_selections` établit aussi la réciproque. Si une entrée échoue à un rang donné, le choix classique permet de la sélectionner. La suite ainsi construite contredirait la garantie pour toutes les sélections. Ce choix peut être non calculable.
* `fixed_input` et `moving_input` séparent les deux notions. Posons f(i,n) = exp(p s(n)) quand i = n, et 1 ailleurs. Chaque entrée fixée finit par coûter 1. Pour p positif et s(n) tendant vers +∞, la diagonale conserve le taux p. Une borne de taux zéro pour chaque entrée fixe ne suffit donc pas.

Pour interpréter le quotient comme un taux de croissance, on utilise une échelle finalement positive. L'équivalence formelle elle-même ne demande aucune croissance de s. Elle ne démontre ni borne de complexité pour un algorithme concret ni résolution de l'ECDLP.

## Reproduire

Avec Git, Python 3.11 et Elan, depuis la racine du dépôt, exécuter les commandes suivantes. Le manifeste fige les dépendances de Lean 4.8.0.

```sh
(cd lean && lake exe cache get)
python3 scripts/verify.py
```

Le vérificateur reconstruit les modules dans un espace séparé et produit [le rapport](verification/latest.json), [le journal](verification/build.log) et [l'audit des axiomes](verification/axioms.txt). Une nouvelle exécution modifie les horodatages locaux.

Pour approfondir, lire [le transfert des bornes](docs/TRANSFER.md) puis [la distinction entre moyenne et pire cas](docs/MEAN-WORST.md). Voir les [licences](LICENSING.md).

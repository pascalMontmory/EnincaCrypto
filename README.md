# EnincaCrypto

**Quand une estimation du coût pour chaque entrée vaut-elle pour toutes les entrées à la fois ?** Ce dépôt étudie la question en Lean 4, à partir de modèles mathématiques de coût issus des discussions sur le logarithme discret elliptique.

[53 théorèmes](docs/CATALOGUE.md) · [Programme et initiatives](docs/PROGRAMME.md) · [Relectures et preuves](docs/REVUE.md) · [Sources](ATTRIBUTION.md)

[Chronologie et reçus / Evidence timeline](evidence/README.md) · 17 théorèmes horodatés via Bitcoin le 12 décembre 2026, inclus dans les 44 enregistrés via Securaw le 16 décembre.

## Quand la famille change avec le rang

Pour une [famille finie fixée](docs/programs/enincacrypto/EC-01.md), si chaque propriété devient vraie à partir de son propre seuil, un même seuil convient à toute la famille. Par exemple, pour deux seuils 2 et 7, le rang 7 suffit.

Pour une [famille variable](docs/programs/enincacrypto/EC-02.md), il faut comparer les seuils au rang où l’on examine la famille. Si à partir d’un certain rang tous les seuils des indices présents sont au plus égaux au rang courant, la propriété vaut simultanément pour ces indices.

**Une borne trop prudente peut faire échouer ce test alors que la propriété est vraie.** Au rang n, prenons uniquement l’indice n. La propriété associée à i est « le rang est au moins i ». Elle vaut à chaque rang pour l’indice présent. Pourtant, en choisissant le seuil valide i + 1, le test échoue à chaque rang. Ce contre-exemple concerne les seuils fournis. Il laisse ouverte la question générale des seuils minimaux.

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

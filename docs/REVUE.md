# Historique des vérifications

**Français** · [English](REVUE.en.md)

## Vérification actuelle

Le [dernier rapport](../verification/latest.json) indique le nombre de théorèmes vérifiés et les empreintes des sources. Le [catalogue](CATALOGUE.md) relie chaque énoncé à son code Lean. Les [horodatages historiques](../evidence/README.md) couvrent uniquement les 44 premiers théorèmes.

## Contrôle de la première version

Deux relectures distinctes assistées par IA ont porté sur la même version compilée. La première a contrôlé la portée du choix classique et la différence entre une entrée fixe et une sélection variable. La seconde a rapproché les 16 entrées du rapport, les huit modules recompilés et les 48 résultats de l'audit. Les seules dépendances axiomatiques signalées sont propext, Classical.choice et Quot.sound. Ces contrôles internes ne constituent pas une évaluation indépendante par des pairs humains.

| Fichier examiné | SHA-256 |
| --- | --- |
| [Uniformity.lean](../lean/EnincaCrypto/Uniformity.lean) | 1081e00f6d49a0745b45ecbd0856a4ecde6a955fc7d2c2a5cae2987952ffd48c |
| [Rapport initial](https://github.com/pascalMontmory/EnincaCrypto/blob/de061302f6e295d9ee3820aa52ba75cc2c8fc838/verification/latest.json) | 63b074d19d0b2e9fea1c1d4d2cd9117d5cfaa57d80e23ad418bdcfc1a99532ad |

La [chronologie des preuves](../evidence/README.md) distingue les 17 premiers théorèmes horodatés le 12 décembre et le lot de 44 du 16 décembre qui les inclut.

Le [manifeste historique](../evidence/manifest.json) et les reçus OpenTimestamps conservés dans le même dossier concernent le lot antérieur de 44 théorèmes. Les quatre résultats d'uniformité sont hors de ce périmètre. Un reçu en attente ne prouve aucune inclusion dans un bloc Bitcoin. L'horodatage documente l'existence des données et la compilation contrôle les énoncés.

Pour chaque extension, consigner les hypothèses, les cas limites et les sources, compiler le candidat, contrôler les axiomes puis refaire les deux lectures sur ces mêmes fichiers. Toute modification d'une preuve appelle une nouvelle vérification.

## EC-01 et EC-02 du 17 décembre 2026

Chaque mission a reçu deux avis internes favorables après compilation, sur la validité mathématique et la fidélité des hypothèses. Les deux fichiers Lean sont reproduits à l’identique. Les textes explicatifs ont été adaptés pour la lecture publique.

| Module | Théorèmes | SHA-256 du fichier Lean |
| --- | ---: | --- |
| [FiniteThreshold](../lean/EnincaCrypto/FiniteThreshold.lean) | 3 | `840af0820f92ae49fc2e110f4d9804c6a1f962a6a8a5ad5b22c2e45a4d55234f` |
| [VariableThreshold](../lean/EnincaCrypto/VariableThreshold.lean) | 2 | `90a3b352e84b33dbad14f0fa517ff19a71d9bb9dadd0be58362c9ed84a126536` |

EC-01 applique le lemme de Mathlib sur les familles finies de propriétés finalement vraies. EC-02 fournit une implication et réfute sa réciproque pour des seuils choisis. Le contre-exemple ne montre aucune erreur dans une publication externe.

Le [rapport des 53 théorèmes](https://github.com/pascalMontmory/EnincaCrypto/blob/02c3e50cb130369ee91f84180a76743a910d1bbb/verification/latest.json) inclut les cinq résultats. Le manifeste historique de 44 théorèmes ne couvre aucun des cinq nouveaux résultats.

## EC-03 du 17 décembre 2026

Le module [QuantileMean](../lean/EnincaCrypto/QuantileMean.lean) contient trois résultats sur les distributions finies. Il a reçu deux avis internes favorables après compilation. Le contrôle porte sur les hypothèses de normalisation et de positivité, les masses zéro et un, et la distinction entre la masse d’un événement et sa contribution au coût moyen.

Empreinte SHA-256 du module reproduit à l’identique `76dc860017bcc2dc1a87ed87d0ea56746d0ddc5a4a97db41739fda9e56ef9226`. L’horodatage historique ne couvre pas EC-03.

## EC-04 du 17 décembre 2026

Le module [UniformTruncation](../lean/EnincaCrypto/UniformTruncation.lean) a reçu deux avis internes favorables sur la même version compilée. Ils portent sur la démonstration de l’équivalence et sur la fidélité des hypothèses et des quantificateurs. La coupure et le rang du contrôle du reste sont communs à toutes les lois concernées.

Empreinte SHA-256 du module `1e193db0519a986ee789fa821df726355b0ec445fc2231b9a15d9bfea3cc2176`.

Le [rapport du 17 décembre](https://github.com/pascalMontmory/EnincaCrypto/blob/93d89d2a7fb2132af6078e5e5794a11c97eeaa93/verification/latest.json) couvrait 57 théorèmes. Le [guide bilingue](../preprints/uniform-thresholds-and-mean-cost/proof-guide.md) relie les neuf résultats EC-01 à EC-04 aux sources Lean. Les avis internes concernent les résultats mathématiques et ne constituent pas une évaluation externe des deux PDF. Les empreintes de la note permettent un contrôle d’intégrité local, sans nouvel horodatage.

## Consensus Bitcoin · 18 décembre 2026

- [90 théorèmes](https://github.com/pascalMontmory/EnincaCrypto/blob/86a909cbc394b36f53a18098fbc4c78170dd9a0e/verification/latest.json) après 33 ajouts sur les préfixes, la genèse, la couverture temporelle et la provenance des chaînes observées.
- [100 théorèmes](https://github.com/pascalMontmory/EnincaCrypto/blob/ae5c00bc9bcf305507a9a9332267d4b79af1abe2/verification/latest.json) après 10 résultats supplémentaires sur les observations simultanées. Ces résultats portent sur un modèle fini. Ils ne chiffrent pas le risque de réorganisation sur Bitcoin.

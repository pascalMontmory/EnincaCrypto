# Contrôle de la première version

Deux relectures distinctes assistées par IA ont porté sur la même version compilée. La première a contrôlé la portée du choix classique et la différence entre une entrée fixe et une sélection variable. La seconde a rapproché les 16 entrées du rapport, les huit modules recompilés et les 48 résultats de l'audit. Les seules dépendances axiomatiques signalées sont propext, Classical.choice et Quot.sound. Ces contrôles internes ne constituent pas une évaluation indépendante par des pairs humains.

| Fichier examiné | SHA-256 |
| --- | --- |
| [Uniformity.lean](../lean/EnincaCrypto/Uniformity.lean) | 1081e00f6d49a0745b45ecbd0856a4ecde6a955fc7d2c2a5cae2987952ffd48c |
| [Rapport initial](../verification/latest.json) | 63b074d19d0b2e9fea1c1d4d2cd9117d5cfaa57d80e23ad418bdcfc1a99532ad |

Le [manifeste historique](../evidence/manifest.json) et les reçus OpenTimestamps conservés dans le même dossier concernent le lot antérieur de 44 théorèmes. Les quatre résultats d'uniformité sont hors de ce périmètre. Un reçu en attente ne prouve aucune inclusion dans un bloc Bitcoin. L'horodatage documente l'existence des données et la compilation contrôle les énoncés.

Pour chaque extension, consigner les hypothèses, les cas limites et les sources, compiler le candidat, contrôler les axiomes puis refaire les deux lectures sur ces mêmes fichiers. Toute modification d'une preuve appelle une nouvelle vérification.

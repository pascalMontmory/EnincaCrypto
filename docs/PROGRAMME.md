# Programme de recherche

**Français** · [English](PROGRAMME.en.md) · [Études et preuves](programs/enincacrypto/README.md)

[Référentiel Bitcoin](BITCOIN.md) · [Historique des vérifications](REVUE.md)

## Consensus Bitcoin

Quand un bloc observé par un participant honnête reste-t-il à la même position dans la chaîne d’un autre participant ? La [synthèse sur les confirmations](../preprints/note-47083a21bb23e5fa/note.md) distingue l’accord à une ronde donnée de la stabilité au fil du temps. Les [notes sur le consensus](../preprints/README.md#bitcoin--consensus) précisent les hypothèses nécessaires pour comparer les chaînes. Les [résultats Lean sur les observations simultanées](CATALOGUE.md#simultaneous-10) étudient les conditions permettant de passer de rondes distinctes à une même ronde.

## Coût des calculs

[EC-05](programs/enincacrypto/EC-05.md) étudie l’effet d’un changement de loi sur le coût moyen. Sa preuve analytique reste à formaliser en Lean.

EC-01 à EC-04 ont été vérifiées en Lean. Le [guide des preuves](../preprints/uniform-thresholds-and-mean-cost/proof-guide.md) relie les neuf théorèmes aux énoncés de la note. Les initiatives proposent des tests complémentaires.

## Études EC-01 à EC-04

### EC-01 · Uniformité sur une famille finie

[Trois théorèmes et leurs hypothèses](programs/enincacrypto/EC-01.md)

Sur une famille finie de prédicats $P(i,n)$, établir dans Lean que chaque prédicat finalement vrai admet un seuil commun. Appliquer à un seuil strict sur des coûts réels, traiter la famille vide et séparer famille fixe et famille croissante. Utiliser un énoncé local autonome. Ne pas reproduire la diagonale infinie déjà vérifiée.

Théorème Lean pour ensemble fini arbitraire, application à une majoration stricte, domaine et seuil commun explicites.

### EC-02 · Familles variables et seuils d'entrée

[Condition suffisante et contre-exemple](programs/enincacrypto/EC-02.md)

Pour une suite de familles finies variables, étudier quand un majorant des seuils individuels permet de commuter les quantificateurs. Chercher un contre-exemple à la nécessité pour des seuils non minimaux.

Condition suffisante formalisée et preuve ou contre-exemple exact pour la réciproque, avec hypothèses distinctes.

Liens avec les missions EC-01.

### EC-03 · Quantiles et coût moyen

[Décomposition, borne et contre-exemple](programs/enincacrypto/EC-03.md)

Dans un modèle de coût fini non négatif, établir une borne de moyenne à partir d'un quantile et d'une borne sur la contribution du complément. Distinguer masse de la queue et coût de la queue.

Inégalité exacte Lean sur la décomposition et cas de masse nulle ou totale.

Liens avec les missions EC-02.

### EC-04 · Uniformité du contrôle des queues

[Critère de troncature uniforme](programs/enincacrypto/EC-04.md)

Étudier la convergence en moyenne de coûts bornés après troncature uniforme. Isoler la condition résiduelle sur le reste, conserver les quantificateurs sur la taille et la famille.

Preuve sous hypothèses explicites ou contre-exemple minimal. Relever les limites du passage aux espaces infinis.

Liens avec les missions EC-03.

## Initiatives

### EC-I1 · Tester la dépendance du rang à la famille

Chercher un exemple fini variable qui échappe à chaque seuil proposé et préciser les quantificateurs.

La finitude à chaque rang ne fournit pas un ensemble fixe.

Liens avec les missions EC-02.

### EC-I2 · Contrôler le cas des poids nuls

Vérifier sur les événements de probabilité zéro les hypothèses du passage entre quantile et majoration uniforme.

Maximum et maximum essentiel peuvent différer.

Liens avec les missions EC-03.

### EC-I3 · Séparer les ordres des limites

Proposer un lemme de contrôle uniforme de la contribution résiduelle au-delà du seuil de troncature.

La convergence ponctuelle seule ne suffit pas.

Liens avec les missions EC-04.

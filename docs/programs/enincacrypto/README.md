# EnincaCrypto · Études et preuves

[Français](README.md) · [English](README.en.md) · [Lean](../../CATALOGUE.md) · [Graphes](../../GRAPHES.md)

Choisir une question pour lire le résultat et retrouver chaque preuve dans le code Lean.

## EC-B01

- [BIP 340 — Quand l’abscisse suffit-elle à restituer un point ?](EC-B01-Canonical.md) · Canonical (12)

## EC-B02

- [Scope](EC-B02-Scope.md) · Scope (10)

## EC-B03

- [BIP 340 — Correction de la signature avant autovérification](EC-B03-Precheck.md) · Precheck (13)
- [Order](EC-B03-Order.md) · Order (13)
- [Conservation des valeurs et des refus lors du décodage des signatures BIP 340](EC-B03-GuardedDecode.md) · GuardedDecode (7)
- [ChallengeDecode](EC-B03-ChallengeDecode.md) · ChallengeDecode (4)
- [Encoder](EC-B03-Encoder.md) · Encoder (3)
- [KeyRead](EC-B03-KeyRead.md) · KeyRead (3)
- [Emission](EC-B03-Emission.md) · Emission (2)
- [KeyReadWidth](EC-B03-KeyReadWidth.md) · KeyReadWidth (3)
- [ReaderExact](EC-B03-ReaderExact.md) · ReaderExact (4)
- [ReaderCoverage](EC-B03-ReaderCoverage.md) · ReaderCoverage (5)
- [Split](EC-B03-Split.md) · Split (4)

## EC-B04

- [Séparation des entrées du hachage étiqueté dans Bitcoin](EC-B04-TaggedInput.md) · TaggedInput (4)

## EC-B05 · Consensus et confirmations

- [Stabilité des confirmations Bitcoin sur un horizon fini](EC-B05.md) · Prefix (8)
- [Préfixe commun et conservation du bloc de genèse](EC-B05-Genesis.md) · Genesis (4)
- [Couverture temporelle et stabilité des préfixes dans un modèle de blockchain](EC-B05-Coverage.md) · Coverage (7)
- [Provenance temporelle des chaînes honnêtes et préfixe commun](EC-B05-Observation.md) · Observation (9)
- [Retrait des derniers blocs et conservation du préfixe d’une chaîne](EC-B05-LongPrefix.md) · LongPrefix (5)
- [La stabilité future des chaînes implique-t-elle leur accord simultané ?](EC-B05-Simultaneous.md) · Simultaneous (10)
- [Dispersion](EC-B05-Dispersion.md) · Dispersion (10)

## EC-B07

- [Composition](EC-B07-Composition.md) · Composition (17)
- [Taproot — Fidélité de l’index d’entrée dans le message de signature](EC-B07-InputIndex.md) · InputIndex (8)
- [Witness](EC-B07-Witness.md) · Witness (7)
- [Codage canonique de la longueur d’une annexe Taproot](EC-B07-CompactSize.md) · CompactSize (16)
- [Longueur exacte du message de signature Taproot par clé](EC-B07-SigMsgLength.md) · SigMsgLength (5)
- [ScriptPubKey](EC-B07-ScriptPubKey.md) · ScriptPubKey (11)
- [AmountOrigin](EC-B07-AmountOrigin.md) · AmountOrigin (12)
- [Taproot et ANYONECANPAY — Conditions exactes de construction du message de signature](EC-B07-Lookup.md) · Lookup (6)
- [Taproot et ANYONECANPAY — Quand deux messages identiques révèlent-ils les mêmes données ?](EC-B07-AgreementConverse.md) · AgreementConverse (3)
- [Montants Bitcoin sur huit octets et admissibilité monétaire](EC-B07-AmountRange.md) · AmountRange (7)
- [Taproot sous ANYONECANPAY : conditions d’accord entre un cache et un fournisseur de données](EC-B07-Cache.md) · Cache (11)
- [Retention](EC-B07-Retention.md) · Retention (10)
- [CheckedView](EC-B07-CheckedView.md) · CheckedView (1)
- [TwoCalls](EC-B07-TwoCalls.md) · TwoCalls (7)
- [OutpointKey](EC-B07-OutpointKey.md) · OutpointKey (8)
- [OutpointSlice](EC-B07-OutpointSlice.md) · OutpointSlice (3)

## Seuils, moyennes et probabilités

- [EC-01 — Seuil commun pour une famille finie fixée](EC-01.md) · Lean (3)
- [EC-02 — Familles variables et seuils d’entrée](EC-02.md) · Lean (2)
- [EC-03 — Quantiles et coût moyen](EC-03.md) · Lean (3)
- [EC-04 — Critère uniforme de troncature](EC-04.md) · Lean (1)
- [EC-05 · Variation totale et stabilité du coût moyen](EC-05.md) · Preuve analytique

[Bernoulli](../../../preprints/note-e0352545be7edafd/note.md) · Preuve analytique

## Corpus initial

[ArithmeticPacking](../../../lean/ECDLP/ArithmeticPacking.lean) (8) · [Obstructions](../../../lean/ECDLP/Obstructions.lean) (9) · [ExponentEnvelope](../../../lean/ECDLP/ExponentEnvelope.lean) (9) · [CostTransfer](../../../lean/ECDLP/CostTransfer.lean) (11) · [MeanWorst](../../../lean/ECDLP/MeanWorst.lean) (7) · [Uniformity](../../../lean/EnincaCrypto/Uniformity.lean) (4)

# EnincaCrypto · Graphes de recherche

[Français](GRAPHES.md) · [English](GRAPHES.en.md) · [Lean](CATALOGUE.md) · [JSON](graph.json)

Les nombres comptent des théorèmes. Ils ne mesurent ni la sécurité de Bitcoin ni le degré de résolution d’une question.

## 1. Les sept axes

Chaque branche indique le nombre de preuves rattachées explicitement à cet axe. Zéro signifie qu’aucune preuve du registre ne lui est rattachée.

```mermaid
flowchart TB
  P["Bitcoin"]
  A0["EC-B01 · Clés x-only · 12"]
  P --> A0
  A1["EC-B02 · Difficulté computationnelle · 10"]
  P --> A1
  A2["EC-B03 · Signatures Schnorr · 57"]
  P --> A2
  A3["EC-B04 · Hachage étiqueté · 4"]
  P --> A3
  A4["EC-B05 · Consensus probabiliste · 53"]
  P --> A4
  A5["EC-B06 · Transition post-quantique · 0"]
  P --> A5
  A6["EC-B07 · Vérification formelle · 132"]
  P --> A6
```

## 2. Du corpus initial aux résultats intégrés

Le corpus initial réunit 44 résultats historiques et 4 sur l’uniformité. Les ajouts du laboratoire passent par deux relectures et une validation Lean. [Historique](REVUE.md)

```mermaid
flowchart TB
  T["Lean · 325"]
  H["Corpus historique · 48"]
  R["Résultats intégrés · 277"]
  T --> H
  T --> R
  G0["EC-01 · 3"]
  R --> G0
  G1["EC-02 · 2"]
  R --> G1
  G2["EC-03 · 3"]
  R --> G2
  G3["EC-04 · 1"]
  R --> G3
  G4["EC-B01 · 12"]
  R --> G4
  G5["EC-B02 · 10"]
  R --> G5
  G6["EC-B03 · 57"]
  R --> G6
  G7["EC-B04 · 4"]
  R --> G7
  G8["EC-B05 · 53"]
  R --> G8
  G9["EC-B07 · 132"]
  R --> G9
```

## 3. Dépendances documentées

La flèche va du théorème vers le résultat utilisé. Seuls les liens « utilise » du registre sont représentés. Les imports de fichiers ne suffisent pas à établir ce lien.

```mermaid
flowchart TB
  D0["finite_common_threshold"]
  D1["finite_cost_lt"]
  D2["quantile_decomposition"]
  D3["quantile_mean_bound"]
  D4["uniform_truncation_iff"]
  D1 --> D0
  D3 --> D2
  D4 --> D2
```

- [EnincaCrypto.finite_common_threshold](../lean/EnincaCrypto/FiniteThreshold.lean)
- [EnincaCrypto.finite_cost_lt](../lean/EnincaCrypto/FiniteThreshold.lean)
- [EnincaCrypto.quantile_decomposition](../lean/EnincaCrypto/QuantileMean.lean)
- [EnincaCrypto.quantile_mean_bound](../lean/EnincaCrypto/QuantileMean.lean)
- [EnincaCrypto.uniform_truncation_iff](../lean/EnincaCrypto/UniformTruncation.lean)

## 4. Consensus et confirmations

Les branches regroupent les résultats par module. Les preuves portent sur des modèles finis. Elles ne donnent pas la probabilité de réorganisation du réseau. [Notes et hypothèses](../preprints/README.md#bitcoin--consensus)

```mermaid
flowchart TB
  C["EC-B05 · Consensus"]
  M0["Coverage · 7"]
  C --> M0
  M1["Dispersion · 10"]
  C --> M1
  M2["Genesis · 4"]
  C --> M2
  M3["LongPrefix · 5"]
  C --> M3
  M4["Observation · 9"]
  C --> M4
  M5["Prefix · 8"]
  C --> M5
  M6["Simultaneous · 10"]
  C --> M6
```

[Coverage](../lean/EnincaCrypto/Coverage.lean) · [Dispersion](../lean/EnincaCrypto/Dispersion.lean) · [Genesis](../lean/EnincaCrypto/Genesis.lean) · [LongPrefix](../lean/EnincaCrypto/LongPrefix.lean) · [Observation](../lean/EnincaCrypto/Observation.lean) · [Prefix](../lean/EnincaCrypto/Prefix.lean) · [Simultaneous](../lean/EnincaCrypto/Simultaneous.lean)

[Bitcoin](BITCOIN.md) · [Lean 4](../verification/latest.json) · [Audit](../verification/axioms.txt)

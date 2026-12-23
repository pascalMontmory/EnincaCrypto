# EnincaCrypto · Research graphs

[Français](GRAPHES.md) · [English](GRAPHES.en.md) · [Lean](CATALOGUE.en.md) · [JSON](graph.json)

Counts refer to theorems. They measure neither Bitcoin security nor how close a question is to resolution.

## 1. Seven research areas

Each branch counts proofs explicitly linked to that area. Zero means no registered proof is linked to it.

```mermaid
flowchart TB
  P["Bitcoin"]
  A0["EC-B01 · X-only keys · 12"]
  P --> A0
  A1["EC-B02 · Computational hardness · 10"]
  P --> A1
  A2["EC-B03 · Schnorr signatures · 61"]
  P --> A2
  A3["EC-B04 · Tagged hashing · 4"]
  P --> A3
  A4["EC-B05 · Probabilistic consensus · 53"]
  P --> A4
  A5["EC-B06 · Post-quantum transition · 0"]
  P --> A5
  A6["EC-B07 · Formal verification · 132"]
  P --> A6
```

## 2. From the initial corpus to integrated results

The initial corpus includes 44 historical results and 4 on uniformity. Laboratory additions undergo two reviews and Lean validation. [History](REVUE.en.md)

```mermaid
flowchart TB
  T["Lean · 329"]
  H["Historical corpus · 48"]
  R["Integrated results · 281"]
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
  G6["EC-B03 · 61"]
  R --> G6
  G7["EC-B04 · 4"]
  R --> G7
  G8["EC-B05 · 53"]
  R --> G8
  G9["EC-B07 · 132"]
  R --> G9
```

## 3. Documented dependencies

Arrows point from a theorem to a result it uses. Only explicit registry links are shown. File imports alone do not establish this relation.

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

## 4. Consensus and confirmations

Branches group results by module. Proofs concern finite models. They do not give a network reorganisation probability. [Studies and assumptions](../preprints/README.md#bitcoin--consensus)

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

[Bitcoin](BITCOIN.en.md) · [Lean 4](../verification/latest.json) · [Audit](../verification/axioms.txt)

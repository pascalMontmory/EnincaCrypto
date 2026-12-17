# EnincaCrypto · Chronologie des preuves / Evidence timeline

[English](#english) · [Sources Lean](../lean/ECDLP/) · [Archive d’origine / Original archive](https://github.com/pascalMontmory/lean-verified-research/tree/28678f22df2278297d76ad132faa25ba3ce475bb/timestamps/releases)

## Français

**Les 17 premiers théorèmes font partie des 44.** Les dates ci-dessous concernent les fichiers du dépôt d’origine repris à l’identique dans EnincaCrypto. Elles ne datent ni la création de ce dépôt ni une découverte scientifique.

| Date UTC en 2026 | Événement | Périmètre vérifiable |
|---|---|---|
| 10 décembre | [Commit 36df800](https://github.com/pascalMontmory/lean-verified-research/commit/36df8000ed49b4b9dabfcf99117f825aef2a356f) | [ArithmeticPacking](../lean/ECDLP/ArithmeticPacking.lean) (8) et [Obstructions](../lean/ECDLP/Obstructions.lean) (9). La date Git est distincte de l’horodatage indépendant. |
| 12 décembre | [Manifeste](2026-12-12/manifest.json) et [reçu OpenTimestamps enrichi](2026-12-12/manifest.upgraded.ots) | Les deux fichiers figurent dans le manifeste commun, conservé intégralement pour préserver son empreinte. Le [rapport Bitcoin](2026-12-12/bitcoin-verification.json) recense quatre blocs. Le premier, 979741, porte l’heure de 02 h 04 min 30 s UTC. |
| 16 décembre | [Manifeste ECDLP](manifest.json) et [reçu Securaw de niveau 3](level3.json) | Aux 17 s’ajoutent [CostTransfer](../lean/ECDLP/CostTransfer.lean) (11), [ExponentEnvelope](../lean/ECDLP/ExponentEnvelope.lean) (9) et [MeanWorst](../lean/ECDLP/MeanWorst.lean) (7). Le [service Securaw](https://www.timechain2.com/securaw/proof.php?event=fileproof-20261216233128-2268) rattache ce manifeste au bloc **TimeChain** 29618678 à 23 h 31 min 28 s UTC. |

Les reçus du 16 décembre concernent séparément le [manifeste](manifest.json.ots) et le [bloc TimeChain](timechain-block.ots). Les pièces conservées ici ne démontrent pas de confirmation Bitcoin pour les 44 théorèmes. Les résultats du dossier [EnincaCrypto](../lean/EnincaCrypto/) sont hors des deux manifestes.

## English

**The first 17 theorems are included in the 44.** These records date source files from the original repository. They do not establish priority, correctness or the creation date of EnincaCrypto.

- **10 December 2026.** [Commit 36df800](https://github.com/pascalMontmory/lean-verified-research/commit/36df8000ed49b4b9dabfcf99117f825aef2a356f) contains ArithmeticPacking (8) and Obstructions (9). The Git date is separate from the independent timestamp.
- **12 December.** The [original receipt](2026-12-12/manifest.json.ots) and [upgraded receipt](2026-12-12/manifest.upgraded.ots) cover the complete multi-project manifest. Only the two modules above count here. The [archived report](2026-12-12/bitcoin-verification.json) lists four Bitcoin attestations, the earliest in block 979741 at 02:04:30 UTC.
- **16 December.** The [ECDLP manifest](manifest.json) adds 27 theorems across CostTransfer, ExponentEnvelope and MeanWorst. The [Securaw receipt](level3.json) records inclusion in TimeChain block 29618678 at 23:31:28 UTC. The archived evidence does not establish Bitcoin confirmation for the full set of 44. Neither manifest covers the separate lean/EnincaCrypto modules.

## Vérification locale / Local verification

```sh
python3 scripts/check_evidence.py
```

Depuis la racine, ce contrôle hors ligne compare les [empreintes](SHA256SUMS), les reçus archivés, les cinq sources Lean et les noms des déclarations. Il ne revalide pas les chaînes de blocs et ne recompile pas les preuves.

Run from the repository root to compare archived checksums, receipt metadata, the five Lean sources and declaration names. This offline check does not validate the blockchains or recompile proofs.

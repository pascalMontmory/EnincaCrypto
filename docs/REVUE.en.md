# Verification history

[Français](REVUE.md) · **English**

## Current verification

The [latest report](../verification/latest.json) records the verified theorem count and source hashes. The [catalogue](CATALOGUE.en.md) links each statement to its Lean source. [Historical timestamps](../evidence/README.md) cover the original 44 theorems only.

## First version

Two AI-assisted internal reviews examined the same compiled version. The first checked classical choice and the difference between fixed inputs and varying selections. The second compared the 16 report entries, eight recompiled modules and 48 axiom reports. The only reported dependencies were `propext`, `Classical.choice` and `Quot.sound`. The project has no independent human peer review on record here.

| File | SHA-256 |
|---|---|
| [Uniformity.lean](../lean/EnincaCrypto/Uniformity.lean) | 1081e00f6d49a0745b45ecbd0856a4ecde6a955fc7d2c2a5cae2987952ffd48c |
| [First report](https://github.com/pascalMontmory/EnincaCrypto/blob/de061302f6e295d9ee3820aa52ba75cc2c8fc838/verification/latest.json) | 63b074d19d0b2e9fea1c1d4d2cd9117d5cfaa57d80e23ad418bdcfc1a99532ad |

The [evidence timeline](../evidence/README.md) distinguishes the 17 theorems timestamped on 12 December and the 44 that include them on 16 December. Neither historical manifest covers Uniformity or EC-01 through EC-04. Timestamps establish evidence of existence. Lean checks the formal statements.

## EC-01 and EC-02 · 17 December 2026

Each study received two favorable internal reviews after compilation, covering mathematical validity and fidelity to the assumptions. The Lean files are unchanged. The explanations were adapted for publication.

| Module | Theorems | SHA-256 |
|---|---:|---|
| [FiniteThreshold](../lean/EnincaCrypto/FiniteThreshold.lean) | 3 | `840af0820f92ae49fc2e110f4d9804c6a1f962a6a8a5ad5b22c2e45a4d55234f` |
| [VariableThreshold](../lean/EnincaCrypto/VariableThreshold.lean) | 2 | `90a3b352e84b33dbad14f0fa517ff19a71d9bb9dadd0be58362c9ed84a126536` |

EC-01 applies Mathlib's finite-family lemma for eventual truth. EC-02 proves a sufficient condition and gives a counterexample to its converse for supplied thresholds. This does not identify an error in any external publication. The [53-theorem report](https://github.com/pascalMontmory/EnincaCrypto/blob/02c3e50cb130369ee91f84180a76743a910d1bbb/verification/latest.json) includes these five results.

## EC-03 · 17 December 2026

[QuantileMean](../lean/EnincaCrypto/QuantileMean.lean) contains three results about finite distributions. The two favorable internal reviews covered normalization, nonnegativity, masses zero and one, and the difference between the mass of an event and its contribution to mean cost.

Module SHA-256 `76dc860017bcc2dc1a87ed87d0ea56746d0ddc5a4a97db41739fda9e56ef9226`.

## EC-04 · 17 December 2026

[UniformTruncation](../lean/EnincaCrypto/UniformTruncation.lean) received two favorable internal reviews of the same compiled version. The reviewers checked the proof of the equivalence and the fidelity of the assumptions and quantifiers. The cutoff and rank in the remainder bound work across all relevant laws.

Module SHA-256 `1e193db0519a986ee789fa821df726355b0ec445fc2231b9a15d9bfea3cc2176`.

The [17 December report](https://github.com/pascalMontmory/EnincaCrypto/blob/93d89d2a7fb2132af6078e5e5794a11c97eeaa93/verification/latest.json) covered 57 theorems. The [bilingual guide](../preprints/uniform-thresholds-and-mean-cost/proof-guide.md) maps the nine EC-01 through EC-04 results to their Lean declarations. The internal reviews cover the mathematical results. The PDFs have no external peer review on record here. The note’s checksums support local integrity checks without a new timestamp.

## Bitcoin consensus · 18 December 2026

- [90 theorems](https://github.com/pascalMontmory/EnincaCrypto/blob/86a909cbc394b36f53a18098fbc4c78170dd9a0e/verification/latest.json) after 33 additions on prefixes, genesis, time coverage and the origin of observed chains.
- [100 theorems](https://github.com/pascalMontmory/EnincaCrypto/blob/ae5c00bc9bcf305507a9a9332267d4b79af1abe2/verification/latest.json) after 10 further results on simultaneous observations. These results concern a finite model. They do not quantify the risk of a Bitcoin reorganisation.

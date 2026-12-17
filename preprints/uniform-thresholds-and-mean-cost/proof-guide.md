# Proof guide · Guide des preuves

[English PDF](paper.pdf) · [PDF français](paper.fr.pdf) · [Axiom audit / Audit des axiomes](../../verification/axioms.txt)

Each row links the statement to its source declaration. Les liens FR et EN mènent aux hypothèses détaillées dans les deux langues.

| Note | Result / Résultat | Lean |
|---|---|---|
| EC-01 [FR](../../docs/programs/enincacrypto/EC-01.md) · [EN](../../docs/programs/enincacrypto/EC-01.en.md) | Empty family / Famille vide | [empty_threshold_zero](../../lean/EnincaCrypto/FiniteThreshold.lean#L12) |
| (1) | Common threshold / Seuil commun | [finite_common_threshold](../../lean/EnincaCrypto/FiniteThreshold.lean#L18) |
| (1) | Strict cost bound / Borne stricte | [finite_cost_lt](../../lean/EnincaCrypto/FiniteThreshold.lean#L26) |
| EC-02 [FR](../../docs/programs/enincacrypto/EC-02.md) · [EN](../../docs/programs/enincacrypto/EC-02.en.md) · (2) | Moving families / Familles variables | [variable_threshold](../../lean/EnincaCrypto/VariableThreshold.lean#L10) |
| (2) | Supplied thresholds / Seuils fournis | [variable_threshold_not_necessary](../../lean/EnincaCrypto/VariableThreshold.lean#L21) |
| EC-03 [FR](../../docs/programs/enincacrypto/EC-03.md) · [EN](../../docs/programs/enincacrypto/EC-03.en.md) · (3) | Tail split / Décomposition | [quantile_decomposition](../../lean/EnincaCrypto/QuantileMean.lean#L14) |
| (3) | Mean bound / Borne de moyenne | [quantile_mean_bound](../../lean/EnincaCrypto/QuantileMean.lean#L50) |
| (3) | Fixed mass / Masse fixée | [quantile_fixed_mass_example](../../lean/EnincaCrypto/QuantileMean.lean#L66) |
| EC-04 [FR](../../docs/programs/enincacrypto/EC-04.md) · [EN](../../docs/programs/enincacrypto/EC-04.en.md) · (4)–(5) | Uniform truncation / Troncature uniforme | [uniform_truncation_iff](../../lean/EnincaCrypto/UniformTruncation.lean#L11) |

EC-04 uses the decomposition in EC-03. Both contributions are nonnegative, so each is bounded by the total. Conversely, first choose a cutoff that controls the remainder, then apply convergence at that fixed cutoff.

EC-04 utilise la décomposition d’EC-03. Les deux contributions sont non négatives et majorées par le total. Pour la réciproque, on choisit d’abord une coupure qui contrôle le reste, puis on applique la convergence à cette coupure fixée.

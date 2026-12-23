# Catalogue des théorèmes Lean

**Français** · [English](CATALOGUE.en.md)

## ArithmeticPacking (8)

Factorisation de la phase et de la somme de Cooley–Tukey sous $w^{ab}=1$, convolution pondérée finie, identités de retenue, unicité des résidus bornés et inégalités sur des paramètres réels. Aucune implémentation complète de FFT, construction de corps fini, procédure de contraction ni borne de temps pour le logarithme discret elliptique.

- [`ECDLPArithmetic.block_count_tradeoff`](../lean/ECDLP/ArithmeticPacking.lean#L99)
- [`ECDLPArithmetic.bounded_residue_unique`](../lean/ECDLP/ArithmeticPacking.lean#L63)
- [`ECDLPArithmetic.carry_telescope`](../lean/ECDLP/ArithmeticPacking.lean#L68)
- [`ECDLPArithmetic.cooley_tukey_phase`](../lean/ECDLP/ArithmeticPacking.lean#L19)
- [`ECDLPArithmetic.cooley_tukey_sum`](../lean/ECDLP/ArithmeticPacking.lean#L30)
- [`ECDLPArithmetic.packing_parameter_ceiling`](../lean/ECDLP/ArithmeticPacking.lean#L93)
- [`ECDLPArithmetic.product_as_weighted_convolution`](../lean/ECDLP/ArithmeticPacking.lean#L47)
- [`ECDLPArithmetic.proposed_parameters`](../lean/ECDLP/ArithmeticPacking.lean#L86)

## Obstructions (9)

Inégalité sur les exposants pour $b\ge 0$ et $m,t>0$, identité polynomiale de Semaev, annulation sur une orbite de multiplication complexe pour $\beta^2+\beta+1=0$, contraintes de parité et de localité, parité du complément et identité de prédiction booléenne. Aucun groupe de courbe elliptique formalisé, aucune attaque ni accélération démontrée.

- [`ECDLPCompression.cm_orbit_automatic_zero`](../lean/ECDLP/Obstructions.lean#L49)
- [`ECDLPCompression.even_completion`](../lean/ECDLP/Obstructions.lean#L64)
- [`ECDLPCompression.exponent_balance_attained`](../lean/ECDLP/Obstructions.lean#L30)
- [`ECDLPCompression.exponent_balance_bound`](../lean/ECDLP/Obstructions.lean#L19)
- [`ECDLPCompression.invariant_predictor_pair`](../lean/ECDLP/Obstructions.lean#L110)
- [`ECDLPCompression.local_constraint_is_trivial`](../lean/ECDLP/Obstructions.lean#L80)
- [`ECDLPCompression.negation_flips_parity`](../lean/ECDLP/Obstructions.lean#L105)
- [`ECDLPCompression.semaev3_symmetric`](../lean/ECDLP/Obstructions.lean#L42)
- [`ECDLPCompression.short_clause_not_implied`](../lean/ECDLP/Obstructions.lean#L95)

## ExponentEnvelope (9)

- [`ExponentEnvelope.gap`](../lean/ECDLP/ExponentEnvelope.lean#L12)
- [`ExponentEnvelope.unique_min`](../lean/ECDLP/ExponentEnvelope.lean#L20)
- [`ExponentEnvelope.sqrt12_min`](../lean/ECDLP/ExponentEnvelope.lean#L37)
- [`ExponentEnvelope.improvement_iff`](../lean/ECDLP/ExponentEnvelope.lean#L43)
- [`ExponentEnvelope.eventually_below_linear`](../lean/ECDLP/ExponentEnvelope.lean#L56)
- [`ExponentEnvelope.crossing_min`](../lean/ECDLP/ExponentEnvelope.lean#L69)
- [`ExponentEnvelope.eventual_exp_comparison`](../lean/ECDLP/ExponentEnvelope.lean#L88)
- [`ExponentEnvelope.zero_counterexample`](../lean/ECDLP/ExponentEnvelope.lean#L92)
- [`ExponentEnvelope.log_sum_rate`](../lean/ECDLP/ExponentEnvelope.lean#L98)

## CostTransfer (11)

[Transfert des bornes](TRANSFER.md)

- [`CostTransfer.of_limit`](../lean/ECDLP/CostTransfer.lean#L17)
- [`CostTransfer.dominated`](../lean/ECDLP/CostTransfer.lean#L22)
- [`CostTransfer.product`](../lean/ECDLP/CostTransfer.lean#L28)
- [`CostTransfer.sum`](../lean/ECDLP/CostTransfer.lean#L38)
- [`CostTransfer.constant`](../lean/ECDLP/CostTransfer.lean#L62)
- [`CostTransfer.ceil_bound`](../lean/ECDLP/CostTransfer.lean#L66)
- [`CostTransfer.trace_bound`](../lean/ECDLP/CostTransfer.lean#L72)
- [`CostTransfer.exp_rate`](../lean/ECDLP/CostTransfer.lean#L84)
- [`CostTransfer.strict_majorant`](../lean/ECDLP/CostTransfer.lean#L90)
- [`CostTransfer.same_rate_iff`](../lean/ECDLP/CostTransfer.lean#L101)
- [`CostTransfer.missing_overhead`](../lean/ECDLP/CostTransfer.lean#L119)

## MeanWorst (7)

[Espérance et pire cas](MEAN-WORST.md)

- [`MeanWorst.mean_le_cap`](../lean/ECDLP/MeanWorst.lean#L14)
- [`MeanWorst.event_bound`](../lean/ECDLP/MeanWorst.lean#L21)
- [`MeanWorst.uniform_factor_iff`](../lean/ECDLP/MeanWorst.lean#L29)
- [`MeanWorst.peak_rate`](../lean/ECDLP/MeanWorst.lean#L48)
- [`MeanWorst.rare_pair`](../lean/ECDLP/MeanWorst.lean#L68)
- [`MeanWorst.separation`](../lean/ECDLP/MeanWorst.lean#L87)
- [`MeanWorst.tail_decay`](../lean/ECDLP/MeanWorst.lean#L104)

## Uniformity (4)

[Garantie uniforme](../README.md#résultat-sur-les-seuils-communs)

- [`EnincaCrypto.uniform_selection`](../lean/EnincaCrypto/Uniformity.lean#L10)
- [`EnincaCrypto.uniform_iff_selections`](../lean/EnincaCrypto/Uniformity.lean#L18)
- [`EnincaCrypto.fixed_input`](../lean/EnincaCrypto/Uniformity.lean#L35)
- [`EnincaCrypto.moving_input`](../lean/EnincaCrypto/Uniformity.lean#L43)

## EC-01 · FiniteThreshold

[Seuil commun](programs/enincacrypto/EC-01.md)

- [`EnincaCrypto.empty_threshold_zero`](../lean/EnincaCrypto/FiniteThreshold.lean#L12)
- [`EnincaCrypto.finite_common_threshold`](../lean/EnincaCrypto/FiniteThreshold.lean#L18)
- [`EnincaCrypto.finite_cost_lt`](../lean/EnincaCrypto/FiniteThreshold.lean#L26)

## EC-02 · VariableThreshold

[Familles variables](programs/enincacrypto/EC-02.md)

- [`EnincaCrypto.variable_threshold`](../lean/EnincaCrypto/VariableThreshold.lean#L10)
- [`EnincaCrypto.variable_threshold_not_necessary`](../lean/EnincaCrypto/VariableThreshold.lean#L21)

## EC-03 · QuantileMean

[Quantiles et coût moyen](programs/enincacrypto/EC-03.md)

- [`EnincaCrypto.quantile_decomposition`](../lean/EnincaCrypto/QuantileMean.lean#L14)
- [`EnincaCrypto.quantile_mean_bound`](../lean/EnincaCrypto/QuantileMean.lean#L50)
- [`EnincaCrypto.quantile_fixed_mass_example`](../lean/EnincaCrypto/QuantileMean.lean#L66)

## EC-04 · UniformTruncation

[Critère uniforme de troncature](programs/enincacrypto/EC-04.md)

- [`EnincaCrypto.uniform_truncation_iff`](../lean/EnincaCrypto/UniformTruncation.lean#L11)

## Prefix (8)

[Stabilité sur un horizon fini et bornes de risque](../preprints/note-47083a21bb23e5fa/note.md)

- [`EnincaCrypto.prune_short`](../lean/EnincaCrypto/Prefix.lean#L33)
- [`EnincaCrypto.ordered_inRound`](../lean/EnincaCrypto/Prefix.lean#L36)
- [`EnincaCrypto.ordered_persists`](../lean/EnincaCrypto/Prefix.lean#L40)
- [`EnincaCrypto.round_separation`](../lean/EnincaCrypto/Prefix.lean#L51)
- [`EnincaCrypto.round_failure_bound`](../lean/EnincaCrypto/Prefix.lean#L72)
- [`EnincaCrypto.shared_event_bound`](../lean/EnincaCrypto/Prefix.lean#L83)
- [`EnincaCrypto.intervalGood_subset`](../lean/EnincaCrypto/Prefix.lean#L93)
- [`EnincaCrypto.two_event_loss`](../lean/EnincaCrypto/Prefix.lean#L100)

## Genesis (4)

[Deux conventions pour la genèse commune](../preprints/note-eb9313aa61069ffe/note.md)

- [`EnincaCrypto.genesis_prefix_iff`](../lean/EnincaCrypto/Genesis.lean#L16)
- [`EnincaCrypto.ordered_genesis_iff`](../lean/EnincaCrypto/Genesis.lean#L25)
- [`EnincaCrypto.distinct_genesis`](../lean/EnincaCrypto/Genesis.lean#L38)
- [`EnincaCrypto.ordered_genesis_separation`](../lean/EnincaCrypto/Genesis.lean#L45)

## Coverage (7)

[Conditions de couverture de plusieurs observations](../preprints/note-9244db78f0a7afc8/note.md)

- [`EnincaCrypto.intervalGood_offsets`](../lean/EnincaCrypto/Coverage.lean#L9)
- [`EnincaCrypto.intervalGood_separate`](../lean/EnincaCrypto/Coverage.lean#L21)
- [`EnincaCrypto.intervalGood_cover_iff`](../lean/EnincaCrypto/Coverage.lean#L31)
- [`EnincaCrypto.intervalGood_left_gap`](../lean/EnincaCrypto/Coverage.lean#L45)
- [`EnincaCrypto.intervalGood_right_gap`](../lean/EnincaCrypto/Coverage.lean#L50)
- [`EnincaCrypto.intervalGood_empty`](../lean/EnincaCrypto/Coverage.lean#L55)
- [`EnincaCrypto.covered_prefix`](../lean/EnincaCrypto/Coverage.lean#L68)

## Observation (9)

[De la chaîne observée à son adoption](../preprints/note-bb14b65274b1dc10/note.md)

- [`EnincaCrypto.state_origin`](../lean/EnincaCrypto/Observation.lean#L28)
- [`EnincaCrypto.history_admissible`](../lean/EnincaCrypto/Observation.lean#L67)
- [`EnincaCrypto.observed_admissible`](../lean/EnincaCrypto/Observation.lean#L77)
- [`EnincaCrypto.simultaneous_admissible`](../lean/EnincaCrypto/Observation.lean#L88)
- [`EnincaCrypto.initial_prefix`](../lean/EnincaCrypto/Observation.lean#L93)
- [`EnincaCrypto.observed_prefix`](../lean/EnincaCrypto/Observation.lean#L103)
- [`EnincaCrypto.initial_without_adoption`](../lean/EnincaCrypto/Observation.lean#L130)
- [`EnincaCrypto.single_round_shift`](../lean/EnincaCrypto/Observation.lean#L146)
- [`EnincaCrypto.replaced_chain`](../lean/EnincaCrypto/Observation.lean#L162)

## LongPrefix (5)

[Position du dernier bloc conservé](../preprints/note-f95bc88be9d2fde3/note.md)

- [`EnincaCrypto.long_split_iff`](../lean/EnincaCrypto/LongPrefix.lean#L9)
- [`EnincaCrypto.long_length`](../lean/EnincaCrypto/LongPrefix.lean#L24)
- [`EnincaCrypto.long_position`](../lean/EnincaCrypto/LongPrefix.lean#L31)
- [`EnincaCrypto.long_last`](../lean/EnincaCrypto/LongPrefix.lean#L41)
- [`EnincaCrypto.long_target_iff`](../lean/EnincaCrypto/LongPrefix.lean#L51)

## Simultaneous (10)

[La stabilité future des chaînes implique-t-elle leur accord simultané ?](../preprints/note-f99bf66978ab79ec/note.md)

[Stabilité des préfixes lors de lectures simultanées](../preprints/note-ff77bb96024e36a6/note.md)

Si chaque chaîne observée à une ronde est observée de nouveau plus tard, la garantie de préfixe entre rondes strictement ordonnées s’étend aux observations de cette même ronde.

- [`EnincaCrypto.same_of_reread`](../lean/EnincaCrypto/Simultaneous.lean#L18)
- [`EnincaCrypto.admissible_of_reread`](../lean/EnincaCrypto/Simultaneous.lean#L25)
- [`EnincaCrypto.terminal_reread_iff`](../lean/EnincaCrypto/Simultaneous.lean#L36)
- [`EnincaCrypto.inclusive_iff_terminal`](../lean/EnincaCrypto/Simultaneous.lean#L45)
- [`EnincaCrypto.staggered_strict`](../lean/EnincaCrypto/Simultaneous.lean#L77)
- [`EnincaCrypto.staggered_gap`](../lean/EnincaCrypto/Simultaneous.lean#L89)
- [`EnincaCrypto.interior_separation`](../lean/EnincaCrypto/Simultaneous.lean#L98)
- [`EnincaCrypto.terminal_separation`](../lean/EnincaCrypto/Simultaneous.lean#L111)
- [`EnincaCrypto.strict_adoption`](../lean/EnincaCrypto/Simultaneous.lean#L124)
- [`EnincaCrypto.historical_separation`](../lean/EnincaCrypto/Simultaneous.lean#L132)

## TaggedInput (4)

[Séparation des entrées du hachage étiqueté dans Bitcoin](../preprints/note-e2587a0b2c798901/note.md)

- [`EnincaCrypto.tagged_input_eq_iff`](../lean/EnincaCrypto/TaggedInput.lean#L13)
- [`EnincaCrypto.tagged_input_injective_iff`](../lean/EnincaCrypto/TaggedInput.lean#L27)
- [`EnincaCrypto.tagged_constant_empty`](../lean/EnincaCrypto/TaggedInput.lean#L36)
- [`EnincaCrypto.tagged_variable_width`](../lean/EnincaCrypto/TaggedInput.lean#L47)

## Canonical (12)

[BIP 340 — Quand l’abscisse suffit-elle à restituer un point ?](../preprints/note-c018ff6be3de1dba/note.md)

- [`EnincaCrypto.evenRoot_zero`](../lean/EnincaCrypto/Canonical.lean#L13)
- [`EnincaCrypto.evenRoot_sq`](../lean/EnincaCrypto/Canonical.lean#L16)
- [`EnincaCrypto.neg_even_iff`](../lean/EnincaCrypto/Canonical.lean#L22)
- [`EnincaCrypto.evenRoot_even`](../lean/EnincaCrypto/Canonical.lean#L28)
- [`EnincaCrypto.evenRoot_unique`](../lean/EnincaCrypto/Canonical.lean#L39)
- [`EnincaCrypto.checkedLift_reject`](../lean/EnincaCrypto/Canonical.lean#L56)
- [`EnincaCrypto.checkedLift_no_root`](../lean/EnincaCrypto/Canonical.lean#L62)
- [`EnincaCrypto.checkedLift_restore`](../lean/EnincaCrypto/Canonical.lean#L67)
- [`EnincaCrypto.bip_generator`](../lean/EnincaCrypto/Canonical.lean#L85)
- [`EnincaCrypto.bip_odd`](../lean/EnincaCrypto/Canonical.lean#L93)
- [`EnincaCrypto.bip_restore`](../lean/EnincaCrypto/Canonical.lean#L97)
- [`EnincaCrypto.bip_opposites`](../lean/EnincaCrypto/Canonical.lean#L103)

## Precheck (13)

[BIP 340 — Correction de la signature avant autovérification](../preprints/note-9550a1dc0733fe83/note.md)

- [`EnincaCrypto.sig_opposite`](../lean/EnincaCrypto/Precheck.lean#L53)
- [`EnincaCrypto.sig_normalized`](../lean/EnincaCrypto/Precheck.lean#L58)
- [`EnincaCrypto.sig_split`](../lean/EnincaCrypto/Precheck.lean#L72)
- [`EnincaCrypto.sig_reconstruct`](../lean/EnincaCrypto/Precheck.lean#L79)
- [`EnincaCrypto.sig_lift_challenge`](../lean/EnincaCrypto/Precheck.lean#L83)
- [`EnincaCrypto.sig_guards`](../lean/EnincaCrypto/Precheck.lean#L97)
- [`EnincaCrypto.sig_before_selfcheck`](../lean/EnincaCrypto/Precheck.lean#L118)
- [`EnincaCrypto.sig_raw_nonce`](../lean/EnincaCrypto/Precheck.lean#L127)
- [`EnincaCrypto.sig_raw_key`](../lean/EnincaCrypto/Precheck.lean#L132)
- [`EnincaCrypto.sig_raw_key_witness`](../lean/EnincaCrypto/Precheck.lean#L140)
- [`EnincaCrypto.sig_zero_challenge`](../lean/EnincaCrypto/Precheck.lean#L159)
- [`EnincaCrypto.sig_zero_response`](../lean/EnincaCrypto/Precheck.lean#L163)
- [`EnincaCrypto.sig_bad_width`](../lean/EnincaCrypto/Precheck.lean#L170)

## Scope (10)

- [`EnincaCrypto.Scope.forward`](../lean/EnincaCrypto/Scope.lean#L33)
- [`EnincaCrypto.Scope.backward`](../lean/EnincaCrypto/Scope.lean#L38)
- [`EnincaCrypto.Scope.fresh_map`](../lean/EnincaCrypto/Scope.lean#L51)
- [`EnincaCrypto.Scope.fresh_both`](../lean/EnincaCrypto/Scope.lean#L61)
- [`EnincaCrypto.Scope.single`](../lean/EnincaCrypto/Scope.lean#L69)
- [`EnincaCrypto.Scope.distinguish`](../lean/EnincaCrypto/Scope.lean#L81)
- [`EnincaCrypto.Scope.guard_needed`](../lean/EnincaCrypto/Scope.lean#L89)
- [`EnincaCrypto.Scope.width`](../lean/EnincaCrypto/Scope.lean#L98)
- [`EnincaCrypto.Scope.transfer`](../lean/EnincaCrypto/Scope.lean#L111)
- [`EnincaCrypto.Scope.history_guard_needed`](../lean/EnincaCrypto/Scope.lean#L118)

## Composition (17)

- [`EnincaCrypto.KeyPath.decode_exact`](../lean/EnincaCrypto/Composition.lean#L39)
- [`EnincaCrypto.KeyPath.modes`](../lean/EnincaCrypto/Composition.lean#L114)
- [`EnincaCrypto.KeyPath.payload_exact`](../lean/EnincaCrypto/Composition.lean#L120)
- [`EnincaCrypto.KeyPath.build_exact`](../lean/EnincaCrypto/Composition.lean#L127)
- [`EnincaCrypto.KeyPath.input_exact`](../lean/EnincaCrypto/Composition.lean#L153)
- [`EnincaCrypto.KeyPath.digest_exact`](../lean/EnincaCrypto/Composition.lean#L162)
- [`EnincaCrypto.KeyPath.accept_exact`](../lean/EnincaCrypto/Composition.lean#L173)
- [`EnincaCrypto.KeyPath.composition`](../lean/EnincaCrypto/Composition.lean#L187)
- [`EnincaCrypto.KeyPath.bad_length`](../lean/EnincaCrypto/Composition.lean#L197)
- [`EnincaCrypto.KeyPath.short`](../lean/EnincaCrypto/Composition.lean#L203)
- [`EnincaCrypto.KeyPath.long`](../lean/EnincaCrypto/Composition.lean#L213)
- [`EnincaCrypto.KeyPath.length65`](../lean/EnincaCrypto/Composition.lean#L227)
- [`EnincaCrypto.KeyPath.zero_suffix`](../lean/EnincaCrypto/Composition.lean#L239)
- [`EnincaCrypto.KeyPath.undefined_type`](../lean/EnincaCrypto/Composition.lean#L242)
- [`EnincaCrypto.KeyPath.single`](../lean/EnincaCrypto/Composition.lean#L248)
- [`EnincaCrypto.KeyPath.always_true`](../lean/EnincaCrypto/Composition.lean#L261)
- [`EnincaCrypto.KeyPath.long_domain`](../lean/EnincaCrypto/Composition.lean#L266)

## InputIndex (8)

[Taproot — Fidélité de l’index d’entrée dans le message de signature](../preprints/note-47380f7842e18eb5/note.md)

- [`EnincaCrypto.KeyPath.InputIndex.byte`](../lean/EnincaCrypto/InputIndex.lean#L15)
- [`EnincaCrypto.KeyPath.InputIndex.width`](../lean/EnincaCrypto/InputIndex.lean#L17)
- [`EnincaCrypto.KeyPath.InputIndex.restore`](../lean/EnincaCrypto/InputIndex.lean#L19)
- [`EnincaCrypto.KeyPath.InputIndex.boundaries`](../lean/EnincaCrypto/InputIndex.lean#L24)
- [`EnincaCrypto.KeyPath.InputIndex.field_slice`](../lean/EnincaCrypto/InputIndex.lean#L35)
- [`EnincaCrypto.KeyPath.InputIndex.constructed`](../lean/EnincaCrypto/InputIndex.lean#L57)
- [`EnincaCrypto.KeyPath.InputIndex.canonical_message`](../lean/EnincaCrypto/InputIndex.lean#L81)
- [`EnincaCrypto.KeyPath.InputIndex.independent`](../lean/EnincaCrypto/InputIndex.lean#L103)

## Witness (7)

- [`EnincaCrypto.KeyPath.Witness.many`](../lean/EnincaCrypto/Witness.lean#L22)
- [`EnincaCrypto.KeyPath.Witness.select_exact`](../lean/EnincaCrypto/Witness.lean#L33)
- [`EnincaCrypto.KeyPath.Witness.stack_exact`](../lean/EnincaCrypto/Witness.lean#L55)
- [`EnincaCrypto.KeyPath.Witness.boundaries`](../lean/EnincaCrypto/Witness.lean#L61)
- [`EnincaCrypto.KeyPath.Witness.empty_signature`](../lean/EnincaCrypto/Witness.lean#L68)
- [`EnincaCrypto.KeyPath.Witness.annex_bytes`](../lean/EnincaCrypto/Witness.lean#L77)
- [`EnincaCrypto.KeyPath.Witness.stale`](../lean/EnincaCrypto/Witness.lean#L93)

## CompactSize (16)

[Codage canonique de la longueur d’une annexe Taproot](../preprints/note-cd5599ea7ea64821/note.md)

- [`EnincaCrypto.KeyPath.CompactSize.byte_bound`](../lean/EnincaCrypto/CompactSize.lean#L16)
- [`EnincaCrypto.KeyPath.CompactSize.byte_back`](../lean/EnincaCrypto/CompactSize.lean#L18)
- [`EnincaCrypto.KeyPath.CompactSize.size`](../lean/EnincaCrypto/CompactSize.lean#L24)
- [`EnincaCrypto.KeyPath.CompactSize.recover`](../lean/EnincaCrypto/CompactSize.lean#L27)
- [`EnincaCrypto.KeyPath.CompactSize.reconstruct`](../lean/EnincaCrypto/CompactSize.lean#L34)
- [`EnincaCrypto.KeyPath.CompactSize.body_exact`](../lean/EnincaCrypto/CompactSize.lean#L76)
- [`EnincaCrypto.KeyPath.CompactSize.restore`](../lean/EnincaCrypto/CompactSize.lean#L92)
- [`EnincaCrypto.KeyPath.CompactSize.read_exact`](../lean/EnincaCrypto/CompactSize.lean#L108)
- [`EnincaCrypto.KeyPath.CompactSize.limited_exact`](../lean/EnincaCrypto/CompactSize.lean#L141)
- [`EnincaCrypto.KeyPath.CompactSize.fe_body`](../lean/EnincaCrypto/CompactSize.lean#L157)
- [`EnincaCrypto.KeyPath.CompactSize.width`](../lean/EnincaCrypto/CompactSize.lean#L168)
- [`EnincaCrypto.KeyPath.CompactSize.jumps`](../lean/EnincaCrypto/CompactSize.lean#L173)
- [`EnincaCrypto.KeyPath.CompactSize.bit_domain`](../lean/EnincaCrypto/CompactSize.lean#L184)
- [`EnincaCrypto.KeyPath.CompactSize.marked`](../lean/EnincaCrypto/CompactSize.lean#L191)
- [`EnincaCrypto.KeyPath.CompactSize.tables`](../lean/EnincaCrypto/CompactSize.lean#L202)
- [`EnincaCrypto.KeyPath.CompactSize.boundaries`](../lean/EnincaCrypto/CompactSize.lean#L212)

## SigMsgLength (5)

[Longueur exacte du message de signature Taproot par clé](../preprints/note-46e86f8783172a86/note.md)

- [`EnincaCrypto.KeyPath.SigMsgLength.length_exact`](../lean/EnincaCrypto/SigMsgLength.lean#L20)
- [`EnincaCrypto.KeyPath.SigMsgLength.maximum`](../lean/EnincaCrypto/SigMsgLength.lean#L33)
- [`EnincaCrypto.KeyPath.SigMsgLength.realized`](../lean/EnincaCrypto/SigMsgLength.lean#L55)
- [`EnincaCrypto.KeyPath.SigMsgLength.oversized`](../lean/EnincaCrypto/SigMsgLength.lean#L73)
- [`EnincaCrypto.KeyPath.SigMsgLength.single`](../lean/EnincaCrypto/SigMsgLength.lean#L79)

## ScriptPubKey (11)

- [`EnincaCrypto.KeyPath.ScriptPubKey.layout`](../lean/EnincaCrypto/ScriptPubKey.lean#L14)
- [`EnincaCrypto.KeyPath.ScriptPubKey.restore`](../lean/EnincaCrypto/ScriptPubKey.lean#L28)
- [`EnincaCrypto.KeyPath.ScriptPubKey.parse_exact`](../lean/EnincaCrypto/ScriptPubKey.lean#L37)
- [`EnincaCrypto.KeyPath.ScriptPubKey.unique`](../lean/EnincaCrypto/ScriptPubKey.lean#L52)
- [`EnincaCrypto.KeyPath.ScriptPubKey.binding`](../lean/EnincaCrypto/ScriptPubKey.lean#L67)
- [`EnincaCrypto.KeyPath.ScriptPubKey.widths`](../lean/EnincaCrypto/ScriptPubKey.lean#L84)
- [`EnincaCrypto.KeyPath.ScriptPubKey.build`](../lean/EnincaCrypto/ScriptPubKey.lean#L106)
- [`EnincaCrypto.KeyPath.ScriptPubKey.verify`](../lean/EnincaCrypto/ScriptPubKey.lean#L113)
- [`EnincaCrypto.KeyPath.ScriptPubKey.different`](../lean/EnincaCrypto/ScriptPubKey.lean#L130)
- [`EnincaCrypto.KeyPath.ScriptPubKey.wrong_prefix`](../lean/EnincaCrypto/ScriptPubKey.lean#L136)
- [`EnincaCrypto.KeyPath.ScriptPubKey.truncated`](../lean/EnincaCrypto/ScriptPubKey.lean#L138)

## AmountOrigin (12)

- [`EnincaCrypto.KeyPath.AmountOrigin.filled`](../lean/EnincaCrypto/AmountOrigin.lean#L32)
- [`EnincaCrypto.KeyPath.AmountOrigin.origin`](../lean/EnincaCrypto/AmountOrigin.lean#L37)
- [`EnincaCrypto.KeyPath.AmountOrigin.other`](../lean/EnincaCrypto/AmountOrigin.lean#L46)
- [`EnincaCrypto.KeyPath.AmountOrigin.amount_exact`](../lean/EnincaCrypto/AmountOrigin.lean#L51)
- [`EnincaCrypto.KeyPath.AmountOrigin.split_table`](../lean/EnincaCrypto/AmountOrigin.lean#L66)
- [`EnincaCrypto.KeyPath.AmountOrigin.slices`](../lean/EnincaCrypto/AmountOrigin.lean#L77)
- [`EnincaCrypto.KeyPath.AmountOrigin.extract`](../lean/EnincaCrypto/AmountOrigin.lean#L86)
- [`EnincaCrypto.KeyPath.AmountOrigin.success`](../lean/EnincaCrypto/AmountOrigin.lean#L116)
- [`EnincaCrypto.KeyPath.AmountOrigin.single_refused`](../lean/EnincaCrypto/AmountOrigin.lean#L129)
- [`EnincaCrypto.KeyPath.AmountOrigin.insufficient`](../lean/EnincaCrypto/AmountOrigin.lean#L144)
- [`EnincaCrypto.KeyPath.AmountOrigin.frame_example`](../lean/EnincaCrypto/AmountOrigin.lean#L172)
- [`EnincaCrypto.KeyPath.AmountOrigin.rows`](../lean/EnincaCrypto/AmountOrigin.lean#L176)

## Lookup (6)

[Taproot et ANYONECANPAY — Conditions exactes de construction du message de signature](../preprints/note-c436ad77b57fce9b/note.md)

- [`EnincaCrypto.KeyPath.Lookup.success_iff`](../lean/EnincaCrypto/Lookup.lean#L14)
- [`EnincaCrypto.KeyPath.Lookup.refusal_iff`](../lean/EnincaCrypto/Lookup.lean#L27)
- [`EnincaCrypto.KeyPath.Lookup.disjoint`](../lean/EnincaCrypto/Lookup.lean#L49)
- [`EnincaCrypto.KeyPath.Lookup.agreement`](../lean/EnincaCrypto/Lookup.lean#L55)
- [`EnincaCrypto.KeyPath.Lookup.guard_insufficient`](../lean/EnincaCrypto/Lookup.lean#L61)
- [`EnincaCrypto.KeyPath.Lookup.presence_insufficient`](../lean/EnincaCrypto/Lookup.lean#L68)

## AgreementConverse (3)

[Taproot et ANYONECANPAY — Quand deux messages identiques révèlent-ils les mêmes données ?](../preprints/note-47be0cef69dafad1/note.md)

- [`EnincaCrypto.KeyPath.Lookup.recover_coin`](../lean/EnincaCrypto/AgreementConverse.lean#L12)
- [`EnincaCrypto.KeyPath.Lookup.agreement_iff`](../lean/EnincaCrypto/AgreementConverse.lean#L30)
- [`EnincaCrypto.KeyPath.Lookup.masked_responses`](../lean/EnincaCrypto/AgreementConverse.lean#L57)

## AmountRange (7)

[Montants Bitcoin sur huit octets et admissibilité monétaire](../preprints/note-242db7ef174601ec/note.md)

- [`EnincaCrypto.KeyPath.AmountOrigin.signed_cases`](../lean/EnincaCrypto/AmountRange.lean#L16)
- [`EnincaCrypto.KeyPath.AmountOrigin.signed_exact`](../lean/EnincaCrypto/AmountRange.lean#L22)
- [`EnincaCrypto.KeyPath.AmountOrigin.monetary_iff`](../lean/EnincaCrypto/AmountRange.lean#L27)
- [`EnincaCrypto.KeyPath.AmountOrigin.digit_at`](../lean/EnincaCrypto/AmountRange.lean#L34)
- [`EnincaCrypto.KeyPath.AmountOrigin.wire_byte`](../lean/EnincaCrypto/AmountRange.lean#L46)
- [`EnincaCrypto.KeyPath.AmountOrigin.extract_range`](../lean/EnincaCrypto/AmountRange.lean#L57)
- [`EnincaCrypto.KeyPath.AmountOrigin.boundaries`](../lean/EnincaCrypto/AmountRange.lean#L69)

## Cache (11)

[Taproot sous ANYONECANPAY : conditions d’accord entre un cache et un fournisseur de données](../preprints/note-c0c7045fbf345b13/note.md)

- [`EnincaCrypto.KeyPath.Cache.normal_form`](../lean/EnincaCrypto/Cache.lean#L54)
- [`EnincaCrypto.KeyPath.Cache.fail_transfers`](../lean/EnincaCrypto/Cache.lean#L72)
- [`EnincaCrypto.KeyPath.Cache.fail_iff`](../lean/EnincaCrypto/Cache.lean#L81)
- [`EnincaCrypto.KeyPath.Cache.assert_iff`](../lean/EnincaCrypto/Cache.lean#L87)
- [`EnincaCrypto.KeyPath.Cache.assertion_iff`](../lean/EnincaCrypto/Cache.lean#L93)
- [`EnincaCrypto.KeyPath.Cache.projection`](../lean/EnincaCrypto/Cache.lean#L102)
- [`EnincaCrypto.KeyPath.Cache.fields`](../lean/EnincaCrypto/Cache.lean#L128)
- [`EnincaCrypto.KeyPath.Cache.availability`](../lean/EnincaCrypto/Cache.lean#L165)
- [`EnincaCrypto.KeyPath.Cache.single_boundary`](../lean/EnincaCrypto/Cache.lean#L179)
- [`EnincaCrypto.KeyPath.Cache.read_before_refusal`](../lean/EnincaCrypto/Cache.lean#L190)
- [`EnincaCrypto.KeyPath.Cache.permutation`](../lean/EnincaCrypto/Cache.lean#L201)

## Order (13)

- [`EnincaCrypto.Order.digits`](../lean/EnincaCrypto/Order.lean#L14)
- [`EnincaCrypto.Order.canonical`](../lean/EnincaCrypto/Order.lean#L19)
- [`EnincaCrypto.Order.head_value`](../lean/EnincaCrypto/Order.lean#L27)
- [`EnincaCrypto.Order.head_lt`](../lean/EnincaCrypto/Order.lean#L31)
- [`EnincaCrypto.Order.lex_iff`](../lean/EnincaCrypto/Order.lean#L39)
- [`EnincaCrypto.Order.different_widths`](../lean/EnincaCrypto/Order.lean#L66)
- [`EnincaCrypto.Order.threshold`](../lean/EnincaCrypto/Order.lean#L77)
- [`EnincaCrypto.Order.limits`](../lean/EnincaCrypto/Order.lean#L86)
- [`EnincaCrypto.Order.guards`](../lean/EnincaCrypto/Order.lean#L88)
- [`EnincaCrypto.Order.equality_refused`](../lean/EnincaCrypto/Order.lean#L92)
- [`EnincaCrypto.Order.checks_iff`](../lean/EnincaCrypto/Order.lean#L106)
- [`EnincaCrypto.Order.verify_iff`](../lean/EnincaCrypto/Order.lean#L117)
- [`EnincaCrypto.Order.verify_refuses`](../lean/EnincaCrypto/Order.lean#L130)

## GuardedDecode (7)

[Conservation des valeurs et des refus lors du décodage des signatures BIP 340](../preprints/note-08ba56835a63cdd2/note.md)

- [`EnincaCrypto.GuardedDecode.pointwise`](../lean/EnincaCrypto/GuardedDecode.lean#L14)
- [`EnincaCrypto.GuardedDecode.both`](../lean/EnincaCrypto/GuardedDecode.lean#L28)
- [`EnincaCrypto.GuardedDecode.codec_iff`](../lean/EnincaCrypto/GuardedDecode.lean#L46)
- [`EnincaCrypto.GuardedDecode.criterion`](../lean/EnincaCrypto/GuardedDecode.lean#L59)
- [`EnincaCrypto.GuardedDecode.saturation`](../lean/EnincaCrypto/GuardedDecode.lean#L69)
- [`EnincaCrypto.GuardedDecode.codec_insufficient`](../lean/EnincaCrypto/GuardedDecode.lean#L83)
- [`EnincaCrypto.GuardedDecode.checks_iff`](../lean/EnincaCrypto/GuardedDecode.lean#L93)

## Retention (10)

- [`EnincaCrypto.KeyPath.Retention.criterion`](../lean/EnincaCrypto/Retention.lean#L21)
- [`EnincaCrypto.KeyPath.Retention.at_current`](../lean/EnincaCrypto/Retention.lean#L30)
- [`EnincaCrypto.KeyPath.Retention.slot`](../lean/EnincaCrypto/Retention.lean#L44)
- [`EnincaCrypto.KeyPath.Retention.messages`](../lean/EnincaCrypto/Retention.lean#L54)
- [`EnincaCrypto.KeyPath.Retention.retained_fields`](../lean/EnincaCrypto/Retention.lean#L62)
- [`EnincaCrypto.KeyPath.Retention.disappearance`](../lean/EnincaCrypto/Retention.lean#L77)
- [`EnincaCrypto.KeyPath.Retention.outside`](../lean/EnincaCrypto/Retention.lean#L85)
- [`EnincaCrypto.KeyPath.Retention.replacement`](../lean/EnincaCrypto/Retention.lean#L93)
- [`EnincaCrypto.KeyPath.Retention.masked`](../lean/EnincaCrypto/Retention.lean#L126)
- [`EnincaCrypto.KeyPath.Retention.boundary`](../lean/EnincaCrypto/Retention.lean#L140)

## CheckedView (1)

- [`EnincaCrypto.KeyPath.Retention.checked_fields`](../lean/EnincaCrypto/CheckedView.lean#L9)

## TwoCalls (7)

- [`EnincaCrypto.KeyPath.TwoCalls.branches`](../lean/EnincaCrypto/TwoCalls.lean#L30)
- [`EnincaCrypto.KeyPath.TwoCalls.origin`](../lean/EnincaCrypto/TwoCalls.lean#L38)
- [`EnincaCrypto.KeyPath.TwoCalls.absent`](../lean/EnincaCrypto/TwoCalls.lean#L52)
- [`EnincaCrypto.KeyPath.TwoCalls.presence`](../lean/EnincaCrypto/TwoCalls.lean#L64)
- [`EnincaCrypto.KeyPath.TwoCalls.skipped`](../lean/EnincaCrypto/TwoCalls.lean#L70)
- [`EnincaCrypto.KeyPath.TwoCalls.unprepared`](../lean/EnincaCrypto/TwoCalls.lean#L78)
- [`EnincaCrypto.KeyPath.TwoCalls.disagreement`](../lean/EnincaCrypto/TwoCalls.lean#L85)

## ChallengeDecode (4)

- [`EnincaCrypto.ChallengeDecode.criterion`](../lean/EnincaCrypto/ChallengeDecode.lean#L9)
- [`EnincaCrypto.ChallengeDecode.upper_iff`](../lean/EnincaCrypto/ChallengeDecode.lean#L23)
- [`EnincaCrypto.ChallengeDecode.witness`](../lean/EnincaCrypto/ChallengeDecode.lean#L38)
- [`EnincaCrypto.ChallengeDecode.sigE_eq`](../lean/EnincaCrypto/ChallengeDecode.lean#L51)

## Encoder (3)

- [`EnincaCrypto.Encoder.canonical_of_contract`](../lean/EnincaCrypto/Encoder.lean#L9)
- [`EnincaCrypto.Encoder.sigModel`](../lean/EnincaCrypto/Encoder.lean#L23)
- [`EnincaCrypto.Encoder.law_insufficient`](../lean/EnincaCrypto/Encoder.lean#L31)

## KeyRead (3)

- [`EnincaCrypto.KeyRead.criterion`](../lean/EnincaCrypto/KeyRead.lean#L9)
- [`EnincaCrypto.KeyRead.constant_insufficient`](../lean/EnincaCrypto/KeyRead.lean#L24)
- [`EnincaCrypto.KeyRead.boundary`](../lean/EnincaCrypto/KeyRead.lean#L38)

## Emission (2)

- [`EnincaCrypto.Emission.canonical_output`](../lean/EnincaCrypto/Emission.lean#L11)
- [`EnincaCrypto.Emission.zero_response`](../lean/EnincaCrypto/Emission.lean#L34)

## KeyReadWidth (3)

- [`EnincaCrypto.KeyReadWidth.necessary`](../lean/EnincaCrypto/KeyReadWidth.lean#L9)
- [`EnincaCrypto.KeyReadWidth.criterion`](../lean/EnincaCrypto/KeyReadWidth.lean#L22)
- [`EnincaCrypto.KeyReadWidth.boundary`](../lean/EnincaCrypto/KeyReadWidth.lean#L36)

## ReaderExact (4)

- [`EnincaCrypto.ReaderExact.gap`](../lean/EnincaCrypto/ReaderExact.lean#L9)
- [`EnincaCrypto.ReaderExact.criterion`](../lean/EnincaCrypto/ReaderExact.lean#L11)
- [`EnincaCrypto.ReaderExact.without_congruence`](../lean/EnincaCrypto/ReaderExact.lean#L38)
- [`EnincaCrypto.ReaderExact.without_width`](../lean/EnincaCrypto/ReaderExact.lean#L48)

## ReaderCoverage (5)

- [`EnincaCrypto.ReaderCoverage.omitted`](../lean/EnincaCrypto/ReaderCoverage.lean#L15)
- [`EnincaCrypto.ReaderCoverage.criterion`](../lean/EnincaCrypto/ReaderCoverage.lean#L49)
- [`EnincaCrypto.ReaderCoverage.boundary`](../lean/EnincaCrypto/ReaderCoverage.lean#L59)
- [`EnincaCrypto.ReaderCoverage.empty`](../lean/EnincaCrypto/ReaderCoverage.lean#L64)
- [`EnincaCrypto.ReaderCoverage.universal`](../lean/EnincaCrypto/ReaderCoverage.lean#L67)

## OutpointKey (8)

- [`EnincaCrypto.KeyPath.OutpointKey.width`](../lean/EnincaCrypto/OutpointKey.lean#L12)
- [`EnincaCrypto.KeyPath.OutpointKey.fields`](../lean/EnincaCrypto/OutpointKey.lean#L15)
- [`EnincaCrypto.KeyPath.OutpointKey.observations`](../lean/EnincaCrypto/OutpointKey.lean#L34)
- [`EnincaCrypto.KeyPath.OutpointKey.criterion`](../lean/EnincaCrypto/OutpointKey.lean#L44)
- [`EnincaCrypto.KeyPath.OutpointKey.outputs`](../lean/EnincaCrypto/OutpointKey.lean#L49)
- [`EnincaCrypto.KeyPath.OutpointKey.identifiers`](../lean/EnincaCrypto/OutpointKey.lean#L56)
- [`EnincaCrypto.KeyPath.OutpointKey.exchanged`](../lean/EnincaCrypto/OutpointKey.lean#L70)
- [`EnincaCrypto.KeyPath.OutpointKey.boundary`](../lean/EnincaCrypto/OutpointKey.lean#L76)

## OutpointSlice (3)

- [`EnincaCrypto.KeyPath.OutpointSlice.consulted`](../lean/EnincaCrypto/OutpointSlice.lean#L12)
- [`EnincaCrypto.KeyPath.OutpointSlice.decoded`](../lean/EnincaCrypto/OutpointSlice.lean#L40)
- [`EnincaCrypto.KeyPath.OutpointSlice.shifted`](../lean/EnincaCrypto/OutpointSlice.lean#L52)

## Dispersion (10)

- [`EnincaCrypto.Dispersion.attained`](../lean/EnincaCrypto/Dispersion.lean#L18)
- [`EnincaCrypto.Dispersion.same_iff`](../lean/EnincaCrypto/Dispersion.lean#L43)
- [`EnincaCrypto.Dispersion.minimum`](../lean/EnincaCrypto/Dispersion.lean#L58)
- [`EnincaCrypto.Dispersion.bounds`](../lean/EnincaCrypto/Dispersion.lean#L71)
- [`EnincaCrypto.Dispersion.equal_lengths`](../lean/EnincaCrypto/Dispersion.lean#L89)
- [`EnincaCrypto.Dispersion.short`](../lean/EnincaCrypto/Dispersion.lean#L95)
- [`EnincaCrypto.Dispersion.singleton`](../lean/EnincaCrypto/Dispersion.lean#L103)
- [`EnincaCrypto.Dispersion.pair_stats`](../lean/EnincaCrypto/Dispersion.lean#L130)
- [`EnincaCrypto.Dispersion.interior`](../lean/EnincaCrypto/Dispersion.lean#L155)
- [`EnincaCrypto.Dispersion.terminal`](../lean/EnincaCrypto/Dispersion.lean#L177)

## Split (4)

- [`EnincaCrypto.Split.slices`](../lean/EnincaCrypto/Split.lean#L8)
- [`EnincaCrypto.Split.recover_iff`](../lean/EnincaCrypto/Split.lean#L14)
- [`EnincaCrypto.Split.misplaced`](../lean/EnincaCrypto/Split.lean#L28)
- [`EnincaCrypto.Split.reject`](../lean/EnincaCrypto/Split.lean#L43)

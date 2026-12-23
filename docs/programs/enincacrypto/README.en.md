# EnincaCrypto · Studies and proofs

[Français](README.md) · [English](README.en.md) · [Lean](../../CATALOGUE.en.md) · [Graphs](../../GRAPHES.en.md)

Choose a question to read the result and find each proof in the Lean source.

## EC-B01

- [BIP 340 — When Is the x-Coordinate Sufficient to Recover a Point?](EC-B01-Canonical.en.md) · Canonical (12)

## EC-B02

- [Scope](EC-B02-Scope.en.md) · Scope (10)

## EC-B03

- [BIP 340 — Signature Correctness Before Self-Verification](EC-B03-Precheck.en.md) · Precheck (13)
- [Order](EC-B03-Order.en.md) · Order (13)
- [Preserving Values and Rejections When Decoding BIP 340 Signatures](EC-B03-GuardedDecode.en.md) · GuardedDecode (7)
- [ChallengeDecode](EC-B03-ChallengeDecode.en.md) · ChallengeDecode (4)
- [Encoder](EC-B03-Encoder.en.md) · Encoder (3)
- [KeyRead](EC-B03-KeyRead.en.md) · KeyRead (3)
- [Emission](EC-B03-Emission.en.md) · Emission (2)
- [KeyReadWidth](EC-B03-KeyReadWidth.en.md) · KeyReadWidth (3)
- [ReaderExact](EC-B03-ReaderExact.en.md) · ReaderExact (4)
- [ReaderCoverage](EC-B03-ReaderCoverage.en.md) · ReaderCoverage (5)
- [Split](EC-B03-Split.en.md) · Split (4)

## EC-B04

- [Separation of Tagged Hash Inputs in Bitcoin](EC-B04-TaggedInput.en.md) · TaggedInput (4)

## EC-B05 · Consensus and confirmations

- [Stability of Bitcoin Confirmations over a Finite Horizon](EC-B05.en.md) · Prefix (8)
- [Common Prefix and Preservation of the Genesis Block](EC-B05-Genesis.en.md) · Genesis (4)
- [Temporal Coverage and Prefix Stability in a Blockchain Model](EC-B05-Coverage.en.md) · Coverage (7)
- [Temporal Provenance of Honest Chains and the Common Prefix Property](EC-B05-Observation.en.md) · Observation (9)
- [Removing the Last Blocks and Preserving the Prefix of a Chain](EC-B05-LongPrefix.en.md) · LongPrefix (5)
- [Does Future Chain Stability Imply Simultaneous Agreement?](EC-B05-Simultaneous.en.md) · Simultaneous (10)
- [Dispersion](EC-B05-Dispersion.en.md) · Dispersion (10)

## EC-B07

- [Composition](EC-B07-Composition.en.md) · Composition (17)
- [Taproot — Fidelity of the Input Index in the Signature Message](EC-B07-InputIndex.en.md) · InputIndex (8)
- [Witness](EC-B07-Witness.en.md) · Witness (7)
- [Canonical Encoding of Taproot Annex Lengths](EC-B07-CompactSize.en.md) · CompactSize (16)
- [Exact Length of the Taproot Key-Path Signature Message](EC-B07-SigMsgLength.en.md) · SigMsgLength (5)
- [ScriptPubKey](EC-B07-ScriptPubKey.en.md) · ScriptPubKey (11)
- [AmountOrigin](EC-B07-AmountOrigin.en.md) · AmountOrigin (12)
- [Taproot and ANYONECANPAY — Exact Conditions for Constructing the Signature Message](EC-B07-Lookup.en.md) · Lookup (6)
- [Taproot and ANYONECANPAY — When Do Identical Messages Imply Identical Data?](EC-B07-AgreementConverse.en.md) · AgreementConverse (3)
- [Eight-Byte Bitcoin Amounts and Monetary Validity](EC-B07-AmountRange.en.md) · AmountRange (7)
- [Taproot under ANYONECANPAY: Conditions for Agreement Between a Cache and a Data Provider](EC-B07-Cache.en.md) · Cache (11)
- [Retention](EC-B07-Retention.en.md) · Retention (10)
- [CheckedView](EC-B07-CheckedView.en.md) · CheckedView (1)
- [TwoCalls](EC-B07-TwoCalls.en.md) · TwoCalls (7)
- [OutpointKey](EC-B07-OutpointKey.en.md) · OutpointKey (8)
- [OutpointSlice](EC-B07-OutpointSlice.en.md) · OutpointSlice (3)

## Thresholds, means and probability

- [EC-01 — A common threshold for a fixed finite family](EC-01.en.md) · Lean (3)
- [EC-02 — Varying families and supplied thresholds](EC-02.en.md) · Lean (2)
- [EC-03 — Quantiles and mean cost](EC-03.en.md) · Lean (3)
- [EC-04 — A uniform truncation criterion](EC-04.en.md) · Lean (1)
- [EC-05 · Total variation and stability of mean cost](EC-05.en.md) · Analytical proof

[Bernoulli](../../../preprints/note-e0352545be7edafd/note.en.md) · Analytical proof

## Initial corpus

[ArithmeticPacking](../../../lean/ECDLP/ArithmeticPacking.lean) (8) · [Obstructions](../../../lean/ECDLP/Obstructions.lean) (9) · [ExponentEnvelope](../../../lean/ECDLP/ExponentEnvelope.lean) (9) · [CostTransfer](../../../lean/ECDLP/CostTransfer.lean) (11) · [MeanWorst](../../../lean/ECDLP/MeanWorst.lean) (7) · [Uniformity](../../../lean/EnincaCrypto/Uniformity.lean) (4)

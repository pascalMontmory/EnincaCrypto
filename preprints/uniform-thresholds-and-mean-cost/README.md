# Uniform thresholds and mean cost in finite families

**[English PDF](paper.pdf) · [PDF français](paper.fr.pdf) · [Proof guide / Guide des preuves](proof-guide.md)**

A two-page research note on common thresholds, changing families, and the difference between tail probability and tail cost. The four sections correspond to **nine Lean theorems**. The worked numerical examples illustrate the statements. The note makes no claim of novelty or concrete cryptographic performance.

## Seuils uniformes et coût moyen dans les familles finies

Cette note de recherche de deux pages relie les seuils communs au contrôle des coûts moyens. Les quatre sections correspondent à **neuf théorèmes Lean**. Les exemples numériques illustrent les énoncés. La note ne revendique ni priorité scientifique ni performance cryptographique concrète.

[Sources LaTeX](latex/paper.tex) · [Citation](CITATION.cff) · [SHA-256](SHA256SUMS.txt) · [Review / Relectures](../../docs/REVUE.md)

### Reproduction

From this directory, check the published files before rebuilding with pdfLaTeX. The two languages share one source. The build requires the English and French Babel packages, Latin Modern and TeX Gyre.

Depuis ce dossier, vérifier les fichiers publiés avant de régénérer les deux PDF avec pdfLaTeX. Le texte bilingue utilise Babel anglais et français, Latin Modern et TeX Gyre.

```sh
sha256sum -c SHA256SUMS.txt
sh build.sh
```

[Lean verification / Vérification Lean](../../README.md#reproduire) · [Historical receipts / Reçus historiques](../../evidence/README.md)

The historical receipts cover earlier modules only. Les reçus des 12 et 16 décembre ne couvrent ni ces neuf résultats ni les PDF.

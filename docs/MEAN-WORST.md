# Une borne en espérance contrôle-t-elle le pire cas ?

**Français** · [English](MEAN-WORST.en.md)\n
**Sans contrôle de la masse des issues maximales, la moyenne seule ne suffit pas.**
Deux issues de probabilités strictement positives suffisent à le montrer.
Une garantie sur la probabilité des événements coûteux permet néanmoins
de retrouver une borne uniforme. Les sept preuves ci-dessous portent
sur des sommes finies et des suites réelles.

## MW-01 — Une séparation exacte

Fixons $R>1$. La loi suivante a une espérance de coût égale à 1.

| Issue | Probabilité | Coût |
|---|---|---|
| 0 | $1/R$ | $R$ |
| 1 | $1-1/R$ | $0$ |

[rare_pair](../lean/ECDLP/MeanWorst.lean#L68) vérifie la positivité des
poids, leur normalisation, le coût maximal et la moyenne. Pour $p>0$
et une échelle réelle $s_n\to+\infty$, prenons $R_n=\exp(p s_n)$.
Ces poids forment une loi dès que $s_n>0$, donc à partir d'un certain rang.
[separation](../lean/ECDLP/MeanWorst.lean#L87) montre que la moyenne
admet le taux supérieur 0 et que le pire coût a pour taux exact $p$.
Ce dernier n'admet donc pas le taux supérieur 0.

## MW-02 — La condition exacte pour tous les coûts

Sur un ensemble fini $S$ d'indices naturels, posons
$E_w(c)=\sum_{i\in S} w_i c_i$ avec $w_i\ge0$. Les poids sont
de somme 1 pour l'interprétation probabiliste.
[mean_le_cap](../lean/ECDLP/MeanWorst.lean#L14) montre sous cette
normalisation que $c_i\le M$ partout implique $E_w(c)\le M$.

Dans l'autre sens, pour $K\ge0$, [uniform_factor_iff](../lean/ECDLP/MeanWorst.lean#L29)
donne une équivalence, même sans normalisation :

$$
\left(\forall c\ge0,\ \forall i\in S,\ c_i\le K E_w(c)\right)
\iff \left(\forall i\in S,\ K w_i\ge1\right).
$$

La nécessité se voit en concentrant le coût sur un seul indice. Pour la
suffisance, sa contribution est au plus la somme. La quantification sur
**tous les coûts** est essentielle. Pour une loi fixée sur un ensemble
non vide dont chaque poids est positif, le meilleur facteur uniforme
est donc l'inverse du plus petit poids. Un seul poids nul exclut tout
facteur fini si l'on inclut cette issue dans le pire cas.

## MW-03 — Ce que contrôle la moyenne

Pour $A\subseteq S$, des poids et coûts non négatifs et un seuil $M$
tel que $c_i\ge M$ sur $A$, [event_bound](../lean/ECDLP/MeanWorst.lean#L21)
établit la forme finie de l'inégalité de Markov,

$$
M\sum_{i\in A}w_i\le E_w(c).
$$

Les deux résultats suivants autorisent les ensembles, les poids et
les coûts à varier avec $n$. Les conditions de signe et d'inclusion
sont requises à partir d'un certain rang. On utilise le [taux supérieur
de CT-01](TRANSFER.md) à l'échelle $s_n\to+\infty$ avec logarithme naturel.
Supposons que la moyenne admette le taux supérieur $p$.

- [tail_decay](../lean/ECDLP/MeanWorst.lean#L104). Si les coûts sur $A_n$
  valent au moins $\exp(qs_n)$, alors, pour tout $0<d<q-p$, la masse
  de $A_n$ est finalement strictement inférieure à $\exp(-ds_n)<1$.
  Le rang peut dépendre de $d$. Une masse nulle est admise. Ce résultat ne borne pas le maximum.
- [peak_rate](../lean/ECDLP/MeanWorst.lean#L48). Si les coûts sur $A_n$
  sont au moins $m_n>0$ et si $k_n\sum_{i\in A_n}w_{ni}\ge1$ avec
  $k_n$ de taux supérieur $r$, alors $m_n$ admet le taux supérieur $p+r$.
  Prendre pour $A_n$ toutes les issues qui atteignent le maximum
  donne ce transfert au pire cas, sous les mêmes hypothèses.
  Un coût maximal finalement positif et une masse suffisante sur ces
  issues sont indispensables à cette application du lemme.

## MW-04 — Lecture des sources et limites

Dans le [résumé de la prépublication v1 d'Eike Kiltz, p. 1](https://hexagonmath.org/pdf/2612.03048v1#page=1),
consulté le 16 décembre 2026, la borne déterministe au pire cas suppose
une information sur l'ordre. En l'absence de cette information, l'auteur
annonce un temps en espérance et une borne d'espace sur chaque exécution.
Ces garanties ont des quantificateurs différents. Le [guide de Zhang](https://github.com/kzoacn/math/blob/90fe9f2b74a83b6138af0063688356711ea81b78/preprints/Elliptic-Curve-Discrete-Logarithms-in-L-half-Time-December-16-2026/proof-guide.md)
étudie pour sa part une majoration déterministe.

La loi finie concerne les issues d'une expérience à entrée fixée. Elle ne
modélise pas une moyenne sur les entrées ni une suite potentiellement
infinie de tirages. Nous n'avons établi aucune hypothèse de masse pour
ces algorithmes. Aucune preuve externe n'a été compilée ici.
Les inégalités de moyenne et de Markov sont classiques. Aucune priorité
mathématique n'est revendiquée.

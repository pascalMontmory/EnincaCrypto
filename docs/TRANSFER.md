# Du coût facturé au coût observé

**Français** · [English](TRANSFER.en.md)\n
**Question.** Quand une majoration du coût arithmétique reste-t-elle valable
pour le nombre de pas d'une machine ? Nous donnons des conditions suffisantes
et isolons les obligations qui restent à vérifier pour chaque implémentation.

## CT-01 — Échelle et taux supérieur

Pour des suites réelles indexées par les naturels, on travaille à une
échelle commune $s_n$ tendant vers $+\infty$. La définition
[Upper](../lean/ECDLP/CostTransfer.lean#L12) exige que $f_n$ soit strictement
positif à partir d'un certain rang et que

$$
\forall r>p,\quad \frac{\log f_n}{s_n}<r
\quad\text{à partir d'un rang qui peut dépendre de }r.
$$

Le logarithme est naturel. La divergence de l'échelle est une hypothèse
séparée, utilisée seulement là où l'énoncé Lean la demande.
[of_limit](../lean/ECDLP/CostTransfer.lean#L17) passe de la limite $p$ à cette
majoration pour un coût finalement positif.
[dominated](../lean/ECDLP/CostTransfer.lean#L22) la transmet à un coût
finalement positif et finalement inférieur ou égal au premier.

## CT-02 — Règles de composition

Sous les majorations $p,q$ respectives de $f,g$, on obtient les bornes suivantes.

| Opération | Taux supérieur garanti | Preuve |
|---|---|---|
| $f_ng_n$ | $p+q$ | [product](../lean/ECDLP/CostTransfer.lean#L28) |
| $f_n+g_n$ | $\max(p,q)$ | [sum](../lean/ECDLP/CostTransfer.lean#L38) |
| Constante strictement positive | $0$ | [constant](../lean/ECDLP/CostTransfer.lean#L62) |
| Plafond naturel de $f_n$ | $\max(p,0)$ | [ceil_bound](../lean/ECDLP/CostTransfer.lean#L66) |

Le plafond traite l'arrondi du coût lui-même. Il ne justifie pas l'arrondi
d'un paramètre interne avant une exponentiation.

## CT-03 — Transfert conditionnel sur une trace finie

Pour chaque taille $n$, prendre une longueur naturelle $L_n$. Chaque ligne
$i<L_n$ porte une charge $a_{ni}$ et un coût $t_{ni}$ en pas. Supposons
qu'à partir d'un certain rang **toutes** les lignes et le total satisfassent

$$
t_{ni}\le g_n a_{ni},\qquad
M_n\le\sum_{i<L_n}t_{ni}+B_n.
$$

Si la somme des charges, le facteur uniforme $g_n$ et les frais $B_n$
ont des taux supérieurs respectifs $p,q,b$ au sens de CT-01, alors pour
un coût total finalement positif, [trace_bound](../lean/ECDLP/CostTransfer.lean#L72)
donne

$$
\mathrm{Upper}(s,M,\max(q+p,b)).
$$

Ainsi, si $q=0$ et $b\le p$, la majoration $p$ passe au coût total.
Les lignes sont réelles et leurs signes individuels ne sont pas contraints
par Lean. Une interprétation en pas physiques exige des comptes valides.
Les totaux entrant dans Upper doivent être finalement positifs. Des frais
nuls peuvent être majorés par 1, ce qui donne alors $b=0$.

## CT-04 — Égalité des limites

Si les coûts $F_n,M_n$ sont finalement positifs et si $\log F_n/s_n\to p$,
[same_rate_iff](../lean/ECDLP/CostTransfer.lean#L101) démontre

$$
\frac{\log M_n}{s_n}\to p\quad\Longleftrightarrow\quad
\frac{\log(M_n/F_n)}{s_n}\to0.
$$

## CT-05 — Contre-exemples exacts

[exp_rate](../lean/ECDLP/CostTransfer.lean#L84) donne le taux exact $r$ de
$\exp(r s_n)$ pour tout réel $r$. Pour $p>0$,

- [strict_majorant](../lean/ECDLP/CostTransfer.lean#L90) établit que
  $1\le\exp(p s_n)$ finalement et que le taux du coût constant 1 ne converge pas vers $p$.
- [missing_overhead](../lean/ECDLP/CostTransfer.lean#L119) établit que 1 admet
  la borne 0 et que $1+\exp(p s_n)$ ne l'admet pas. Une dépense omise peut
  donc invalider le transfert.

## CT-06 — Revue documentaire du 16 décembre 2026 (UTC)

| Source consultée | Périmètre décrit | Obligation ouverte pour notre comparaison |
|---|---|---|
| [Zhang, guide après (10.5)](https://github.com/kzoacn/math/blob/90fe9f2b74a83b6138af0063688356711ea81b78/preprints/Elliptic-Curve-Discrete-Logarithms-in-L-half-Time-December-16-2026/proof-guide.md) | Somme de deux postes, facteur commun, constante explicite | Justifier séparément les paramètres arrondis et les estimations de coût. |
| [Proposition 4](https://github.com/kzoacn/math/pull/4), [révision](https://github.com/oscardssmith/math/tree/15dee4f8da57ed3423ce4d9f9afda4ed85c869c8) | Le résumé distingue prix arithmétiques et instructions primitives. | Produire la correspondance des lignes, un facteur uniforme et le contrôle des frais de CT-03. |
| [Question 5](https://github.com/kzoacn/math/issues/5) et [proposition 6](https://github.com/kzoacn/math/pull/6), [révision](https://github.com/panuhorsmalahti/math/tree/d73166f1eeca7b13b54098f88052457e3f6c3430) | La constante proposée dépend du maintien des estimations des autres postes. | Les hypothèses de cette réduction restent externes à nos preuves. |

Lecture du guide et des descriptions publiques. Les révisions identifient les
propositions examinées. Aucune compilation de ces dépôts externes. Le code
local ne définit ni machine, ni exécution ECDLP, ni correspondance avec
les spécifications externes. Les conclusions CT-01 à CT-05 sont générales.

# BIP 340 — Quand l’abscisse suffit-elle à restituer un point ?

## Question et contexte Bitcoin

La spécification [BIP 340](https://bips.dev/340/) représente une clé publique par les 32 octets de son abscisse. Lors du décodage, la fonction `lift_x` sélectionne le point dont l’ordonnée canonique est paire. Cette convention intervient dans la vérification des signatures de Schnorr et dans la reconstruction de la clé interne de Taproot.

Deux points opposés possèdent la même abscisse. Sur quel ensemble de points le décodage restitue-t-il exactement le point initial après suppression de son ordonnée ?

## Hypothèses et définitions

Soit $p$ un nombre premier impair. On travaille dans le corps $\mathbb{F}_p$ des entiers modulo $p$. Pour tout élément $a$ de ce corps, on note $v(a)$ son représentant entier canonique, caractérisé par $0\leq v(a)<p$.

On note $e(a)$ le reste de la division euclidienne de $v(a)$ par $2$. Ainsi, $e(a)=0$ lorsque le représentant est pair et $e(a)=1$ lorsqu’il est impair.

Soit $x$ un entier naturel strictement inférieur à $p$. On note $\bar{x}$ sa classe modulo $p$ et l’on pose

$$c=\bar{x}^3+7.$$

On considère un point affine $P=(\bar{x},y)$ satisfaisant $y^2=c$. On suppose fournie une racine correcte $r$, telle que $r^2=c$. Aucune hypothèse de parité ne porte sur $y$ ou sur $r$.

La normalisation de l’ordonnée est définie par

$$N(r)=\begin{cases}r & e(r)=0\\-r & e(r)=1\end{cases}$$

## Résultat

La normalisation conserve le carré et sélectionne une ordonnée de représentant canonique pair. Si deux éléments $r$ et $y$ satisfont $r^2=y^2$, leurs valeurs normalisées sont identiques.

$$N(r)=N(y).$$

Sous les hypothèses précédentes, le point décodé $(\bar{x},N(r))$ est égal au point initial $P$ si et seulement si $e(y)=0$.

Le décodage affine est donc inverse à gauche du codage par l’abscisse exactement sur les points admissibles dont l’ordonnée canonique est paire, sous réserve de disposer d’une racine correcte.

## Preuve analytique

**Conservation du carré.** La normalisation choisit $r$ ou $-r$. Ces deux éléments ont le même carré, donc

$$N(r)^2=r^2.$$

**Parité des opposés.** Si $r\neq 0$, son représentant canonique satisfait $1\leq v(r)<p$. Le représentant de son opposé vérifie alors

$$v(-r)=p-v(r).$$

Comme $p$ est impair, les entiers $v(r)$ et $v(-r)$ sont de parités opposées. La normalisation sélectionne celui des deux éléments dont le représentant est pair.

**Racine nulle.** Lorsque $r=0$, les deux opposés coïncident et $N(0)=0$. Le représentant obtenu est pair. La formule précédente exige une racine non nulle, car son application à zéro donnerait $p$, en dehors de l’intervalle canonique.

**Unicité.** Supposons $r^2=y^2$. La conservation du carré donne

$$N(r)^2-N(y)^2=0.$$

La factorisation de la différence des carrés entraîne

$$(N(r)-N(y))(N(r)+N(y))=0.$$

La primalité de $p$ garantit l’absence de diviseurs de zéro. Les deux valeurs normalisées sont donc égales ou opposées. Si elles étaient opposées et non nulles, leurs représentants auraient des parités différentes, alors qu’ils sont tous deux pairs. Si elles sont nulles, elles sont égales. On obtient ainsi $N(r)=N(y)$ dans tous les cas.

**Restitution.** Si le point initial est restitué, alors $y=N(r)$ et son représentant est pair. Réciproquement, si $v(y)$ est pair, la définition donne $N(y)=y$. L’unicité impose $N(r)=N(y)=y$, ce qui établit la restitution.

## Entrées rejetées

Le modèle contrôle la borne de l’abscisse et vérifie le carré du candidat fourni.

Pour une entrée naturelle $x$ et un candidat $r$, le rejet intervient exactement lorsque $x\geq p$ ou lorsque $r^2\neq\bar{x}^3+7$.

Cette condition couvre notamment la frontière $x=p$. Elle empêche qu’une abscisse hors domaine soit acceptée à la suite d’une simple réduction modulo $p$.

Si $\bar{x}^3+7$ ne possède aucune racine dans le corps, tout candidat est rejeté. L’échec d’un candidat isolé ne démontre toutefois pas l’inexistence d’une racine correcte.

## Contre-exemple concret sur secp256k1

Considérons le module et le point générateur $G=(x_G,y_G)$ dont les constantes sont données dans [BIP 340, Specification](https://bips.dev/340/#specification). Le module vaut

$$p=2^{256}-2^{32}-977.$$

Le calcul exact sur les coordonnées publiées vérifie leurs bornes canoniques et l’égalité suivante dans l’anneau des entiers modulo $p$.

$$y_G^2=x_G^3+7.$$

Le représentant de $y_G$ est pair et non nul. Celui de $-y_G$ est impair. Les points $G$ et $-G$ sont donc distincts et possèdent la même abscisse.

Leurs ordonnées donnent la même valeur normalisée.

$$N(y_G)=N(-y_G)=y_G.$$

Le décodage affine restitue ainsi $G$ dans les deux cas. En particulier, il ne restitue pas $-G$ lorsque ce dernier est le point initial. Ce témoin réfute la restitution universelle. Sa vérification arithmétique ne requiert aucune hypothèse de primalité du module concret.

## Théorème formel en Lean

La formalisation distingue la fonction de normalisation `evenRoot` et la fonction de contrôle `checkedLift`. Cette dernière reçoit une abscisse naturelle et une racine candidate, puis renvoie un couple affine ou un échec.

Les théorèmes `evenRoot_sq`, `neg_even_iff` et `evenRoot_even` établissent respectivement la conservation du carré, la complémentarité des parités pour deux opposés non nuls et la parité paire du représentant normalisé.

Le théorème `evenRoot_unique` établit l’indépendance du choix de racine. Le théorème `checkedLift_restore` formalise les deux implications de l’équivalence de restitution pour un module premier impair, une abscisse canonique et deux racines du même élément. La parité de l’ordonnée initiale figure dans la conclusion de cette équivalence.

Les théorèmes `evenRoot_zero`, `checkedLift_reject` et `checkedLift_no_root` traitent respectivement la racine nulle, la caractérisation exacte des rejets et l’échec de tout candidat en l’absence de racine.

La spécialisation `bip_restore` établit le critère de restitution pour les paramètres de BIP 340 sous une hypothèse explicite de primalité du module. Les théorèmes `bip_generator`, `bip_odd` et `bip_opposites` vérifient séparément les propriétés arithmétiques nécessaires au contre-exemple concret.

Les douze théorèmes ont été contrôlés par le noyau de Lean 4.8.0. Les dépendances axiomatiques recensées sont `propext` et `Quot.sound`, auxquelles s’ajoute `Classical.choice` pour neuf déclarations. Aucun axiome supplémentaire destiné à remplacer une preuve n’est signalé.

## Portée et limites

BIP 340 prescrit le calcul d’une racine candidate par exponentiation modulaire. Dans le corps associé au module de secp256k1, cette étape s’écrit

$$r=c^{(p+1)/4}.$$

La formalisation étudiée reçoit déjà un candidat. Elle établit les propriétés du contrôle de son carré et du choix de son signe. La démonstration que cette exponentiation fournit effectivement une racine pour chaque carré admissible demeure distincte.

La primalité du module concret reste une hypothèse du théorème spécialisé de restitution. Son imparité est démontrée. Le traitement abstrait de la racine nulle ne démontre pas que cette situation est impossible sur secp256k1.

Le modèle se limite aux coordonnées affines. Il ne couvre ni le point à l’infini, ni la loi de groupe complète, ni les conversions entre entiers et chaînes de 32 octets. La correction intégrale de `Verify`, la validation complète de Taproot et la conformité d’une implémentation déployée restent hors de son domaine.

Ce résultat constitue un corollaire formalisé de la convention de représentation. Il ne fournit aucune garantie d’inforgeabilité ou de sécurité globale de Bitcoin. Aucune revendication de nouveauté internationale n’est formulée.

## Références

1. Pieter Wuille, Jonas Nick et Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), version consultée le 18 décembre 2026. Section *Design*, choix de l’ordonnée paire et note sur la parité, ligne 79 de la capture. Section *Specification*, paramètres, coordonnées et générateur, lignes 98–103. Encodage et définition de `lift_x`, lignes 109–119. Section *Verification*, lignes 174–182.

2. Pieter Wuille, Jonas Nick et Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), version consultée le 18 décembre 2026. Section *Specification*, validation du bloc de contrôle et reconstruction de la clé interne par `lift_x`, lignes 68–69 de la capture.

3. Mathlib, [factorisation et égalité des carrés](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Algebra/Ring/Commute.lean#L259-L279), [représentant canonique de l’opposé](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Data/ZMod/Basic.lean#L1086-L1087), [parité de la soustraction naturelle](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Algebra/Group/Nat.lean#L86-L129) et [caractérisation de l’imparité](https://github.com/leanprover-community/mathlib4/blob/b5eba595428809e96f3ed113bc7ba776c5f801ac/Mathlib/Algebra/Ring/Parity.lean#L253-L270).

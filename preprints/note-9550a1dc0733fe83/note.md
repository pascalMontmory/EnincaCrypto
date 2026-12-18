# BIP 340 — Correction de la signature avant autovérification

## 1. Objet du résultat

La spécification [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/) décrit un algorithme qui construit une signature de 64 octets, puis vérifie cette signature avant de la restituer. La question étudiée consiste à établir que la signature intermédiaire satisfait déjà toutes les conditions de vérification.

Cette distinction évite un raisonnement circulaire. Supposer que l’algorithme de signature a terminé avec succès incorporerait dans les prémisses la réussite de son autovérification. La propriété étudiée porte précisément sur la signature construite à la ligne 157 de la version examinée, avant le contrôle de la ligne 158.

Sous les hypothèses explicitées ci-dessous, l’acceptation de cette signature découle de l’algèbre du groupe, des conventions de parité et des propriétés de sérialisation.

## 2. Cadre mathématique et hypothèses

On considère un groupe abélien écrit additivement, d’élément neutre $O$, contenant un élément $G$ d’ordre exact $n>0$. Le nombre $p$ représente le module des coordonnées du corps de base dans l’interprétation visée. Les rôles de $p$ et de $n$ sont distincts.

Pour tout point fini $Q$, c’est-à-dire distinct de $O$, on dispose d’une abscisse entière $x(Q)$ comprise entre $0$ et $p-1$. On note $b(Q)$ le bit de parité de son ordonnée canonique. Il vaut $0$ lorsque cette ordonnée est paire et $1$ lorsqu’elle est impaire.

On suppose que la négation conserve l’abscisse et inverse la parité sur les points finis.

$$x(-Q)=x(Q)$$

$$b(-Q)=1-b(Q)$$

On désigne par $L$ l’opération de relèvement d’une abscisse, appelée `lift_x` dans BIP 340. Pour tout point fini $Q$ dont l’ordonnée est paire, on suppose que le relèvement réussit et restitue ce point.

$$L(x(Q))=Q$$

On note $B$ l’encodage des entiers naturels en chaînes d’octets et $I$ le décodage des chaînes d’octets en entiers naturels. Pour tout entier naturel $u$ vérifiant $u<p$ ou $u<n$, le modèle suppose exactement les deux propriétés suivantes.

$$|B(u)|=32$$

$$I(B(u))=u$$

La première propriété fixe la longueur de l’encodage. La seconde garantit que le décodage après encodage restitue l’entier initial. Aucune hypothèse de restitution d’une chaîne arbitraire $w$ par la composition $B(I(w))$ n’est requise.

La clé secrète et la donnée auxiliaire comportent chacune 32 octets. L’entier $d_0$ obtenu par décodage de la clé satisfait $0<d_0<n$. Le message $m$ est une chaîne finie d’octets, éventuellement vide. Le nonce réduit $k_0$ issu du calcul de signature satisfait $0<k_0<n$.

Les calculs sont supposés exacts. La génération du nonce et le calcul du défi restent abstraits. Le signataire et le vérificateur utilisent la même fonction de défi. L’identité de leurs entrées sérialisées sera démontrée. Aucune hypothèse de résistance aux collisions ou d’inforgeabilité n’intervient dans la démonstration.

## 3. Construction de la signature

Les points initiaux associés à la clé et au nonce sont donnés par

$$P_0=d_0G$$

$$R_0=k_0G$$

L’ordre exact de $G$ et les bornes imposées à $d_0$ et $k_0$ garantissent que ces deux points sont différents de $O$.

Pour tout entier $a$ vérifiant $0<a<n$, on définit sa normalisation à partir du bit de parité de l’ordonnée du point $aG$.

$$N(a)=\begin{cases}a & b(aG)=0 \\ n-a & b(aG)=1\end{cases}$$

On normalise séparément le scalaire secret et le nonce.

$$d=N(d_0)$$

$$k=N(k_0)$$

Les points correspondants sont

$$P=dG$$

$$R=kG$$

Comme $nG=O$, le remplacement de $a$ par $n-a$ transforme $aG$ en son opposé. Les deux normalisations rendent donc les ordonnées de $P$ et de $R$ paires tout en conservant leurs abscisses respectives. Elles préservent également les bornes strictes des scalaires.

La clé publique sérialisée est $B(x(P_0))$, qui est égale à $B(x(P))$. La première composante de la signature est déterminée par

$$r=x(R_0)=x(R)$$

On note $C$ la concaténation de chaînes d’octets dans l’ordre de leurs arguments et $H$ la fonction abstraite représentant le hachage étiqueté du défi de BIP 340. Pour un entier naturel $u$, on note $D(u)$ le reste de sa division euclidienne par $n$.

Le défi réduit est

$$e=D(I(H(C(B(r),B(x(P_0)),m))))$$

La réponse scalaire est

$$s=D(k+ed)$$

La signature intermédiaire étudiée est alors

$$\sigma=C(B(r),B(s))$$

## 4. Preuve analytique de l’acceptation

### Restitution de la clé publique

Le point $P$ est fini et son ordonnée est paire. La normalisation conserve l’abscisse. Puisque $x(P_0)<p$, le décodage de l’encodage de cette abscisse la restitue. Le contrat de relèvement donne donc

$$L(I(B(x(P_0))))=L(x(P))=P$$

La clé publique comporte 32 octets et son relèvement réussit. La première condition de refus du vérificateur est ainsi écartée.

### Découpage et bornes

La borne sur les abscisses et la réduction de la réponse donnent

$$0\leq r<p$$

$$0\leq s<n$$

Les deux composantes de $\sigma$ relèvent donc du domaine du contrat de sérialisation. Elles occupent chacune 32 octets. La signature comporte exactement 64 octets.

La séparation après les 32 premiers octets restitue les deux encodages d’origine. Leur décodage fournit respectivement $r$ et $s$. Les deux contrôles de bornes du vérificateur sont satisfaits.

### Identité des défis

Le vérificateur a retrouvé $r$ et relevé la clé publique en $P$. Comme $x(P)=x(P_0)$, les chaînes d’octets utilisées pour calculer le défi coïncident.

$$C(B(r),B(x(P)),m)=C(B(r),B(x(P_0)),m)$$

L’application de la même fonction de hachage, du même décodage et de la même réduction restitue donc $e$.

### Reconstruction du point

Le vérificateur calcule

$$R'=sG-eP$$

Par définition du reste de la division euclidienne, il existe un entier naturel $q$ tel que

$$k+ed=qn+s$$

Puisque $nG=O$, le terme $qnG$ est nul. Il en résulte

$$sG=(k+ed)G$$

La distributivité de l’action scalaire donne

$$sG=kG+e(dG)$$

En utilisant $P=dG$, on obtient finalement

$$R'=kG+e(dG)-e(dG)=kG=R$$

Le point reconstruit est fini puisque $0<k<n$ et que $G$ est d’ordre exact $n$. Son ordonnée est paire par normalisation et son abscisse vaut $r$ par construction. Les trois derniers motifs de refus sont donc exclus.

Les six contrôles de BIP 340 relatifs au relèvement, aux deux bornes et aux trois propriétés du point reconstruit sont satisfaits. Le vérificateur accepte la signature intermédiaire sans que la réussite de l’autovérification ait été supposée.

## 5. Rôle des normalisations et cas particuliers

Les normalisations de la clé et du nonce sont indépendantes. Lorsque les ordonnées de $P_0$ et $R_0$ sont toutes deux paires, les représentants retenus sont $(P_0,R_0)$. Lorsque seule la seconde est impaire, ils sont $(P_0,-R_0)$. Lorsque seule la première est impaire, ils sont $(-P_0,R_0)$. Lorsque les deux sont impaires, ils sont $(-P_0,-R_0)$. La même identité de reconstruction vaut dans les quatre situations.

### Omission de la normalisation du nonce

À nonce fixé, si le point initial $R_0$ possède une ordonnée impaire et si la réponse utilise directement $k_0$, le vérificateur reconstruit $R_0$. Il refuse alors la signature lors du contrôle de parité, même si l’abscisse est correcte.

### Omission de la normalisation de la clé

Supposons que $P_0$ possède une ordonnée impaire et que le signataire utilise directement $d_0$, tandis que le vérificateur relève l’abscisse vers $-P_0$. À nonce fixé, le point reconstruit devient

$$R'=kG+2eP_0$$

Un témoin abstrait est fourni par $d_0=n-1$, $k=1$ et $e=1$, lorsque $n>1$ et que l’ordonnée de $G$ est paire. On a alors $P_0=-G$ et la réponse calculée sans normalisation de la clé vaut zéro. Le calcul donne

$$R'=G-2G=-G$$

Le point obtenu possède une ordonnée impaire et entraîne un refus. Ce témoin dépend du défi indiqué. Il ne démontre pas l’existence d’une entrée concrète de SHA-256 produisant ce défi. Une modification du traitement de la clé peut également modifier le nonce effectivement généré.

### Défi nul

Lorsque $e=0$, la réponse honnête vaut $k$ et le point reconstruit vaut $kG$. Dans cette situation, l’omission de la normalisation de la clé est invisible dans l’identité de reconstruction.

### Réponse nulle

La condition $s=0$ est compatible avec la borne imposée par BIP 340. Si le calcul honnête satisfait $D(k+ed)=0$, l’identité de reconstruction donne

$$-eP=kG$$

Le point reconstruit demeure donc fini, d’ordonnée paire et d’abscisse correcte.

En particulier, supposons que $n>1$, que l’ordonnée de $G$ soit paire, que $d_0=k_0=1$ et que le défi obtenu soit $e=n-1$. La réponse honnête vaut alors

$$s=D(1+(n-1))=0$$

Le vérificateur reconstruit $G$ et accepte la signature. Cet exemple est conditionné par la valeur du défi. Il montre qu’une réponse nulle ne constitue pas, à elle seule, un motif de refus.

## 6. Théorème formel en Lean

La formalisation comprend treize théorèmes portant sur un modèle abstrait de signature. Le théorème principal `sig_before_selfcheck` établit l’acceptation de la signature intermédiaire pour toute clé secrète valide de 32 octets, tout message fini et toute donnée auxiliaire de 32 octets donnant un nonce réduit non nul, sous les contrats du modèle.

Le théorème `sig_normalized` établit les propriétés des représentants d’ordonnée paire. Le théorème `sig_split` démontre les propriétés de découpage et de décodage. Le théorème `sig_lift_challenge` relie la restitution de la clé à l’égalité des défis. Le théorème `sig_reconstruct` établit l’identité de reconstruction dans le groupe. Le théorème `sig_guards` réunit les conditions d’acceptation.

La preuve formelle utilise les multiples naturels d’un élément de groupe, la réduction modulo son ordre et les propriétés de découpage des listes d’octets. Elle ne contient aucune prémisse affirmant que l’algorithme de signature ou le vérificateur a déjà réussi.

Les treize déclarations ont été contrôlées par le noyau de Lean. Les dépendances axiomatiques recensées se limitent à `Classical.choice`, `propext` et `Quot.sound`.

La démonstration analytique du paragraphe 4 expose le mécanisme mathématique du résultat. Le théorème Lean certifie sa formulation abstraite sous les hypothèses déclarées. La correspondance complète entre ces hypothèses et les opérations concrètes de BIP 340 reste à établir.

## 7. Portée et limites

Le résultat porte sur la correction fonctionnelle de la signature intermédiaire lorsque les hypothèses du modèle sont satisfaites. Les entrées rejetées en raison d’une clé secrète invalide ou d’un nonce réduit nul sont exclues de l’énoncé principal.

L’instanciation complète sur secp256k1 demande encore de justifier l’ordre concret de $G$, la correspondance avec les coordonnées affines, les propriétés de parité et le calcul effectif du relèvement. Elle demande également de vérifier les conversions en ordre grand-boutien sur 256 bits et de relier les bornes concrètes de $p$ et de $n$ aux domaines de sérialisation.

Le contrat de sérialisation suffit au traitement des encodages produits par le signataire. Il ne caractérise pas le comportement du décodeur sur toutes les chaînes d’octets possibles.

Les opérations internes de génération du nonce, le XOR, la réalisation de SHA-256 et le comportement complet sur les entrées invalides restent hors du résultat formel présenté. Les exemples d’omission des normalisations sont conditionnels et ne constituent pas des attaques contre le protocole spécifié.

Cette preuve ne fournit aucune garantie d’inforgeabilité, de résistance aux fautes ou de sécurité d’une implémentation déployée.

Le lien avec Bitcoin est direct pour la vérification des signatures Schnorr. Dans le cas d’une dépense Taproot par clé, [BIP 341](https://bips.dev/341/) appelle la vérification de BIP 340. La construction de la clé de sortie, la détermination du message de signature et le traitement des signatures de 65 octets exigent des justifications supplémentaires. La validité complète de Taproot ne découle donc pas de ce seul résultat.

## 8. Références

1. Pieter Wuille, Jonas Nick et Tim Ruffing, [BIP 340 — Schnorr Signatures for secp256k1](https://bips.dev/340/), sections Specification, Default Signing et Verification. Version MediaWiki examinée le 18 décembre 2026, lignes 98–120 pour les conventions et le relèvement, 140–159 pour la signature et 177–194 pour la vérification. Les lignes 157–158 distinguent la construction de la signature de son autovérification.

2. Pieter Wuille, Jonas Nick et Anthony Towns, [BIP 341 — Taproot: SegWit version 1 spending rules](https://bips.dev/341/), passage consacré à la validation des dépenses par clé, lignes 142–144 de la version MediaWiki examinée. Ce passage précise les modalités d’appel au vérificateur de BIP 340 pour les signatures de 64 et 65 octets.

La numérotation des lignes renvoie aux versions documentaires examinées. BIP 340 énonce la propriété de correction à la ligne 192 et explique à la ligne 194 le rôle du relèvement vers un point d’ordonnée paire. Ces passages ne présentent pas la démonstration algébrique détaillée du paragraphe 4. La présente note développe cette démonstration et expose la formalisation de ses obligations intermédiaires sous hypothèses explicites, sans revendication de priorité scientifique.

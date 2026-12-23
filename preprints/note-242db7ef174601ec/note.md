# Montants Bitcoin sur huit octets et admissibilité monétaire

Dans le message de signature Taproot, l’option `ANYONECANPAY` impose de représenter sur huit octets le montant de la sortie dépensée par l’entrée courante. Pour un entier naturel inférieur à $2^{64}$, la lecture signée restitue exactement sa valeur si et seulement si celle-ci est inférieure à $2^{63}$. Le contrôle monétaire impose une borne plus restrictive de $2\,100\,000\,000\,000\,000$ satoshis inclus. La formalisation Lean établit ces deux équivalences et leur application au champ extrait du message, sous des hypothèses explicites de construction et de consultation de la sortie antérieure.

## Contexte et hypothèses

La spécification [BIP 341, section « Common signature message »](https://bips.dev/341/#common-signature-message) décrit les données incorporées au message de signature. Lorsque le drapeau `ANYONECANPAY` est actif, le montant de la sortie dépensée par l’entrée courante occupe huit octets en ordre petit-boutien, après la référence à cette sortie et avant son `scriptPubKey` sérialisé.

Dans [Bitcoin Core v28.0, amount.h, lignes 11 à 27](https://github.com/bitcoin/bitcoin/blob/v28.0/src/consensus/amount.h#L11-L27), le type `CAmount` représente un nombre signé de satoshis sur 64 bits. La constante `COIN` vaut $10^8$ satoshis. La borne `MAX_MONEY`, exprimée en satoshis, est donnée par

$$M=21\,000\,000\times 10^8=2\,100\,000\,000\,000\,000.$$

Le prédicat `MoneyRange`, noté $R$, impose deux bornes inclusives.

$$R(z)\iff 0\leq z\leq M.$$

On considère un montant naturel $u$ satisfaisant $0\leq u<256^8=2^{64}$. Cette hypothèse garantit sa représentation non signée sur huit octets. L’admissibilité monétaire reste à démontrer.

## Lecture signée du mot de 64 bits

Notons $s(u)$ l’interprétation signée du mot de 64 bits obtenu à partir de $u$. Dans le domaine considéré, la représentation en complément à deux donne

$$s(u)=\begin{cases}u & 0\leq u<2^{63}\\u-2^{64} & 2^{63}\leq u<2^{64}\end{cases}$$

Les deux propriétés recherchées sont les suivantes.

$$s(u)=u\iff u<2^{63}.$$

$$R(s(u))\iff u\leq M.$$

## Preuve analytique

Lorsque $u<2^{63}$, le bit de poids fort est nul et la lecture signée conserve la valeur naturelle. Lorsque $2^{63}\leq u<2^{64}$, cette lecture donne $u-2^{64}<0$. Elle diffère alors nécessairement de $u$. Ces deux cas établissent la première équivalence.

Pour la seconde, observons que $M<2^{63}$. Si $u\leq M$, la première équivalence donne $s(u)=u$, d’où $0\leq s(u)\leq M$.

Réciproquement, supposons $R(s(u))$. La condition $s(u)\geq 0$ exclut la branche $u\geq 2^{63}$. On obtient donc $s(u)=u$, puis $u\leq M$ grâce à la borne supérieure du prédicat monétaire.

La distinction entre les deux propriétés apparaît dès le montant $M+1$.

$$M+1=2\,100\,000\,000\,000\,001<2^{63}.$$

Sa lecture signée est exacte, tandis que le contrôle `MoneyRange` échoue.

## Conservation des huit octets

Pour chaque indice naturel $i$ tel que $0\leq i\leq 8$, notons $q_i$ et $r_i$ le quotient et le reste de la division euclidienne de $u$ par $256^i$.

$$u=256^i q_i+r_i.$$

$$0\leq r_i<256^i.$$

À l’indice initial, la division par $256^0=1$ donne $q_0=u$ et $r_0=0$. À l’indice terminal, l’hypothèse $u<256^8$ donne $q_8=0$ et $r_8=u$.

Pour chaque indice naturel $i<8$, définissons l’octet $b_i(u)$ de rang $i$ dans l’écriture petit-boutienne comme le reste de la division euclidienne de $q_i$ par $256$.

$$0\leq b_i(u)<256.$$

Notons $d$ le quotient de cette division. En substituant $q_i=256d+b_i(u)$ dans la décomposition de $u$, on obtient

$$u=256^{i+1}d+256^i b_i(u)+r_i.$$

Les bornes sur l’octet et sur le reste entraînent

$$0\leq 256^i b_i(u)+r_i<256^{i+1}.$$

L’unicité du quotient euclidien donne donc $d=q_{i+1}$. Pour chacun des huit indices $i<8$, on a ainsi

$$q_i=256q_{i+1}+b_i(u).$$

En particulier, pour $i=7$, l’égalité $q_8=0$ donne $q_7=b_7(u)$. En remontant les huit relations à partir de ce dernier quotient, on retrouve la décomposition complète du montant.

$$u=\sum_{i=0}^{7}256^i b_i(u).$$

Notons maintenant $w$ le reste de la division euclidienne de $s(u)$ par $2^{64}$. Il existe un entier $a$ tel que

$$s(u)=2^{64}a+w.$$

$$0\leq w<2^{64}.$$

Dans la branche basse, cette décomposition est obtenue avec $a=0$ et $w=u$. Dans la branche haute, elle est obtenue avec $a=-1$ et $w=u$. L’unicité du reste donne donc $w=u$ dans les deux branches.

Pour chacun des huit indices $i<8$, il en résulte

$$b_i(w)=b_i(u).$$

La conversion du mot signé vers son représentant non signé conserve ainsi tous les octets du modèle, y compris lorsque la lecture signée est négative. La convention informatique correspondante est documentée dans [Bitcoin Core v28.0, serialize.h, lignes 78 à 82](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L78-L82) et [ligne 263](https://github.com/bitcoin/bitcoin/blob/v28.0/src/serialize.h#L263), ainsi que dans le [projet de norme C++, conversions intégrales, paragraphe 3](https://eel.is/c%2B%2Bdraft/conv.integral#3).

## Théorème formel et application au message de signature

La formalisation sous Lean 4.8.0 utilise `BitVec.ofNat 64` puis `BitVec.toInt` pour définir la lecture signée. Les propriétés générales employées figurent dans les [lemmes de BitVec, ligne 139](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/BitVec/Lemmas.lean#L139) et [lignes 218 à 223](https://github.com/leanprover/lean4/blob/v4.8.0/src/Init/Data/BitVec/Lemmas.lean#L218-L223).

Les théorèmes `signed_cases`, `signed_exact` et `monetary_iff` établissent respectivement la décomposition de la lecture signée et les deux équivalences précédentes. Le théorème `digit_at` généralise la formule positionnelle à toute largeur naturelle $k$ et tout indice $i<k$. Le théorème `wire_byte` la spécialise aux huit octets après conversion signée et réduction modulo $2^{64}$.

Le théorème `extract_range` applique ces résultats au message construit. Il suppose que la consultation de la référence de sortie courante fournit effectivement une sortie dont le montant $u$ est inférieur à $256^8$ et dont le script correspond à un programme Taproot natif de 32 octets. Il exige également que la version et le temps de verrouillage occupent chacun quatre octets, que la référence de sortie en occupe 36 et que le numéro de séquence en occupe quatre.

Le type de signature doit activer `ANYONECANPAY` et la construction du message avec les données de cette sortie doit réussir. Cette dernière hypothèse conserve notamment les conditions particulières du mode `SINGLE`.

Soit $v$ la tranche de huit octets réservée au montant dans le message obtenu. Sa position initiale, comptée depuis zéro dans `SigMsg`, est 78 pour le type de signature de valeur décimale 129 et 46 pour les autres types admis par cette branche du modèle. Notons $V(v)$ sa lecture naturelle petit-boutienne.

Les résultats préalables d’extraction et de restitution donnent $V(v)=u$. Leur composition avec les théorèmes arithmétiques établit simultanément les trois conclusions suivantes.

$$|v|=8.$$

$$s(V(v))=u\iff u<2^{63}.$$

$$R(s(V(v)))\iff u\leq M.$$

La validité monétaire du montant ne figure pas parmi les hypothèses du théorème.

## Valeurs frontières et domaine de validité

Le théorème `boundaries` vérifie neuf témoins arithmétiques. Les montants $0$, $1$, $M-1$ et $M$ satisfont le prédicat monétaire. Les valeurs $M+1$ et $2^{63}-1$ conservent leur interprétation naturelle en lecture signée et dépassent la borne monétaire.

Le changement de signe intervient exactement au seuil suivant.

$$s(2^{63})=-2^{63}.$$

$$s(2^{63}+1)=-2^{63}+1.$$

Le dernier mot de la plage non signée donne

$$s(2^{64}-1)=-1.$$

Ces témoins illustrent les équivalences générales. Leur vérification finie complète la preuve universelle.

La borne stricte $u<2^{64}$ est indispensable à l’équivalence monétaire. Si l’on autorise $u=2^{64}$, la construction du mot de 64 bits le réduit à zéro. Sa lecture signée satisfait alors `MoneyRange`, bien que le montant naturel initial dépasse $M$. De même, $2^{64}+1$ se réduit à un. Ces deux valeurs sont exclues du domaine du théorème.

## Portée et limites

La sélection de la sortie dépensée dans le cache est visible dans [Bitcoin Core v28.0, interpreter.cpp, lignes 1532 à 1535](https://github.com/bitcoin/bitcoin/blob/v28.0/src/script/interpreter.cpp#L1532-L1535). La structure et l’ordre de sérialisation des champs de cette sortie sont décrits dans [transaction.h, lignes 152 à 162](https://github.com/bitcoin/bitcoin/blob/v28.0/src/primitives/transaction.h#L152-L162).

Le transfert du résultat formel à cette exécution exige encore de justifier que le fournisseur de sorties non dépensées et le cache conservent les champs de la bonne sortie au même indice, y compris lors de la réutilisation du cache. Les comportements en cas de données absentes doivent également correspondre aux différentes politiques du programme.

La preuve des octets repose sur une conversion modulo $2^{64}$ suivie d’une émission petit-boutienne fidèle. La correspondance complète entre ces opérations mathématiques et l’exécution du code C++ reste à établir.

Les résultats portent exclusivement sur la représentation du montant et son extraction conditionnelle. Ils ne suffisent à établir ni la reconstruction intégrale du message, ni la validité d’une signature, ni celle d’une transaction au regard du consensus. Aucune revendication de nouveauté mathématique ne découle de cette formalisation.

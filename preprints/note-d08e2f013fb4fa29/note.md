# Lecture de la clé publique avant le relèvement dans BIP 340

La vérification d’une signature Schnorr selon BIP 340 commence par convertir une clé publique de 32 octets en entier naturel, puis tente de relever cet entier en un point de la courbe. À quelles conditions peut-on remplacer la conversion de référence sans modifier le résultat de cette étape ? Une caractérisation exacte s’obtient en considérant toutes les opérations partielles qui refusent les valeurs supérieures ou égales au module du corps. Le lecteur doit restituer exactement les valeurs inférieures au module et maintenir les autres au niveau de ce seuil ou au-dessus. Une opération qui refuse systématiquement ses entrées montre pourquoi l’accord observé après une seule opération arbitraire ne suffit pas.

## Cadre et hypothèses

La [spécification BIP 340](https://bips.dev/340/) définit la lecture des entiers en ordre grand-boutien, le premier octet étant le plus significatif. Elle fixe le module du corps de secp256k1 à

$$p=2^{256}-2^{32}-977.$$

Soit $X$ l’ensemble des mots de 32 octets. Pour $x=(x_0,\ldots,x_{31})$ dans $X$, la conversion de référence est

$$D(x)=\sum_{i=0}^{31}x_i256^{31-i}.$$

Chaque octet satisfait $0\leq x_i<256$. Il en résulte que $D(x)<256^{32}$. On considère également un lecteur total $d$ des listes d’octets vers $\mathbb{N}$, sans borne imposée à ses résultats. La comparaison porte exclusivement sur ses entrées de longueur 32.

Pour tout type $A$, une observation partielle $L$ associe à chaque entier naturel soit une valeur de $A$, soit un refus, représentés respectivement par $\mathrm{some}(a)$ et $\mathrm{none}$. La seule condition imposée à cette observation est

$$\forall u\in\mathbb{N},\quad u\geq p\Rightarrow L(u)=\mathrm{none}.$$

Une observation peut donc échouer également sous le seuil. On applique toujours la même fonction $L$ aux deux lectures.

## Caractérisation du contrat de lecture

Définissons le témoin naturel qui conserve la valeur lue lorsqu’elle appartient à l’intervalle autorisé.

$$T_p(u)=\begin{cases}\mathrm{some}(u)&u<p\\\mathrm{none}&u\geq p\end{cases}$$

Le contrat de lecture exige l’égalité suivante pour tous les mots considérés.

$$\forall x\in X,\quad T_p(d(x))=T_p(D(x)).$$

**Proposition.** Ce contrat est équivalent à la conservation de toute observation partielle satisfaisant la condition de refus. Autrement dit, pour tout type $A$ et toute observation admissible $L$ à valeurs dans $\mathrm{Option}(A)$, on a

$$\forall x\in X,\quad L(d(x))=L(D(x)).$$

L’égalité porte sur le résultat complet de l’observation, y compris la valeur retournée en cas de succès.

## Preuve analytique

Supposons le contrat satisfait et fixons un mot $x$ de 32 octets. Si $D(x)<p$, le témoin de référence renvoie $\mathrm{some}(D(x))$. L’égalité imposée par le contrat entraîne alors $d(x)=D(x)$. L’application de la même fonction $L$ donne immédiatement l’égalité recherchée.

Si $D(x)\geq p$, le témoin de référence renvoie $\mathrm{none}$. Le contrat implique donc $d(x)\geq p$. La condition de refus de $L$ donne

$$L(d(x))=\mathrm{none}=L(D(x)).$$

Ces deux possibilités épuisent les valeurs de $D(x)$ et établissent le sens direct.

Réciproquement, supposons que toutes les observations admissibles soient conservées. Prenons $A=\mathbb{N}$ et $L=T_p$. Ce choix satisfait la condition de refus. L’égalité obtenue est exactement celle du contrat, ce qui démontre la réciproque.

Le témoin naturel suffit ainsi à caractériser le contrat. Aucune hypothèse d’injectivité ou de réussite systématique sous le seuil n’est nécessaire pour les autres observations.

## Pourquoi une observation arbitraire ne suffit pas

Considérons un lecteur qui restitue les valeurs inférieures au module et remplace les autres par zéro.

$$R(x)=\begin{cases}D(x)&D(x)<p\\0&D(x)\geq p\end{cases}$$

Pour tout entier naturel $u<256^{32}$, notons $E(u)$ son encodage grand-boutien sur 32 octets. Notons $n$ l’ordre du groupe de secp256k1, défini dans la [spécification BIP 340](https://bips.dev/340/). Les constantes de cette spécification vérifient $n<p$.

La loi de restitution considérée porte sur les entiers naturels $u$ satisfaisant $u<p$ ou $u<n$. Pour chacun de ces entiers naturels, on a $D(E(u))=u$ et $u<p$. La définition de $R$ donne donc

$$R(E(u))=u.$$

Prenons maintenant l’observation constante $L_0(u)=\mathrm{none}$ à valeurs dans $\mathrm{Option}(\mathbb{N})$. Elle satisfait la condition de refus et donne le même résultat après les deux lectures pour tout mot de 32 octets.

$$\forall x\in X,\quad L_0(R(x))=L_0(D(x)).$$

Pourtant, puisque $0<p<256^{32}$, le mot $E(p)$ existe et sa lecture de référence vaut $p$. Le lecteur modifié renvoie zéro sur ce mot. Les observations naturelles divergent donc au seuil.

$$T_p(R(E(p)))=\mathrm{some}(0).$$

$$T_p(D(E(p)))=\mathrm{none}.$$

L’accord après une observation arbitraire, même accompagné de la loi de restitution sur les valeurs autorisées, ne permet donc pas de déduire le contrat.

## Contrôle des valeurs frontières

Les entiers naturels $p-1$ et $p$ possèdent tous deux un encodage de longueur exactement 32. Leurs 24 premiers octets valent chacun `FF`. Les huit derniers octets sont respectivement `FFFFFFFEFFFFFC2E` et `FFFFFFFEFFFFFC2F`, en notation hexadécimale.

La restitution par le lecteur de référence et la définition du témoin donnent

$$T_p(D(E(p-1)))=\mathrm{some}(p-1).$$

$$T_p(D(E(p)))=\mathrm{none}.$$

Le succès du témoin en $p-1$ établit que cette valeur appartient à l’intervalle autorisé. L’existence d’un point de la courbe ayant cette abscisse constitue une question distincte.

## Théorèmes formels

La formalisation Lean établit trois résultats distincts.

Le premier démontre l’équivalence universelle pour un lecteur total des listes d’octets vers les entiers naturels et pour tout type de résultats du premier univers de types. Il utilise la caractérisation ponctuelle du contrat, puis choisit le témoin naturel pour la réciproque.

Le deuxième établit simultanément la condition de refus de l’observation constante, son accord sur toutes les entrées de longueur 32, la loi de restitution du lecteur modifié sur les entiers naturels du domaine prescrit et la violation du contrat par ce lecteur.

Le troisième certifie la longueur des deux encodages frontières et les résultats du témoin naturel après leur lecture de référence. Les représentations hexadécimales données plus haut constituent un contrôle documentaire complémentaire.

## Application conditionnelle à la vérification Schnorr

Dans [BIP 340, section « Verification »](https://bips.dev/340/#verification), la première opération de vérification applique `lift_x` au résultat de `int(pk)`. La procédure échoue si le relèvement échoue. La caractérisation précédente s’applique à cette composition dès que le lecteur considéré satisfait le contrat et que le relèvement commun satisfait la condition de refus pour le même module $p$.

La spécification décrit `lift_x` sur les entiers non signés de 256 bits. Le lecteur abstrait peut produire des entiers naturels au-delà de cette largeur. Exiger le refus pour tout naturel supérieur ou égal à $p$ prolonge donc explicitement la condition de la spécification au domaine élargi du modèle.

Une loi garantissant la restitution de certains points à partir de leurs abscisses ne fournit pas, à elle seule, cette propriété de refus. Pour appliquer le théorème à un modèle concret, il faut encore identifier son module, établir le contrat de son lecteur et justifier le comportement de sa fonction de relèvement sur tout le domaine requis.

## Portée et limites

Le résultat est un corollaire de la caractérisation ponctuelle de la lecture avec contrôle de seuil. Il concerne la composition de fonctions déterministes sur des octets publics. Il laisse ouvertes la correction du relèvement concret, les autres conversions, le calcul du défi et la vérification complète des signatures.

Il ne certifie aucune implémentation de Bitcoin ou de Taproot et ne démontre aucune propriété d’inforgeabilité. La question de l’antériorité spécialisée de cette caractérisation demeure indéterminée.

## Références

- [BIP 340, Schnorr Signatures for secp256k1](https://bips.dev/340/), section « Specification », définition du module $p$ et de l’ordre $n$, conventions d’encodage des entiers et définition de `lift_x`. Version documentaire du 18 décembre 2026, lignes 98–99 et 109–118 du texte source.
- [BIP 340, Verification](https://bips.dev/340/#verification), définition des entrées et première étape de `Verify`. Même version documentaire, lignes 177–182.

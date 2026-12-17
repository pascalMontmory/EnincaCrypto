# Maximum de variables de Bernoulli et probabilité d’une réunion

## Hypothèses et résultat

Soient $m \geq 1$ un entier et $p_1,\ldots,p_m \in [0,1]$. On considère toutes les lois conjointes de variables de Bernoulli $X_1,\ldots,X_m$ satisfaisant $\mathbb{P}(X_i=1)=p_i$. Aucune hypothèse d’indépendance n’est imposée.

Les valeurs réalisables de l’espérance du maximum forment exactement l’intervalle

$$\left[\max_{1\leq i\leq m}p_i,\;\min\left(1,\sum_{i=1}^{m}p_i\right)\right].$$

Chaque valeur de cet intervalle est atteinte par une loi portée par au plus $m+2$ vecteurs binaires. Cette borne sur la taille du support est suffisante, sans revendication de minimalité.

## Preuve analytique

Posons $A_i=\{X_i=1\}$. Pour tout vecteur binaire, le maximum de ses coordonnées vaut un si et seulement si leur somme atteint au moins un. Par conséquent,

$$\mathbb{E}\left[\max_i X_i\right]=\mathbb{P}\left(\bigcup_{i=1}^{m}A_i\right)=\mathbb{P}\left(\sum_{i=1}^{m}X_i\geq 1\right).$$

La réunion contient chacun des événements $A_i$. Sa probabilité est donc au moins $\max_i p_i$. L’inégalité de Boole et la normalisation des probabilités donnent la majoration $\min(1,\sum_i p_i)$.

Pour établir la réciproque, fixons une valeur $t$ dans l’intervalle annoncé. Si $t=0$, toutes les marginales sont nulles et la masse unité au vecteur nul convient. Supposons désormais $t>0$.

Posons $s_0=0$ et $s_i=\sum_{j=1}^{i}p_j$. Sur le cercle de circonférence $t$, représenté par $[0,t)$, projetons modulo $t$ les intervalles successifs $[s_{i-1},s_i)$. Leurs images sont les ensembles

$$A_i=\{u\in[0,t)\mid \exists k\in\mathbb{Z}_{\geq 0},\;s_{i-1}\leq u+kt<s_i\}.$$

Chaque intervalle a une longueur $p_i\leq t$. Sa projection conserve cette longueur, y compris lorsqu’il traverse l’origine du cercle. Comme $s_m\geq t$, les intervalles successifs recouvrent avant projection tout $[0,t)$. Leurs images ont donc une réunion de longueur exactement $t$.

## Construction d’une loi à support fini

Définissons $r_i=s_i-t\lfloor s_i/t\rfloor$. Rangeons les valeurs distinctes de $\{0,t,r_1,\ldots,r_m\}$ dans l’ordre $0=b_0<b_1<\cdots<b_n=t$. Les indicatrices des ensembles $A_i$ sont constantes sur chaque intervalle $[b_j,b_{j+1})$.

À chaque intervalle associons le vecteur $v_j=(\mathbf{1}_{A_i}(b_j))_{i=1}^{m}$ et la masse $b_{j+1}-b_j$. Ajoutons une masse $1-t$ au vecteur nul. Après regroupement des vecteurs identiques, la loi obtenue est donnée par

$$w(x)=(1-t)\mathbf{1}_{\{x=0\}}+\sum_{j:v_j=x}(b_{j+1}-b_j).$$

Les masses sont positives ou nulles et leur somme vaut $1-t+t=1$. Pour chaque coordonnée $i$, la somme des masses correspondant à $x_i=1$ vaut la longueur de $A_i$, donc $p_i$. Le recouvrement du cercle garantit que chaque $v_j$ possède au moins une coordonnée égale à un. L’espérance du maximum vaut ainsi $t$.

Le découpage comporte au plus $m+1$ intervalles. Avec le vecteur nul supplémentaire, le support contient au plus $m+2$ points. La construction accepte des marginales réelles, y compris les valeurs nulles et unitaires.

## Attribution de la borne supérieure

Padmanabhan, Ahipasaoglu, Ramachandra et Natarajan définissent la classe des lois conjointes à marginales prescrites dans [*Extremal Probability Bounds in Combinatorial Optimization*, arXiv:2109.01591v1, p. 1–2](https://arxiv.org/pdf/2109.01591v1#page=1). Ils distinguent explicitement cette optimisation du calcul sous la loi produit.

Pour des variables binaires, toute loi admissible détermine les masses $w(x)=\mathbb{P}(X=x)$ sur $\{0,1\}^m$. Réciproquement, des masses non négatives de somme un dont les marginales valent $p_i$ définissent une telle loi. La probabilité de la valeur zéro pour la coordonnée $i$ est automatiquement $1-p_i$. Cette correspondance est bijective, même pour les marginales dégénérées.

Les auteurs donnent explicitement au [§ 2.2, p. 8](https://arxiv.org/pdf/2109.01591v1#page=8) la borne optimale

$$S(1,1)=\min\left(\sum_{i=1}^{m}p_i,1\right).$$

Dans leur [équation (2.6), p. 9](https://arxiv.org/pdf/2109.01591v1#page=9), le choix $r=1$ impose que l’unique indice de minimisation soit zéro. Le dénominateur vaut alors un et le classement des marginales conserve leur somme. On retrouve exactement l’extrémité supérieure de l’intervalle démontré ici.

Cette extrémité supérieure est donc un résultat connu. Les passages cités ne suffisent pas à établir la priorité historique de la caractérisation complète, de la construction circulaire ou de la borne sur le support.

## Importance de la dépendance et du seuil

Prenons $m=2$ et $p_1=p_2=1/2$. Une loi attribuant une masse $1/2$ à chacun des vecteurs $(1,0)$ et $(0,1)$ donne une réunion certaine. Sous indépendance, la probabilité de la réunion vaut $1-(1-1/2)^2=3/4$. Le couplage qui concentre les masses sur $(0,0)$ et $(1,1)$ donne quant à lui la valeur $1/2$.

Ces trois lois ont les mêmes marginales. Elles montrent pourquoi la structure de dépendance intervient dans la valeur de la réunion. Pour le premier couplage, remplacer le seuil $\sum_i X_i\geq 1$ par le seuil strict $\sum_i X_i>1$ ferait également passer la probabilité de un à zéro.

## Portée de la vérification formelle

Les théorèmes Lean existants sur la décomposition d’une moyenne pondérée, sa majoration par un seuil et un exemple à masse de queue fixée portent sur une loi donnée.

En particulier, pour une famille finie de poids et de coûts réels non négatifs, avec des poids de somme un, si la masse $a$ des coûts strictement supérieurs à $q$ satisfait $a\leq\delta$, si leur contribution pondérée $R$ satisfait $R\leq aB$ et si $q\leq B$, la majoration formelle donne

$$\sum_i w_i c_i\leq q+\delta(B-q).$$

La caractérisation des valeurs réalisables de l’espérance du maximum et la construction du témoin circulaire relèvent ici de la preuve analytique. Leur certification en Lean reste à établir. La compilation des théorèmes existants ne certifie pas cette construction.

## Limites pour le consensus Bitcoin

Sur un même espace probabilisé d’exécutions du protocole et un horizon fini de $m$ observations, désignons par $F_i$ une défaillance de la propriété de préfixe commun à l’observation $i$. Si l’on dispose uniquement de majorations ponctuelles $\mathbb{P}(F_i)\leq\varepsilon_i$, alors

$$\mathbb{P}\left(\bigcup_{i=1}^{m}F_i\right)\leq\min\left(1,\sum_{i=1}^{m}\varepsilon_i\right).$$

Cette inégalité ne requiert aucune indépendance. Les majorations ponctuelles ne déterminent en général ni les probabilités exactes des défaillances ni les dépendances réalisables dans une exécution du protocole. L’optimalité obtenue pour tous les couplages abstraits ne garantit donc pas l’atteignabilité de cette borne dans Bitcoin.

La comparaison avec [Nakamoto, *Bitcoin: A Peer-to-Peer Electronic Cash System*, §§ 4 et 11](https://bitcoin.org/bitcoin.pdf) et [Garay, Kiayias et Leonardos, *The Bitcoin Backbone Protocol: Analysis and Applications*, EUROCRYPT 2015](https://doi.org/10.1007/978-3-662-46803-6_10) exige de préciser la synchronie du réseau, la puissance honnête, les paramètres de production des blocs, l’horizon et l’ordre des quantificateurs.

Il faut distinguer l’accord entre observateurs honnêtes à une ronde fixée, la validité simultanée de cet accord sur plusieurs rondes et la persistance d’une transaction d’une ronde à la suivante. Il reste notamment à vérifier si le théorème de préfixe commun couvre déjà simultanément toutes les observations considérées. Une nouvelle majoration par réunion pourrait alors être superflue. Aucune garantie supplémentaire de finalité ou de sécurité du consensus Bitcoin n’est établie par cette note.

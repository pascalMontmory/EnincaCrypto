# Bitcoin · Hypothèses et garanties

**Français** · [English](BITCOIN.en.md) · [Graphes de recherche](GRAPHES.md)

**Aucune garantie de sécurité ne doit être héritée par simple citation. Son transfert doit être justifié.** Chaque étude part d’un mécanisme de Bitcoin et distingue la spécification, le théorème publié et les hypothèses à vérifier.

## Exemple de lecture du graphe

La [note 2 du BIP 340](https://bips.dev/340/#footnotes) distingue la représentation $(e,s)$ des preuves citées et la variante qui encode $(x(R),s)$. Pour appliquer une garantie d’inforgeabilité, il faut vérifier le jeu de sécurité, le domaine des entrées et les hypothèses de la réduction. Le graphe représente cette vérification en attente. Il ne permet de conclure ni à une vulnérabilité ni à une question ouverte dans la littérature.

```mermaid
graph TD
  A["BIP 340"] -->|cite| B["Kiltz, Masny et Pan, 2016"]
  A --> C["Encodage de la signature"]
  B --> D["Théorème sous hypothèses"]
  C --> E["EC-C01 · Justifier le transfert"]
  D --> E
```

## Sept axes de recherche défensive

| Axe | Objet | Vérification à effectuer |
|---|---|---|
| EC-B01 | Clés x-only | Quand le décodage restitue-t-il le point initial, compte tenu de la parité ? |
| EC-B02 | Difficulté computationnelle | Quelles prémisses de la [preuve publiée](https://eprint.iacr.org/2016/191) sont supposées dans le modèle choisi ? |
| EC-B03 | Signatures Schnorr | Séparer correction de la vérification et inforgeabilité. |
| EC-B04 | Hachage étiqueté | Distinguer séparation des entrées et propriétés des sorties. |
| EC-B05 | Consensus probabiliste | Comparer les horizons et la synchronie du [modèle de préfixe commun](https://doi.org/10.1007/978-3-662-46803-6_10) aux garanties visées. |
| EC-B06 | Transition post-quantique | Documenter une règle de transition avant toute comparaison avec [FIPS 204](https://csrc.nist.gov/pubs/fips/204/final). Lien indirect. |
| EC-B07 | Vérification formelle | Comparer la construction du message dans [BIP 341](https://bips.dev/341/) et les préconditions de vérification du BIP 340. |

Une proposition doit préciser le problème, son lien direct avec Bitcoin, les références vérifiables, la limite constatée, l’apport réfutable et la faisabilité de la preuve. Ces axes ne préjugent pas de l’originalité des questions.

## Acquis et limites

Les [quatre premières études](PROGRAMME.md) comptent neuf théorèmes Lean. [EC-05](programs/enincacrypto/EC-05.md) donne une preuve analytique sur la stabilité des moyennes. Sa portée reste mathématique. Les limites suivies concernent la variation totale seule, les constantes optimales, les moments, le passage au maximum, la dimension et l’applicabilité aux coûts réels. Aucun transfert à Bitcoin n’est établi par ces études.

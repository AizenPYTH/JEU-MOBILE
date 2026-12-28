# Affaire #010 — « C'EST MOI, MAMIE »

Quai des Tilleuls, Annecy. Dernière trace : 2027-06-12 15:16.
**Une vraie voix, découpée dans de vrais messages, pour dire ce que personne n'a jamais dit.**

## Solution

**Responsable : Brigitte Caillat.** Brigitte Caillat a volé 9 400 euros avec des mots gentils.

Depuis un an, Brigitte Caillat se servait un peu dans la caisse du club. Dix euros, puis cent. En juin, il manquait l'acompte de Venise, et 47 personnes avaient acheté un chapeau.

Le 6 juin, Monique lui transfère un vocal de Nino. Elle est fière, c'est la première fois qu'elle y arrive toute seule. Le 8, elle lui dit la somme exacte.

Brigitte a déjà les autres vocaux : c'est elle qui a créé les groupes, et personne n'a osé l'enlever. Elle coupe, elle recolle. Elle l'avait appris à dix personnes le jeudi d'avant.

Le coursier lui apporte l'enveloppe au local. Elle a donné le numéro de Monique pour la course, par habitude. Le reçu est arrivé dans le mauvais téléphone.

Elle pensait que Monique perdrait de l'argent, pas connaissance. Le soir même, elle lui gardait sa place dans le car.

Monique est rentrée chez elle le mercredi. Elle garde tous les vocaux de Nino. Elle a juste demandé qu'il en refasse un, un vrai, avec un mot de passe : « myrtille ».

**Mécanisme neuf** : le faux vocal est vraiment monté à partir des trois autres (`pieces` dans voices.json, test `theFakeMessageIsMadeOfRealOnes`). Le joueur le démonte en réécoutant.

## Chronologie

| Moment | Fait | Pièce |
|---|---|---|
| 2027-05-02 20:47 | « J'ai eu un accident. De raclette. » | `e10_colle` |
| 2027-05-24 19:05 | « Dis rien à papa. » Franck n'est pas dans le groupe | `e10_surprise` |
| 2027-06-03 09:15 | L'agence réclame 9 400 euros au club | `e10_acompte` |
| 2027-06-03 14:00 | Atelier du jeudi : couper et coller un son | `e10_atelier` |
| 2027-06-06 10:15 | Monique transfère le vocal de la tarte, une seule fois | `e10_transfert` |
| 2027-06-12 14:06 | Le faux vocal arrive | `e10_colle` |
| 2027-06-12 14:58 | L'enveloppe est livrée passage des Clercs | `e10_colis` |
| 2027-06-12 17:35 | L'agence remercie la trésorière | `e10_acompte` |

## Suspects

| | Piège | Ce qui disculpe |
|---|---|---|
| Franck Perrault, fils de Monique, patron de brasserie | « Tu regretteras de pas l'avoir donné à la bonne personne. » Quatre jours plus tard, l'argent partait. | Il n'était pas dans le groupe des 50 ans. Le morceau « dis rien à papa » lui a toujours échappé. |
| Sylvie Perrault, fille de Monique, infirmière scolaire | « Un jour il va t'arriver un truc et tu comprendras. » | Le 7 juin, elle demande encore à écouter ce vocal. Monique ne l'a envoyé qu'une fois, la veille. |
| Ludo Zanetti, ami de Nino, imitateur du dimanche | « Je fais Nino au téléphone, sa propre prof y a cru. » | À 14h01, il est au milieu du lac, les deux mains sur le guidon. |
| **Brigitte Caillat**, trésorière du club, anime les ateliers | — | — |

**Chemin minimal** : `e10_colle`, `e10_transfert`, `e10_atelier`, `e10_acompte`, `e10_colis`.
**Preuves clés** :
- `e10_colle` « Trois vocaux dans un seul » : « C'est grave » vient de la tarte, « j'ai eu un accident » de la raclette, « dis rien à papa » des ballons. Il fallait avoir les trois.
- `e10_transfert` « « Je l'ai fait toute seule » » : Le vocal de la tarte n'est sorti du téléphone de Monique qu'une fois. Vers Brigitte.
- `e10_atelier` « Couper et coller un son » : Neuf jours avant, Brigitte apprenait à toute une classe comment recoller des morceaux de voix.
- `e10_acompte` « 9 400 euros, en espèces » : Il manquait 9 400 euros au club. Deux heures après le coursier, sa trésorière les pose sur le comptoir de l'agence.
- `e10_colis` « 12 passage des Clercs » : Le coursier a livré au local du club, un samedi, jour où une seule personne s'y trouve.

**Proche** : Nino Perrault, Petit-fils de Monique.

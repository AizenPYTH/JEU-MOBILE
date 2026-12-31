# Mode ALIBI — les dix vérifications

> **VÉRIFIER. CROISER. CONCLURE.**
> Une personne affirme avoir été à un endroit précis à une heure précise. Le joueur reçoit un mini-dossier, fouille
> **le téléphone de cette personne**, verse au dossier ce qui confirme ou contredit sa déclaration, puis répond
> **ALIBI CONFIRMÉ** ou **ALIBI CONTREDIT**. Une partie dure 3 à 6 minutes.

Fichiers :

| Affaire | JSON |
|---|---|
| ALIBI #001 « LE DÎNER » | `ScreenshotKit/Sources/CaseLibrary/Resources/Cases/alibi_001.json` |
| ALIBI #002 « LE DERNIER MÉTRO » | `…/Cases/alibi_002.json` |
| ALIBI #003 « LE RENDEZ-VOUS » | `…/Cases/alibi_003.json` |

Répartition des réponses : **#001 contredit, #002 confirmé, #003 contredit**. Le joueur rencontre un alibi qui tient
dès sa deuxième partie : il n'apprend jamais que « c'est toujours contredit ».

Chaque photo a une image, une légende, une date, une source, et ce que l'analyse révèle.

---

## ALIBI #001 — « LE DÎNER » · très simple · **ALIBI CONTREDIT**

- **Ville** : Nantes / Rezé (Trentemoult). Vendredi 6 novembre 2026. Téléphone remis le 7 à 10:15.
- **Durée** : 300 s (Enquêteur 540 · Détective 300 · Expert 210). Note du dossier : 1/5.
- **Contexte** : entre 21h45 et 22h30, l'ordinateur portable de l'Atelier des Antilles (atelier partagé de l'Île de
  Nantes) disparaît. Porte non forcée : seuls les membres ont le code.
- **Personne** : Mathis Lebreton, 31 ans, graphiste, membre de l'atelier (propriétaire du téléphone).
- **Déclaration** : « J'étais au dîner chez Coline, à Rezé, de 20h à minuit. Je n'ai pas quitté la table. »
  (créneau vérifié : 20:00 → 00:00).
- **Parcours minimal** : `e_left` → `e_calls` → `e_grue`.

| Preuve | Importance | Où | Ce qu'elle montre |
|---|---|---|---|
| `e_left` « Petit truc à régler » | clé | Messages › Coline, 21:40 et 21:42 | Il est sorti avec ses clés de voiture, « je reviens dans 30-40 min ». |
| `e_calls` Deux appels manqués | clé | Téléphone › Coline, 21:55 et 22:10 (un seul suffit) | On n'appelle pas quelqu'un assis à sa table. |
| `e_grue` La grue jaune, 22:07 | clé | Photos › analyser la photo de la grue | Prise par son iPhone, quai des Antilles (Île de Nantes), en plein créneau. |
| `e_track` Historique de position | complémentaire | Localisation › Moi | Trentemoult → pont des Trois-Continents 21:46 → quai des Antilles 22:01 → retour 22:37. |
| `e_portable` Le portable neuf | complémentaire | Messages › Yoann, 04/11 | Tous les membres savaient où il était rangé. |
| `f_table` La table du dîner, 20:41 | fausse piste | Photos | Vraie, mais elle ne couvre que le début de soirée. |
| `f_merci` « Merci d'être venus » | fausse piste | Messages › groupe « Dîner vendredi », 23:47 | Il était revenu ; un merci de fin de soirée ne couvre pas le milieu. |

- **Pourquoi c'est juste** : trois éléments évidents, dans trois apps différentes (Messages, Téléphone, Photos),
  disent la même chose sans jamais conclure à la place du joueur. Les fausses pistes sont vraies (il était bien là à
  20:41 et à 23:47) : c'est l'heure du milieu qui compte — la leçon du mode.
- **Pour une première partie** : le joueur n'a qu'à lire la conversation de l'hôte, ouvrir le journal d'appels et
  analyser la seule photo de nuit.

## ALIBI #002 — « LE DERNIER MÉTRO » · simple · **ALIBI CONFIRMÉ**

- **Ville** : Lille / Villeneuve-d'Ascq. Nuit du vendredi 23 au samedi 24 octobre 2026. Téléphone remis le 24 à 11:30.
- **Durée** : 300 s (540 · 300 · 210). Note du dossier : 2/5.
- **Contexte** : à 01h10, rue Masséna, Dylan Maes reçoit un coup de poing à la sortie d'un bar. Un témoin décrit un
  homme grand en veste kaki.
- **Personne** : Léo Vandamme, 28 ans, développeur, ancien colocataire de Dylan, qui lui doit 200 €.
- **Déclaration** : « J'ai quitté la rue Masséna vers minuit et quart. J'ai pris le dernier métro à
  République–Beaux-Arts. À 1h, j'étais chez moi, à Villeneuve-d'Ascq. » (créneau : 00:30 → 01:30).
- **Parcours minimal** : `e_rame` → `e_trajet`.

| Preuve | Importance | Où | Ce qu'elle montre |
|---|---|---|---|
| `e_rame` La rame de 00:39 | clé | Photos › analyser la photo du métro | Prise par son iPhone à 00:39, ligne 1, Gare Lille-Flandres. |
| `e_trajet` Historique de position | clé | Localisation › Moi | Masséna 00:21 → République 00:29 → Lille-Flandres 00:36 → Triolo 00:52 → domicile 00:58. |
| `e_coloc` « Le vélo dans l'entrée » | clé | Messages › Robin, 01:02 et 01:03 | Le colocataire l'entend rentrer : ce n'est pas seulement le téléphone qui est rentré. |
| `f_photo_rue` La rue Masséna à 01:14 | fausse piste | Photos (reçue dans le groupe) | Dans sa galerie mais prise par le Galaxy de Warren et reçue à 01:15. |
| `f_dette` Les 200 € de Dylan | fausse piste | Messages › Dylan, 23:52 et 23:55 | Un vrai différend, un vrai mobile — aucun lieu, aucune heure. |

- **Le piège** : le joueur voit une photo de la rue Masséna à 01:14 dans la galerie, un mobile, et Warren qui a donné
  son nom à la police. Tout paraît l'accabler ; les métadonnées et la position disent le contraire.
- **Pourquoi c'est juste** : la photo de la rame et l'historique se recoupent (même station, mêmes minutes), et le
  message du colocataire répond à l'objection « le téléphone a pu voyager sans lui ». Aucun élément ne le place rue
  Masséna après 00:21.

## ALIBI #003 — « LE RENDEZ-VOUS » · intermédiaire · **ALIBI CONTREDIT**

- **Ville** : Strasbourg (Neudorf, place Kléber). Jeudi 19 novembre 2026. Téléphone remis le 20 à 09:40.
- **Durée** : 360 s (648 · 360 · 252). Note du dossier : 3/5.
- **Contexte** : entre 14h et 15h, la voiture d'Aurélie Schmitt est rayée sur toute la longueur et un pneu crevé,
  place du Marché à Neudorf, devant chez elle.
- **Personne** : Élias Muller, 34 ans, ancien associé d'Aurélie (agence d'aménagement intérieur fermée en
  septembre, en mauvais termes).
- **Déclaration** : « Entre 14h et 15h, j'avais rendez-vous à la banque, place Kléber, pour mon prêt. Je n'ai pas mis
  les pieds à Neudorf. » (créneau : 14:00 → 15:00).
- **Parcours minimal** : `e_report` → `e_pluie`.

| Preuve | Importance | Où | Ce qu'elle montre |
|---|---|---|---|
| `e_report` Le rendez-vous reporté | clé | Mail du conseiller 11:20, sa réponse 11:31, ou l'évènement du 26 dans l'Agenda (un seul suffit) | Le rendez-vous de 14h n'a pas eu lieu, et il le savait. |
| `e_pluie` La pluie sur le pare-brise, 14:31 | clé | Photos › analyser (photo aussi envoyée à Jonas) | Prise par son iPhone depuis une voiture, place du Marché à Neudorf. |
| `e_parking` Le reçu de stationnement | clé | Mail « PayStat », 14:06 | Stationnement payé place du Marché de 14:06 à 15:06. |
| `e_aurelie` « Ne reviens pas devant chez moi » | complémentaire | Messages › Aurélie, 12/11 | Il connaissait l'endroit et y avait déjà été vu. |
| `f_agenda` RDV prêt à 14:00 | fausse piste | Agenda, 19/11 | L'évènement n'a jamais été supprimé : prévu ≠ fait. |
| `f_kleber` La place Kléber | fausse piste | Photos | Bien place Kléber… à 15:24, après les faits. |

- **Ce qui la rend intermédiaire** : rien ne contredit la déclaration dans une seule app. L'Agenda la confirme, la
  photo de Kléber semble la confirmer, et il écrit à sa mère que « ça s'est bien passé ». Il faut croiser l'Agenda
  avec les Mails (report, reçu de stationnement) et les métadonnées des Photos (lieu et heure).
- **Pourquoi c'est juste** : deux sources indépendantes le placent à Neudorf pendant le créneau (reçu de
  stationnement et photo géolocalisée), et une troisième montre que le rendez-vous avancé comme alibi n'existait
  plus. Le rappel en direct (« RDV prêt — reporté ») et le message de sa mère relancent la piste sans conclure.

<!-- 004-010: scripts/docs_cases.py -->

## ALIBI #004 — « LE CONCERT » · 2/5 · **ALIBI CONTREDIT**

- **Personne** : Jade Ferrand, 27 ans, Déclarante — ancienne bibliothécaire.
- **Déclaration** : « J'étais au concert des Marmottes, de 20h30 à 23h. J'ai des photos, regardez. » (Salle du Grand Canal, Toulouse, 20:30 → 23:00).
- **Parcours minimal** : `e104_revente`, `e104_recues`.

| Preuve | Importance | Ce qu'elle montre |
|---|---|---|
| `e104_revente` Le billet vendu | clé | À 18h12, son billet ne marche plus. Elle ne pouvait pas entrer. |
| `e104_recues` Prises par Inès | clé | Les photos du concert viennent d'un autre téléphone, et ont été reçues. |
| `e104_malade` « Vas-y sans moi » | clé | À 18h20, elle écrit elle-même qu'elle ne viendra pas. |
| `e104_plan` Commencer par les moustaches | complémentaire | Un plan, une heure, une couleur. |
| `f104_agenda` L'agenda dit « concert » | fausse piste | C'était prévu. Ça ne prouve pas qu'elle y était. |

- **Ce qui s'est passé** : Jade n'a jamais mis les pieds au concert. Elle a revendu son billet à 18h12. Les photos de la scène viennent du téléphone d'Inès. Pendant ce temps, elle peignait des moustaches.
- **Le piège** : Il y a un billet, un rendez-vous dans l'agenda et deux photos de la scène dans sa galerie. Mais une photo dans un téléphone n'a pas toujours été prise par ce téléphone.

## ALIBI #005 — « ENTRE DEUX ÉTAGES » · 2/5 · **ALIBI CONFIRMÉ**

- **Personne** : Bastien Lacour, 33 ans, Déclarant — livreur.
- **Déclaration** : « De 17h40 à 19h10, j'étais coincé dans l'ascenseur de la tour des Émailleurs, avec un ficus. Je vous jure. » (Tour des Émailleurs, entre le 6e et le 7e, 17:40 → 19:10).
- **Parcours minimal** : `e105_appel`, `e105_technicien`.

| Preuve | Importance | Ce qu'elle montre |
|---|---|---|
| `e105_appel` Quatorze minutes d'urgence | clé | À 17h46, il appelle le dépannage d'ascenseurs. On ne fait pas ça pour s'amuser. |
| `e105_technicien` Une personne et une plante | clé | La société confirme : libéré à 19h06, tour des Émailleurs. |
| `e105_ficus` Assis à 18h22 | clé | Une paroi en métal, un ficus, une casquette. À l'heure exacte du vol. |
| `e105_syndic` Les excuses du syndic | complémentaire | Panne de 17h41 à 19h06. |
| `f105_position` La position place du Présidial | fausse piste | C'est écrit : « dernière position connue ». Après, le téléphone ne capte plus. |
| `f105_colere` « Vous allez le regretter » | fausse piste | Il parlait d'un avis à une étoile. |

- **Ce qui s'est passé** : Tout est vrai, même le ficus. Il a appelé les urgences de l'ascenseur à 17h46. Le technicien l'a libéré à 19h06.
- **Le piège** : Pendant deux heures, le téléphone affiche la place de la fleuriste. C'est la dernière position connue : dans un ascenseur, il n'y a plus de signal.

## ALIBI #006 — « LE TROISIÈME RANG » · 2/5 · **ALIBI CONFIRMÉ**

- **Personne** : Aimé Lantier, 72 ans, Déclarant — voisin, ténor.
- **Déclaration** : « Je chantais à la cathédrale, au troisième rang, de 15h30 à 18h. J'ai même raté une note. » (Cathédrale de Reims, 15:30 → 18:00).
- **Parcours minimal** : `e106_photo`, `e106_sonne`.

| Preuve | Importance | Ce qu'elle montre |
|---|---|---|
| `e106_photo` Le troisième rang, à 16h32 | clé | Un monsieur à moustache fait coucou. C'est lui, à trois kilomètres de la piscine. |
| `e106_sonne` Un téléphone dans le couloir | clé | À 15h12, sa femme l'entend sonner. Il est parti sans lui. |
| `e106_oriol` « Votre fa était un sol » | clé | Celle qui dirige l'a entendu. Tout le monde l'a entendu. |
| `e106_frein` Le frein cassé | complémentaire | Une tondeuse sans frein, un jardin en pente, une piscine en bas. |
| `f106_position` Toute la journée à la maison | fausse piste | C'est la journée du téléphone. Pas celle d'Aimé. |
| `f106_piscine` « Dans votre piscine » | fausse piste | Une menace, une semaine avant. Une drôle de coïncidence. |

- **Ce qui s'est passé** : Son téléphone était à la maison, mais pas lui. À 16h32, il est sur la photo du concert, au troisième rang. La tondeuse, elle, avait le frein cassé, dans un jardin en pente.
- **Le piège** : La position ne ment pas : le téléphone n'a pas bougé. Mais un téléphone n'est pas une personne.

## ALIBI #007 — « CAMÉRA ALLUMÉE » · 3/5 · **ALIBI CONTREDIT**

- **Personne** : Yanis Kaddour, 30 ans, Déclarant — agent immobilier.
- **Déclaration** : « J'étais en réunion vidéo de 18h à 19h30, chez moi. Huit personnes m'ont vu. Demandez-leur. » (Chez lui, à Metz, 18:00 → 19:30).
- **Parcours minimal** : `e107_rapport`, `e107_photo`.

| Preuve | Importance | Ce qu'elle montre |
|---|---|---|
| `e107_rapport` Dix-huit fois la même séquence | clé | Le résumé de la réunion parle d'un fichier importé. Ce n'était pas une caméra. |
| `e107_photo` 18h58, place d'Armes | clé | Prise avec son téléphone, en pleine réunion, à côté d'une échelle. |
| `e107_boucle` « Il tourne en boucle » | clé | Il a préparé son film à midi. Son frère apportait l'échelle. |
| `e107_maman` Un panneau dans les bras | complémentaire | On ne ment pas à sa mère. Pas à 18h52. |
| `f107_agenda` La réunion est dans l'agenda | fausse piste | Elle a bien eu lieu. Sans lui. |
| `f107_concentre` « Très concentré ! » | fausse piste | Il répond une minute après la fin. Il n'a rien écouté. |

- **Ce qui s'est passé** : Huit personnes ont regardé un film de cinq minutes, dix-huit fois de suite. Pendant ce temps, Yanis mettait la cathédrale en vente.
- **Le piège** : Huit témoins sincères, une caméra allumée, un agenda. Mais ils ont vu son image, pas lui.

## ALIBI #008 — « L'HEURE D'HIVER » · 3/5 · **ALIBI CONFIRMÉ**

- **Personne** : Samia Le Guen, 38 ans, Déclarante — ambulancière.
- **Déclaration** : « À 2h50, j'étais aux urgences avec une patiente. Les deux fois. » (Hôpital de la Cavale, Brest, 02:00 → 03:00).
- **Parcours minimal** : `e108_heure`, `e108_mission`, `e108_photo`.

| Preuve | Importance | Ce qu'elle montre |
|---|---|---|
| `e108_heure` 2h50 a existé deux fois | clé | À 3h, on revient à 2h. Il faut donc un alibi pour chaque 2h50. |
| `e108_mission` Une heure 34 sur place | clé | De 2h31 (été) à 3h05 (hiver), elle n'a pas quitté l'hôpital. |
| `e108_photo` Le premier 2h48 | clé | La patiente, l'horloge, l'affiche. |
| `e108_cafe` Le deuxième 2h49 | complémentaire | Un café, marqué « H ». |
| `e108_double` Le double était prêté | complémentaire | Quelqu'un d'autre avait les clés. Et du zouk. |
| `f108_messages` 2h55, puis 2h10 | fausse piste | Les heures semblent à l'envers. Elles sont justes. |
| `f108_cles` « Un jour je partirai avec » | fausse piste | Une blague entre gens de mer. |

- **Ce qui s'est passé** : Cette nuit-là, 2h50 a existé deux fois. Samia était à l'hôpital les deux fois : elle y arrive à 2h31, heure d'été, et en repart à 3h05, heure d'hiver.
- **Le piège** : Un message de 2h55, puis un autre de 2h10 : on croit à un mensonge. C'est l'heure qui a reculé.

## ALIBI #009 — « MARÉE HAUTE » · 3/5 · **ALIBI CONTREDIT**

- **Personne** : Gildas Morvan, 44 ans, Déclarant — deuxième du concours.
- **Déclaration** : « De 14h à 17h, j'étais coincé sur l'îlot du Guet. Marée haute. On ne marche pas sur l'eau. » (Îlot du Guet, 14:00 → 17:00).
- **Parcours minimal** : `e109_marees`, `e109_gue`.

| Preuve | Importance | Ce qu'elle montre |
|---|---|---|
| `e109_marees` Passage ouvert | clé | De 13h20 à 17h40, on pouvait repartir à pied. Il a reçu l'alerte le matin. |
| `e109_gue` Une poussette sur le sable | clé | Sa propre photo, à 14h35 : pas une goutte d'eau. |
| `e109_secours` Personne à secourir | clé | Il a demandé une attestation. On lui a répondu gentiment. |
| `e109_pieds` Les pieds secs | complémentaire | Annick regarde par la fenêtre. |
| `f109_position` Bien sur l'îlot, à 13h48 | fausse piste | Il y était. Puis il a éteint son téléphone, et il est revenu. |

- **Ce qui s'est passé** : Entre 13h20 et 17h40, l'îlot n'était pas une île. On y allait à pied, avec une poussette. Gildas a confondu deux lignes du tableau des marées.
- **Le piège** : Il est vraiment allé sur l'îlot, et le téléphone le montre. Mais être quelque part et ne pas pouvoir en partir, ce n'est pas pareil.

## ALIBI #010 — « LE MÊME VISAGE » · 3/5 · **ALIBI CONFIRMÉ**

- **Personne** : Rémi Aubertin, 36 ans, Déclarant — facteur, papa depuis hier.
- **Déclaration** : « Je n'ai pas bougé de la maternité, de 18h à 21h. Ma fille est née à 19h12. Regardez mes mains, elles tremblent encore. » (Maternité du Bocage, Dijon, 18:00 → 21:00).
- **Parcours minimal** : `e110_naissance`, `e110_jumeau`, `e110_parking`.

| Preuve | Importance | Ce qu'elle montre |
|---|---|---|
| `e110_naissance` Née à 19h12 | clé | Le père est noté présent. Allongé, mais présent. |
| `e110_jumeau` Deux fois le même visage | clé | Rémi a un jumeau. Le gâteau porte deux prénoms. |
| `e110_parking` De 17h56 à 21h44 | clé | Sa voiture n'a pas quitté la maternité. |
| `e110_bebe` Un homme pâle en blouse verte | complémentaire | Trois minutes après la naissance. |
| `e110_boutique` « Je suis parti en courant » | complémentaire | Robin raconte tout, sans le savoir. |
| `f110_video` C'est sa tête | fausse piste | C'est un visage. Mais la montre est à droite. |

- **Ce qui s'est passé** : À 19h12, Rémi était allongé par terre, à la maternité. L'homme de la vidéo a le même visage, mais pas la même montre : c'est Robin, son jumeau.
- **Le piège** : Une vidéo, un visage, tout le quartier qui le reconnaît. On oublie de demander s'il y en a deux.

<!-- /004-010 -->

---

## Écrire une nouvelle affaire ALIBI

Une affaire ALIBI est un fichier `Cases/alibi_NNN.json` (numéro `100 + N`), un `CaseFile` normal plus trois champs.
Écrire le fichier par un script de génération (comme les affaires principales), puis le valider.

### Champs obligatoires

- [ ] `schemaVersion: 1`, `id: "alibi_00N"`, `number: 10N`, `mode: "alibi"`.
- [ ] `title` en majuscules (« LE DÎNER »), `tagline` d'une ligne, `synopsis` en 2–3 courts paragraphes (le contexte,
      la personne, sa déclaration), `objective` du type « Vérifiez l'alibi de X : était-il … entre …h et …h ? ».
- [ ] `difficulty` 1…3, `durationSeconds` 240–360, `challengeDurations` = Enquêteur 1,8× · Détective 1× · Expert 0,7×.
- [ ] `phoneStartTime` : le moment où le téléphone est remis, **après** tout ce qu'il contient.
- [ ] `claim` : `person: "me"`, `statement` (entre guillemets « »), `place`, `from`, `to` (`to` après `from`).
- [ ] `minimalPath` : 2 à 4 ids de preuves, dont au moins 2 `key`, jamais une fausse piste.
- [ ] `devices` : **un seul** téléphone, celui de la personne (`contacts` avec `"id": "me"`, `"isOwner": true`),
      avec son propre `wallpaper` et `batteryPercent`.
- [ ] `suspects` : **exactement un**, `id: "s_<prénom>"`, `contact: "me"`, `role`, `statement` (= la déclaration),
      `verdict` (ce qui s'est vraiment passé, montré à la fin), `trap` (pourquoi le téléphone pouvait tromper).
- [ ] `evidence` : au moins 2 `key` sur cette personne (elles prouvent la réponse, dans au moins deux apps), 0–2
      `supporting`, au moins 1 `falseLead`. Chaque `refs` pointe vers un élément existant (`message:`, `call:`,
      `photo:`, `photoInfo:`, `track:`, `calendar:`, `note:`, `mail:`, `browser:`, `contact:`).
- [ ] `hints` : exactement `h1`, `h2`, `h3`, coûts 0, 5, 10. h1 « Commencez par vérifier les horaires. », h2
      « Comparez les traces du téléphone avec ce qu'il affirme. », h3 : où regarder, **jamais la réponse**.
- [ ] `solution` : `culprit` (= l'id du suspect), `alibiHolds` (`true` = confirmé, `false` = contredit),
      `headline`, `summary`, `reveal` (étapes horodatées liées aux preuves), `story`.
- [ ] `dossier` : `category: "VÉRIFICATION D'ALIBI"`, `city`, `place` (le lieu des faits), `subject` (nom de la
      personne), `subjectLabel: "DÉCLARANT"`, `subjectContact: "me"`, `rating`.
- [ ] Pas d'`introScene`.

### Règles de conception

1. **Une personne, une déclaration, une réponse nette.** Pas de réseau de suspects : 3 à 5 éléments vraiment utiles,
   quelques éléments secondaires, 1 ou 2 fausses pistes légères.
2. **Alterner les réponses.** Sur une série d'affaires, il faut des alibis qui tiennent (malgré une fausse piste qui
   inquiète) et des alibis contredits.
3. **Les fausses pistes sont vraies.** Une photo prise au bon endroit mais à la mauvaise heure, un agenda qui dit ce
   qui était prévu, une photo reçue d'un autre téléphone, un mobile sans lieu ni heure.
4. **Un téléphone banal.** La majorité des messages ne sont pas des preuves (viser plus de 70 %) ; quelques
   conversations, des appels, 6 à 12 photos, 1 à 3 évènements d'agenda, 1 ou 2 notes, une carte de 3 à 6 lieux
   (vraies coordonnées, `x`/`y` entre 0 et 1).
5. **Tout ce qui est stocké précède `phoneStartTime`** (messages, appels, photos, réception, positions, notes, mails,
   historique). Seuls l'agenda à venir et les évènements en direct peuvent être après.
6. **Validateur** : ids uniques dans tout le fichier ; un message dans une conversation vient de `me` ou d'un
   participant ; une photo envoyée dans un message existe déjà ; une photo reçue a `from` et `receivedAt` (après
   `takenAt`) ; une preuve clé ne dépend jamais d'un évènement en direct.
7. **Photos** : 5 images au plus, une légende courte et neutre. Les preuves photo reposent sur les métadonnées (heure, lieu,
   appareil, reçue de…) et sur `details`, jamais sur une conclusion.
8. **Vocabulaire** : Verser au dossier, Conclure, ALIBI CONFIRMÉ / ALIBI CONTREDIT. Aucun mot interdit (voir
   `LegacyWordsTests.swift` et `LocalizationTests.swift`). Villes françaises réelles, dates d'automne cohérentes
   (jour de la semaine, nuit, météo), SMS français plausibles, ton adulte, sans violence mise en avant.
9. **Vérifier** : `python3 -m json.tool` sur chaque fichier, puis `swift run CaseLint` et `swift test` (CI).

"""« Avis de recherche », secteurs 1 et 2. Français ¦ anglais, côte à côte (voir gen_search.py)."""
LEVELS = r"""
### s101 | 1 | 3 | biblio
Zoé Lambert | 9
seen: Mardi, 16 h 35, devant l'école des Tilleuls. Bottes jaunes, il pleut. ¦ Tuesday, 16:35, outside Linden School. Yellow boots; it's raining.
story: Personne n'est venu la chercher : chacun croyait que c'était le tour de l'autre. Sa mère appelle à 17 h 30, la voix blanche. ¦ Nobody came to pick her up: everyone thought it was someone else's turn. Her mother calls at 17:30, her voice shaking.
P biblio | culture | .28 .24 | Bibliothèque des Tilleuls ¦ Linden Library | Ouverte jusqu'à 19 h. Des tables, du chauffage. ¦ Open until 19:00. Tables, heating.
P square | park | .66 .18 | Square Colbert ¦ Colbert Square | Des jeux, deux bancs, aucun abri. ¦ A playground, two benches, no shelter.
P piscine | sport | .82 .52 | Piscine municipale ¦ Town Pool | Au chaud. Fermée un jour par semaine. ¦ Nice and warm. Closed one day a week.
P mamie | home | .22 .70 | Chez sa grand-mère ¦ Her grandmother's | Zoé n'a pas la clé. ¦ Zoé doesn't have a key.
P pain | snack | .56 .78 | Boulangerie Petit ¦ Petit Bakery | À emporter seulement : ni table, ni chaise. ¦ Takeaway only: no tables, no chairs.
T msg | message | square pain mamie | Message de Zoé, 17 h 10 ¦ Text from Zoé, 17:10 | « Je suis assise au chaud, à une table. Tu viens quand tu peux. » ¦ "I'm sitting at a table, it's warm. Come when you can." | Au chaud, à une table : ni le square, ni la boulangerie, ni devant une porte fermée. ¦ Warm, at a table: not the square, not the bakery, not outside a locked door.
T site | web | piscine | Site de la ville, horaires ¦ Town website, opening hours | Mardi : piscine fermée pour entretien. ¦ Tuesday: pool closed for maintenance. | La piscine était fermée ce jour-là. ¦ The pool was closed that day.
T cam | camera | | Caméra de l'école, 16 h 38 ¦ School camera, 16:38 | Zoé s'éloigne seule, parapluie ouvert. ¦ Zoé walks away alone, umbrella up. | Elle part, mais on ne voit pas vers où. ¦ She leaves, but you can't tell which way.
T tick | ticket | pain | Boulangerie, ticket de 16 h 47 ¦ Bakery receipt, 16:47 | Un pain au chocolat, à emporter. ¦ One pain au chocolat, to go. | Elle y est passée, elle n'y est pas restée. ¦ She stopped by; she didn't stay.
T gm | relative | mamie | Sa grand-mère, au téléphone ¦ Her grandmother, by phone | « Je viens de rentrer. Il n'y a personne sur le palier. » ¦ "I just got home. There's nobody on the landing." | Sa grand-mère est devant la porte, seule. ¦ Her grandmother is at the door, alone.
end: Zoé était à la bibliothèque, au rayon des dinosaures, avec les miettes d'un pain au chocolat interdit. « J'ai attendu là où il y a de la lumière », a-t-elle expliqué. ¦ Zoé was in the library, in the dinosaur section, with the crumbs of a forbidden pain au chocolat. "I waited where there was light," she explained.

### s102 | 1 | 4 | marche
Albert Roussel | 81
seen: Samedi, 9 h 15, en bas de chez lui. Béret, cabas à roulettes. ¦ Saturday, 9:15, outside his building. Beret, shopping cart.
story: Albert oublie un peu les heures, jamais les visages. Son fils l'attend pour déjeuner. À 14 h, l'assiette est froide. ¦ Albert loses track of time a little, never of faces. His son is expecting him for lunch. By 14:00, the plate is cold.
P marche | shop | .50 .22 | Halles du marché ¦ Market Hall | Sur la place. Les étals ferment à 15 h. ¦ On the square. Stalls close at 15:00.
P cafe | snack | .24 .40 | Café de l'Horloge ¦ Clock Café | En terrasse, on paie à table. ¦ Tables outside; you pay at the table.
P gare | station | .80 .30 | Gare routière ¦ Bus Station | Tout au bout de la ligne. ¦ At the very end of the line.
P cime | worship | .74 .72 | Vieux cimetière ¦ Old Cemetery | Sur la colline. Sa femme y repose. ¦ On the hill. His wife is buried there.
P banque | work | .30 .76 | Banque de la Poste ¦ Post Office Bank | Fermée le samedi après-midi. ¦ Closed on Saturday afternoons.
T ant | antenna | gare cime | Son téléphone, 13 h 40 ¦ His phone, 13:40 | Il capte l'antenne du centre. ¦ It's connected to the downtown cell tower. | Le cercle de l'antenne laisse la gare et la colline dehors. ¦ The tower's range leaves out the station and the hill. | zone .36 .46 .36
T card | card | cafe | Sa carte bancaire ¦ His bank card | Aucun paiement aujourd'hui. Son fils : « Il ne paie jamais en liquide. » ¦ No payments today. His son: "He never pays cash." | Quatre heures en terrasse, il aurait payé. ¦ After four hours at a café, he would have paid.
T banq | badge | banque | Porte de la banque ¦ Bank door log | Verrouillée à 12 h 30, plus personne à l'intérieur. ¦ Locked at 12:30, nobody left inside. | La banque était vide et fermée. ¦ The bank was empty and locked.
T vois | witness | | Sa voisine du dessous ¦ His downstairs neighbor | « Il est parti avec son cabas, comme tous les samedis. » ¦ "He left with his cart, same as every Saturday." | Un cabas, on l'emmène partout. ¦ You can take a cart anywhere.
T bus | ticket | gare cime | Ligne 4, validations ¦ Bus line 4, ticket log | Sa carte senior n'a pas servi aujourd'hui. ¦ His senior pass hasn't been used today. | Sans bus, ni le bout de la ligne, ni la colline. ¦ Without the bus, neither the end of the line nor the hill.
end: Albert était assis derrière l'étal du fromager, un tablier autour du cou. Il aidait depuis dix heures. « On m'a demandé si j'avais cinq minutes. » ¦ Albert was sitting behind the cheesemonger's stall, an apron around his neck. He'd been helping since ten. "They asked if I had five minutes."

### s103 | 1 | 4 | serre
Inès Belkacem | 16
seen: Mercredi, 13 h 05, à la sortie du lycée. Sac à dos vert. ¦ Wednesday, 13:05, leaving high school. Green backpack.
story: Inès devait passer un oral de rattrapage à 15 h. Elle n'y est pas allée. Son téléphone sonne, et personne ne répond. ¦ Inès had a make-up oral exam at 15:00. She never showed up. Her phone rings, and nobody answers.
P serre | park | .20 .30 | Serres du jardin botanique ¦ Botanical Greenhouses | Il y fait 28 degrés toute l'année. ¦ It's 28 degrees in there all year round.
P cine | culture | .52 .20 | Cinéma Le Palace ¦ Palace Cinema | On éteint son téléphone, et on paie sa place. ¦ Phones off, and you buy a ticket.
P lac | water | .84 .34 | Ponton du lac ¦ Lake Pier | Face au vent. Deux degrés aujourd'hui. ¦ Out in the wind. Two degrees today.
P salle | sport | .36 .66 | Salle d'escalade ¦ Climbing Gym | On badge pour entrer. ¦ You badge in.
P amie | home | .74 .76 | Chez son amie Lou ¦ Her friend Lou's | Lou est en cours jusqu'à 17 h. ¦ Lou is in class until 17:00.
T photo | photo | lac | Photo envoyée à Lou, 14 h 20 ¦ Photo sent to Lou, 14:20 | Son manteau, plié à côté d'elle. L'objectif est couvert de buée. ¦ Her coat, folded beside her. The lens is fogged up. | De la buée et plus de manteau : elle est au chaud, pas sur le ponton. ¦ Fog and no coat: she's somewhere warm, not on the pier.
T badge | badge | salle | Salle d'escalade, entrées ¦ Climbing gym, entry log | Son badge n'a pas servi depuis dimanche. ¦ Her badge hasn't been used since Sunday. | Pas de badge, pas d'escalade. ¦ No badge, no climbing.
T tel | call | cine salle | Son téléphone, 14 h 45 ¦ Her phone, 14:45 | On décroche par erreur : des gouttes d'eau, un oiseau, personne d'autre. ¦ It gets answered by accident: dripping water, a bird, nobody else. | Au cinéma, il serait éteint ; à la salle d'escalade, on entendrait du monde. ¦ At the movies it would be off; at the climbing gym you'd hear people.
T lou | relative | amie | Lou, à la récréation ¦ Lou, at recess | « Mes parents sont là, ils ne l'ont pas vue. Elle révise mieux au chaud. » ¦ "My parents are home, they haven't seen her. She studies better where it's warm." | Les parents de Lou sont chez eux : Inès n'y est pas. ¦ Lou's parents are home: Inès isn't there.
T web | web | | Ses recherches, 12 h 58 ¦ Her searches, 12:58 | « comment ne plus avoir peur de parler devant un jury » ¦ "how to stop being afraid of speaking in front of examiners" | Cela dit pourquoi elle est partie, pas où. ¦ It says why she left, not where.
end: Inès récitait son oral à un bananier. Elle avait oublié l'heure, pas le texte. Le jury l'a reçue le lendemain. Elle a eu 17. ¦ Inès was rehearsing her exam in front of a banana tree. She'd forgotten the time, not the words. The examiners saw her the next day. She got top marks.

### s104 | 1 | 4 | atelier
Malik Haddad | 34
seen: Jeudi, 18 h 10, devant son immeuble. Il portait un carton. ¦ Thursday, 18:10, outside his building. He was carrying a box.
story: Ce soir, on fête l'anniversaire de sa fille. À 20 h, les bougies sont prêtes. Pas lui. ¦ It's his daughter's birthday tonight. At 20:00, the candles are ready. He isn't.
P atelier | work | .26 .22 | Atelier de vélos partagé ¦ Shared Bike Workshop | Ouvert le soir. Des outils, un poste à souder. ¦ Open evenings. Tools, a welding station.
P jouets | shop | .60 .24 | Magasin de jouets ¦ Toy Store | Ferme à 19 h. ¦ Closes at 19:00.
P bureau | work | .86 .44 | Son bureau ¦ His office | Tour vitrée, on badge à l'étage. ¦ Glass tower; you badge in upstairs.
P frere | home | .30 .72 | Chez son frère ¦ His brother's | Au sixième, sans ascenseur. ¦ Sixth floor, no elevator.
P parking | parking | .66 .74 | Parking souterrain ¦ Underground Garage | Deuxième sous-sol. Aucun réseau. ¦ Second basement. No signal.
T net | antenna | parking | Son téléphone, 20 h 05 ¦ His phone, 20:05 | Allumé, plein réseau. Il ne décroche pas. ¦ On, full signal. He's not picking up. | Au deuxième sous-sol, il n'aurait pas de réseau. ¦ In the second basement he'd have no signal.
T pas | web | frere bureau | Sa montre, étages montés ¦ His watch, floors climbed | Depuis 18 h : zéro étage. ¦ Since 18:00: zero floors. | Son frère et son bureau sont en hauteur. ¦ Both his brother's place and his office are upstairs.
T jou | ticket | jouets | Magasin de jouets, ticket de 18 h 32 ¦ Toy store receipt, 18:32 | Deux petites roues, une sonnette. Le rideau est tombé à 19 h. ¦ Two training wheels, one bell. The shutters came down at 19:00. | Le magasin est fermé depuis une heure. ¦ The store has been closed for an hour.
T bad | badge | bureau | Badge du bureau ¦ Office badge | Sorti à 17 h 02, pas revenu. ¦ Out at 17:02, never back in. | Il n'est pas remonté travailler. ¦ He didn't go back to work.
T fem | relative | | Sa compagne ¦ His partner | « Il m'a dit : une petite surprise, vingt minutes. » ¦ "He told me: a little surprise, twenty minutes." | Vingt minutes, à pied, tout le quartier est possible. ¦ Twenty minutes on foot covers the whole neighborhood.
end: Malik soudait les petites roues d'un vélo rouge, un casque sur les oreilles. Il est arrivé à 20 h 40, les mains noires. Le vélo a eu plus de succès que le gâteau. ¦ Malik was welding training wheels onto a red bike, headphones on. He got home at 20:40, hands black. The bike was a bigger hit than the cake.

### s105 | 1 | 3 | chapelle
Sœur Agnès Colin | 72
seen: Dimanche, 7 h 50, sur le chemin du canal. Manteau gris. ¦ Sunday, 7:50, on the canal path. Gray coat.
story: Elle dirige la chorale depuis quarante ans et n'a jamais manqué une répétition. À 11 h, trente voix l'attendent en silence. ¦ She has led the choir for forty years and has never missed a rehearsal. At 11:00, thirty voices are waiting in silence.
river: 0 .58 .3 .52 .6 .56 1 .48
P chapelle | worship | .22 .22 | Chapelle Sainte-Cécile ¦ St. Cecilia's Chapel | Rive nord. Fermée au public, il faut la clé. ¦ North bank. Closed to the public; you need the key.
P ecluse | water | .54 .30 | Maison de l'éclusier ¦ Lockkeeper's House | Rive nord. Habitée, toujours du monde. ¦ North bank. Lived in; always someone there.
P hopital | care | .84 .24 | Hôpital de jour ¦ Day Hospital | Rive nord. Fermé le dimanche. ¦ North bank. Closed on Sundays.
P eglise | worship | .32 .80 | Église Saint-Jean ¦ St. John's Church | Rive sud. La messe commence à 10 h. ¦ South bank. Mass starts at 10:00.
P jardin | park | .72 .76 | Jardins ouvriers ¦ Allotment Gardens | Rive sud. Elle y a un carré de menthe. ¦ South bank. She grows mint there.
T pont | camera | eglise jardin | Caméra du pont, 8 h à 11 h ¦ Bridge camera, 8:00 to 11:00 | Personne n'a traversé vers le sud. ¦ Nobody crossed to the south bank. | Elle est donc restée rive nord. ¦ So she stayed on the north bank.
T cle | witness | | Le sacristain ¦ The sexton | « Il me manque un trousseau au tableau. Lequel ? Il n'y a pas d'étiquettes. » ¦ "There's a set of keys missing from the board. Which one? They aren't labeled." | Un trousseau manque, mais on ne sait pas lequel. ¦ Keys are missing, but nobody knows which ones.
T ecl | call | ecluse | L'éclusier, au téléphone ¦ The lockkeeper, by phone | « Elle m'a salué à huit heures et elle a continué. » ¦ "She said hello at eight and kept walking." | Elle est passée devant l'écluse sans s'arrêter. ¦ She walked past the lock without stopping.
T hop | badge | hopital | Hôpital, portes ¦ Hospital doors | Aucune ouverture depuis samedi soir. ¦ Not opened since Saturday night. | L'hôpital est resté fermé. ¦ The hospital stayed closed.
T mel | message | ecluse hopital | Mot laissé à la chorale ¦ Note left for the choir | « L'orgue est réparé. Je vérifie, puis j'arrive. » ¦ "The organ is fixed. I'll check it, then I'll be right there." | Un orgue : ni chez l'éclusier, ni à l'hôpital. ¦ An organ: not at the lockkeeper's, not at the hospital.
end: La vieille serrure de la chapelle s'était refermée sur elle. Elle a joué, fort, pendant deux heures, en espérant qu'on l'entende. La chorale est venue chanter là-bas. ¦ The chapel's old lock had shut behind her. She played, loudly, for two hours, hoping someone would hear. The choir came and sang there instead.

### s106 | 1 | 4 | quai
Tom Verdier | 12
seen: Vendredi, 17 h 15, à l'arrêt « République ». Casquette rouge, sac de sport. ¦ Friday, 17:15, at the République stop. Red cap, gym bag.
story: Tom a dit à son père qu'il dormait chez sa mère. Il a dit à sa mère qu'il dormait chez son père. À 21 h, ses parents se parlent enfin. ¦ Tom told his father he was sleeping at his mother's. He told his mother he was sleeping at his father's. At 21:00, his parents finally talk to each other.
rail: .62 0 .6 .3 .7 .62 .66 1
P quai | station | .66 .20 | Petite gare de Saint-Clair ¦ Saint-Clair Station | Au bord de la voie. Le dernier train est à 21 h 40. ¦ By the tracks. The last train is at 21:40.
P stade | sport | .24 .26 | Stade ¦ Stadium | Éclairé les soirs d'entraînement. ¦ Lit up on training nights.
P depot | work | .76 .72 | Dépôt des trains ¦ Train Depot | Au bord de la voie. Grillagé, gardé par des chiens. ¦ By the tracks. Fenced, guarded by dogs.
P pizz | snack | .28 .60 | Pizzeria Roma ¦ Roma Pizzeria | On entend la rue, pas les trains. ¦ You can hear the street, not the trains.
P cousin | home | .50 .84 | Chez son cousin ¦ His cousin's | Au bord de la voie. Le cousin est en colonie. ¦ By the tracks. The cousin is away at camp.
T voc | call | stade pizz | Message vocal, 20 h 50 ¦ Voicemail, 20:50 | « Tout va bien, papa… » Derrière lui, un train passe, tout près. ¦ "I'm fine, Dad…" Behind him, a train goes by, very close. | Un train tout près : ni le stade, ni la pizzeria. ¦ A train that close: not the stadium, not the pizzeria.
T gard | camera | depot | Caméra du dépôt ¦ Depot camera | Les chiens dorment. Personne au grillage. ¦ The dogs are asleep. Nobody at the fence. | Les chiens auraient réagi. ¦ The dogs would have reacted.
T cous | meter | cousin | Compteur électrique du cousin ¦ The cousin's electric meter | Plat depuis lundi. Aucune lampe allumée. ¦ Flat since Monday. Not a single light on. | L'appartement est noir et vide. ¦ The apartment is dark and empty.
T ent | witness | stade | Son entraîneur ¦ His coach | « Pas d'entraînement ce soir, tout est éteint. » ¦ "No practice tonight. The lights are off." | Le stade est fermé et noir. ¦ The stadium is closed and dark.
T his | web | | Ses recherches ¦ His searches | « jusqu'à quel âge on paie demi-tarif » ¦ "until what age do you pay half fare" | Il pense voyager, mais vers où ? ¦ He's thinking of traveling, but where to?
end: Tom attendait le dernier train avec un sandwich pour trois. « Comme ça, vous seriez venus me chercher tous les deux. » Ils sont venus tous les deux. ¦ Tom was waiting for the last train with a sandwich for three. "That way you'd both come and get me." They both came.

### s201 | 2 | 4 | musee
Chiara Conti | 27
seen: Samedi, 14 h, à l'office de tourisme. Elle a demandé un plan. ¦ Saturday, 14:00, at the tourist office. She asked for a map.
story: Chiara voyage seule. Son car repart à 19 h, avec sa valise dans la soute. Son siège est vide. ¦ Chiara is traveling alone. Her coach leaves at 19:00 with her suitcase in the hold. Her seat is empty.
river: 0 .5 .25 .55 .55 .47 1 .53
P musee | culture | .24 .24 | Musée des horloges ¦ Clock Museum | Rive nord. Entrée gratuite, réserves au sous-sol. ¦ North bank. Free entry, storage in the basement.
P tour | culture | .52 .20 | Tour du beffroi ¦ Belfry Tower | Rive nord. 312 marches, entrée 6 €. ¦ North bank. 312 steps, 6 € entry.
P marche | shop | .80 .28 | Marché couvert ¦ Covered Market | Rive nord. Ferme à 13 h. ¦ North bank. Closes at 13:00.
P thermes | care | .22 .74 | Thermes ¦ Baths | Rive sud. Casiers à téléphone obligatoires. ¦ South bank. Phones must be left in lockers.
P chateau | culture | .54 .78 | Château ¦ Castle | Rive sud. Visite guidée à 15 h, 9 €. ¦ South bank. Guided tour at 15:00, 9 €.
P parcs | park | .82 .74 | Parc aux daims ¦ Deer Park | Rive sud. Portes closes à 18 h. ¦ South bank. Gates close at 18:00.
T carte | card | tour chateau thermes | Sa carte bancaire ¦ Her bank card | Dernier paiement : un café à 13 h 20. Rien depuis. ¦ Last payment: a coffee at 13:20. Nothing since. | Elle n'a rien payé : ni la tour, ni le château, ni les thermes. ¦ She hasn't paid for anything: not the tower, the castle or the baths.
T pont | camera | thermes chateau parcs | Caméra du pont ¦ Bridge camera | De 14 h à 19 h, aucun passage avec sa veste jaune. ¦ From 14:00 to 19:00, no sign of her yellow jacket. | Elle est restée rive nord. ¦ She stayed on the north bank.
T hall | badge | marche | Marché couvert, rideaux ¦ Covered market, shutters | Baissés à 13 h 05. ¦ Down at 13:05. | Le marché était fermé avant qu'on la voie à l'office. ¦ The market had closed before she was seen at the tourist office.
T guide | witness | | L'hôtesse de l'office ¦ The tourist office clerk | « Elle m'a demandé ce qui valait le détour. J'ai entouré quatre choses. » ¦ "She asked what was worth seeing. I circled four things." | Quatre choses entourées, sur six. ¦ Four things circled, out of six.
T net | antenna | tour marche parcs | Son téléphone, 17 h 30 ¦ Her phone, 17:30 | Aucun réseau. Dernière position : inconnue. ¦ No signal. Last position: unknown. | Pas de réseau : un sous-sol, d'épais murs ou un casier. Pas une tour, ni un parc, ni la place du marché. ¦ No signal: a basement, thick walls or a locker. Not a tower, a park or the market square.
T soeur | message | | Message à sa sœur, 13 h 50 ¦ Text to her sister, 13:50 | « Cette ville sonne toutes les cinq minutes, je l'adore. » ¦ "This town chimes every five minutes, I love it." | Une ville entière qui sonne : cela ne dit pas où. ¦ A whole town that chimes: it doesn't say where.
end: La porte des réserves s'était refermée derrière elle, au milieu de deux cents horloges. « Au moins, je savais l'heure. » Le car l'a attendue. ¦ The storage door had closed behind her, among two hundred clocks. "At least I knew what time it was." The coach waited for her.

### s202 | 2 | 4 | labo
Dr Paul Winter | 58
seen: Lundi, 19 h 20, au parking de l'hôpital. Il a oublié ses clés sur le toit de sa voiture. ¦ Monday, 19:20, in the hospital parking lot. He left his keys on the roof of his car.
story: Chirurgien, trois nuits de garde d'affilée. Il devait rentrer dormir. Sa femme appelle à minuit. ¦ A surgeon, three night shifts in a row. He was supposed to go home and sleep. His wife calls at midnight.
P labo | care | .20 .26 | Laboratoire de l'hôpital ¦ Hospital Lab | Désert la nuit. Un canapé dans la salle de pause. ¦ Empty at night. There's a couch in the break room.
P hotel | night | .50 .18 | Hôtel des Voyageurs ¦ Travelers' Hotel | Paiement à l'arrivée. ¦ You pay on arrival.
P bar | night | .82 .28 | Bar Le Central ¦ Central Bar | Bruyant. Ferme à 1 h. ¦ Noisy. Closes at 1:00.
P maison | home | .80 .74 | Sa maison ¦ His house | À 14 km. ¦ 14 km away.
P golf | sport | .50 .60 | Club de golf ¦ Golf Club | Fermé depuis 18 h. ¦ Closed since 18:00.
P clin | care | .20 .72 | Clinique du Parc ¦ Park Clinic | On y entre avec son nom, au registre. ¦ You sign in at the desk.
T voit | camera | maison golf | Sa voiture ¦ His car | Toujours au parking de l'hôpital, moteur froid. ¦ Still in the hospital parking lot, engine cold. | Sans voiture, ni la maison à 14 km, ni le golf fermé en pleine nuit. ¦ Without the car: not the house 14 km away, nor a golf club closed for the night.
T carte | card | hotel bar | Sa carte bancaire ¦ His bank card | Aucun paiement depuis dimanche. Il n'a jamais d'espèces. ¦ No payments since Sunday. He never carries cash. | Ni chambre, ni verre. ¦ No room, no drink.
T reg | badge | clin | Clinique, registre ¦ Clinic sign-in sheet | Aucun Winter ce soir. ¦ No Winter tonight. | Il n'est pas entré à la clinique. ¦ He never entered the clinic.
T montre | web | bar | Sa montre, 22 h ¦ His watch, 22:00 | Pouls : 52. Immobile depuis 19 h 45. ¦ Pulse: 52. Hasn't moved since 19:45. | Immobile, pouls lent : il dort. Pas dans un bar bruyant. ¦ Still, slow pulse: he's asleep. Not in a noisy bar.
T coll | witness | | Un infirmier ¦ A nurse | « Il tenait debout par habitude. » ¦ "He was only standing out of habit." | Il était épuisé, cela ne dit pas où il est. ¦ He was exhausted; it doesn't say where he is.
T cles | witness | maison | Le gardien ¦ The security guard | « J'ai retrouvé son trousseau, avec la clé de chez lui. » ¦ "I found his key ring, with his house key on it." | Sans ses clés, il n'est pas chez lui. ¦ Without his keys, he isn't at home.
end: Il s'était assis cinq minutes sur le canapé du laboratoire. Il y a dormi neuf heures. On a posé une couverture sur lui et une pancarte sur la porte. ¦ He'd sat down on the lab couch for five minutes. He slept there for nine hours. Someone put a blanket on him, and a sign on the door.

### s203 | 2 | 4 | friche
Naël Fontaine | 19
seen: Samedi, 22 h 10, à l'arrêt du tram. Bombe de peinture dans la poche. ¦ Saturday, 22:10, at the tram stop. A can of spray paint in his pocket.
story: Son colocataire a trouvé un mot : « Ne m'attends pas, ce soir c'est le grand. » Naël a peur du vide. ¦ His roommate found a note: "Don't wait up, tonight's the big one." Naël is afraid of heights.
rail: 0 .42 .35 .46 .7 .40 1 .44
P friche | culture | .22 .24 | Friche des filatures ¦ Old Mill | Au nord de la voie. Murs de six mètres, aucun gardien. ¦ North of the tracks. Six-meter walls, no guard.
P chateau | water | .52 .18 | Château d'eau ¦ Water Tower | Au nord de la voie. Une échelle de 40 mètres. ¦ North of the tracks. A 40-meter ladder.
P gare | station | .82 .24 | Gare de triage ¦ Rail Yard | Au nord de la voie. Projecteurs toute la nuit. ¦ North of the tracks. Floodlit all night.
P viaduc | parking | .20 .70 | Viaduc ¦ Viaduct | Au sud de la voie. On peint suspendu à une corde. ¦ South of the tracks. You paint hanging from a rope.
P lycee | school | .52 .78 | Lycée ¦ High School | Au sud de la voie. Alarme aux portes. ¦ South of the tracks. Alarms on the doors.
P zone | shop | .82 .66 | Zone commerciale ¦ Retail Park | Au sud de la voie. Vigile et chien. ¦ South of the tracks. Guard and dog.
T ant | antenna | viaduc lycee zone | Son téléphone, 23 h 30 ¦ His phone, 23:30 | Il capte l'antenne nord. ¦ It's connected to the north tower. | L'antenne nord s'arrête à la voie ferrée. ¦ The north tower stops at the railway.
T coloc | relative | chateau viaduc | Son colocataire ¦ His roommate | « Il ne monte même pas sur une chaise. » ¦ "He won't even stand on a chair." | Ni échelle, ni corde. ¦ No ladder, no rope.
T photo | photo | gare | Photo publiée à 23 h 45 ¦ Photo posted at 23:45 | Un mur noir, éclairé par une seule lampe de poche. ¦ A black wall, lit by a single flashlight. | Sous les projecteurs, pas besoin de lampe de poche. ¦ Under floodlights you don't need a flashlight.
T vig | camera | zone | Zone commerciale, 23 h ¦ Retail park, 23:00 | Le chien fait sa ronde. Rien. ¦ The dog is making its rounds. Nothing. | Personne sur la zone. ¦ Nobody at the retail park.
T alar | meter | lycee | Alarme du lycée ¦ High school alarm | Aucun déclenchement ce soir. ¦ Not triggered tonight. | Personne n'est entré au lycée. ¦ Nobody entered the high school.
T mag | ticket | | Magasin de peinture ¦ Paint store | Huit bombes : bleu, or, blanc. ¦ Eight cans: blue, gold, white. | Une grande fresque, sans doute. Mais où ? ¦ A big mural, probably. But where?
end: Une fresque de six mètres : sa grand-mère, en bleu et or, au rez-de-chaussée du vieux moulin. Il s'était foulé la cheville en reculant pour l'admirer. ¦ A six-meter mural: his grandmother, in blue and gold, on the ground floor of the old mill. He'd sprained his ankle stepping back to admire it.

### s204 | 2 | 4 | refuge
Hélène Marchand | 46
seen: Dimanche, 8 h 30, au départ du sentier. Bonnet orange. ¦ Sunday, 8:30, at the trailhead. Orange beanie.
story: Une marche de trois heures, qu'elle connaît par cœur. À 15 h, sa voiture est encore là. Le brouillard aussi. ¦ A three-hour hike she knows by heart. At 15:00, her car is still there. So is the fog.
P refuge | home | .24 .20 | Refuge du Col ¦ Pass Shelter | 1 850 m. Un poêle, pas de gardien l'hiver. ¦ 1,850 m. A stove, no warden in winter.
P lac | water | .56 .24 | Lac noir ¦ Black Lake | 1 900 m. Plage de galets, sans abri. ¦ 1,900 m. A pebble beach, no shelter.
P crete | park | .84 .20 | Crête des Vents ¦ Windy Ridge | 2 300 m. Vent violent aujourd'hui. ¦ 2,300 m. Gale-force winds today.
P bergerie | farm | .26 .56 | Bergerie ¦ Sheepfold | 1 200 m. Des chiens, un berger. ¦ 1,200 m. Dogs, a shepherd.
P foret | park | .56 .62 | Forêt des Hêtres ¦ Beech Forest | 1 000 m. Le chemin est balisé. ¦ 1,000 m. A marked trail.
P auberge | snack | .82 .76 | Auberge du Pont ¦ Bridge Inn | 700 m. Au bord de la route. ¦ 700 m. By the road.
T alti | web | bergerie foret auberge | Sa montre, altitude à 11 h ¦ Her watch, altitude at 11:00 | 1 830 mètres, puis plus de batterie. ¦ 1,830 meters, then the battery died. | À 1 830 m, et avec ce brouillard, elle n'est pas redescendue sous les 1 200 m. ¦ At 1,830 m, in that fog, she hasn't come back down below 1,200 m.
T fumee | camera | lac crete | Webcam de la vallée, 14 h 50 ¦ Valley webcam, 14:50 | Entre deux nuages, une mince fumée, tout là-haut. ¦ Between two clouds, a thin line of smoke, way up high. | De la fumée : quelqu'un a un feu. Pas sur des galets nus, ni en plein vent. ¦ Smoke: someone has a fire going. Not on bare pebbles, nor in a gale.
T vent | web | crete | Météo de montagne ¦ Mountain weather | Crête : rafales à 110 km/h depuis 10 h. ¦ Ridge: 110 km/h gusts since 10:00. | On ne tient pas debout sur la crête. ¦ You can't stand up on the ridge.
T berg | witness | bergerie | Le berger ¦ The shepherd | « Elle est passée à neuf heures et demie, elle montait bien. » ¦ "She came by at nine thirty, climbing well." | Elle a dépassé la bergerie. ¦ She went on past the sheepfold.
T aub | call | auberge | L'aubergiste ¦ The innkeeper | « Sa table est réservée à midi. Personne. » ¦ "Her table was booked for noon. Nobody came." | Elle n'est jamais arrivée à l'auberge. ¦ She never reached the inn.
T mari | relative | | Son mari ¦ Her husband | « Elle ne s'affole pas. Elle s'arrête et elle attend. » ¦ "She doesn't panic. She stops and waits." | Elle attend, oui. Mais où ? ¦ She's waiting, yes. But where?
end: Elle avait allumé le poêle et rangé le bois par taille. « On ne marche pas dans le coton », a-t-elle dit. C'est la phrase que les secouristes ont affichée au mur. ¦ She'd lit the stove and sorted the wood by size. "You don't walk through cotton wool," she said. The rescue team put that sentence up on their wall.

### s205 | 2 | 4 | theatre
Victor Salva | 63
seen: Mercredi, 17 h, à la sortie des artistes. Écharpe rouge. ¦ Wednesday, 17:00, at the stage door. Red scarf.
story: Dans deux heures, il joue Cyrano pour la dernière fois. Sa loge est ouverte. Le nez en carton est sur la table. ¦ In two hours, he plays Cyrano for the last time. His dressing room is open. The cardboard nose is on the table.
P theatre | culture | .50 .30 | Grenier du théâtre ¦ Theater Attic | Au-dessus de la scène. On y entre par la scène. ¦ Above the stage. You get in from the stage.
P brasserie | snack | .22 .20 | Brasserie du Parvis ¦ Parvis Brasserie | Bondée avant le spectacle. ¦ Packed before the show.
P quai | water | .80 .22 | Quai des Brumes ¦ Misty Quay | Un banc face au fleuve. ¦ A bench facing the river.
P hotel | night | .20 .62 | Son hôtel ¦ His hotel | Clé à carte. Relié au théâtre par une cour. ¦ Key card. Connected to the theater by a courtyard.
P gare | station | .52 .72 | Gare centrale ¦ Central Station | Trains jusqu'à minuit. ¦ Trains until midnight.
P medecin | care | .82 .64 | Cabinet médical ¦ Doctor's Office | Sur rendez-vous. ¦ By appointment.
T cles | badge | hotel | Hôtel, chambre 12 ¦ Hotel, room 12 | Ouverte à 9 h 14 pour la dernière fois. ¦ Last opened at 9:14. | Il n'est pas remonté à l'hôtel. ¦ He didn't go back to the hotel.
T ech | witness | brasserie | La brasserie ¦ The brasserie | « Une écharpe rouge ? Ici, on l'aurait applaudie. » ¦ "A red scarf? In here, it would have gotten applause." | Dans une brasserie pleine de spectateurs, on l'aurait reconnu. ¦ In a brasserie full of theatergoers, he'd have been recognized.
T cam | camera | quai gare medecin brasserie | Caméra de la sortie des artistes ¦ Stage door camera | 17 h 02 : il fume. 17 h 06 : il rentre. Il ne ressort plus. ¦ 17:02: he's smoking. 17:06: he goes back in. He doesn't come out again. | Il est resté dans le théâtre, ou dans l'hôtel relié par la cour. ¦ He stayed in the theater, or in the hotel connected by the courtyard.
T dir | relative | | Le directeur ¦ The director | « Quarante ans qu'il a le trac. Il s'en va toujours, et il revient toujours. » ¦ "Forty years of stage fright. He always walks out, and he always comes back." | Il a l'habitude de disparaître ; pas toujours au même endroit. ¦ He's used to disappearing; not always to the same place.
T med | web | medecin | Cabinet médical, agenda ¦ Doctor's office, schedule | Fermé le mercredi. ¦ Closed on Wednesdays. | Le cabinet est fermé. ¦ The office is closed.
T bil | card | gare | Sa carte bancaire ¦ His bank card | Aucun billet de train. ¦ No train ticket. | Il n'a pas pris le train. ¦ He didn't take a train.
end: Assis au milieu des décors de quarante saisons, il disait adieu à chacun. Il est descendu à 19 h 58. À 20 h, le rideau s'est levé. ¦ Sitting among the sets of forty seasons, he was saying goodbye to each one. He came down at 19:58. At 20:00, the curtain rose.

### s206 | 2 | 4 | cabane
Lila et Jules Perrin ¦ Lila and Jules Perrin | 8
seen: Samedi, 15 h, dans le jardin de leurs grands-parents. Une corde et un pot de confiture. ¦ Saturday, 15:00, in their grandparents' yard. A rope and a jar of jam.
story: Des jumeaux, une carte au trésor dessinée au feutre, et un trou dans la haie. À 18 h, la nuit tombe. ¦ Twins, a treasure map drawn in felt-tip pen, and a hole in the hedge. At 18:00, night is falling.
river: .38 0 .42 .35 .36 .7 .4 1
P cabane | park | .20 .24 | Cabane du garde ¦ Gamekeeper's Hut | À l'ouest du ruisseau, dans le bois. ¦ West of the stream, in the woods.
P moulin | water | .18 .60 | Moulin en ruine ¦ Ruined Mill | À l'ouest du ruisseau. La roue fait un bruit d'enfer. ¦ West of the stream. The wheel makes a terrible racket.
P ferme | farm | .62 .20 | Ferme des Aulnes ¦ Alder Farm | À l'est du ruisseau. Deux oies très méchantes. ¦ East of the stream. Two very mean geese.
P ecole | school | .84 .42 | Ancienne école ¦ Old Schoolhouse | À l'est du ruisseau. Fenêtres murées. ¦ East of the stream. Bricked-up windows.
P grange | farm | .60 .56 | Grange à foin ¦ Hay Barn | À l'est du ruisseau. Fermée au cadenas. ¦ East of the stream. Padlocked.
P etang | water | .80 .82 | Étang ¦ Pond | À l'est du ruisseau. Une barque sans rames. ¦ East of the stream. A boat with no oars.
T gue | photo | ferme ecole grange etang | Traces au bord du ruisseau ¦ Footprints by the stream | Quatre petites bottes entrent dans l'eau. Elles ressortent en face, à l'ouest. ¦ Four small boots go into the water. They come out on the far side, to the west. | Ils ont traversé vers l'ouest. ¦ They crossed to the west.
T radio | call | moulin | Talkie-walkie de Lila, 17 h 20 ¦ Lila's walkie-talkie, 17:20 | « On a le trésor ! Chut, écoute comme c'est calme. » ¦ "We've got the treasure! Shh, listen how quiet it is." | Calme : pas à côté de la roue du moulin. ¦ Quiet: not next to the mill wheel.
T oies | witness | ferme | Le fermier ¦ The farmer | « Mes oies n'ont pas crié de l'après-midi. » ¦ "My geese haven't made a sound all afternoon." | Avec ces oies, personne n'entre sans bruit. ¦ With those geese, nobody gets in quietly.
T cad | photo | grange | Cadenas de la grange ¦ Barn padlock | Rouillé, intact. ¦ Rusty, untouched. | Personne n'a ouvert la grange. ¦ Nobody opened the barn.
T carte | note | | La carte au trésor ¦ The treasure map | Une croix, un arbre, un pirate. Aucune échelle. ¦ A cross, a tree, a pirate. No scale. | Des arbres, il y en a partout. ¦ There are trees everywhere.
T mam | relative | etang | Leur grand-mère ¦ Their grandmother | « Jules a peur de l'eau noire. L'étang, jamais. » ¦ "Jules is scared of dark water. Never the pond." | Jules n'approche pas de l'étang. ¦ Jules won't go near the pond.
end: Dans la cabane du garde, deux pirates dormaient sur un sac de pommes de pin. Le trésor. La confiture, elle, n'a pas été retrouvée. ¦ In the gamekeeper's hut, two pirates were asleep on a sack of pine cones. The treasure. The jam was never recovered.
"""

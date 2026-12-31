"""« Avis de recherche », secteurs 3 et 4 : à partir d'ici, quelqu'un peut se tromper (« ! »)."""
LEVELS = r"""
### s301 | 3 | 5 | moulin
Jeanne Aubry | 39
seen: Mardi, 16 h, à la sortie de son étude de notaire. Vélo bleu. ¦ Tuesday, 16:00, leaving her law office. Blue bike.
story: Jeanne a signé un héritage qu'elle n'attendait pas : la maison d'un inconnu. À 21 h, elle ne répond plus. ¦ Jeanne signed for an inheritance she wasn't expecting: a stranger's house. By 21:00, she has stopped answering.
river: 0 .5 .3 .46 .65 .56 1 .5
P moulin | home | .22 .22 | Vieux moulin ¦ Old Mill | Rive nord. Inhabité, l'électricité y marche encore. ¦ North bank. Empty, but the power still works.
P manoir | home | .50 .18 | Manoir des Ifs ¦ Yew Manor | Rive nord. À vendre, compteur coupé. ¦ North bank. For sale, power cut off.
P auberge | snack | .80 .24 | Auberge du Gué ¦ Ford Inn | Rive nord. Douze tables, un seul service. ¦ North bank. Twelve tables, one sitting.
P gare | station | .20 .74 | Halte de Brame ¦ Brame Halt | Rive sud. Un train par jour, à 7 h. ¦ South bank. One train a day, at 7:00.
P mairie | work | .46 .80 | Mairie ¦ Town Hall | Rive sud. Archives ouvertes jusqu'à 18 h. ¦ South bank. Archives open until 18:00.
P parents | home | .68 .72 | Chez ses parents ¦ Her parents' | Rive sud. Ils se couchent tard. ¦ South bank. They go to bed late.
P bois | park | .88 .84 | Bois de Brame ¦ Brame Woods | Rive sud. Aucun abri. ¦ South bank. No shelter.
T velo | bike | mairie parents gare bois | Traceur de son vélo ¦ Her bike tracker | Le pont, vers le nord, 16 h 31. Dernier signal. ¦ The bridge, heading north, 16:31. Last signal. | Elle est passée rive nord, et n'est pas revenue. ¦ She crossed to the north bank and didn't come back.
T vois | witness! | moulin manoir | Un pêcheur ¦ An angler | « Le vélo bleu ? Reparti au sud vers cinq heures. J'en suis sûr. » ¦ "The blue bike? Went back south around five. I'm certain." | Le traceur ne montre qu'un seul passage, vers le nord. Le pêcheur a vu un autre vélo. ¦ The tracker shows only one crossing, heading north. The angler saw a different bike.
T comp | meter | manoir | Compteurs de la rive nord ¦ North bank electric meters | Une lampe allumée au moulin ou à l'auberge. Rien au manoir. ¦ A lamp on at the mill or the inn. Nothing at the manor. | Le manoir n'a plus de courant. ¦ The manor has no power.
T aub | ticket | auberge | Auberge, addition du soir ¦ Inn, tonight's bill | Douze couverts, tous des réguliers. ¦ Twelve guests, all regulars. | Jeanne n'est pas une habituée : elle n'y a pas dîné. ¦ Jeanne isn't a regular: she didn't dine there.
T par | relative | parents | Sa mère ¦ Her mother | « Elle devait passer. La soupe a refroidi. » ¦ "She was supposed to come by. The soup went cold." | Elle n'est pas chez ses parents. ¦ She isn't at her parents'.
T not | mail | | L'étude de notaire ¦ The law office | « Nous ne donnons pas l'adresse d'un héritage par téléphone. » ¦ "We don't give out the address of an inheritance over the phone." | Prudent, mais cela n'aide pas. ¦ Careful, but no help.
end: Au moulin, une lampe, une boîte de lettres. L'inconnu avait été sauvé par sa grand-mère, en 1944. Jeanne lisait depuis cinq heures. Elle avait oublié la nuit. ¦ At the mill, a lamp and a box of letters. The stranger had been saved by her grandmother in 1944. Jeanne had been reading for five hours. She'd forgotten it was night.

### s302 | 3 | 5 | camping
Bruno Keller | 51
seen: Vendredi, 12 h, à la cantine de l'usine. Il a laissé son plateau plein. ¦ Friday, 12:00, in the factory canteen. He left his tray untouched.
story: Ce matin, l'usine a annoncé sa fermeture. Bruno y travaille depuis trente ans. Il n'a rien dit. Il est sorti. ¦ This morning, the factory announced it's closing. Bruno has worked there for thirty years. He didn't say a word. He just walked out.
P camping | home | .22 .22 | Camping du Lac ¦ Lakeside Campground | Fermé pour l'hiver. Sa vieille caravane y dort. ¦ Closed for the winter. His old trailer is stored there.
P usine | work | .54 .20 | Usine ¦ The Factory | Vidée à midi, tourniquets à badge. ¦ Emptied at noon, badge turnstiles.
P syndicat | work | .82 .22 | Local du syndicat ¦ Union Hall | Quarante personnes y parlent très fort. ¦ Forty people talking very loudly.
P casino | night | .20 .56 | Casino ¦ Casino | Pièce d'identité à l'entrée. ¦ ID checked at the door.
P gare | station | .50 .54 | Gare ¦ Train Station | Caméras sur tous les quais. ¦ Cameras on every platform.
P fils | home | .82 .60 | Chez son fils ¦ His son's | À 90 km. ¦ 90 km away.
P pont | parking | .50 .86 | Aire du pont ¦ Bridge Rest Area | Au bord de l'autoroute, grand bruit. ¦ Beside the highway, very noisy.
T car | web | fils | Le compteur de sa voiture ¦ His car's odometer | 22 km depuis midi. Moteur coupé à 12 h 40. ¦ 22 km since noon. Engine off at 12:40. | Son fils habite bien plus loin. ¦ His son lives much farther away.
T voc | call | syndicat casino pont gare | Message vocal, 18 h 05 ¦ Voicemail, 18:05 | « Je vais bien. J'ai besoin de silence. » Derrière : rien. Un canard. ¦ "I'm fine. I need some quiet." In the background: nothing. A duck. | Ce silence exclut tout ce qui est bruyant ou plein de monde. ¦ That silence rules out anywhere noisy or crowded.
T coll | witness! | camping gare fils | Un collègue ¦ A coworker | « Il est retourné à l'usine. Je l'ai vu entrer à une heure. » ¦ "He went back to the factory. I saw him go in at one." | Les tourniquets n'ont pas bougé après midi : le collègue a vu quelqu'un d'autre. ¦ The turnstiles didn't move after noon: the coworker saw someone else.
T tour | badge | usine | Tourniquets de l'usine ¦ Factory turnstiles | Dernière sortie : 12 h 11. Aucune entrée ensuite. ¦ Last exit: 12:11. No entries after that. | Personne n'est revenu à l'usine. ¦ Nobody came back to the factory.
T gar | camera | gare | Caméras de la gare ¦ Station cameras | Huit heures d'images. Pas de Bruno. ¦ Eight hours of footage. No Bruno. | Il n'est pas à la gare. ¦ He isn't at the station.
T fem | relative | casino | Sa femme ¦ His wife | « Le casino ? Il refuse même les tombolas. » ¦ "The casino? He won't even buy a raffle ticket." | Bruno ne joue jamais. ¦ Bruno never gambles.
end: Il avait ouvert les volets de la caravane et fait du café pour deux, par habitude. Sa femme s'est assise en face. Ils ont regardé le lac jusqu'à la nuit. ¦ He'd opened the trailer's shutters and made coffee for two, out of habit. His wife sat down across from him. They watched the lake until dark.

### s303 | 3 | 5 | ecole
Mina Sorel | 24
seen: Jeudi, 7 h 45, dans le bus 12. Un carton de craies sur les genoux. ¦ Thursday, 7:45, on bus 12. A box of chalk on her lap.
story: C'était son premier jour d'institutrice remplaçante. À 9 h, vingt-deux enfants sont seuls dans la cour. ¦ It was her first day as a substitute teacher. At 9:00, twenty-two children are alone in the yard.
rail: 0 .62 .4 .5 .7 .52 1 .4
P ecole | school | .20 .22 | École de Mareuil-le-Haut ¦ Mareuil-le-Haut School | Au nord de la voie. Fermée depuis deux ans. ¦ North of the tracks. Closed for two years.
P bus | station | .46 .20 | Terminus du bus 12 ¦ Bus 12 Terminus | Au nord de la voie. Un abri vitré, vide. ¦ North of the tracks. An empty glass shelter.
P cafe | snack | .76 .16 | Café des Sports ¦ Sports Café | Au nord de la voie. Ouvre à 11 h. ¦ North of the tracks. Opens at 11:00.
P mareuil | school | .30 .82 | École de Mareuil-le-Bas ¦ Mareuil-le-Bas School | Au sud de la voie. C'est ici qu'on l'attend. ¦ South of the tracks. This is where she's expected.
P medecin | care | .54 .74 | Cabinet médical ¦ Doctor's Office | Au sud de la voie. Ouvert dès 8 h. ¦ South of the tracks. Open from 8:00.
P appart | home | .80 .66 | Son appartement ¦ Her apartment | Au sud de la voie. ¦ South of the tracks.
P rect | work | .84 .90 | Rectorat ¦ Education Office | Au sud de la voie. En ville. ¦ South of the tracks. In town.
T bus | ticket | medecin appart rect mareuil | Bus 12, validations ¦ Bus 12, ticket log | Montée à 7 h 38. La ligne finit au nord de la voie. Pas de trajet retour. ¦ Boarded at 7:38. The line ends north of the tracks. No return trip. | Sans retour, elle est encore au nord. ¦ With no return trip, she's still north.
T dir | witness! | ecole bus cafe | Le directeur ¦ The principal | « Elle a dû faire demi-tour, elles font toutes ça le premier jour. » ¦ "She must have turned back. They all do, on the first day." | Il suppose, il n'a rien vu. Le bus, lui, a compté. ¦ He's guessing; he didn't see anything. The bus keeps count.
T abri | camera | bus | Caméra du terminus ¦ Terminus camera | 8 h 04 : elle descend. 8 h 06 : elle part à pied, le carton sous le bras. ¦ 8:04: she gets off. 8:06: she walks off, the box under her arm. | Elle n'est pas restée sous l'abri. ¦ She didn't stay in the shelter.
T cafe | web | cafe | Café des Sports, site ¦ Sports Café website | Ce jeudi : fermeture exceptionnelle. ¦ This Thursday: closed. | Le café est resté fermé. ¦ The café stayed closed.
T mel | mail | | Le message du rectorat ¦ The education office's email | « Vous êtes attendue à l'école de Mareuil. » Rien de plus. ¦ "You are expected at Mareuil school." Nothing more. | Il y a deux Mareuil. L'indice est là, pas la preuve. ¦ There are two Mareuils. It's a hint, not proof.
T app | badge | appart | Digicode de son immeuble ¦ Her building's door code | Sortie à 7 h 21. Aucun retour. ¦ Out at 7:21. Never back. | Elle n'est pas rentrée chez elle. ¦ She didn't go home.
end: Dans une école vide, Mina avait écrit la date au tableau et attendait ses élèves depuis une heure. Elle est arrivée à la bonne à 10 h. On l'a applaudie. ¦ In an empty school, Mina had written the date on the board and had been waiting for her pupils for an hour. She reached the right one at 10:00. They applauded.

### s304 | 3 | 5 | studio
Sacha Renko | 31
seen: Samedi, 21 h, dans les coulisses. Il a posé sa guitare et il est sorti. ¦ Saturday, 21:00, backstage. He put down his guitar and walked out.
story: Cinq mille personnes scandent son nom. La lumière est faite. La scène est vide. ¦ Five thousand people are chanting his name. The lights are up. The stage is empty.
P studio | work | .20 .20 | Studio Onde ¦ Onde Studio | Insonorisé. Porte à code, seuls les musiciens l'ont. ¦ Soundproof. Door code known only to the band.
P toit | parking | .48 .16 | Toit de la salle ¦ Venue Rooftop | On y entend tout le concert. ¦ You can hear the whole show from up there.
P hotel | night | .78 .20 | Palace Bellevue ¦ Bellevue Palace | Des fans devant toutes les portes. ¦ Fans at every door.
P bar | night | .20 .52 | Bar L'Escale ¦ L'Escale Bar | Musique jusqu'à 2 h. ¦ Music until 2:00.
P aero | station | .82 .54 | Aéroport ¦ Airport | Dernier vol à 20 h 30. ¦ Last flight at 20:30.
P mere | home | .46 .60 | Chez sa mère ¦ His mother's | Un petit chien qui aboie sans arrêt. ¦ A little dog that never stops barking.
P phare | water | .72 .86 | Phare ¦ Lighthouse | En travaux, plein vent. ¦ Under repair, in the wind.
T mes | call | toit bar mere phare | Message vocal, 21 h 50 ¦ Voicemail, 21:50 | « Je cherche la chanson. » Pas un souffle derrière lui : un silence parfait. ¦ "I'm looking for the song." Not a breath behind him: perfect silence. | Ni concert, ni musique, ni chien, ni vent. ¦ No show, no music, no dog, no wind.
T fan | witness! | studio bar mere | Une fan ¦ A fan | « Il est à l'hôtel ! On l'a vu à la fenêtre ! » ¦ "He's at the hotel! We saw him in the window!" | À l'hôtel, sa carte de chambre n'a pas servi : elles ont vu ce qu'elles espéraient. ¦ His hotel key card wasn't used: they saw what they were hoping to see.
T hot | badge | hotel | Palace, suite 501 ¦ Palace, suite 501 | Aucune ouverture depuis 17 h. ¦ Not opened since 17:00. | Il n'est pas dans sa chambre. ¦ He isn't in his room.
T avi | web | aero | Aéroport ¦ Airport | Le dernier avion a décollé avant sa disparition. ¦ The last plane left before he disappeared. | Plus de vol, plus de raison d'y être. ¦ No more flights, no reason to be there.
T taxi | ticket | aero phare | Course de taxi, 21 h 12 ¦ Taxi ride, 21:12 | Quatre minutes, 6,20 €. ¦ Four minutes, 6.20 €. | L'aéroport et le phare sont à plus de vingt minutes. ¦ The airport and the lighthouse are over twenty minutes away.
T man | relative | | Sa manageuse ¦ His manager | « Il fait ça quand il a une idée. Il finit toujours par rappeler. » ¦ "He does this when he has an idea. He always calls back in the end." | Cela rassure, cela n'aide pas. ¦ Reassuring, but no help.
end: Il avait la mélodie, il lui manquait la fin. Il est remonté sur scène à 22 h 40, et il l'a jouée. Personne n'a demandé à être remboursé. ¦ He had the melody; he was missing the ending. He walked back on stage at 22:40 and played it. Nobody asked for a refund.

### s305 | 3 | 5 | serres
Odile Carrère | 67
seen: Lundi, 6 h 30, devant sa pépinière. Gants, sécateur. ¦ Monday, 6:30, outside her plant nursery. Gloves, pruning shears.
story: Odile devait recevoir un prix pour sa rose. Le jury est là, la rose aussi. Il manque Odile. ¦ Odile was supposed to receive a prize for her rose. The judges are here, and so is the rose. Odile isn't.
P serres | farm | .22 .24 | Serres du bas ¦ Lower Greenhouses | Chauffées. Porte automatique, sans poignée dedans. ¦ Heated. Automatic door, no handle on the inside.
P marche | shop | .50 .18 | Marché aux fleurs ¦ Flower Market | De 5 h à 9 h. ¦ From 5:00 to 9:00.
P bois | park | .80 .20 | Bois des Fougères ¦ Fern Wood | Il y gèle. ¦ It's freezing out there.
P banque | work | .22 .58 | Banque ¦ Bank | Ouvre à 9 h. ¦ Opens at 9:00.
P veto | care | .52 .56 | Vétérinaire ¦ Vet | Pour son vieux chat. ¦ For her old cat.
P concur | shop | .82 .56 | Jardinerie Vasseur ¦ Vasseur Garden Center | Son concurrent. Caméras partout. ¦ Her competitor. Cameras everywhere.
P soeur | home | .50 .86 | Chez sa sœur ¦ Her sister's | Fâchées depuis neuf ans. ¦ They haven't spoken in nine years.
T cam | card | marche banque veto | Sa camionnette ¦ Her van | Dans la cour, pare-brise gelé. Tout ce qui est en ville est à 8 km. ¦ In the yard, windshield frozen over. Everything in town is 8 km away. | Sans camionnette, ni le marché, ni la banque, ni le vétérinaire, en ville. ¦ Without the van: not the market, the bank or the vet, all in town.
T chal | web | bois soeur | Sa montre ¦ Her watch | Température autour d'elle : 24 degrés. Elle marche en rond. ¦ Temperature around her: 24 degrees. She's walking in circles. | Ni un bois gelé, ni la maison de sa sœur, que l'on chauffe à 17. ¦ Not a freezing wood, nor her sister's house, kept at 17.
T emp | witness! | serres bois | Son employé ¦ Her employee | « Les serres ? J'en viens. Il n'y a personne. » ¦ "The greenhouses? I just came from there. Nobody there." | La porte ne s'est ouverte qu'une fois, à 6 h 41 : il n'y est jamais entré. ¦ The door only opened once, at 6:41: he never went in.
T por | meter | | Porte automatique des serres ¦ Greenhouse automatic door | Ouverte une fois : 6 h 41. En panne depuis. ¦ Opened once: 6:41. Out of order since. | Une ouverture, une seule personne. L'employé n'a donc rien vérifié. ¦ One opening, one person. So the employee didn't check a thing.
T vas | camera | concur | Caméras de Vasseur ¦ Vasseur's cameras | Il répète un discours, au cas où. Il est seul. ¦ He's rehearsing a speech, just in case. He's alone. | Odile n'est pas chez son concurrent. ¦ Odile isn't at her competitor's.
T sr | relative | soeur | Sa sœur ¦ Her sister | « Neuf ans. Et c'est la police qui m'appelle. » Elle pleure. ¦ "Nine years. And it's the police who call me." She's crying. | Odile n'est pas chez elle. ¦ Odile isn't at her place.
end: Enfermée avec dix mille roses, Odile en avait profité pour les arroser. Sa sœur a ouvert la porte. Le prix a attendu. ¦ Locked in with ten thousand roses, Odile had made the most of it and watered them. Her sister opened the door. The prize could wait.

### s306 | 3 | 5 | ile
Yann Le Goff | 44
seen: Mercredi, 5 h 10, sur le port. Ciré jaune. ¦ Wednesday, 5:10, in the harbor. Yellow oilskin.
story: Le bateau est rentré au moteur, tout droit, bien réglé. À bord : le café, chaud. Pas Yann. ¦ The boat motored home, dead straight, perfectly trimmed. On board: the coffee, still warm. No Yann.
river: 0 .40 .3 .44 .6 .38 1 .42
P ile | water | .24 .18 | Îlot aux Oiseaux ¦ Bird Island | En mer. Découvert à marée basse. ¦ At sea. Uncovered at low tide.
P bouee | water | .54 .14 | Bouée du large ¦ Outer Buoy | En mer. Rien pour se tenir. ¦ At sea. Nothing to hold on to.
P phare | water | .82 .18 | Phare des Pierres ¦ Stone Lighthouse | En mer. Lampe et caméra automatiques. ¦ At sea. Automatic lamp and camera.
P port | work | .20 .62 | Criée ¦ Fish Auction | À terre. Ouverte dès 4 h, très éclairée. ¦ On land. Open from 4:00, brightly lit.
P bar | snack | .48 .64 | Café du Port ¦ Harbor Café | À terre. Ouvre à 5 h. ¦ On land. Opens at 5:00.
P frere | home | .78 .60 | Chez son frère ¦ His brother's | À terre. ¦ On land.
P hop | care | .50 .88 | Hôpital ¦ Hospital | À terre. ¦ On land.
T cafe | photo | port bar frere hop | Le café, à bord ¦ The coffee on board | Encore chaud à 6 h 30. Le bateau a mis vingt minutes à rentrer. ¦ Still warm at 6:30. The boat took twenty minutes to come home. | À 6 h 10, il était à bord, au large : il n'est pas à terre. ¦ At 6:10 he was on board, out at sea: he isn't on land.
T mar | web | bouee | Horaires des marées ¦ Tide tables | Basse mer à 6 h 20. Les îlots sont à sec, l'eau est à 9 degrés. ¦ Low tide at 6:20. The islets are dry; the water is 9 degrees. | À la bouée, il ne tiendrait pas dix minutes. ¦ At the buoy, he wouldn't last ten minutes.
T pha | camera | phare | Caméra du phare ¦ Lighthouse camera | Des vagues, un phoque. ¦ Waves, one seal. | Personne au phare. ¦ Nobody at the lighthouse.
T bar | witness! | ile bouee phare | Le patron du café ¦ The café owner | « Yann ? Il a bu un café ici à six heures et demie. » ¦ "Yann? He had a coffee here at six thirty." | À 6 h 30, son café à lui refroidissait à bord. Le patron parle d'hier. ¦ At 6:30, his own coffee was cooling on board. The owner is thinking of yesterday.
T frr | relative | frere | Son frère ¦ His brother | « Il n'est pas chez moi. J'enfile mes bottes. » ¦ "He's not here. I'm putting my boots on." | Son frère part déjà le chercher. ¦ His brother is already on his way to look for him.
T rad | call | | La radio du bord ¦ The ship's radio | Un grésillement, trois coups. Puis plus rien. ¦ A crackle, three knocks. Then nothing. | Trois coups : il appelle, mais d'où ? ¦ Three knocks: he's calling, but from where?
end: Il avait sauté sur l'îlot pour dégager un oiseau pris dans un filet. Le bateau est parti sans lui. L'oiseau aussi. Son frère est arrivé avant la mer. ¦ He'd jumped onto the islet to free a bird caught in a net. The boat left without him. So did the bird. His brother got there before the sea did.

### s401 | 4 | 5 | gare
Nora Lindqvist | 36
seen: Dimanche, 23 h 50, sur le quai 3. Valise rouge. ¦ Sunday, 23:50, on platform 3. Red suitcase.
story: Témoin dans un procès qui s'ouvre demain. On devait la protéger. L'agent s'est absenté deux minutes. ¦ A witness in a trial that opens tomorrow. She was supposed to be protected. The officer stepped away for two minutes.
rail: 0 .5 .3 .5 .65 .5 1 .5
P gare | station | .50 .36 | Consigne de la gare ¦ Station Luggage Room | Au nord des voies. Fermée au public la nuit. ¦ North of the tracks. Closed to the public at night.
P hotel | night | .18 .20 | Hôtel Terminus ¦ Terminus Hotel | Au nord des voies. Veilleur de nuit. ¦ North of the tracks. Night clerk.
P parking | parking | .82 .20 | Parking P2 ¦ P2 Garage | Au nord des voies. Barrière à ticket. ¦ North of the tracks. Ticket barrier.
P bar | night | .50 .12 | Bar de nuit ¦ Night Bar | Au nord des voies. Ferme à minuit le dimanche. ¦ North of the tracks. Closes at midnight on Sundays.
P trib | work | .18 .70 | Tribunal ¦ Courthouse | Au sud des voies. Gardé jour et nuit. ¦ South of the tracks. Guarded day and night.
P planque | home | .50 .70 | Appartement protégé ¦ Safe House | Au sud des voies. L'agent a la seule clé. ¦ South of the tracks. The officer has the only key.
P squat | parking | .82 .68 | Entrepôt ¦ Warehouse | Au sud des voies. Chaîne et cadenas. ¦ South of the tracks. Chain and padlock.
P fleuve | water | .34 .90 | Quai du fleuve ¦ Riverside | Au sud des voies. ¦ South of the tracks.
T pass | camera | trib planque squat fleuve | Passerelle, caméra ¦ Footbridge camera | De 23 h 45 à 1 h : personne n'a traversé les voies. ¦ From 23:45 to 1:00: nobody crossed the tracks. | Elle est restée au nord. ¦ She stayed on the north side.
T agent | witness! | gare hotel bar | L'agent ¦ The officer | « Elle est partie en voiture, par le parking. J'ai vu les phares. » ¦ "She left by car, through the garage. I saw the headlights." | La barrière ne s'est pas levée. Il ment : il n'était pas à son poste. ¦ The barrier never lifted. He's lying: he wasn't at his post.
T bar | meter | parking | Parking, barrière ¦ Garage barrier | Aucun mouvement entre 23 h et 5 h. Aucun piéton non plus. ¦ No movement from 23:00 to 5:00. No pedestrians either. | Personne n'est passé par le parking. ¦ Nobody went through the garage.
T veil | witness | hotel | Le veilleur de l'hôtel ¦ The night clerk | « Complet depuis vendredi. Je n'ai ouvert à personne. » ¦ "Fully booked since Friday. I didn't let anyone in." | Il n'a ouvert à personne. ¦ He didn't let anyone in.
T rid | web | bar | Bar de nuit, alarme ¦ Night bar, alarm | Activée à 0 h 02. Aucune présence. ¦ Set at 00:02. No one inside. | Le bar est vide. ¦ The bar is empty.
T sms | message | hotel bar | Message à sa sœur, 0 h 20 ¦ Text to her sister, 00:20 | « J'entends les annonces. Je ne bouge pas avant le jour. » ¦ "I can hear the announcements. I'm not moving before daylight." | Des annonces : elle est dans la gare, ou tout contre. ¦ Announcements: she's in the station, or right next to it.
end: Elle avait vu l'agent téléphoner, et compris. Une employée de la consigne lui avait ouvert, sans poser de questions. À 9 h, Nora a témoigné. L'agent aussi, plus tard. ¦ She'd seen the officer make a call, and understood. A luggage room attendant had let her in, no questions asked. At 9:00, Nora testified. So did the officer, later on.

### s402 | 4 | 5 | piano
Elias Baum | 14
seen: Vendredi, 19 h, à la sortie du conservatoire. Une partition sous le bras. ¦ Friday, 19:00, leaving the conservatory. Sheet music under his arm.
story: On vient de lui dire que son professeur ne reviendra pas. Il a dit merci, très poliment. Puis il n'est pas rentré. ¦ He's just been told his teacher isn't coming back. He said thank you, very politely. Then he never came home.
P piano | shop | .20 .20 | Pianos Ferrand ¦ Ferrand Pianos | Fermé. Son professeur y donnait ses cours. ¦ Closed. His teacher used to give lessons there.
P conserv | school | .48 .18 | Conservatoire ¦ Conservatory | Alarme de présence la nuit. ¦ Motion alarm at night.
P metro | station | .78 .20 | Métro Arsenal ¦ Arsenal Metro | Un piano en libre accès. Ferme à 0 h 30. ¦ A public piano. Closes at 00:30.
P eglise | worship | .20 .50 | Église Saint-Paul ¦ St. Paul's Church | Un orgue, pas de piano. ¦ An organ, no piano.
P hotel | night | .50 .50 | Bar de l'hôtel Régent ¦ Regent Hotel Bar | Un pianiste y joue. Interdit aux moins de 18 ans. ¦ There's a pianist. Over-18s only.
P hopital | care | .80 .52 | Hôpital ¦ Hospital | Visites jusqu'à 20 h. ¦ Visiting hours until 20:00.
P maison | home | .34 .82 | Chez son professeur ¦ His teacher's home | Le piano a été vendu hier. ¦ The piano was sold yesterday.
P parc | park | .68 .84 | Kiosque du parc ¦ Park Bandstand | Dehors, trois degrés. ¦ Outdoors, three degrees.
T voi | call | eglise hopital maison parc | Un appel muet à sa mère, 23 h 10 ¦ A silent call to his mother, 23:10 | Personne ne parle. On entend un piano, juste, sans écho de rue. ¦ Nobody speaks. There's a piano, in tune, with no street noise. | Un vrai piano, à l'intérieur : ni orgue, ni hôpital, ni maison vidée, ni kiosque. ¦ A real piano, indoors: not an organ, a hospital, an emptied house or a bandstand.
T cam | camera | metro | Métro Arsenal ¦ Arsenal metro | Piano silencieux : une affiche « en panne ». ¦ The piano is silent: there's an "out of order" sign. | Le piano du métro ne joue plus. ¦ The metro piano doesn't work.
T ala | meter | conserv | Alarme du conservatoire ¦ Conservatory alarm | Active depuis 21 h. Aucun mouvement. ¦ On since 21:00. No movement. | Personne au conservatoire. ¦ Nobody at the conservatory.
T bar | badge | hotel | Hôtel Régent ¦ Regent Hotel | Pièce d'identité demandée à chacun. Aucun mineur. ¦ Everyone is carded. No minors. | Il a quatorze ans : on ne l'aurait pas laissé entrer. ¦ He's fourteen: they wouldn't have let him in.
T fer | witness! | piano | Monsieur Ferrand ¦ Mr. Ferrand | « J'ai fermé moi-même. Le magasin est vide, je vous assure. » ¦ "I locked up myself. The shop is empty, I promise you." | Il a fermé, oui, sans regarder derrière les pianos à queue. ¦ He locked up, yes, without looking behind the grand pianos.
T ami | relative | | Sa mère ¦ His mother | « Il ne pleure pas. Il joue. C'est pareil. » ¦ "He doesn't cry. He plays. It's the same thing." | Il cherche un piano. Lequel ? ¦ He's looking for a piano. Which one?
end: Il jouait le morceau que son professeur n'avait pas eu le temps de lui apprendre, jusqu'à la dernière page. Monsieur Ferrand a rallumé la vitrine et s'est assis. ¦ He was playing the piece his teacher hadn't had time to teach him, right to the last page. Mr. Ferrand turned the window lights back on and sat down.

### s403 | 4 | 5 | peniche
Dalila Mansour | 55
seen: Mardi, 18 h 40, devant le tribunal. Un dossier bleu serré contre elle. ¦ Tuesday, 18:40, outside the courthouse. A blue file held tight against her.
story: Journaliste. Elle devait publier ce soir le nom d'un ministre. À 20 h, son téléphone et son nom disparaissent du réseau. ¦ A journalist. She was due to publish a minister's name tonight. At 20:00, her phone drops off the network.
river: 0 .45 .3 .5 .6 .42 1 .5
P peniche | home | .26 .32 | Péniche « L'Encre » ¦ Barge "Ink" | Rive nord, à quai. Appartient à une imprimeuse. ¦ North bank, moored. Belongs to a printer.
P journal | work | .54 .18 | La rédaction ¦ The Newsroom | Rive nord. Ouverte toute la nuit. ¦ North bank. Open all night.
P hotel | night | .82 .22 | Hôtel Métropole ¦ Metropole Hotel | Rive nord. Passeport demandé. ¦ North bank. Passport required.
P cimet | park | .16 .12 | Cimetière ¦ Cemetery | Rive nord. Grilles fermées à 18 h. ¦ North bank. Gates close at 18:00.
P gare | station | .20 .72 | Gare du Sud ¦ South Station | Rive sud. ¦ South bank.
P avocat | work | .50 .74 | Son avocate ¦ Her lawyer | Rive sud. Cabinet au 4e étage. ¦ South bank. Office on the 4th floor.
P soeur | home | .82 .70 | Chez sa sœur ¦ Her sister's | Rive sud. ¦ South bank.
P ambass | work | .66 .90 | Ambassade ¦ Embassy | Rive sud. ¦ South bank.
T ponts | camera | gare avocat soeur ambass | Les trois ponts ¦ The three bridges | Lecture des visages, 18 h 40 à minuit : aucun passage. ¦ Face recognition, 18:40 to midnight: no match. | Elle n'a pas quitté la rive nord. ¦ She hasn't left the north bank.
T red | badge | journal | Tourniquet du journal ¦ Newsroom turnstile | Son badge est resté sur son bureau. Personne n'est entré sans badge. ¦ Her badge was left on her desk. Nobody got in without one. | Elle n'est pas à la rédaction. ¦ She isn't in the newsroom.
T edi | witness! | peniche hotel cimet | Son rédacteur ¦ Her editor | « Elle est chez son avocate. Elle me l'a dit elle-même. » ¦ "She's at her lawyer's. She told me so herself." | Aucun pont franchi : elle lui a menti, pour le protéger. ¦ No bridge crossed: she lied to him, to protect him.
T met | badge | hotel | Hôtel Métropole, arrivées ¦ Metropole Hotel, check-ins | Quatre passeports ce soir. Aucun au nom de Mansour. ¦ Four passports tonight. None in the name of Mansour. | Elle ne s'est pas présentée à l'hôtel. ¦ She never checked in at the hotel.
T art | web | cimet | Un message sur le site du journal, 23 h 58 ¦ A post on the paper's site, 23:58 | L'article paraît, envoyé depuis un ordinateur branché sur secteur. ¦ The article goes up, sent from a computer plugged into the mains. | Pas de prise de courant dans un cimetière fermé. ¦ No power outlets in a locked cemetery.
T min | call | | Le ministère ¦ The ministry | « Nous ne connaissons pas cette personne. » L'appel dure neuf secondes. ¦ "We don't know this person." The call lasts nine seconds. | On ne le leur avait pas encore demandé. ¦ Nobody had asked them yet.
end: Dans la cale, entre deux presses, Dalila relisait la une. À minuit, le nom était partout. Elle a rallumé son téléphone : 412 appels. Le premier venait de sa sœur. ¦ In the hold, between two printing presses, Dalila was proofreading the front page. By midnight, the name was everywhere. She turned her phone back on: 412 calls. The first was from her sister.

### s404 | 4 | 5 | halte
Ruben Costa | 29
seen: Jeudi, 2 h 15, à une station-service. Il conduisait un camion blanc. ¦ Thursday, 2:15, at a gas station. He was driving a white truck.
story: Il transporte des vaccins. Il reste six heures avant qu'ils soient perdus. Le camion n'est jamais arrivé. ¦ He's carrying vaccines. There are six hours left before they spoil. The truck never arrived.
P halte | farm | .22 .22 | Ferme abandonnée ¦ Abandoned Farm | Au nord. Chemin de terre, pas de réseau. ¦ To the north. Dirt track, no signal.
P tunnel | parking | .52 .16 | Tunnel du Vallon ¦ Valley Tunnel | Au nord. Filmé d'un bout à l'autre. ¦ To the north. Filmed from end to end.
P depot | work | .82 .20 | Dépôt ¦ Depot | À l'est. C'est là qu'on l'attend. ¦ To the east. This is where he's expected.
P motel | night | .20 .52 | Motel 47 ¦ Motel 47 | Au nord. Parking éclairé, wifi. ¦ To the north. Lit parking lot, wifi.
P aire | parking | .52 .54 | Aire de repos ¦ Rest Area | Au sud. Vingt camions chaque nuit. ¦ To the south. Twenty trucks every night.
P port | work | .82 .56 | Port de commerce ¦ Commercial Port | À l'est. Portiques et badges. ¦ To the east. Gates and badges.
P village | home | .34 .84 | Son village ¦ His village | Au sud. Sa mère y habite. ¦ To the south. His mother lives there.
P casse | shop | .70 .86 | Casse automobile ¦ Scrapyard | Au sud. Portail fermé, molosses. ¦ To the south. Locked gate, guard dogs.
T peage | camera | depot port aire village casse | Péage, 2 h 41 ¦ Toll booth, 2:41 | Le camion prend la sortie nord. ¦ The truck takes the north exit. | Il est parti vers le nord. ¦ He headed north.
T tel | antenna | motel tunnel | Son téléphone ¦ His phone | Plus aucun réseau depuis 3 h 02. ¦ No signal since 3:02. | Le motel et le tunnel sont couverts. ¦ The motel and the tunnel both have coverage.
T tun | camera | tunnel | Caméras du tunnel ¦ Tunnel cameras | Onze véhicules cette nuit. Aucun camion blanc. ¦ Eleven vehicles tonight. No white truck. | Il n'est pas passé par le tunnel. ¦ He didn't go through the tunnel.
T rout | witness! | halte motel | Un routier ¦ A trucker | « Un camion blanc ? Il dormait à l'aire de repos, à côté de moi. » ¦ "A white truck? It was parked at the rest area, next to me." | Au péage, il a pris le nord : c'était un autre camion blanc. ¦ At the toll booth he headed north: it was a different white truck.
T mot | ticket | motel | Motel 47, registre ¦ Motel 47 register | Une seule arrivée cette nuit : un couple, en moto. ¦ Only one check-in tonight: a couple on a motorcycle. | Il n'est pas au motel. ¦ He isn't at the motel.
T pat | call | | Son patron ¦ His boss | « Il connaît la route par cœur. Il n'est jamais en retard. » ¦ "He knows the road by heart. He's never late." | Alors c'est qu'il s'est passé quelque chose. ¦ Then something must have happened.
end: Un pneu éclaté, la rampe en panne. Ruben avait enfoui les caisses dans la neige, derrière la grange, et montait la garde. Pas un vaccin n'a été perdu. ¦ A blown tire, a dead cooling unit. Ruben had buried the crates in the snow behind the barn and was standing guard. Not one vaccine was lost.

### s405 | 4 | 5 | archives
Commissaire Irène Vasseur ¦ Superintendent Irène Vasseur | 61
seen: Lundi, 20 h 30, au commissariat. C'était son dernier jour. ¦ Monday, 20:30, at the police station. It was her last day.
story: Le discours est prêt, le gâteau est coupé. Celle qu'on fête n'est pas là. Sur son bureau, un dossier manque : une affaire de 1998. ¦ The speech is ready, the cake is cut. The guest of honor isn't there. A file is missing from her desk: a case from 1998.
P archives | work | .20 .22 | Archives judiciaires ¦ Court Archives | Sous-sol, sans fenêtre ni réseau. ¦ Basement, no windows, no signal.
P maison | home | .50 .18 | Chez elle ¦ Her home | Un voisin très bavard. ¦ A very chatty neighbor.
P pont | water | .80 .22 | Pont des Lavandières ¦ Washerwomen's Bridge | Là où tout s'est passé, en 1998. ¦ Where it all happened, in 1998.
P bar | night | .20 .54 | Bar des Collègues ¦ The Precinct Bar | Vingt policiers l'y attendent. ¦ Twenty officers are waiting for her there.
P prison | work | .52 .52 | Maison d'arrêt ¦ Jail | Aucune visite après 18 h. ¦ No visits after 18:00.
P gare | station | .82 .54 | Gare ¦ Train Station | Un billet à son nom, pour demain. ¦ A ticket in her name, for tomorrow.
P cimet | park | .34 .84 | Cimetière de l'Est ¦ East Cemetery | Fermé la nuit. ¦ Closed at night.
P fam | home | .70 .84 | Chez la famille Morand ¦ The Morand family's home | Les parents du disparu de 1998. ¦ The parents of the boy who went missing in 1998.
T tel | antenna | maison pont bar gare cimet fam | Son téléphone, 22 h ¦ Her phone, 22:00 | Aucun réseau. Toute la ville est couverte, sauf sous terre et derrière les murs d'une prison. ¦ No signal. The whole city has coverage, except underground and behind prison walls. | Il ne reste que deux endroits sans réseau. ¦ Only two places have no signal.
T pri | badge | prison | Maison d'arrêt, entrées ¦ Jail entry log | Aucune visite, aucun policier ce soir. ¦ No visitors, no police officers tonight. | Elle n'est pas entrée à la prison. ¦ She didn't enter the jail.
T gard | witness! | archives | Le gardien des archives ¦ The archives guard | « Fermé à dix-neuf heures, madame. Il n'y a jamais personne ici. » ¦ "Closed at seven o'clock, ma'am. There's never anybody here." | Elle a son propre badge depuis 1998. Il ne l'a pas vue passer. ¦ She's had her own badge since 1998. He didn't see her go by.
T vois | witness | maison | Son voisin ¦ Her neighbor | « Ses volets sont fermés, et son chat est chez moi. » ¦ "Her shutters are closed, and I have her cat." | Elle n'est pas rentrée. ¦ She didn't go home.
T mor | relative | fam | Madame Morand ¦ Mrs. Morand | « Elle m'appelle chaque année. Ce soir, elle n'a pas appelé. » ¦ "She calls me every year. Tonight, she didn't call." | Elle n'est pas chez les Morand. ¦ She isn't at the Morands'.
T lac | message | | Un message de Lacaze ¦ A text from Lacaze | « Laissez-la chercher encore dix minutes. Mais trouvez-la. » ¦ "Let her look for ten more minutes. But find her." | Lacaze sait ce qu'elle cherche, pas où elle est. ¦ Lacaze knows what she's looking for, not where she is.
end: Au troisième sous-sol, à genoux dans les cartons, elle tenait une photo mal classée depuis vingt-huit ans. Un visage, une date. L'affaire Morand est rouverte. Elle a raté son gâteau. ¦ On the third basement level, on her knees among the boxes, she was holding a photo that had been misfiled for twenty-eight years. A face, a date. The Morand case has been reopened. She missed her cake.

### s406 | 4 | 5 | refuge
Lucas Morand | 9
seen: 14 juin 1998, 18 h, près du Pont des Lavandières. Vélo vert. ¦ June 14, 1998, 18:00, near the Washerwomen's Bridge. Green bike.
story: L'affaire que la commissaire n'a jamais refermée. Aujourd'hui, Lucas aurait trente-sept ans. Rouvrez les cartons : où l'a-t-on emmené ce soir-là ? ¦ The case the superintendent never closed. Today, Lucas would be thirty-seven. Reopen the boxes: where was he taken that evening?
river: 0 .5 .3 .56 .6 .46 1 .52
P refuge | care | .22 .26 | Foyer Sainte-Marthe ¦ St. Martha's Home | Rive nord. Accueille des enfants sans papiers. ¦ North bank. Takes in children with no papers.
P cirque | culture | .52 .22 | Cirque Bellini ¦ Bellini Circus | Rive nord. Parti le 13 juin au matin. ¦ North bank. Left on the morning of June 13.
P gare | station | .82 .26 | Gare du Nord ¦ North Station | Rive nord. En grève tout le mois de juin 1998. ¦ North bank. On strike for all of June 1998.
P oncle | home | .20 .82 | Chez son oncle ¦ His uncle's | Rive sud. Longtemps soupçonné. ¦ South bank. Long suspected.
P carr | parking | .44 .78 | Carrière ¦ Quarry | Rive sud. Fouillée trois fois. ¦ South bank. Searched three times.
P ecole | school | .66 .74 | École Pasteur ¦ Pasteur School | Rive sud. ¦ South bank.
P usine | work | .88 .72 | Usine à gaz ¦ Gasworks | Rive sud. ¦ South bank.
P bar | snack | .56 .92 | Café des Lavandières ¦ Washerwomen's Café | Rive sud. ¦ South bank.
T velo | photo | oncle carr ecole usine bar | La photo mal classée ¦ The misfiled photo | Datée du 14 juin 1998, 19 h 20 : un vélo vert contre un mur de la rive nord. ¦ Dated June 14, 1998, 19:20: a green bike against a wall on the north bank. | À 19 h 20, il était déjà sur la rive nord. ¦ By 19:20 he was already on the north bank.
T cir | ticket | cirque | Autorisation du cirque ¦ Circus permit | Place libérée le 13 juin, à 9 h. ¦ Site vacated on June 13 at 9:00. | Le cirque était parti la veille. ¦ The circus had left the day before.
T gre | web | gare | Journal du 14 juin 1998 ¦ Newspaper, June 14, 1998 | « Quatorzième jour de grève : pas un train au nord. » ¦ "Day fourteen of the strike: no trains in the north." | Aucun train, gare fermée. ¦ No trains, station closed.
T onc | witness! | refuge cirque gare | Le témoin de 1998 ¦ The 1998 witness | « C'est l'oncle. J'ai vu le petit monter dans sa voiture, au sud. » ¦ "It was the uncle. I saw the boy get into his car, on the south side." | La photo est au nord, à la même heure. L'oncle a porté ce soupçon vingt-huit ans. ¦ The photo is on the north bank, at the same hour. The uncle carried that suspicion for twenty-eight years.
T reg | mail | | Registre du foyer, juin 1998 ¦ The home's register, June 1998 | Une page arrachée. ¦ One page torn out. | On ne sait pas ce qu'elle disait, seulement qu'elle manque. ¦ Nobody knows what it said, only that it's missing.
T mere | relative | carr | Madame Morand ¦ Mrs. Morand | « Il avait une peur bleue de la carrière. » ¦ "He was terrified of the quarry." | Lucas n'allait jamais à la carrière. ¦ Lucas never went to the quarry.
end: Tombé à l'eau, sans mémoire, sans nom, Lucas a grandi sous un autre prénom. Il est luthier, à quarante kilomètres. Ce soir, la commissaire a passé un seul appel. À sa mère. ¦ He'd fallen in the river, with no memory and no name, and grew up under a different one. He's a violin maker, forty kilometers away. Tonight, the superintendent made just one call. To his mother.
"""

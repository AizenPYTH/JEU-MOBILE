#!/usr/bin/env python3
"""L'affaire du jour : les 120 défis (la première série ici, la deuxième dans series_2.py), compilés dans CaseLibrary/Resources/Daily/daily.json.

    python3 scripts/daily/gen_daily.py            # écrit le fichier
    python3 scripts/daily/gen_daily.py --blind    # affiche les défis sans leur réponse, pour les résoudre

Ordre : mensonge, chronologie, mensonge, code… La difficulté (1 à 3) suit un motif de 7 jours ; le jeu
trie ensuite chaque semaine du lundi au dimanche, le plus dur à la fin.
"""
import json, random, re, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from series_2 import SERIES

OUT = Path(__file__).resolve().parents[2] / "ScreenshotKit/Sources/CaseLibrary/Resources/Daily/daily.json"

# LE MENSONGE : (titre, qui, déclaration, la pièce qui contredit, les 4 autres, explication)
# une pièce = (genre, source ou heure, texte)
LIES = {1: [
 ("Une soirée tranquille", "Sonia, voisine du dessus", "Hier soir, je suis restée chez moi. Je n'ai pas mis le nez dehors.",
  ("control", "Contrôle de bus · hier, 20 h 42", "Sonia Marec, identité vérifiée. Titre de transport en règle."),
  [("message", "À sa sœur · hier, 19 h 10", "Pas envie de sortir ce soir. Pyjama et série."),
   ("log", "Box internet · hier", "Télévision allumée de 19 h 02 à 23 h 15."),
   ("note", "Voisin d'en face", "Il y avait de la lumière chez elle toute la soirée."),
   ("message", "De sa sœur · hier, 22 h 50", "Bonne nuit, à demain !")],
  "À 20 h 42, Sonia était dans un bus. La télévision et la lumière tournaient sans elle."),
 ("Le dernier morceau", "Théo, seize ans", "Le gâteau ? Je n'y ai pas touché. Je déteste le chocolat.",
  ("message", "De Théo à sa grand-mère · en mars", "Ton fondant au chocolat, c'est le meilleur du monde. J'en ai repris trois fois."),
  [("photo", "Photo · 17 h 05", "Un carton de pâtisserie vide sur la table du salon."),
   ("message", "De sa sœur · 17 h 10", "QUI a fini le gâteau ???"),
   ("message", "De Théo à un copain · 16 h 20", "Je rentre, je meurs de faim."),
   ("note", "Carnet de santé", "Théo : allergique aux noix. Rien d'autre à signaler.")],
  "Théo adore le chocolat : il l'a écrit lui-même à sa grand-mère. La faim et le carton vide, eux, n'accusent personne."),
 ("La perceuse", "Marc, collègue", "Ta perceuse ? Jamais vue. Personne ne me l'a prêtée.",
  ("message", "De Marc · samedi, 18 h 12", "Elle pèse une tonne, la tienne ! Mais les trous sont parfaits."),
  [("photo", "Photo de Marc · samedi", "Une étagère toute neuve, bien droite, au-dessus d'un canapé."),
   ("ticket", "Magasin de bricolage · vendredi", "Chevilles × 20, vis × 20."),
   ("message", "De Marc · jeudi", "Tu t'y connais en étagères, toi ?"),
   ("note", "Liste au bureau", "Outils à rendre avant la fin du mois.")],
  "« La tienne », « les trous » : Marc parlait bien de la perceuse. L'étagère, il aurait pu la poser avec une autre."),
 ("Le week-end à Lyon", "Inès, amie de Paris", "Samedi, j'étais à Lyon toute la journée et toute la soirée. Je suis rentrée à Paris dimanche.",
  ("ticket", "Pharmacie de garde, Paris · samedi, 21 h 30", "Ordonnance remise en main propre à Inès R."),
  [("ticket", "Billet de train", "Paris → Lyon, samedi, départ 7 h 04."),
   ("ticket", "Billet de train", "Lyon → Paris, dimanche, départ 18 h 30."),
   ("photo", "Photo · samedi, 11 h 20", "Inès sur une passerelle, au-dessus du Rhône."),
   ("message", "D'Inès · dimanche, 20 h 45", "Bien rentrée, je suis morte.")],
  "Samedi à 21 h 30, on lui a remis ses médicaments à Paris, en main propre. Un billet de retour, cela ne prouve pas qu'on l'a utilisé."),
 ("En retard", "Karima, en réunion", "Je n'ai pas pu prévenir : à 8 heures, mon téléphone était déjà éteint, plus de batterie.",
  ("call", "Téléphone de Karima · 8 h 12", "Appel sortant vers « Maman ». Durée : 4 min."),
  [("message", "D'une collègue · 8 h 45", "Tu es où ? On a commencé. (non lu)"),
   ("log", "Info trafic · 8 h 05", "Ligne 4 interrompue jusqu'à 8 h 40."),
   ("ticket", "Kiosque de la gare · 8 h 50", "Un café, un journal."),
   ("agenda", "Agenda", "Réunion d'équipe, 8 h 30, salle bleue.")],
  "À 8 h 12, elle appelait sa mère avec ce téléphone. Le retard de la ligne 4, lui, était bien réel."),
 ("Les plantes du voisin", "Hugo, deuxième étage", "Du 1er au 15 août, j'ai arrosé vos plantes tous les jours, sans exception.",
  ("message", "De Hugo à un ami · 9 août", "Je suis chez ma mère à Brest jusqu'à mardi, on se voit après ?"),
  [("photo", "Photo · 5 août", "Les plantes du salon, bien vertes."),
   ("note", "Mot sur la table", "Un verre d'eau chacune, pas plus. Merci Hugo !"),
   ("message", "De Hugo · 1er août", "Clés récupérées, partez tranquilles."),
   ("ticket", "Jardinerie · 3 août", "Un arrosoir, 9,90 €.")],
  "Le 9 août, il était à Brest, et pour plusieurs jours. « Sans exception » ne tient pas."),
 ("Quarante-deux kilomètres", "Damien, sportif", "Dimanche, j'ai couru le marathon. En entier, jusqu'à la ligne d'arrivée.",
  ("log", "Résultats officiels · Damien V.", "Passage à mi-parcours : 2 h 04. Passage au 30e km : aucun. Arrivée : aucune."),
  [("photo", "Photo · dimanche, 8 h 50", "Damien au départ, dossard 4418, pouce levé."),
   ("message", "De Damien · dimanche, 15 h", "J'ai mal partout, je ne sens plus mes jambes."),
   ("ticket", "Pharmacie · dimanche, 14 h 10", "Pansements, crème pour les muscles."),
   ("mail", "Inscription", "Votre dossard est à retirer samedi avant 18 h.")],
  "Il a bien pris le départ, mais il a disparu des relevés avant le 30e kilomètre."),
 ("Première visite", "Clara, invitée", "C'est charmant chez vous ! Je n'étais jamais venue dans cette maison.",
  ("photo", "Album de la maison · il y a trois ans", "Un anniversaire dans ce salon. Au premier rang, Clara souffle les bougies avec les autres."),
  [("message", "De Clara · 18 h 02", "Tu peux me renvoyer l'adresse ?"),
   ("log", "Itinéraire · 19 h 10", "Trajet calculé : 24 min jusqu'à la maison."),
   ("ticket", "Fleuriste · 18 h 40", "Un bouquet, 25 €."),
   ("message", "De l'hôte · 17 h 30", "Hâte de te montrer le jardin !")],
  "Elle est sur la photo, dans ce même salon. On peut redemander une adresse qu'on a oubliée."),
 ("Les lunettes", "Gérard, retraité", "Mes lunettes étaient cassées depuis le matin. Je n'ai donc pas conduit de la journée.",
  ("photo", "Radar automatique · 16 h 20", "La voiture de Gérard. Au volant, Gérard, des lunettes sur le nez."),
  [("ticket", "Opticien · le lendemain", "Un verre à remplacer. Déposé à 10 h."),
   ("message", "À son fils · 9 h 05", "Je me suis assis sur mes lunettes. Quel idiot."),
   ("agenda", "Agenda · 14 h", "Belote chez Raymond (annulé)."),
   ("call", "Téléphone de Gérard · 9 h 30", "Appel vers « Opticien ». Durée : 2 min.")],
  "Le radar l'a photographié au volant. Il avait sans doute une vieille paire de rechange."),
 ("Du début à la fin", "Lina, étudiante", "Vendredi, j'ai vu tout le concert, de la première à la dernière chanson.",
  ("message", "De Lina · vendredi, 21 h 47", "Je suis en bas de chez toi, ouvre !"),
  [("ticket", "Programme de la salle", "Vendredi : ouverture à 19 h. Concert de 20 h à 22 h 30, sans entracte."),
   ("photo", "Photo de Lina · vendredi, 19 h 40", "L'affiche du concert, à l'entrée."),
   ("ticket", "Vestiaire · vendredi, 19 h 45", "Un manteau, jeton 212."),
   ("message", "D'une amie · vendredi, 23 h 10", "Alors, c'était bien ?")],
  "À 21 h 47, le concert durait encore quarante minutes, et Lina était devant chez quelqu'un."),
 ("Les deux frères", "Bruno, l'aîné", "Mon frère ? On ne s'est pas parlé depuis dix ans.",
  ("call", "Relevé de la ligne de Bruno · mardi dernier", "Appel vers « Alain (mon frère) ». Durée : 18 min."),
  [("photo", "Photo · été 2009", "Bruno et Alain sur un bateau, bras dessus, bras dessous."),
   ("mail", "Carte de vœux · janvier", "Pour Alain. Retour à l'expéditeur : adresse inconnue."),
   ("message", "De leur mère · en mars", "Appelle ton frère, je t'en supplie."),
   ("note", "Notaire", "La maison revient à mes deux fils, à parts égales.")],
  "Dix-huit minutes au téléphone, mardi. Les vœux renvoyés et la mère inquiète collent, eux, avec une vraie brouille."),
 ("Une semaine en Bretagne", "Fabrice, au bureau", "Des vacances pourries. Il a plu du matin au soir, tous les jours. On n'a pas vu le soleil.",
  ("ticket", "Pharmacie de Roscoff · mercredi", "Crème apaisante. Conseil : éviter le soleil trois jours, coup de soleil important."),
  [("photo", "Photo · dimanche", "Toute la famille en ciré jaune, sous un auvent."),
   ("ticket", "Magasin de jouets · mardi", "Un puzzle de 1 000 pièces."),
   ("message", "De Fabrice · lundi", "Vivement la rentrée, je te jure."),
   ("mail", "Location", "Gîte du samedi 8 au samedi 15. Bon séjour !")],
  "On n'attrape pas un coup de soleil important sous la pluie."),
 ("L'ordinateur de Samuel", "Julie, colocataire", "Je n'ai pas ouvert son ordinateur. Je ne connais même pas le code.",
  ("message", "De Julie à Samuel · le mois dernier", "Ton code marche, merci ! J'ai imprimé mes billets."),
  [("log", "Ordinateur de Samuel · 14 h 02", "Session ouverte."),
   ("agenda", "Agenda de Julie", "15 h : entretien."),
   ("message", "De Samuel · 18 h 30", "Quelqu'un a touché à mes fichiers."),
   ("photo", "Photo du bureau", "L'ordinateur fermé, une tasse posée dessus.")],
  "Elle s'en est servie le mois dernier : elle connaît le code. Rien ne dit en revanche qui a ouvert la session à 14 h 02."),
], 2: [
 ("Avis de passage", "Éric, livreur", "Au 12, rue des Lilas ? Je suis monté au quatrième étage, j'ai sonné, et personne n'a répondu.",
  ("mail", "Annonce immobilière", "12, rue des Lilas. Petit immeuble de trois étages, calme, sans ascenseur."),
  [("note", "Avis de passage · 11 h 20", "Vous étiez absent. Colis à retirer demain."),
   ("photo", "Caméra de la rue · 11 h 18", "Un fourgon garé en double file devant le 12."),
   ("log", "Tournée du jour", "31 colis, 6 avis de passage."),
   ("message", "D'un collègue · 11 h 05", "Tu en es où ? On est en retard.")],
  "Il n'y a que trois étages : il n'a pas pu monter au quatrième. Le fourgon, lui, était bien là."),
 ("Sur le balcon", "Odile, face au port", "Le soir du 14 juillet, j'ai regardé le feu d'artifice du port depuis mon balcon. Magnifique.",
  ("note", "Affiche de la mairie · 14 juillet, 18 h", "En raison du vent, le feu d'artifice du port est reporté à demain soir."),
  [("mail", "Programme des fêtes · juin", "14 juillet : bal à 21 h, feu d'artifice du port à 23 h."),
   ("photo", "Photo · au printemps", "La vue du balcon d'Odile : tout le port, sans rien devant."),
   ("message", "D'Odile · 12 juillet", "Venez chez moi, on voit tout !"),
   ("ticket", "Supérette · 14 juillet, 17 h", "Limonade, gobelets, une nappe en papier.")],
  "Ce soir-là, il n'y a pas eu de feu d'artifice : il a été reporté au 15. Le programme de juin ne le savait pas encore."),
 ("Une seule clé", "Madame Roy, propriétaire", "Personne d'autre ne peut entrer chez moi. Il n'existe qu'une clé, et elle ne quitte pas mon sac.",
  ("ticket", "Cordonnier · 3 mars", "Au nom de Roy : deux doubles de clé, 14 €."),
  [("message", "À une amie · en mai", "Non, je ne laisse ma clé à personne, même pour les plantes."),
   ("photo", "Photo", "Un sac ouvert : un porte-monnaie, un mouchoir, une clé."),
   ("message", "De son fils · 18 h 15", "Je suis devant ta porte, tu rentres quand ?"),
   ("mail", "Assurance", "Pensez à changer votre serrure tous les dix ans.")],
  "Elle a fait faire deux doubles en mars : il y a donc trois clés. Son fils, justement, n'en avait pas."),
 ("Un chat d'appartement", "Monsieur Petit, voisin", "Moustache n'a pas pu entrer chez vous. Il est gris, il est vieux, et il ne sort jamais.",
  ("note", "Vétérinaire · la semaine dernière", "Moustache : une tique retirée, une griffure faite par un autre chat."),
  [("photo", "Photo", "Un chat gris derrière une vitre, au troisième étage."),
   ("note", "Affichette du hall", "Un chat roux se promène sur les toits. À qui est-il ?"),
   ("ticket", "Animalerie", "Litière, 10 kg. Croquettes pour chat âgé."),
   ("message", "De Monsieur Petit", "Il dort dix-huit heures par jour, vous savez.")],
  "Une tique et une bagarre : Moustache sort. Le chat des toits est roux, ce n'est pas lui."),
 ("Le vieux carnet", "Édouard, né en 1974", "Ce carnet date de 1994. Je l'ai acheté à vingt ans et je l'ai rempli cette année-là.",
  ("photo", "Photo du dos du carnet", "L'étiquette d'origine, un peu jaunie : 3,50 €."),
  [("note", "Première page", "Lundi 3 octobre 1994. Il pleut, j'ai vingt ans."),
   ("photo", "Photo · 1994", "Édouard sur un banc, un carnet à la main."),
   ("note", "Dernière page", "Je relirai tout cela quand je serai vieux."),
   ("log", "Carte d'identité", "Édouard M., né le 2 mars 1974.")],
  "En 1994, on payait en francs. Un carnet étiqueté en euros a été vendu en 2002 au plus tôt."),
 ("Mercredi, 15 heures", "Sami, trente ans", "Mercredi à 15 heures, j'étais dans le fauteuil de mon dentiste, le docteur Vidal.",
  ("call", "Répondeur du docteur Vidal", "Le cabinet est ouvert les lundi, mardi, jeudi et vendredi. Fermé le mercredi."),
  [("agenda", "Agenda de Sami", "Mercredi, 15 h : dentiste !!"),
   ("message", "De sa sœur · mercredi, 12 h", "Courage pour ta dent."),
   ("ticket", "Tramway · mercredi, 14 h 20", "Un trajet, zone 1."),
   ("mail", "Docteur Vidal · en janvier", "Pensez à votre contrôle annuel.")],
  "Le cabinet ferme le mercredi. L'agenda et sa sœur répètent seulement ce que Sami a raconté."),
 ("Seul à Rome", "Noé, voyageur", "J'étais seul à Rome. Toutes les photos, c'est moi qui les ai prises, à la main, sans rien demander à personne.",
  ("photo", "Photo 14", "Noé de dos, les deux mains dans les poches, au milieu d'une place."),
  [("photo", "Photo 9", "Une vitrine. Dans le reflet, Noé, son téléphone à la main."),
   ("mail", "Hôtel", "Chambre simple, trois nuits, un petit déjeuner par jour."),
   ("ticket", "Billet d'avion", "Paris → Rome, un passager."),
   ("photo", "Photo 11", "Une glace à moitié fondue, tenue à bout de bras.")],
  "On ne se photographie pas de dos, les mains dans les poches. Quelqu'un tenait l'appareil."),
 ("La maison du bout", "Monsieur Brun, propriétaire", "La maison est vide depuis janvier. Personne n'y habite, je vous le garantis.",
  ("log", "Compteur d'eau de la maison", "Janvier : 0 m³. Février : 0 m³. Mars : 11 m³. Avril : 12 m³."),
  [("photo", "Photo depuis la route · avril", "Les volets sont fermés, l'herbe est haute."),
   ("mail", "Agence · avril", "Toujours aucune visite pour votre maison."),
   ("note", "Panneau", "À VENDRE. Belle maison, travaux à prévoir."),
   ("mail", "Assurance · janvier", "Contrat maintenu pour un logement inoccupé.")],
  "Onze puis douze mètres cubes d'eau : depuis mars, quelqu'un vit dans cette maison."),
], 3: [
 ("Le départ", "Vincent, locataire", "J'ai garé ma voiture la veille à 19 heures et je n'y ai plus touché avant de partir, à 6 heures.",
  ("photo", "Photo du parking · 5 h 50", "Toutes les voitures sont couvertes de neige. Celle de Vincent n'a pas un flocon, et le sol est blanc sous elle."),
  [("log", "Météo de la nuit", "Neige de 22 h à 3 h. Ensuite, ciel clair."),
   ("message", "De Vincent · la veille, 21 h", "Je me couche, je pars tôt demain."),
   ("ticket", "Station-service · la veille, 18 h 40", "Un plein."),
   ("log", "Badge du bureau · 6 h 40", "Entrée : Vincent T.")],
  "Garée depuis 19 heures, sa voiture serait couverte de neige et le sol serait sec dessous. Elle est revenue après 3 heures."),
 ("Coup de fil à Mamie", "Alice, noctambule", "J'ai appelé Mamie dans la nuit du 28 au 29 mars. Il était exactement 2 h 30, j'ai regardé l'horloge de mon téléphone.",
  ("note", "Rappel de la mairie", "Nuit du 28 au 29 mars : passage à l'heure d'été. À 2 h, il est aussitôt 3 h."),
  [("ticket", "Taxi · 29 mars", "Course terminée à 1 h 50."),
   ("call", "Téléphone de Mamie", "Un appel d'Alice dans la nuit. Durée : 6 min."),
   ("message", "De Mamie · 29 mars, 9 h", "Tu m'as fait peur, à appeler en pleine nuit !"),
   ("photo", "Photo d'Alice · 28 mars, 23 h", "Une piste de danse, des guirlandes.")],
  "Cette nuit-là, 2 h 30 n'a jamais existé : les téléphones sont passés de 1 h 59 à 3 h."),
 ("L'appel de Montréal", "Thomas, à Paris", "Camille m'a appelé de Montréal à midi, heure de là-bas. Je n'ai pas répondu : il était minuit passé ici, je dormais.",
  ("note", "Pense-bête sur le frigo", "Camille est à Montréal ! 6 heures de moins qu'ici."),
  [("call", "Téléphone de Thomas", "Un appel manqué de Camille, le jour de son arrivée."),
   ("message", "De Camille", "Je t'appelle à midi, heure d'ici."),
   ("ticket", "Billet d'avion", "Paris → Montréal, un passager : Camille D."),
   ("message", "De Thomas · le lendemain", "Désolé, je dormais !")],
  "Midi à Montréal, c'est 18 heures à Paris. Bien tôt pour dormir."),
 ("Une nuit claire", "Gaspard, campeur", "Dans la nuit du 14, j'ai tout vu depuis ma tente. Pas de lampe, pas besoin : c'était la pleine lune.",
  ("agenda", "Calendrier du camping", "Le 14 : nouvelle lune. Le 29 : pleine lune."),
  [("log", "Météo · nuit du 14", "Ciel dégagé, aucun nuage, 16 degrés."),
   ("message", "De Gaspard · le 14, 23 h", "Quelle nuit, on voit toutes les étoiles !"),
   ("photo", "Photo · le 14, 20 h", "La tente de Gaspard, tournée vers le lac."),
   ("ticket", "Accueil du camping", "Emplacement 7, du 12 au 16.")],
  "À la nouvelle lune, la lune ne se voit pas : il faisait nuit noire. C'est d'ailleurs pour cela qu'on voyait toutes les étoiles."),
 ("Deux heures de violon", "Hélène, musicienne", "Le 7 au soir, je répétais chez moi, sur mon violon. Les voisins vous le diront.",
  ("ticket", "Atelier du luthier", "Un violon au nom d'Hélène. Déposé le 6, repris le 9. Pas d'instrument de prêt."),
  [("note", "Voisine du dessous · le 7", "On a entendu du violon de 20 h à 22 h, comme tous les soirs."),
   ("agenda", "Agenda d'Hélène", "Le 12 : concert. Répéter !!"),
   ("message", "D'Hélène · le 5", "Une corde a lâché, et le chevalet bouge."),
   ("log", "Enceinte du salon · le 7", "Allumée de 19 h 58 à 22 h 01.")],
  "Le 7, son violon était chez le luthier. Les voisins ont entendu un enregistrement, joué sur l'enceinte."),
 ("Les fleurs", "Denis, amoureux", "Ces fleurs, je les ai achetées moi-même au marché de la place, lundi 9 mars au matin.",
  ("note", "Panneau de la place", "Marché tous les mardis, jeudis et samedis, de 8 h à 13 h."),
  [("message", "De Denis · 9 mars, 8 h", "J'ai une surprise pour toi ce soir."),
   ("photo", "Photo · 9 mars, 19 h", "Un bouquet de tulipes, encore dans son papier."),
   ("agenda", "Agenda de Denis · 9 mars", "Un an ensemble !"),
   ("ticket", "Tramway · 9 mars, 8 h 20", "Arrêt « Place du marché ».")],
  "Mardi, jeudi, samedi : le lundi, il n'y a pas de marché. Son tramway s'arrête bien là, mais la place était vide."),
 ("Un verre d'eau", "Suzanne, propriétaire du chalet", "J'ai laissé ce verre d'eau en partant, à 14 heures. Personne n'est entré avant mon retour, à 20 heures : j'ai la seule clé.",
  ("photo", "Photo du salon · 19 h 30, par la fenêtre", "Sur la table, un verre d'eau avec deux glaçons bien carrés."),
  [("log", "Météo · l'après-midi", "Grand soleil, 31 degrés."),
   ("ticket", "Péage · 14 h 25", "Voiture de Suzanne, sens montagne → ville."),
   ("message", "De Suzanne · 19 h 40", "Encore vingt minutes de route."),
   ("note", "Serrurier", "Serrure du chalet : une clé, sans double.")],
  "Par 31 degrés, des glaçons ne durent pas cinq heures. Quelqu'un s'est servi à boire peu avant 19 h 30."),
 ("Vue sur mer", "Régine, voyageuse", "J'étais assise à gauche, dans le sens de la marche. De Port-Blanc à Cap-Rouge, j'ai eu la mer à ma fenêtre.",
  ("photo", "Carte de la ligne", "Port-Blanc est à gauche, Cap-Rouge à droite. La mer est dessinée juste en dessous de la voie."),
  [("ticket", "Billet de train", "Port-Blanc → Cap-Rouge. Voiture 3, place 41."),
   ("log", "Plan de la voiture 3", "Places impaires : côté fenêtre."),
   ("message", "De Régine · 10 h 15", "Le train vient de partir, il est presque vide."),
   ("mail", "Brochure", "La plus belle ligne du pays : la mer sur tout le trajet.")],
  "En allant de gauche à droite sur la carte, la mer du dessous se trouve à main droite. À gauche, elle a vu les collines."),
 ("Neuf heures pile", "Tom, devant son miroir", "Regardez mon selfie dans le miroir : l'horloge du couloir marque 9 heures. J'étais donc chez moi à 9 heures.",
  ("photo", "Le selfie", "Pris dans le miroir, les lettres du tee-shirt sont à l'envers. Dans le reflet, la petite aiguille est à gauche, la grande tout en haut."),
  [("message", "De Tom · 9 h 05", "Je suis à la maison, tranquille."),
   ("log", "Horloge du couloir", "Achetée en 2019. Toujours à l'heure."),
   ("photo", "Photo du couloir", "Une horloge ronde à aiguilles, sans chiffres."),
   ("agenda", "Agenda de Tom", "11 h : rendez-vous à la banque.")],
  "Un miroir inverse la gauche et la droite. En vrai, la petite aiguille était à droite : il était 3 heures, pas 9."),
]}

# LA CHRONOLOGIE : (titre, contexte, 5 pièces dans l'ordre, 4 raisons : pourquoi chacune suit la précédente)
ORDERS = {1: [
 ("Le parapluie rouge", "La journée de Léa, en désordre.",
  [("message", "De Léa", "Je file ! Je prends le parapluie rouge, on ne sait jamais."),
   ("photo", "Photo de Léa", "Un wagon. Le parapluie rouge est posé sur le siège d'à côté."),
   ("message", "De Léa", "Oh non, je l'ai laissé dans le train !"),
   ("mail", "Objets trouvés", "Un parapluie rouge vous attend au guichet."),
   ("message", "De Léa", "Récupéré. Et il pleut, parfait.")],
  ["Elle le prend avant de monter dans le train.", "Il est encore à côté d'elle sur la photo : elle ne l'a pas encore perdu.", "Le guichet répond après l'oubli.", "Elle le récupère après le mail."]),
 ("Huit bougies", "L'anniversaire de Sam.",
  [("note", "Liste", "À acheter : des bougies ! Huit."),
   ("ticket", "Supérette", "Bougies × 8."),
   ("photo", "Photo", "Un gâteau entier, huit petites flammes."),
   ("photo", "Photo", "Le même gâteau, entier. Huit filets de fumée."),
   ("message", "Du père de Sam", "Il reste deux parts, passe demain.")],
  ["On fait la liste avant les courses.", "Il faut avoir les bougies pour les allumer.", "Les flammes d'abord, la fumée ensuite.", "On coupe les parts une fois les bougies soufflées."]),
 ("Nouvelle adresse", "Le déménagement d'Amir.",
  [("message", "D'Amir", "Si tu entends parler d'un appartement à louer, je cherche toujours."),
   ("mail", "Agence", "Votre dossier est accepté. Remise des clés samedi."),
   ("photo", "Photo", "Un salon vide. Des cartons fermés jusqu'au plafond."),
   ("photo", "Photo", "Le même salon. Une étagère montée, la moitié des cartons ouverts."),
   ("message", "D'Amir", "Dernier carton vidé ! Vous venez vendredi ?")],
  ["Il cherche, puis il trouve.", "Il lui faut les clés pour apporter ses cartons.", "Les cartons sont tous fermés, puis à moitié ouverts.", "Le dernier carton vient à la fin."]),
 ("Un drôle de bruit", "La voiture de Christine.",
  [("message", "De Christine", "Elle fait un drôle de bruit. Je la dépose au garage demain."),
   ("mail", "Garage", "Devis : courroie à remplacer. Nous attendons votre accord."),
   ("message", "De Christine au garage", "C'est d'accord, allez-y."),
   ("ticket", "Garage", "Facture : courroie remplacée. Payé."),
   ("message", "De Christine", "Plus un bruit ! Je rentre avec.")],
  ["Le garage examine la voiture après son dépôt.", "Elle donne son accord après le devis.", "Le garage attendait cet accord pour réparer.", "Elle repart avec une fois la réparation payée."]),
 ("Avis de recherche", "Le quartier cherche Caramel, un chat roux.",
  [("note", "Affiche", "Perdu hier : Caramel, chat roux, très peureux."),
   ("message", "D'un voisin", "J'ai vu votre affiche. Il y a un chat roux sous ma terrasse."),
   ("message", "De sa maîtresse", "C'est lui, j'en suis sûre ! J'arrive avec la caisse."),
   ("photo", "Photo", "Un chat roux, l'air furieux, dans une caisse de transport."),
   ("message", "De sa maîtresse", "Il dort sur mon lit. Vous pouvez enlever les affiches.")],
  ["Le voisin a vu l'affiche.", "Elle répond au voisin.", "Elle apporte la caisse avant d'y mettre le chat.", "La caisse d'abord, le lit ensuite."]),
 ("Une lettre pour Claire", "Une histoire de courrier.",
  [("note", "Brouillon", "Chère Claire. (barré) Claire, (barré) Ma chère Claire,"),
   ("photo", "Photo", "Une enveloppe fermée au nom de Claire. Timbre neuf, sans cachet."),
   ("photo", "Photo", "La même enveloppe, avec le cachet de la poste."),
   ("message", "De Claire", "Je viens de lire ta lettre. Trois fois."),
   ("message", "De Claire", "Je t'ai répondu par lettre, moi aussi. Guette ta boîte.")],
  ["On écrit la lettre avant de fermer l'enveloppe.", "Le cachet vient après l'envoi.", "Claire la lit après sa livraison.", "Elle répond après l'avoir lue."]),
], 2: [
 ("Le bonhomme du jardin", "Trois jours d'hiver.",
  [("photo", "Photo", "La pelouse est verte. Les premiers flocons tombent."),
   ("photo", "Photo", "Un bonhomme de neige tout droit : carotte, écharpe bleue."),
   ("message", "De la voisine", "On lui a pris son écharpe ! Sinon il tient encore bien droit."),
   ("photo", "Photo", "Le bonhomme penche. La carotte pointe vers le sol."),
   ("photo", "Photo", "Une flaque. Une carotte dans l'herbe.")],
  ["Il faut de la neige pour faire un bonhomme.", "Il avait son écharpe, puis on la lui a prise.", "Il tenait encore droit quand la voisine a écrit.", "Il penche, puis il fond."]),
 ("Le poignet d'Hugo", "Un mauvais dimanche, et la suite.",
  [("photo", "Photo", "Dimanche, sur le terrain. Hugo court après un ballon, les deux bras aussi bronzés l'un que l'autre."),
   ("note", "Radio", "Poignet gauche : fracture. Plâtre à poser."),
   ("photo", "Photo", "Hugo et son plâtre, tout blanc."),
   ("photo", "Photo", "Le plâtre, couvert de signatures."),
   ("photo", "Photo", "Deux poignets côte à côte. Le gauche est bien plus pâle.")],
  ["Ses deux bras sont encore pareils : il n'a pas encore eu de plâtre.", "La radio décide du plâtre.", "Le plâtre est blanc avant d'être signé.", "Le poignet a pâli sous le plâtre."]),
 ("Le roman d'Anna", "Un livre qui passe de main en main.",
  [("note", "Première page du livre", "Pour Anna, bon voyage. Ne lis pas la fin !"),
   ("message", "D'Anna", "Page 40. Je parie sur le notaire."),
   ("message", "D'Anna", "Le notaire est mort. J'avais tout faux."),
   ("message", "D'Anna", "C'était la sœur ! Je te le prête, tu vas adorer."),
   ("message", "De Malik", "Je te le rends demain. J'ai fait une tache page 12, pardon.")],
  ["On le lui offre avant qu'elle le lise.", "Elle parie sur le notaire, puis il meurt.", "Elle connaît la fin après s'être trompée.", "Malik le rend après qu'elle l'a prêté."]),
 ("Marée montante", "Un après-midi à la plage.",
  [("message", "De Jade", "On pose les serviettes, la mer est tout au loin."),
   ("photo", "Photo", "Un château de sable terminé. La mer est loin derrière."),
   ("photo", "Photo", "L'eau remplit les douves du château."),
   ("photo", "Photo", "Plus de château. Une vague attrape le coin d'une serviette."),
   ("message", "De Jade", "Tout est trempé. On sèche sur la digue.")],
  ["Ils arrivent avant de bâtir.", "La mer est loin, puis elle touche le château.", "Le château tient encore, puis il a disparu.", "Les serviettes sont mouillées avant de sécher."]),
 ("Les clés de Madame Klein", "Une semaine d'absence.",
  [("message", "De Madame Klein", "Je vous ai glissé mes clés. Je pars ce soir, merci pour les plantes !"),
   ("message", "Du voisin", "Les plantes vont bien. Mais le robinet goutte."),
   ("message", "De Madame Klein", "Zut. Faites venir un plombier, je vous rembourse."),
   ("ticket", "Plombier", "Un joint remplacé. 60 €, réglé par le voisin."),
   ("message", "De Madame Klein", "Je suis rentrée. Plus une goutte ! Voici vos 60 €.")],
  ["Le voisin entre avec les clés.", "Elle répond pour le robinet.", "Le plombier vient à sa demande.", "Elle rembourse après la facture."]),
], 3: [
 ("Le salon bleu", "Cinq photos du même salon, sans date.",
  [("photo", "Photo", "Quatre murs blancs. Une échelle, des pots de peinture fermés."),
   ("photo", "Photo", "Trois murs bleus, un mur blanc. L'échelle est au milieu."),
   ("photo", "Photo", "Quatre murs bleus et nus. L'échelle est contre la porte."),
   ("photo", "Photo", "Un tableau au mur bleu. Un canapé neuf, encore sous plastique."),
   ("photo", "Photo", "Le tableau, le canapé. Sur le canapé, une tache et un enfant qui regarde ailleurs.")],
  ["Les pots sont fermés : rien n'est encore peint.", "Trois murs, puis quatre.", "Les murs étaient nus, puis on a accroché le tableau.", "Il fallait retirer le plastique pour tacher le canapé."]),
 ("Le relevé déchiré", "Cinq lignes d'un relevé de compte. Chaque ligne donne le solde après l'opération.",
  [("ticket", "Virement reçu", "+ 50 €. Solde : 150 €."),
   ("ticket", "Courses", "− 38 €. Solde : 112 €."),
   ("ticket", "Essence", "− 62 €. Solde : 50 €."),
   ("ticket", "Remboursement", "+ 25 €. Solde : 75 €."),
   ("ticket", "Cinéma", "− 11 €. Solde : 64 €.")],
  ["150 − 38 = 112.", "112 − 62 = 50.", "50 + 25 = 75.", "75 − 11 = 64."]),
 ("Les cheveux de Clara", "Une longue année, cinq moments. Et un seul passage chez la coiffeuse pour couper.",
  [("photo", "Photo · au mariage de Jo", "Clara, longs cheveux bruns jusqu'à la taille. « Jamais coupés de ma vie », dit la légende."),
   ("message", "De Clara", "C'est décidé. Demain, je coupe tout."),
   ("photo", "Photo", "Clara, cheveux très courts, bruns."),
   ("photo", "Photo", "Clara, cheveux très courts, tout blonds."),
   ("photo", "Photo", "Clara, cheveux aux épaules, blonds, avec des racines brunes.")],
  ["Ils n'avaient encore jamais été coupés.", "Elle l'annonce, puis elle le fait.", "Bruns juste après la coupe, blonds ensuite.", "Une seule coupe : ils n'ont fait que repousser, et le brun aussi."]),
 ("La bougie du refuge", "Une seule nuit au refuge, du soir au matin. Cinq photos de la même table.",
  [("photo", "Photo", "Une bougie neuve, éteinte. Des sacs à dos encore fermés."),
   ("photo", "Photo", "La bougie, presque entière, brûle. On distribue les cartes."),
   ("photo", "Photo", "La bougie, à moitié consumée, brûle. Il ne reste que deux joueurs."),
   ("photo", "Photo", "La bougie, à moitié consumée, éteinte. Un filet de fumée. La fenêtre est noire."),
   ("photo", "Photo", "La bougie, à moitié consumée, éteinte. Du soleil sur les cartes.")],
  ["Elle est neuve, puis elle a commencé à brûler.", "On distribue, puis on élimine des joueurs. La bougie a baissé.", "Même hauteur : on vient de la souffler.", "La fumée d'abord ; le jour ensuite."]),
]}

# LE CODE : (titre, contexte, 3 indices, code, explication)
CODES = {1: [
 ("Le vélo de Jules", "Un antivol à quatre chiffres.",
  [("note", "Pense-bête de Jules", "Antivol : l'année de naissance de Mamie."),
   ("message", "De Jules · 12 janvier 2026", "Joyeux anniversaire Mamie !"),
   ("photo", "Photo du même jour", "Un gâteau. Dessus, en sucre : 80 ANS.")],
  "1946", "Mamie a eu 80 ans en janvier 2026 : elle est née en 1946."),
 ("La valise de Nora", "Une valise oubliée, un code à quatre chiffres.",
  [("note", "Dans la poche avant", "Code : ma rue, puis ma porte."),
   ("mail", "Enveloppe", "Nora Petit, 27, rue du Port"),
   ("log", "Interphone du 27", "PETIT N. : porte 41")],
  "2741", "La rue d'abord, 27. La porte ensuite, 41."),
 ("Le téléphone de Paul", "Un écran verrouillé.",
  [("message", "De Paul", "Mon code ? L'heure exacte où je suis devenu papa."),
   ("note", "Faire-part", "Alma est née ce matin, à sept heures et quart."),
   ("message", "De Paul", "Quatre chiffres. Si l'heure est petite, je mets un zéro devant.")],
  "0715", "Sept heures et quart, avec un zéro devant : 07 15."),
 ("Le cadenas de Léon", "Un petit cadenas, sur une boîte à lettres d'amour.",
  [("note", "Sous le couvercle", "Le code, c'est notre rencontre : le jour, puis le mois."),
   ("message", "De Léon", "Dire qu'on s'est connus la veille de la Saint-Valentin…"),
   ("agenda", "Calendrier", "14 février : Saint-Valentin.")],
  "1302", "La veille du 14 février, c'est le 13 février : 13 02."),
 ("Le coffre de Rose", "Un coffre, et une tante qui n'a plus de mémoire.",
  [("note", "Sur le coffre", "Quatre fois le même chiffre, c'est plus simple."),
   ("message", "De Rose", "Mon chiffre porte-bonheur ? Le nombre de mes enfants, pardi."),
   ("photo", "Photo de famille", "« Mes enfants : Luc, Marie, Jean, Anne, Paul et Lise. »")],
  "6666", "Rose a six enfants : quatre fois le chiffre 6."),
 ("Le casier de Mehdi", "Un vestiaire, un casier fermé.",
  [("message", "De Mehdi", "Mon code, c'est mon numéro de maillot, deux fois de suite."),
   ("photo", "Photo de l'an dernier", "Mehdi, maillot 32."),
   ("message", "De Mehdi · cette saison", "Ils m'ont changé de numéro, alors j'ai changé de code. J'ai juste inversé les deux chiffres.")],
  "2323", "L'an dernier, 32. Cette saison, l'inverse : 23. Deux fois de suite, 23 23."),
 ("Le portail", "Une vieille maison, un portail à code.",
  [("note", "Mot du gardien", "Le code du portail, c'est l'année gravée sur la maison."),
   ("photo", "Photo de la façade", "Au-dessus de la porte, dans la pierre : MCMVIII."),
   ("note", "Cahier d'école", "M = 1000, CM = 900, V = 5, I = 1.")],
  "1908", "1000 + 900 + 5 + 1 + 1 + 1 = 1908."),
], 2: [
 ("Les trois chats", "Le journal intime de Sarah, avec un cadenas.",
  [("note", "Au dos du journal", "L'âge de mes trois chats, du plus vieux au plus jeune."),
   ("message", "De Sarah", "Filou a douze ans. Quatre de plus que Nino."),
   ("message", "De Sarah", "Zoé est encore un bébé : cinq ans de moins que Nino.")],
  "1283", "Filou a 12 ans, Nino 8, Zoé 3 : 12, 8, 3."),
 ("La montre de Papi", "Une boîte à souvenirs fermée par un code.",
  [("note", "Sur la boîte", "Le code, c'est l'heure où la montre de Papi s'est arrêtée."),
   ("photo", "La montre", "La grande aiguille est sur le 8. La petite est entre le 4 et le 5."),
   ("message", "De Papi", "Elle s'est arrêtée un après-midi. Et chez nous, on dit « quatorze heures », pas « deux heures ».")],
  "1640", "La montre marque 4 h 40. L'après-midi, cela fait 16 h 40."),
 ("Deux places de théâtre", "Un téléphone, et un couple qui aime le théâtre.",
  [("message", "De Lou", "Mon code : ta rangée, puis ton siège. Deux chiffres chacun, et la rangée A, c'est 01."),
   ("ticket", "Billet de Lou", "Rangée H, siège 17."),
   ("message", "De Lou", "Quelle soirée ! Tu étais juste derrière moi, une rangée plus loin, même numéro de siège.")],
  "0917", "La rangée après H, c'est I, la neuvième lettre : 09. Même siège : 17."),
 ("Deux livres", "Le téléphone d'une grande lectrice.",
  [("note", "Marque-page", "Mon code : ce que m'ont coûté mes deux livres préférés, ensemble. Sans la virgule."),
   ("ticket", "Librairie", "Le roman : 12,50 €"),
   ("ticket", "Librairie", "La bande dessinée : 9,90 €")],
  "2240", "12,50 + 9,90 = 22,40. Sans la virgule : 2240."),
], 3: [
 ("Le nom du chien", "Le téléphone d'Adèle.",
  [("message", "D'Adèle", "Mon code, c'est le nom de mon chien. Quatre lettres, tapées sur les touches."),
   ("photo", "Photo", "Un chien blanc, le nez levé. Légende : « Elle porte le nom de ce qu'elle regarde toutes les nuits, là-haut. La seule, la ronde. »"),
   ("log", "Vieux clavier", "2 ABC · 3 DEF · 4 GHI · 5 JKL · 6 MNO · 7 PQRS · 8 TUV · 9 WXYZ")],
  "5863", "La chienne s'appelle Lune : L = 5, U = 8, N = 6, E = 3."),
 ("Le coffre du professeur", "Il enseignait les mathématiques.",
  [("note", "Première feuille", "Quatre chiffres qui se suivent, du plus petit au plus grand."),
   ("note", "Deuxième feuille", "Leur somme fait 22."),
   ("note", "Troisième feuille", "Trop facile. J'ai donc échangé le premier et le dernier.")],
  "7564", "4 + 5 + 6 + 7 = 22. On échange le 4 et le 7 : 7564."),
 ("Dernier vendredi", "Un billet de concert, un téléphone verrouillé.",
  [("note", "Post-it", "Code : la date du concert. Le jour, puis le mois."),
   ("message", "De Yasmine", "On se retrouve au concert, le dernier vendredi d'octobre !"),
   ("agenda", "Calendrier", "1er octobre : jeudi.")],
  "3010", "Si le 1er octobre est un jeudi, les vendredis tombent le 2, 9, 16, 23 et 30. Le dernier : 30 10."),
 ("Le double", "Une sœur, un frère, une énigme.",
  [("note", "Énigme de Maud", "Mon code, c'est l'année où j'ai eu pile le double de l'âge de mon frère."),
   ("log", "Livret de famille", "Maud, née le 1er janvier 1990."),
   ("log", "Livret de famille", "Oscar, né le 1er janvier 1997.")],
  "2004", "Ils ont sept ans d'écart : elle avait le double quand il a eu 7 ans et elle 14, en 2004."),
]}

FORMATS = ["lie", "order", "lie", "code"]
LEVELS = [1, 2, 3, 1, 2, 1, 3]


def check_codes():
    """The codes that arithmetic can prove, recomputed."""
    solo = lambda it: (lambda l: l[0] if len(l) == 1 else None)(list(it))
    import datetime as d
    roman = lambda s: sum(v if i + 1 == len(s) or v >= w else -v for i, (v, w) in enumerate(zip([dict(M=1000, C=100, V=5, I=1)[c] for c in s], [dict(M=1000, C=100, V=5, I=1)[c] for c in s][1:] + [0])))
    keys = {c: str(k) for k, g in {2: "ABC", 3: "DEF", 4: "GHI", 5: "JKL", 6: "MNO", 7: "PQRS", 8: "TUV", 9: "WXYZ"}.items() for c in g}
    run = solo(a for a in range(0, 7) if a + a + 1 + a + 2 + a + 3 == 22)
    fri = [x for x in range(1, 32) if d.date(2026, 10, x).weekday() == 4][-1]
    assert d.date(2026, 10, 1).weekday() == 3 and d.date(2026, 3, 9).weekday() == 0 and d.date(1994, 10, 3).weekday() == 0
    double = solo(y for y in range(1997, 2100) if y - 1990 == 2 * (y - 1997) and y > 1997)
    want = {"Le vélo de Jules": str(2026 - 80), "Le portail": str(roman("MCMVIII")), "Les trois chats": f"{12}{12 - 4}{12 - 4 - 5}",
            "Deux livres": f"{1250 + 990}", "Le nom du chien": "".join(keys[c] for c in "LUNE"),
            "Le coffre du professeur": f"{run + 3}{run + 1}{run + 2}{run}", "Dernier vendredi": f"{fri}10", "Le double": str(double),
            "Deux places de théâtre": f"{ord('I') - 64:02d}17"}
    for items in CODES.values():
        for title, _, _, code, _ in items:
            assert len(code) == 4 and code.isdigit(), title
            assert want.get(title, code) == code, (title, code, want[title])


def second(pairs=None):
    """series_2.py in the shape of LIES, ORDERS and CODES; the (French, English) pairs go to `pairs`."""
    pools = {f: {1: [], 2: [], 3: []} for f in ("lie", "order", "code")}
    def fr(text):
        a, b = [t.strip() for t in text.split("¦")]
        if pairs is not None: pairs.append((a, b))
        return a
    for block in SERIES.split("###")[1:]:
        lines = [l for l in block.strip().splitlines() if l.strip()]
        kind, title = [x.strip() for x in lines[0].split("|", 1)]
        why = [fr(l[1:]) for l in lines if l.startswith("=")]
        code = [l[1:].strip() for l in lines if l.startswith("#")]
        pieces = [(p[0].strip(), fr(p[1]), fr(p[2])) for p in (l.split("|") for l in lines[1:] if re.match(r"[a-z]+ \|", l))]
        head = [fr(l) for l in lines[1:] if not re.match(r"[a-z]+ \||[=#]", l)]
        level = int(kind[1])
        if kind[0] == "L": pools["lie"][level].append((fr(title), head[0], head[1], pieces[0], pieces[1:], why[0]))
        elif kind[0] == "O": pools["order"][level].append((fr(title), head[0], pieces, why))
        else: pools["code"][level].append((fr(title), head[0], pieces, code[0], why[0]))
    return pools


def nbsp(value):
    """« 16 h 47 » never breaks between two lines."""
    if isinstance(value, dict): return {k: nbsp(v) for k, v in value.items()}
    if isinstance(value, list): return [nbsp(v) for v in value]
    if not isinstance(value, str): return value
    return re.sub(r"(\d) h\b(?: (\d))?", lambda m: f"{m[1]}\u00a0h" + (f"\u00a0{m[2]}" if m[2] else ""), value)


def build():
    check_codes()
    first = {"lie": {k: list(v) for k, v in LIES.items()}, "order": {k: list(v) for k, v in ORDERS.items()},
             "code": {k: list(v) for k, v in CODES.items()}}
    pools, out = first, []
    for i in range(120):
        if i == 60:
            assert not any(v for p in pools.values() for v in p.values())
            pools = second()
        fmt, level = FORMATS[i % 60 % 4], LEVELS[i % 60 % 7]
        item = pools[fmt][level].pop(0)
        rnd = random.Random(1000 + i)
        piece = lambda n, p: {"id": f"{n}", "kind": p[0], "source": p[1], "text": p[2]}
        entry = {"id": f"d{i + 1:02d}", "format": fmt, "level": level, "title": item[0]}
        if fmt == "lie":
            _, who, statement, right, others, why = item
            pieces = [right] + others
            order = list(range(5)); rnd.shuffle(order)
            shown = [piece("abcde"[n], pieces[k]) for n, k in enumerate(order)]
            entry |= {"who": who, "context": statement, "pieces": shown, "answer": ["abcde"[order.index(0)]], "explanation": why}
        elif fmt == "order":
            _, context, pieces, because = item
            order = list(range(5))
            while order == sorted(order) or order[0] == 0 or sum(a == b for a, b in enumerate(order)) > 1: rnd.shuffle(order)
            shown = [piece("abcde"[n], pieces[k]) for n, k in enumerate(order)]
            entry |= {"context": context, "pieces": shown, "answer": ["abcde"[order.index(k)] for k in range(5)], "steps": because}
        else:
            _, context, clues, code, why = item
            entry |= {"context": context, "pieces": [piece("abc"[n], p) for n, p in enumerate(clues)], "answer": list(code), "explanation": why}
        out.append(entry)
    assert not any(v for p in pools.values() for v in p.values()), {f: {k: len(v) for k, v in p.items()} for f, p in pools.items()}
    return nbsp(out)


if __name__ == "__main__":
    items = build()
    if "--blind" in sys.argv:
        for e in items:
            print(f"\n[{e['id']}] {e['format']} · {e['title']} · {e.get('who', '')}\n  « {e['context']} »")
            for p in e["pieces"]: print(f"   {p['id']}. ({p['source']}) {p['text']}")
    else:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(json.dumps({"schema": 1, "challenges": items}, ensure_ascii=False, indent=1) + "\n")
        print(len(items), "défis →", OUT)

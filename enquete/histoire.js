"use strict";
/* L'histoire : que des données. {moi} {a} {b} {c} = les prénoms ; {d:a} = « de Sacha » ou « d'Alix ».
   Rien n'indique si quelqu'un est un homme ou une femme : on peut y mettre n'importe quels prénoms.
   k = l'indice que ce passage donne. */
const HISTOIRE = {
  prenoms: { moi: "Camille", a: "Sacha", b: "Alix", c: "Noa" },
  ordre: ["b", "a", "c"],
  menteur: "a",
  duree: 240,
  rallonge: 90,
  heure: [10, 20],

  conversations: [
    { id: "groupe", nom: "Week-end au vert", groupe: true, nonLus: 4, msgs: [
      { d: "Hier" },
      { f: "moi", t: "11:24", p: "disque" },
      { f: "moi", t: "11:24", x: "Regardez ce que j'ai trouvé à la brocante 😭 320 €. On rêve." },
      { f: "c", t: "11:26", x: "320 €, c'est pile la cagnotte. Manger ou danser, faut choisir" },
      { f: "moi", t: "11:27", x: "J'ai laissé mon numéro à la dame, au cas où elle baisse le prix 😇" },
      { f: "c", t: "15:52", p: "foret", k: "echarpe" },
      { f: "c", t: "15:52", x: "On a perdu {a}. Suivez l'écharpe jaune.", k: "echarpe" },
      { f: "a", t: "15:53", x: "Riez, riez. Moi j'ai chaud.", k: "echarpe" },
      { f: "b", t: "18:45", x: "Qui a mis ses chaussures trempées devant le poêle ???" },
      { f: "c", t: "18:46", x: "Pardon" },
      { f: "moi", t: "19:32", p: "boite" },
      { f: "moi", t: "19:32", x: "La cagnotte est là : 320 €, boîte bleue. On paie la maison demain avec." },
      { f: "b", t: "23:50", x: "Je sors prendre l'air. J'emprunte l'écharpe jaune, ça caille" },
      { d: "Aujourd'hui" },
      { f: "b", t: "00:05", x: "De retour. Écharpe remise au porte-manteau. Bonne nuit" },
      { f: "moi", t: "09:14", p: "vide" },
      { f: "moi", t: "09:14", x: "Euh. La boîte est vide." },
      { f: "moi", t: "09:14", x: "Qui a touché à la cagnotte ? Je rigole pas." },
      { f: "b", t: "09:16", x: "Pas moi. Après ma balade de minuit, j'ai dormi d'une traite jusqu'à 9 h.", k: "dit_b" },
      { f: "a", t: "09:17", x: "Moi non plus. Au lit à 23 h, debout à 9 h. J'ai rien entendu.", k: "dit_a" },
      { f: "c", t: "09:19", x: "Debout à 7 h 30, un café à la fenêtre, puis retour sous la couette. J'ai croisé personne.", k: "dit_c" },
      { f: "b", t: "09:21", x: "Quelqu'un est peut-être entré ?" },
      { f: "moi", t: "09:22", x: "Rien de cassé. C'est l'un de vous trois." },
    ] },
    { id: "a", qui: "a", nonLus: 0, msgs: [
      { d: "Vendredi" },
      { f: "a", t: "14:10", x: "Je te dois encore 40 € pour le train. Lundi sans faute" },
      { f: "moi", t: "14:12", x: "T'inquiète" },
      { d: "Hier" },
      { f: "a", t: "22:58", x: "Je monte. Je tombe de sommeil. À demain 🌙" },
      { direct: "partage", d2: "Aujourd'hui" },
    ] },
    { id: "b", qui: "b", nonLus: 3, msgs: [
      { d: "Vendredi" },
      { f: "b", t: "09:10", x: "Je prends les cartes et le fromage" },
      { f: "moi", t: "09:15", x: "Et moi la bonne humeur" },
      { d: "Aujourd'hui" },
      { f: "b", t: "07:38", x: "Y a plus d'eau chaude 😭😭", k: "douche" },
      { f: "b", t: "07:39", x: "Bon. Douche froide. Bonjour dimanche.", k: "douche" },
      { f: "b", t: "09:31", x: "Tu crois que c'est moi ? Franchement, j'aurais pris la boîte avec. Elle est jolie" },
    ] },
    { id: "c", qui: "c", nonLus: 0, msgs: [
      { d: "Hier" },
      { f: "c", t: "20:15", p: "chat" },
      { f: "c", t: "20:15", x: "Le chat des voisins a pris ma place" },
      { d: "Aujourd'hui" },
      { f: "c", t: "07:41", p: "tasse", k: "cafe" },
      { f: "c", t: "07:42", x: "Vue de ce matin. Pas un bruit dans la maison, c'est beau", k: "cafe" },
      { f: "moi", t: "09:05", x: "Magnifique" },
    ] },
    { id: "maman", nom: "Maman", nonLus: 1, msgs: [
      { d: "Hier" },
      { f: "maman", t: "12:01", x: "Je t'ai laissé un message. Couvre-toi bien." },
      { f: "moi", t: "12:30", x: "Mamaaan. J'ai plus 8 ans" },
      { f: "maman", t: "12:31", x: "Non. Tu en as 30 lundi. Ça n'empêche pas les bonnets." },
      { d: "Aujourd'hui" },
      { f: "maman", t: "09:50", x: "Alors, ce week-end ?" },
    ] },
    { id: "gite", nom: "Gîte des Tilleuls", nonLus: 0, msgs: [
      { d: "Vendredi" },
      { f: "gite", t: "16:00", x: "Bienvenue ! La porte et le ballon d'eau chaude sont dans l'appli Maison. Le ballon fait deux douches, pas trois 🙂" },
      { f: "moi", t: "16:20", x: "Merci, à tout à l'heure" },
      { d: "Hier" },
      { f: "gite", t: "10:02", x: "Pensez à la brocante, place de l'église. Le dimanche, ils déballent dès 7 h." },
    ] },
  ],

  directs: {
    partage: { f: "a", t: "10:22", x: "Laisse tomber la cagnotte. On remet 80 € chacun et on n'en parle plus, ok ?" },
  },

  vocaux: [
    { id: "josette", nom: "06 39 98 41 07", quand: "Aujourd'hui, 10:21", son: "josette", s: 13, k: "vocal", tard: true,
      x: "Bonjour, c'est Josette, de la brocante. C'est pour la personne de ce matin, sept heures et demie. Vous avez oublié votre écharpe jaune sur mon stand. Je remballe à treize heures. Et ne vous inquiétez pas. Moi, je n'ai rien dit." },
    { id: "maman", nom: "Maman", quand: "Hier, 11:58", son: "maman", s: 7,
      x: "Coucou, c'est maman. Pense à rapporter mon plat à gratin, hein ? Et couvre-toi, ils annoncent du brouillard." },
  ],
  appels: [
    { nom: "06 39 98 41 07", quand: "10:21", sens: "Manqué · message vocal", rate: true, tard: true },
    { nom: "Maman", quand: "Hier", sens: "Manqué · message vocal", rate: true },
    { nom: "Gîte des Tilleuls", quand: "Vendredi", sens: "Sortant · 2 min" },
    { nom: "{c}", quand: "Vendredi", sens: "Entrant · 1 min" },
  ],

  photos: [
    { id: "vide", quand: "Aujourd'hui, 09:13", de: "Prise avec ce téléphone", x: "La boîte bleue, vide, sur l'étagère." },
    { id: "tasse", quand: "Aujourd'hui, 07:41", de: "Reçue de {c}", x: "Un café fume devant la fenêtre. Dehors, le jardin du gîte.", k: "cafe" },
    { id: "cartes", quand: "Hier, 22:21", de: "Prise avec ce téléphone", x: "Partie de cartes. Quatre joueurs." },
    { id: "feu", quand: "Hier, 21:40", de: "Prise avec ce téléphone", x: "Des chaussettes devant le poêle." },
    { id: "raclette", quand: "Hier, 20:34", de: "Prise avec ce téléphone", x: "Raclette." },
    { id: "chat", quand: "Hier, 20:15", de: "Reçue de {c}", x: "Un chat gris endormi sur le canapé." },
    { id: "boite", quand: "Hier, 19:31", de: "Prise avec ce téléphone", x: "La boîte bleue, une enveloppe dedans." },
    { id: "manteaux", quand: "Hier, 18:50", de: "Prise avec ce téléphone", x: "Le porte-manteau de l'entrée, avec une écharpe jaune." },
    { id: "foret", quand: "Hier, 15:50", de: "Reçue de {c}", x: "Dans la brume, {a} de dos, avec l'écharpe jaune.", k: "echarpe" },
    { id: "disque", quand: "Hier, 11:23", de: "Prise avec ce téléphone", x: "Un tourne-disque rouge, à la brocante." },
    { id: "maison", quand: "Vendredi, 16:48", de: "Prise avec ce téléphone", x: "Le gîte, à l'arrivée." },
  ],

  maison: [
    { d: "Aujourd'hui" },
    { t: "08:21", x: "Porte d'entrée ouverte", y: "de l'extérieur", k: "porte" },
    { t: "07:36", x: "Ballon d'eau chaude vide", y: "remplissage en cours", k: "douche", goutte: true },
    { t: "07:06", x: "Porte d'entrée ouverte", y: "de l'intérieur", k: "porte" },
    { t: "00:04", x: "Porte d'entrée ouverte", y: "de l'extérieur" },
    { d: "Hier" },
    { t: "23:51", x: "Porte d'entrée ouverte", y: "de l'intérieur" },
    { t: "17:58", x: "Porte d'entrée ouverte", y: "de l'extérieur" },
    { t: "14:06", x: "Porte d'entrée ouverte", y: "de l'intérieur" },
    { t: "12:35", x: "Porte d'entrée ouverte", y: "de l'extérieur" },
    { t: "10:48", x: "Porte d'entrée ouverte", y: "de l'intérieur" },
  ],

  agenda: [
    { d: "Samedi" }, { t: "10:45", x: "Brocante, place de l'église" }, { t: "14:00", x: "Balade en forêt" },
    { d: "Dimanche" }, { t: "07:00", x: "Brocante, dernier jour", y: "jusqu'à 13 h" }, { t: "14:00", x: "Rendre les clés du gîte" },
    { d: "Lundi" }, { t: "journée", x: "30 ans 🎂", y: "Personne n'en a parlé. Tant pis." },
    { d: "Mardi" }, { t: "09:30", x: "Dentiste" },
  ],

  notes: [
    { titre: "Comptes du week-end", quand: "Hier", x: "4 × 80 € = 320 €\nEn liquide, dans la boîte bleue.\n\nÀ payer dimanche : la maison." },
    { titre: "Un jour, chez moi", quand: "Hier", x: "Un vrai canapé\nUne plante qui survit\nUn tourne-disque. Le rouge. Un jour." },
    { titre: "Courses", quand: "Vendredi", x: "Pommes de terre\nCornichons\nCafé (beaucoup)\nBougies" },
  ],

  indices: {
    porte: "Quelqu'un est sorti de 7 h 06 à 8 h 21.",
    vocal: "À 7 h 30, à la brocante, cette personne a oublié une écharpe jaune.",
    echarpe: "L'écharpe jaune, c'est celle {d:a}.",
    douche: "À 7 h 38, {b} râlait sous une douche froide. Dans la maison, donc.",
    cafe: "À 7 h 41, {c} photographiait le jardin depuis la fenêtre.",
  },
  erreurs: {
    b: "C'est vrai, {b} n'a pas dormi « d'une traite jusqu'à 9 h ». Mais à 7 h 38, sous sa douche froide, {b} était bien dans la maison.",
    c: "À 7 h 41, {c} était à la fenêtre avec un café. La photo montre le jardin du gîte.",
  },
  piste: "Quelqu'un est sorti ce matin et n'est rentré qu'à 8 h 21. Cherche où cette personne est allée, et ce qu'elle a oublié là-bas.",
  aveu: [
    { f: "a", t: "10:26", x: "Bon. OK. J'ai menti." },
    { f: "a", t: "10:26", x: "À 7 h, j'ai filé à la brocante. Josette ne prend que le liquide, alors j'ai emprunté la cagnotte. Je remets les 320 € demain." },
    { f: "a", t: "10:27", p: "cadeau" },
    { f: "a", t: "10:27", x: "Tu as 30 ans demain. Tu croyais vraiment qu'on allait oublier ?" },
    { f: "a", t: "10:28", x: "Par contre, si quelqu'un peut aller chercher mon écharpe…" },
  ],
};

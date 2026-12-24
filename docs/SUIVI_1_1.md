# Suivi de la 1.1 (branche `release/1.1`)

Où reprendre si le travail s'arrête : la première étape non cochée. Un commit par étape, tests et CaseLint verts.
`release/1.0` est arrêtée : tout se fait ici.

- [x] 1. La Confrontation (5 enquêtes, 21 face-à-face)
- [x] 2. L'affaire du jour (60 défis)
- [x] 3. Le téléphone vivant
- [x] 4. Et après ? (épilogues, phrases de Lacaze)
- [x] 5. Enquêtes #006, #007, #008 (écrites, illustrées, sonorisées, passées sur iPhone)
- [x] Contrôle final, textes App Store, version 1.1.0, TestFlight : build 40.1, accepté par Apple le 23 décembre 2026.
      Remplacé par le 41.1 (tous les modes ouverts, rappels, portraits), accepté par Apple le même jour.
- [x] La 1.1.0 est la première version publiée, la 1.0.0 ne sort pas (décision du porteur de projet, 23 décembre 2026).
      Fiche App Store en 1.1.0 : textes, notes, cinq images, build 42.1, sortie automatique dès l'accord d'Apple.
- [x] Série complète 51282938023 : 21 sur 22 ; testChallengeLevelsAndReplay rejoué seul, vert (51310560506).
- [x] testLargeText a trouvé un défaut : le bandeau d'un appel couvrait les icônes 8 s et avalait les touchers. Corrigé dans le
      build 42.1, associé à la fiche. testLargeText et testQuitAndResume verts (51336639539), les 21 autres aussi (51320245664).
- [x] 1.1.0 (42.1) envoyée à la validation d'Apple le 23 décembre 2026, à la demande du porteur de projet.
      Retirée le même jour : la politique de confidentialité n'était pas accessible dans l'app (règle 5.1.1 d'Apple).
- [x] Paramètres : « Assistance et contact » et « Politique de confidentialité ». Build 43.3.
- [x] 1.1.0 (43.3) envoyée à la validation d'Apple le 23 décembre 2026 à 23 h 55 UTC, sortie automatique dès l'accord.
      Tests (51434889681) : 21 sur 22, grand iPhone 4 sur 4, petit iPhone 3 sur 4. Les deux échecs viennent des tests, vus sur
      leurs enregistrements (rangée plus bas non défilée ; deux notifications sous le doigt), corrigés ensuite.
      Tests corrigés, rejoués (51468089535) : tout est vert, grand iPhone 4 sur 4 et petit iPhone 4 sur 4.
- [ ] Par le porteur de projet : l'essai sur iPhone et l'écoute des voix.

## Choix notés

- Confrontation : le responsable n'avoue l'acte que sur le rapport, après le verdict. Avant, seules ses réactions parlent.
- AVEUX COMPLETS = 3 bonnes pièces ; PARTIELS = 1 ou 2 ; SILENCE = aucune, ou deux erreurs. Pour un innocent, l'aveu est
  celui de son petit secret.
- « Revenir au dossier » n'est proposé que s'il reste du temps, à tous les suspects de la même façon.
- 23 décembre 2026, demandé par le porteur de projet après son essai : tous les modes ouverts dès la première entrée (l'affaire
  du jour a son onglet « Défi »), autorisation des notifications demandée une fois à l'arrivée au Bureau, rappels locaux à 18 h 30
  (un par jour au plus, une semaine, puis silence), interrupteur dans Paramètres. Mêmes changements dans la 1.0, sans le défi.
- « Maintenir l'accusation » contient un mot banni de l'interface : permis pour ce seul bouton, demandé par le porteur.
- L'affaire du jour : chronologie au toucher (1, 2, 3…) plutôt qu'en glissant, plus simple sur petit iPhone et VoiceOver.
  Après un essai raté, on dit combien de pièces ou de chiffres sont à leur place, jamais lesquels.
- « Jours de suite » compte les jours joués, réussis ou non. Rien n'est dit quand la série s'arrête.
- Les 60 défis ont été résolus à partir de leurs seuls textes ; trois étaient ambigus et ont été réécrits. C'est l'auteur
  des défis qui les a relus : un essai par une vraie personne reste utile.
- Téléphone vivant : un appel sonne 8 s (« Vous ne pouvez pas décrocher »), quelqu'un écrit 8 s puis renonce (jamais le
  responsable), un message est supprimé. Un message supprimé sous les yeux du joueur va dans la Corbeille : récupérable.
- Dans une liste ouverte, ce qui arrive attend derrière « 1 nouveau message » : rien ne bouge sous les yeux ni sous le doigt.
- Et après ? : sur le rapport, 3 ou 4 messages ou coupures de presse selon la fin (résolu, résolu sans aveux, mauvaise
  personne, temps écoulé), et une phrase de Lacaze (8 s au plus). Après un échec, rien ne nomme le responsable (testé).
  Les 10 phrases ont été retranscrites par machine et correspondent au texte ; le ton reste à écouter.
- Deux téléphones (#006) : le choix est sur l'écran d'accueil ; chacun a ses contacts, ses appels, ses notifications.
- #006 : le mécanisme est une horloge reculée de 40 minutes. Les photos et les appels suivent l'horloge du téléphone, les
  messages celle du réseau (l'app ne l'explique pas : le téléphone de Théo le dit lui-même, à 0 h 12).
- #007 : personne n'a voulu tuer. Le proche (le mari) ment sur le deuxième stylo ; une question permet de le lui montrer.
- #008 : à 7 h 36, le téléphone reçoit un message de Justine elle-même. Ni nécessaire, ni une pièce.
- Voix des vocaux #006–#008 : trois voix déjà vérifiées pour l'usage commercial dans la 1.0, avec un autre jeu.
